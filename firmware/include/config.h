#pragma once

// ============================================================
//  SHRIMP EYEBALL GIMBAL — Pin & parameter configuration
// ============================================================

// ---------- PS/2 Trackball pins ----------
// Most spherical mice/trackballs speak PS/2.
// Connect CLK and DATA with 4.7kΩ pull-ups to 3.3V.
#define TRACKBALL_CLK_PIN   34   // PS/2 clock  (input, interrupt-capable)
#define TRACKBALL_DATA_PIN  35   // PS/2 data   (input)

// ---------- NEMA17 Stepper (X-axis, 2 motors) ----------
// Using A4988 / DRV8825 stepper drivers.
// Each driver needs STEP + DIR. ENABLE is active-low.
#define STEPPER1_STEP_PIN   26
#define STEPPER1_DIR_PIN    27
#define STEPPER2_STEP_PIN   14
#define STEPPER2_DIR_PIN    12
#define STEPPER_ENABLE_PIN  25   // shared enable for both drivers

// Stepper parameters
#define STEPPER_MAX_SPEED       800    // steps/sec
#define STEPPER_ACCELERATION    400    // steps/sec²
#define STEPS_PER_TRACKBALL_COUNT  2   // stepper steps per trackball delta unit

// ---------- 360° Continuous Rotation Servos (Y-axis, 2 motors) ----------
// MG90S CR / FS90R — continuous rotation, no position feedback.
// write(90) = stop, write(0) = full CW, write(180) = full CCW.
// We track position ourselves by integrating speed over time.
#define SERVO1_PIN  16
#define SERVO2_PIN  17

// Servo parameters — 360° continuous rotation
#define SERVO_SPEED_SENSITIVITY  0.8f  // servo speed per trackball delta unit (0-90 range)
#define SERVO_SPEED_DECAY        0.92f // per-tick decay so servo slows when you stop moving
#define SERVO_SPEED_MAX          90.0f // max offset from center (90±90 → 0 or 180)
#define SERVO_DEADZONE           3.0f  // ignore speed below this (servo jitter near stop)
#define SERVO_STOP_VALUE         90    // PWM value that means "stop" for continuous servo

// Position tracking (estimated, no encoder feedback)
#define SERVO_DEG_PER_SEC_AT_MAX 360.0f  // approx rotation speed at full throttle

// ---------- General ----------
#define TRACKBALL_POLL_MS   5    // how often to read accumulated deltas
#define SERIAL_DEBUG        1    // 1 = print debug info on Serial
