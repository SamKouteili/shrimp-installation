#include <Arduino.h>
#include <ESP32Servo.h>
#include "config.h"
#include "ps2_trackball.h"
#include "gimbal_control.h"

// ============================================================
//  SHRIMP EYEBALL GIMBAL — Main firmware
//
//  Trackball X-axis  →  2× NEMA17 steppers (via A4988 drivers)
//  Trackball Y-axis  →  2× 360° continuous rotation servos
//
//  Both eyeballs move in unison (same deltas).
//  Control logic lives in gimbal_control.h (shared with tests).
// ============================================================

// ----- Servos (360° continuous rotation) -----
Servo servo1;
Servo servo2;

// ----- Shared control state -----
GimbalState gimbal;

hw_timer_t *stepTimer = NULL;
unsigned long lastLoopMicros = 0;

// ----- Stepper ISR: one step pulse per interrupt -----
void IRAM_ATTR onStepTimer() {
    int dir = gimbal_step_tick(gimbal);
    if (dir == 0) return;

    uint8_t dirLevel = (dir > 0) ? HIGH : LOW;
    digitalWrite(STEPPER1_DIR_PIN, dirLevel);
    digitalWrite(STEPPER2_DIR_PIN, dirLevel);

    digitalWrite(STEPPER1_STEP_PIN, HIGH);
    digitalWrite(STEPPER2_STEP_PIN, HIGH);
    delayMicroseconds(3);
    digitalWrite(STEPPER1_STEP_PIN, LOW);
    digitalWrite(STEPPER2_STEP_PIN, LOW);
}

// ----- Setup -----
void setup() {
    Serial.begin(115200);
    Serial.println("=== Shrimp Eyeball Gimbal (360 servo) ===");

    gimbal_init(gimbal,
                STEPS_PER_TRACKBALL_COUNT,
                SERVO_SPEED_SENSITIVITY,
                SERVO_SPEED_DECAY,
                SERVO_SPEED_MAX,
                SERVO_DEADZONE,
                SERVO_DEG_PER_SEC_AT_MAX);

    // Stepper pins
    pinMode(STEPPER1_STEP_PIN, OUTPUT);
    pinMode(STEPPER1_DIR_PIN,  OUTPUT);
    pinMode(STEPPER2_STEP_PIN, OUTPUT);
    pinMode(STEPPER2_DIR_PIN,  OUTPUT);
    pinMode(STEPPER_ENABLE_PIN, OUTPUT);
    digitalWrite(STEPPER_ENABLE_PIN, LOW);

    // Stepper timer ISR
    stepTimer = timerBegin(0, 80, true);
    timerAttachInterrupt(stepTimer, &onStepTimer, true);
    timerAlarmWrite(stepTimer, 1000000 / STEPPER_MAX_SPEED, true);
    timerAlarmEnable(stepTimer);

    // Servos — start stopped
    servo1.attach(SERVO1_PIN);
    servo2.attach(SERVO2_PIN);
    servo1.write(SERVO_STOP_VALUE);
    servo2.write(SERVO_STOP_VALUE);

    trackball.begin();
    lastLoopMicros = micros();

    Serial.println("Ready. Move the trackball.");
}

// ----- Loop -----
void loop() {
    unsigned long now = micros();
    float dt_sec = (now - lastLoopMicros) / 1000000.0f;
    lastLoopMicros = now;

    int dx = 0, dy = 0;
    trackball.read(dx, dy);

    gimbal_update(gimbal, dx, dy);

    // Tick servo: decay speed, update position estimate, get PWM
    int servoPwm = gimbal_servo_tick(gimbal, dt_sec);
    servo1.write(servoPwm);
    servo2.write(servoPwm);

#if SERIAL_DEBUG
    if (dx != 0 || dy != 0) {
        Serial.printf("TB dx=%d dy=%d | stepper=%ld | servo_spd=%.1f pwm=%d est=%.1f\n",
                      dx, dy, gimbal.stepperTargetPos,
                      gimbal.servoSpeed, servoPwm, gimbal.servoEstimatedAngle);
    }
#endif

    delay(TRACKBALL_POLL_MS);
}
