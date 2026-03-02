#pragma once
#include <Arduino.h>
#include "config.h"

// ============================================================
//  PS/2 Trackball reader (interrupt-driven)
//
//  PS/2 protocol: host reads 11-bit frames on each falling edge
//  of CLK.  Frame = 1 start + 8 data + 1 parity + 1 stop.
//  Mice send 3-byte packets: [status, dx, dy].
// ============================================================

class PS2Trackball {
public:
    void begin();

    // Call from loop() — returns true when a new packet is ready.
    // dx/dy are signed movement counts since last call.
    bool read(int &dx, int &dy);

    // ISR callback (must be public so the C trampoline can reach it)
    void IRAM_ATTR onClockFalling();

private:
    // Bit-level reception
    volatile uint8_t  _bitCount  = 0;
    volatile uint8_t  _frameByte = 0;

    // Packet assembly (3 bytes per mouse packet)
    volatile uint8_t  _packet[3] = {};
    volatile uint8_t  _packetIdx = 0;
    volatile bool     _packetReady = false;

    // Accumulated deltas (may span multiple packets)
    volatile int16_t  _accumDx = 0;
    volatile int16_t  _accumDy = 0;

    void sendByte(uint8_t b);          // host-to-device
    void sendCommand(uint8_t cmd);     // send + wait for ACK
};

// Singleton
extern PS2Trackball trackball;
