#pragma once

// ============================================================
//  Pure control logic — no hardware dependencies.
//  Compiles on host (Mac/Linux) for testing AND on ESP32.
//
//  X-axis: NEMA17 steppers (position-controlled)
//  Y-axis: 360° continuous rotation servos (speed-controlled)
// ============================================================

#ifdef ARDUINO
#include <Arduino.h>
#else
#include <cstdint>
#include <cmath>
#include <algorithm>
using std::min;
using std::max;
#endif

struct GimbalState {
    // Stepper (X-axis): position in steps, unbounded
    long stepperTargetPos;
    long stepperCurrentPos;

    // 360° servo (Y-axis): speed-controlled, position estimated
    float servoSpeed;          // current speed command (-90..+90, 0 = stopped)
    float servoEstimatedAngle; // estimated position in degrees (wraps 0-360)

    // Config
    int   stepsPerCount;       // stepper steps per trackball delta unit
    float servoSpeedSens;      // speed added per trackball delta unit
    float servoSpeedDecay;     // multiplicative decay per tick (0-1)
    float servoSpeedMax;       // max absolute speed value
    float servoDeadzone;       // below this speed, snap to 0
    float servoDegPerSecAtMax; // rotation speed (deg/s) at max servo speed
};

inline void gimbal_init(GimbalState &s,
                         int stepsPerCount,
                         float servoSpeedSens,
                         float servoSpeedDecay,
                         float servoSpeedMax,
                         float servoDeadzone,
                         float servoDegPerSecAtMax) {
    s.stepperTargetPos   = 0;
    s.stepperCurrentPos  = 0;
    s.servoSpeed         = 0.0f;
    s.servoEstimatedAngle = 0.0f;
    s.stepsPerCount      = stepsPerCount;
    s.servoSpeedSens     = servoSpeedSens;
    s.servoSpeedDecay    = servoSpeedDecay;
    s.servoSpeedMax      = servoSpeedMax;
    s.servoDeadzone      = servoDeadzone;
    s.servoDegPerSecAtMax = servoDegPerSecAtMax;
}

// Apply trackball deltas. Returns true if anything changed.
inline bool gimbal_update(GimbalState &s, int dx, int dy) {
    bool changed = false;

    if (dx != 0) {
        s.stepperTargetPos += (long)dx * s.stepsPerCount;
        changed = true;
    }

    if (dy != 0) {
        s.servoSpeed += (float)dy * s.servoSpeedSens;
        // Clamp to max speed
        if (s.servoSpeed > s.servoSpeedMax)  s.servoSpeed = s.servoSpeedMax;
        if (s.servoSpeed < -s.servoSpeedMax) s.servoSpeed = -s.servoSpeedMax;
        changed = true;
    }

    return changed;
}

// Called every tick (e.g. every TRACKBALL_POLL_MS).
// Decays servo speed and updates estimated angle.
// dt_sec = time since last tick in seconds.
// Returns the PWM value to write to the servo (0-180, 90=stop).
inline int gimbal_servo_tick(GimbalState &s, float dt_sec) {
    // Decay speed (simulates friction / momentum loss)
    s.servoSpeed *= s.servoSpeedDecay;

    // Deadzone: snap to stop if speed is very low
    if (s.servoSpeed > -s.servoDeadzone && s.servoSpeed < s.servoDeadzone) {
        s.servoSpeed = 0.0f;
    }

    // Update estimated angle based on current speed
    // Speed is normalized: servoSpeedMax maps to servoDegPerSecAtMax
    float degPerSec = (s.servoSpeed / s.servoSpeedMax) * s.servoDegPerSecAtMax;
    s.servoEstimatedAngle += degPerSec * dt_sec;

    // Wrap angle to 0-360
    while (s.servoEstimatedAngle >= 360.0f) s.servoEstimatedAngle -= 360.0f;
    while (s.servoEstimatedAngle < 0.0f)    s.servoEstimatedAngle += 360.0f;

    // Convert speed to PWM: 90 = stop, 0 = full CW, 180 = full CCW
    int pwm = 90 + (int)(s.servoSpeed);
    if (pwm < 0)   pwm = 0;
    if (pwm > 180) pwm = 180;
    return pwm;
}

// Simulate one tick of the stepper ISR (move one step towards target).
// Returns the step direction taken: +1, -1, or 0 (already at target).
inline int gimbal_step_tick(GimbalState &s) {
    long diff = s.stepperTargetPos - s.stepperCurrentPos;
    if (diff == 0) return 0;
    int dir = (diff > 0) ? 1 : -1;
    s.stepperCurrentPos += dir;
    return dir;
}
