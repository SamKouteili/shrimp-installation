// ============================================================
//  Host-side unit tests for gimbal control logic.
//  Compile & run:  cd shrimp && make test
//
//  X-axis: NEMA17 steppers (position-controlled)
//  Y-axis: 360° continuous rotation servos (speed-controlled)
// ============================================================

#include <cstdio>
#include <cstdlib>
#include <cmath>
#include "../firmware/include/gimbal_control.h"

static int tests_run = 0;
static int tests_passed = 0;

#define ASSERT(cond, msg) do { \
    tests_run++; \
    if (!(cond)) { \
        printf("  FAIL: %s\n        %s:%d\n", msg, __FILE__, __LINE__); \
    } else { \
        tests_passed++; \
    } \
} while(0)

#define ASSERT_EQ(a, b, msg)    ASSERT((a) == (b), msg)
#define ASSERT_NEAR(a, b, eps, msg) ASSERT(fabs((double)(a)-(double)(b)) < (eps), msg)

static GimbalState make_default() {
    GimbalState s;
    gimbal_init(s,
        /*stepsPerCount=*/2,
        /*servoSpeedSens=*/0.8f,
        /*servoSpeedDecay=*/0.92f,
        /*servoSpeedMax=*/90.0f,
        /*servoDeadzone=*/3.0f,
        /*servoDegPerSecAtMax=*/360.0f);
    return s;
}

// ---- Test: initialization ----
void test_init() {
    printf("test_init\n");
    GimbalState s = make_default();

    ASSERT_EQ(s.stepperTargetPos, 0L, "stepper target starts at 0");
    ASSERT_EQ(s.stepperCurrentPos, 0L, "stepper current starts at 0");
    ASSERT_NEAR(s.servoSpeed, 0.0f, 0.01, "servo speed starts at 0");
    ASSERT_NEAR(s.servoEstimatedAngle, 0.0f, 0.01, "servo angle starts at 0");
    ASSERT_EQ(s.stepsPerCount, 2, "stepsPerCount = 2");
}

// ---- Test: X movement → stepper target ----
void test_x_movement() {
    printf("test_x_movement\n");
    GimbalState s = make_default();

    gimbal_update(s, 10, 0);
    ASSERT_EQ(s.stepperTargetPos, 20L, "dx=+10 with 2 steps/count -> target=20");

    gimbal_update(s, -5, 0);
    ASSERT_EQ(s.stepperTargetPos, 10L, "dx=-5 -> target backs off to 10");

    gimbal_update(s, -20, 0);
    ASSERT_EQ(s.stepperTargetPos, -30L, "dx=-20 -> target goes negative (-30)");

    // Servo speed should be unchanged
    ASSERT_NEAR(s.servoSpeed, 0.0f, 0.01, "servo speed unchanged by X movement");
}

// ---- Test: Y movement → servo speed ----
void test_y_movement() {
    printf("test_y_movement\n");
    GimbalState s = make_default();

    gimbal_update(s, 0, 10);
    // speed = 10 * 0.8 = 8.0
    ASSERT_NEAR(s.servoSpeed, 8.0f, 0.01, "dy=+10 * 0.8 -> speed=8.0");

    gimbal_update(s, 0, -20);
    // speed = 8.0 + (-20 * 0.8) = 8.0 - 16.0 = -8.0
    ASSERT_NEAR(s.servoSpeed, -8.0f, 0.01, "dy=-20 -> speed reverses to -8.0");

    // Stepper should be unchanged
    ASSERT_EQ(s.stepperTargetPos, 0L, "stepper unchanged by Y movement");
}

// ---- Test: servo speed clamping ----
void test_servo_speed_clamping() {
    printf("test_servo_speed_clamping\n");
    GimbalState s = make_default();

    // Push way past max (90)
    gimbal_update(s, 0, 200);  // 200 * 0.8 = 160, clamped to 90
    ASSERT_NEAR(s.servoSpeed, 90.0f, 0.01, "clamped at +90 (max speed)");

    // Push way past min (-90)
    gimbal_update(s, 0, -400);  // 90 + (-400*0.8) = 90-320 = -230, clamped to -90
    ASSERT_NEAR(s.servoSpeed, -90.0f, 0.01, "clamped at -90 (max reverse speed)");
}

// ---- Test: servo tick — decay and PWM output ----
void test_servo_tick() {
    printf("test_servo_tick\n");
    GimbalState s = make_default();

    gimbal_update(s, 0, 50);  // speed = 40.0
    ASSERT_NEAR(s.servoSpeed, 40.0f, 0.01, "initial speed = 40");

    // One tick with decay 0.92
    int pwm = gimbal_servo_tick(s, 0.005f);
    float expected_speed = 40.0f * 0.92f;  // 36.8
    ASSERT_NEAR(s.servoSpeed, expected_speed, 0.1, "speed decayed to ~36.8");

    // PWM should be 90 + speed = 90 + 36.8 ≈ 126
    ASSERT(pwm > 120 && pwm < 135, "PWM in expected range (~126)");

    // Many ticks: speed should decay towards 0
    for (int i = 0; i < 200; i++) {
        gimbal_servo_tick(s, 0.005f);
    }
    ASSERT_NEAR(s.servoSpeed, 0.0f, 0.01, "speed decayed to 0 after many ticks");
}

// ---- Test: servo deadzone ----
void test_servo_deadzone() {
    printf("test_servo_deadzone\n");
    GimbalState s = make_default();

    // Set a tiny speed below deadzone (3.0)
    gimbal_update(s, 0, 3);  // speed = 2.4, below deadzone
    int pwm = gimbal_servo_tick(s, 0.005f);
    // After decay: 2.4 * 0.92 = 2.208, below deadzone → snapped to 0
    ASSERT_NEAR(s.servoSpeed, 0.0f, 0.01, "speed below deadzone snaps to 0");
    ASSERT_EQ(pwm, 90, "PWM = 90 (stopped) when in deadzone");
}

// ---- Test: servo angle wraps 0-360 ----
void test_servo_angle_wrap() {
    printf("test_servo_angle_wrap\n");
    GimbalState s = make_default();

    // Force full speed and tick for a while
    s.servoSpeed = 90.0f;  // max speed = 360 deg/sec
    // At max speed, 1 second = 360 degrees = back to 0
    for (int i = 0; i < 200; i++) {
        gimbal_servo_tick(s, 0.005f);  // 200 * 5ms = 1 sec
    }
    // Speed will have decayed, so angle won't be exactly 360
    // But it should have wrapped (be between 0 and 360)
    ASSERT(s.servoEstimatedAngle >= 0.0f, "angle >= 0 after wrapping");
    ASSERT(s.servoEstimatedAngle < 360.0f, "angle < 360 after wrapping");
}

// ---- Test: PWM output range ----
void test_pwm_range() {
    printf("test_pwm_range\n");
    GimbalState s = make_default();

    // Full forward
    s.servoSpeed = 90.0f;
    int pwm = gimbal_servo_tick(s, 0.001f);
    ASSERT(pwm <= 180, "PWM <= 180 at full forward");
    ASSERT(pwm >= 170, "PWM near 180 at full forward");

    // Full reverse
    s.servoSpeed = -90.0f;
    pwm = gimbal_servo_tick(s, 0.001f);
    ASSERT(pwm >= 0, "PWM >= 0 at full reverse");
    ASSERT(pwm <= 10, "PWM near 0 at full reverse");

    // Stopped
    s.servoSpeed = 0.0f;
    pwm = gimbal_servo_tick(s, 0.001f);
    ASSERT_EQ(pwm, 90, "PWM = 90 when stopped");
}

// ---- Test: combined X+Y movement ----
void test_combined_movement() {
    printf("test_combined_movement\n");
    GimbalState s = make_default();

    bool changed = gimbal_update(s, 10, -20);
    ASSERT(changed, "combined move returns changed=true");
    ASSERT_EQ(s.stepperTargetPos, 20L, "X: 10*2 = 20");
    ASSERT_NEAR(s.servoSpeed, -16.0f, 0.01, "Y: -20*0.8 = -16.0");
}

// ---- Test: zero delta returns no change ----
void test_zero_delta() {
    printf("test_zero_delta\n");
    GimbalState s = make_default();

    bool changed = gimbal_update(s, 0, 0);
    ASSERT(!changed, "zero delta returns changed=false");
}

// ---- Test: stepper tick simulation ----
void test_step_tick() {
    printf("test_step_tick\n");
    GimbalState s = make_default();

    gimbal_update(s, 3, 0);  // target = 6
    ASSERT_EQ(s.stepperTargetPos, 6L, "target set to 6");

    for (int i = 0; i < 6; i++) {
        int dir = gimbal_step_tick(s);
        ASSERT_EQ(dir, 1, "stepping forward (+1)");
    }
    ASSERT_EQ(s.stepperCurrentPos, 6L, "reached target after 6 ticks");

    int dir = gimbal_step_tick(s);
    ASSERT_EQ(dir, 0, "no step when at target");

    gimbal_update(s, -5, 0);  // target = 6 - 10 = -4
    dir = gimbal_step_tick(s);
    ASSERT_EQ(dir, -1, "first tick goes backward (-1)");
}

// ---- Test: large accumulated deltas ----
void test_large_deltas() {
    printf("test_large_deltas\n");
    GimbalState s = make_default();

    for (int i = 0; i < 100; i++) {
        gimbal_update(s, 50, 0);
    }
    ASSERT_EQ(s.stepperTargetPos, 10000L, "100 updates of dx=50 -> 10000 steps");
    ASSERT_NEAR(s.servoSpeed, 0.0f, 0.01, "servo speed unchanged");
}

// ---- Run all ----
int main() {
    printf("\n=== Shrimp Gimbal Control — Unit Tests (360 servo) ===\n\n");

    test_init();
    test_x_movement();
    test_y_movement();
    test_servo_speed_clamping();
    test_servo_tick();
    test_servo_deadzone();
    test_servo_angle_wrap();
    test_pwm_range();
    test_combined_movement();
    test_zero_delta();
    test_step_tick();
    test_large_deltas();

    printf("\n--- Results: %d/%d passed ---\n", tests_passed, tests_run);
    return (tests_passed == tests_run) ? 0 : 1;
}
