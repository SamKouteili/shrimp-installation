#!/usr/bin/env python3
"""
Shrimp Camera Bridge
====================
Fetches MJPEG streams from ESP32-CAMs and sends raw pixel matrices
to Max/MSP Jitter via the jit.net.recv TCP protocol.

Usage:
    # With real cameras:
    python3 cam_bridge.py \
        --cam1 http://192.168.1.100:81/stream \
        --cam2 http://192.168.1.101:81/stream

    # Test mode (no cameras needed):
    python3 cam_bridge.py --test

    # Custom ports:
    python3 cam_bridge.py --test --port1 7401 --port2 7402

Dependencies:
    pip3 install opencv-python numpy
"""

import argparse
import socket
import struct
import threading
import time
import sys
import signal
import numpy as np

# Try to import cv2, give helpful error if missing
try:
    import cv2
except ImportError:
    print("ERROR: opencv-python not installed. Run: pip3 install opencv-python")
    sys.exit(1)

# ── Jitter network protocol constants ──
# jit.net.recv expects TCP packets with a 288-byte header + raw pixel data.
# Header format (all little-endian int32, except timestamp which is float64):
#   bytes 0-3:    chunk ID = b'JMTX'
#   bytes 4-7:    size of data following chunk header (280 + pixel_data_size)
#   bytes 8-11:   planecount (4 for ARGB)
#   bytes 12-15:  type (0 = char/uint8)
#   bytes 16-19:  dimcount (2 for 2D matrix)
#   bytes 20-147: dim[32] (dimension sizes, only first 2 used)
#   bytes 148-275: dimstride[32] (byte strides, only first 2 used)
#   bytes 276-279: datasize (total pixel bytes)
#   bytes 280-287: timestamp (float64)
# Total header: 288 bytes.

JMTX_ID = b'JMTX'
TYPE_CHAR = 0
HEADER_SIZE = 288
WIDTH = 640
HEIGHT = 480
PLANES = 4  # ARGB
TARGET_FPS = 15


def build_jmtx_header(width, height, planes, datasize):
    """Build the 288-byte JMTX header for a Jitter matrix packet."""
    # Strides: bytes to advance per pixel (dim 0) and per row (dim 1)
    stride0 = planes  # bytes per pixel
    stride1 = width * planes  # bytes per row

    # Dimensions array (32 int32s, only first 2 used)
    dims = [0] * 32
    dims[0] = width
    dims[1] = height

    # Strides array (32 int32s, only first 2 used)
    strides = [0] * 32
    strides[0] = stride0
    strides[1] = stride1

    timestamp = time.time()

    # Pack header: 4s + 9 int32s + 32 int32s (dim) + 32 int32s (stride) + 1 int32 + 1 double
    header = struct.pack('<4s',  JMTX_ID)                    # chunk ID (4 bytes)
    header += struct.pack('<I', HEADER_SIZE - 8 + datasize)   # size after chunk header
    header += struct.pack('<I', planes)                       # planecount
    header += struct.pack('<I', TYPE_CHAR)                    # type = char
    header += struct.pack('<I', 2)                            # dimcount = 2
    header += struct.pack('<32I', *dims)                      # dim[32]
    header += struct.pack('<32I', *strides)                   # dimstride[32]
    header += struct.pack('<I', datasize)                     # datasize
    header += struct.pack('<d', timestamp)                    # timestamp

    assert len(header) == HEADER_SIZE, f"Header size mismatch: {len(header)} != {HEADER_SIZE}"
    return header


def frame_to_argb(frame_bgr, width, height):
    """Convert an OpenCV BGR frame to ARGB bytes for Jitter."""
    # Resize if needed
    h, w = frame_bgr.shape[:2]
    if w != width or h != height:
        frame_bgr = cv2.resize(frame_bgr, (width, height))

    # Convert BGR → RGBA, then swap to ARGB
    frame_rgba = cv2.cvtColor(frame_bgr, cv2.COLOR_BGR2RGBA)
    # RGBA → ARGB: move alpha channel from position 3 to position 0
    frame_argb = frame_rgba[:, :, [3, 0, 1, 2]]
    # Set alpha to 255 (fully opaque)
    frame_argb[:, :, 0] = 255
    return frame_argb.tobytes()


class CameraSender(threading.Thread):
    """Fetches MJPEG from one ESP32-CAM and sends frames to jit.net.recv."""

    def __init__(self, cam_url, jitter_port, cam_id, width=WIDTH, height=HEIGHT):
        super().__init__(daemon=True)
        self.cam_url = cam_url
        self.jitter_port = jitter_port
        self.cam_id = cam_id
        self.width = width
        self.height = height
        self.running = True
        self.sock = None
        self.connected = False
        self.frame_count = 0

    def connect_to_max(self):
        """Connect TCP socket to jit.net.recv in Max."""
        while self.running:
            try:
                self.sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
                self.sock.settimeout(5.0)
                self.sock.connect(('127.0.0.1', self.jitter_port))
                self.connected = True
                print(f"[cam{self.cam_id}] Connected to Max on port {self.jitter_port}")
                return True
            except (ConnectionRefusedError, socket.timeout, OSError) as e:
                print(f"[cam{self.cam_id}] Waiting for Max jit.net.recv on port {self.jitter_port}... ({e})")
                time.sleep(2)
        return False

    def send_frame(self, frame_bgr):
        """Send one frame as a JMTX packet to Max."""
        pixel_data = frame_to_argb(frame_bgr, self.width, self.height)
        header = build_jmtx_header(self.width, self.height, PLANES, len(pixel_data))
        try:
            self.sock.sendall(header + pixel_data)
            self.frame_count += 1
            return True
        except (BrokenPipeError, ConnectionResetError, OSError):
            print(f"[cam{self.cam_id}] Connection to Max lost, reconnecting...")
            self.connected = False
            return False

    def run(self):
        """Main loop: connect to camera, decode frames, send to Max."""
        frame_interval = 1.0 / TARGET_FPS

        while self.running:
            # Connect to Max
            if not self.connect_to_max():
                break

            # Open MJPEG stream
            print(f"[cam{self.cam_id}] Opening stream: {self.cam_url}")
            cap = cv2.VideoCapture(self.cam_url)
            if not cap.isOpened():
                print(f"[cam{self.cam_id}] Failed to open stream, retrying in 3s...")
                time.sleep(3)
                continue

            print(f"[cam{self.cam_id}] Stream opened, sending frames")
            last_frame_time = 0

            while self.running and self.connected:
                now = time.time()
                if now - last_frame_time < frame_interval:
                    time.sleep(0.001)
                    continue

                ret, frame = cap.read()
                if not ret:
                    print(f"[cam{self.cam_id}] Frame read failed, reconnecting stream...")
                    break

                if not self.send_frame(frame):
                    break

                last_frame_time = now

                if self.frame_count % (TARGET_FPS * 5) == 0:
                    print(f"[cam{self.cam_id}] {self.frame_count} frames sent")

            cap.release()
            if self.sock:
                self.sock.close()
                self.sock = None
                self.connected = False

    def stop(self):
        self.running = False
        if self.sock:
            try:
                self.sock.close()
            except OSError:
                pass


class TestSender(threading.Thread):
    """Generates test frames (no camera needed) and sends to jit.net.recv."""

    def __init__(self, jitter_port, cam_id, width=WIDTH, height=HEIGHT):
        super().__init__(daemon=True)
        self.jitter_port = jitter_port
        self.cam_id = cam_id
        self.width = width
        self.height = height
        self.running = True
        self.sock = None
        self.connected = False

    def connect_to_max(self):
        while self.running:
            try:
                self.sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
                self.sock.settimeout(5.0)
                self.sock.connect(('127.0.0.1', self.jitter_port))
                self.connected = True
                print(f"[test{self.cam_id}] Connected to Max on port {self.jitter_port}")
                return True
            except (ConnectionRefusedError, socket.timeout, OSError) as e:
                print(f"[test{self.cam_id}] Waiting for Max jit.net.recv on port {self.jitter_port}... ({e})")
                time.sleep(2)
        return False

    def run(self):
        frame_interval = 1.0 / TARGET_FPS
        frame_count = 0
        hue_offset = 0 if self.cam_id == 1 else 90  # different colors per camera

        while self.running:
            if not self.connect_to_max():
                break

            print(f"[test{self.cam_id}] Sending test frames (hue offset={hue_offset})")

            while self.running and self.connected:
                # Generate a color-cycling gradient frame
                hue = (frame_count * 2 + hue_offset) % 180
                hsv = np.zeros((self.height, self.width, 3), dtype=np.uint8)
                # Horizontal hue gradient
                hsv[:, :, 0] = np.linspace(hue, (hue + 60) % 180, self.width, dtype=np.uint8)
                hsv[:, :, 1] = 200  # saturation
                hsv[:, :, 2] = 180  # value
                # Add a moving vertical bar
                bar_x = int((frame_count * 4) % self.width)
                bar_w = 40
                hsv[:, bar_x:bar_x+bar_w, 2] = 255

                frame_bgr = cv2.cvtColor(hsv, cv2.COLOR_HSV2BGR)

                pixel_data = frame_to_argb(frame_bgr, self.width, self.height)
                header = build_jmtx_header(self.width, self.height, PLANES, len(pixel_data))

                try:
                    self.sock.sendall(header + pixel_data)
                except (BrokenPipeError, ConnectionResetError, OSError):
                    print(f"[test{self.cam_id}] Connection lost, reconnecting...")
                    self.connected = False
                    break

                frame_count += 1
                if frame_count % (TARGET_FPS * 5) == 0:
                    print(f"[test{self.cam_id}] {frame_count} test frames sent")

                time.sleep(frame_interval)

            if self.sock:
                self.sock.close()
                self.sock = None
                self.connected = False

    def stop(self):
        self.running = False
        if self.sock:
            try:
                self.sock.close()
            except OSError:
                pass


def main():
    parser = argparse.ArgumentParser(description="Shrimp Camera Bridge: ESP32-CAM → Max/Jitter")
    parser.add_argument('--cam1', type=str, default='http://192.168.1.100:81/stream',
                        help='URL of ESP32-CAM #1 MJPEG stream')
    parser.add_argument('--cam2', type=str, default='http://192.168.1.101:81/stream',
                        help='URL of ESP32-CAM #2 MJPEG stream')
    parser.add_argument('--port1', type=int, default=7401,
                        help='TCP port for jit.net.recv cam 1 (default: 7401)')
    parser.add_argument('--port2', type=int, default=7402,
                        help='TCP port for jit.net.recv cam 2 (default: 7402)')
    parser.add_argument('--test', action='store_true',
                        help='Test mode: send color-cycling frames without cameras')
    parser.add_argument('--width', type=int, default=WIDTH, help='Frame width (default: 640)')
    parser.add_argument('--height', type=int, default=HEIGHT, help='Frame height (default: 480)')
    args = parser.parse_args()

    print("=" * 50)
    print("  SHRIMP Camera Bridge")
    print("=" * 50)

    senders = []

    if args.test:
        print("TEST MODE — generating synthetic frames")
        print(f"  Cam 1 → localhost:{args.port1}")
        print(f"  Cam 2 → localhost:{args.port2}")
        print()
        print("Make sure Max is running with jit.net.recv on these ports.")
        print("Press Ctrl+C to stop.\n")
        senders = [
            TestSender(args.port1, 1, args.width, args.height),
            TestSender(args.port2, 2, args.width, args.height),
        ]
    else:
        print(f"  Cam 1: {args.cam1} → localhost:{args.port1}")
        print(f"  Cam 2: {args.cam2} → localhost:{args.port2}")
        print()
        print("Make sure Max is running with jit.net.recv on these ports.")
        print("Press Ctrl+C to stop.\n")
        senders = [
            CameraSender(args.cam1, args.port1, 1, args.width, args.height),
            CameraSender(args.cam2, args.port2, 2, args.width, args.height),
        ]

    # Handle Ctrl+C gracefully
    def shutdown(sig, frame):
        print("\nShutting down...")
        for s in senders:
            s.stop()
        sys.exit(0)

    signal.signal(signal.SIGINT, shutdown)
    signal.signal(signal.SIGTERM, shutdown)

    # Start sender threads
    for s in senders:
        s.start()

    # Wait for threads
    for s in senders:
        s.join()


if __name__ == '__main__':
    main()
