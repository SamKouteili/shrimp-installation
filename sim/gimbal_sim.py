"""
SHRIMP EYEBALL GIMBAL — Interactive Simulator (360° servo)

Move your mouse to simulate the trackball.
Watch two shrimp eyeball gimbals respond in real-time.

  Mouse X → NEMA17 steppers (horizontal rotation, position-controlled)
  Mouse Y → 360° servos (vertical rotation, speed-controlled with decay)

Controls:
  - Click to capture mouse (trackball mode)
  - SPACE to release mouse
  - R = reset to center
  - ESC = quit
"""

import math
import pygame

# ---------- Config (mirrors firmware config.h) ----------
STEPS_PER_COUNT = 2
STEPPER_MAX_SPEED = 800       # steps/sec

SERVO_SPEED_SENS = 0.8        # speed per trackball delta
SERVO_SPEED_DECAY = 0.92      # per-tick decay
SERVO_SPEED_MAX = 90.0        # max speed offset
SERVO_DEADZONE = 3.0          # snap to 0 below this
SERVO_DEG_PER_SEC_AT_MAX = 360.0  # rotation rate at max speed

# ---------- Gimbal state (mirrors gimbal_control.h) ----------
class GimbalState:
    def __init__(self):
        self.stepper_target = 0
        self.stepper_current = 0
        self.servo_speed = 0.0          # -90..+90
        self.servo_estimated_angle = 0.0  # 0..360, wrapping

    def update(self, dx, dy):
        if dx != 0:
            self.stepper_target += dx * STEPS_PER_COUNT
        if dy != 0:
            self.servo_speed += dy * SERVO_SPEED_SENS
            self.servo_speed = max(-SERVO_SPEED_MAX, min(SERVO_SPEED_MAX, self.servo_speed))

    def servo_tick(self, dt_sec):
        """Decay speed, update estimated angle, return PWM value."""
        self.servo_speed *= SERVO_SPEED_DECAY

        if -SERVO_DEADZONE < self.servo_speed < SERVO_DEADZONE:
            self.servo_speed = 0.0

        deg_per_sec = (self.servo_speed / SERVO_SPEED_MAX) * SERVO_DEG_PER_SEC_AT_MAX
        self.servo_estimated_angle += deg_per_sec * dt_sec
        self.servo_estimated_angle %= 360.0

        pwm = 90 + int(self.servo_speed)
        return max(0, min(180, pwm))

    def step_tick(self, dt_sec):
        diff = self.stepper_target - self.stepper_current
        if diff == 0:
            return
        max_steps = STEPPER_MAX_SPEED * dt_sec
        move = min(abs(diff), max_steps)
        if diff > 0:
            self.stepper_current += move
        else:
            self.stepper_current -= move

# ---------- Drawing ----------
W, H = 1000, 720
BG = (15, 15, 20)
GRID_COLOR = (35, 35, 45)
TEXT_COLOR = (180, 180, 190)
ACCENT = (0, 200, 255)
ACCENT2 = (255, 100, 60)
EYE_COLOR = (40, 45, 55)
EYE_OUTLINE = (80, 90, 110)
STALK_COLOR = (90, 100, 80)

def draw_grid(surf):
    for x in range(0, W, 40):
        pygame.draw.line(surf, GRID_COLOR, (x, 0), (x, H))
    for y in range(0, H, 40):
        pygame.draw.line(surf, GRID_COLOR, (0, y), (W, y))

def draw_eyeball_front(surf, cx, cy, radius, servo_angle_deg, stepper_angle_deg):
    """Front view: pupil moves based on stepper (horizontal) and servo (vertical)."""
    pygame.draw.circle(surf, EYE_COLOR, (cx, cy), radius)
    pygame.draw.circle(surf, EYE_OUTLINE, (cx, cy), radius, 2)

    rot_rad = math.radians(stepper_angle_deg)
    tilt_rad = math.radians(servo_angle_deg)

    # Pupil offset: project rotation onto front plane
    pupil_x = cx + math.sin(rot_rad) * radius * 0.5
    pupil_y = cy - math.sin(tilt_rad) * radius * 0.5

    # Iris
    pygame.draw.circle(surf, ACCENT, (int(pupil_x), int(pupil_y)), radius // 3)
    # Pupil
    pygame.draw.circle(surf, (10, 10, 15), (int(pupil_x), int(pupil_y)), radius // 6)
    # Highlight
    pygame.draw.circle(surf, (255, 255, 255),
                       (int(pupil_x - radius * 0.08), int(pupil_y - radius * 0.1)),
                       radius // 10)

def draw_eyeball_side(surf, cx, cy, radius, servo_angle_deg, servo_speed):
    """Side view: eye rotates continuously on stalk. Speed shown by motion blur."""
    tilt_rad = math.radians(servo_angle_deg)

    # Stalk
    stalk_base = (cx, cy + radius + 40)
    stalk_lean = math.sin(tilt_rad) * 15  # slight lean based on current angle
    stalk_top = (cx + stalk_lean, cy - 10)
    pygame.draw.line(surf, STALK_COLOR, stalk_base, (int(stalk_top[0]), int(stalk_top[1])), 6)

    # Eyeball
    ex = int(stalk_top[0])
    ey = int(stalk_top[1] - radius * 0.3)
    pygame.draw.circle(surf, EYE_COLOR, (ex, ey), radius)
    pygame.draw.circle(surf, EYE_OUTLINE, (ex, ey), radius, 2)

    # Rotation indicator: line from center showing current angle
    ind_rad = math.radians(servo_angle_deg)
    ind_x = ex + math.cos(ind_rad) * radius * 0.7
    ind_y = ey - math.sin(ind_rad) * radius * 0.7
    pygame.draw.line(surf, ACCENT2, (ex, ey), (int(ind_x), int(ind_y)), 3)
    pygame.draw.circle(surf, ACCENT2, (int(ind_x), int(ind_y)), 4)

    # Speed indicator: arc showing direction
    if abs(servo_speed) > SERVO_DEADZONE:
        speed_norm = servo_speed / SERVO_SPEED_MAX
        arc_len = speed_norm * math.pi  # up to 180° of arc
        arc_r = radius + 8
        steps = max(5, int(abs(arc_len) * 10))
        base_angle = math.radians(servo_angle_deg)
        for i in range(steps):
            t = i / steps
            a = base_angle + arc_len * t
            ax = ex + math.cos(a) * arc_r
            ay = ey - math.sin(a) * arc_r
            alpha = int(255 * (1.0 - t))
            color = (ACCENT2[0], min(255, ACCENT2[1] + alpha // 3), ACCENT2[2])
            pygame.draw.circle(surf, color, (int(ax), int(ay)), 2)

def draw_stepper_gauge(surf, x, y, w, h, current, target):
    pygame.draw.rect(surf, (30, 30, 40), (x, y, w, h), border_radius=4)
    pygame.draw.rect(surf, (50, 50, 65), (x, y, w, h), 1, border_radius=4)

    center = x + w // 2
    scale = w / 400.0

    cx_pos = center + (current % 400 - 200) * scale
    pygame.draw.rect(surf, ACCENT, (int(cx_pos) - 2, y + 2, 4, h - 4))

    tx = center + (target % 400 - 200) * scale
    pygame.draw.rect(surf, ACCENT2, (int(tx) - 1, y, 2, h))

def draw_speed_bar(surf, x, y, w, h, speed, max_speed):
    """Horizontal bar: center = stopped, left = CW, right = CCW."""
    pygame.draw.rect(surf, (30, 30, 40), (x, y, w, h), border_radius=4)
    pygame.draw.rect(surf, (50, 50, 65), (x, y, w, h), 1, border_radius=4)

    # Center line
    center_x = x + w // 2
    pygame.draw.line(surf, (70, 70, 80), (center_x, y), (center_x, y + h), 1)

    # Speed bar
    bar_w = int((speed / max_speed) * (w // 2))
    if bar_w > 0:
        pygame.draw.rect(surf, ACCENT2, (center_x, y + 2, bar_w, h - 4))
    elif bar_w < 0:
        pygame.draw.rect(surf, ACCENT2, (center_x + bar_w, y + 2, -bar_w, h - 4))

def main():
    pygame.init()
    screen = pygame.display.set_mode((W, H))
    pygame.display.set_caption("Shrimp Eyeball Gimbal — 360\u00b0 Servo Simulator")
    clock = pygame.time.Clock()
    font = pygame.font.SysFont("Menlo", 14)
    font_big = pygame.font.SysFont("Menlo", 18, bold=True)

    gimbal = GimbalState()
    mouse_captured = False

    running = True
    while running:
        dt = clock.tick(60) / 1000.0

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False
            elif event.type == pygame.KEYDOWN:
                if event.key == pygame.K_ESCAPE:
                    running = False
                elif event.key == pygame.K_r:
                    gimbal.__init__()
                elif event.key == pygame.K_SPACE:
                    mouse_captured = not mouse_captured
                    pygame.event.set_grab(mouse_captured)
                    pygame.mouse.set_visible(not mouse_captured)
            elif event.type == pygame.MOUSEBUTTONDOWN:
                mouse_captured = True
                pygame.event.set_grab(True)
                pygame.mouse.set_visible(False)
            elif event.type == pygame.MOUSEMOTION and mouse_captured:
                dx, dy = event.rel
                gimbal.update(dx, -dy)

        # Tick physics
        gimbal.step_tick(dt)
        servo_pwm = gimbal.servo_tick(dt)

        # ----- Draw -----
        screen.fill(BG)
        draw_grid(screen)

        # Title
        title = font_big.render("SHRIMP EYEBALL GIMBAL \u2014 360\u00b0 SERVO", True, TEXT_COLOR)
        screen.blit(title, (W // 2 - title.get_width() // 2, 15))

        # Instructions
        if not mouse_captured:
            hint = font.render("Click to capture mouse (trackball mode)  |  ESC = quit  |  R = reset", True, (100, 100, 120))
        else:
            hint = font.render("TRACKBALL ACTIVE \u2014 move mouse  |  SPACE = release  |  R = reset", True, ACCENT)
        screen.blit(hint, (W // 2 - hint.get_width() // 2, 45))

        stepper_deg = (gimbal.stepper_current / 200.0) * 360.0
        servo_deg = gimbal.servo_estimated_angle

        # --- Front view (left) ---
        lbl = font.render("FRONT VIEW", True, TEXT_COLOR)
        screen.blit(lbl, (200 - lbl.get_width() // 2, 80))
        draw_eyeball_front(screen, 150, 230, 80, servo_deg, stepper_deg)
        draw_eyeball_front(screen, 340, 230, 80, servo_deg, stepper_deg)
        screen.blit(font.render("Eye L", True, (120, 120, 130)), (120, 330))
        screen.blit(font.render("Eye R", True, (120, 120, 130)), (310, 330))

        # --- Side view (right) ---
        lbl = font.render("SIDE VIEW (rotation visible)", True, TEXT_COLOR)
        screen.blit(lbl, (680 - lbl.get_width() // 2, 80))
        draw_eyeball_side(screen, 610, 210, 60, servo_deg, gimbal.servo_speed)
        draw_eyeball_side(screen, 780, 210, 60, servo_deg, gimbal.servo_speed)
        screen.blit(font.render("Eye L", True, (120, 120, 130)), (580, 330))
        screen.blit(font.render("Eye R", True, (120, 120, 130)), (750, 330))

        # --- Gauges ---
        y_g = 380

        # Stepper
        lbl = font.render("STEPPER X-AXIS (NEMA17) \u2014 position", True, ACCENT)
        screen.blit(lbl, (50, y_g))
        draw_stepper_gauge(screen, 50, y_g + 22, 400, 28, gimbal.stepper_current, gimbal.stepper_target)
        info = font.render(
            f"Target: {gimbal.stepper_target:.0f}  |  Current: {gimbal.stepper_current:.0f}  |  {stepper_deg:.1f}\u00b0",
            True, TEXT_COLOR)
        screen.blit(info, (50, y_g + 55))

        # Servo speed
        y_s = y_g + 95
        lbl = font.render("SERVO Y-AXIS (360\u00b0 MG90S) \u2014 speed", True, ACCENT2)
        screen.blit(lbl, (50, y_s))
        draw_speed_bar(screen, 50, y_s + 22, 400, 28, gimbal.servo_speed, SERVO_SPEED_MAX)
        info = font.render(
            f"Speed: {gimbal.servo_speed:.1f}  |  PWM: {servo_pwm}  |  Est. angle: {servo_deg:.1f}\u00b0",
            True, TEXT_COLOR)
        screen.blit(info, (50, y_s + 55))

        # Motor commands
        y_m = y_g + 195
        lbl = font.render("MOTOR COMMANDS (what ESP32 sends)", True, TEXT_COLOR)
        screen.blit(lbl, (50, y_m))

        lines = [
            f"Stepper 1 (GPIO26/27): target={gimbal.stepper_target:.0f} steps",
            f"Stepper 2 (GPIO14/12): target={gimbal.stepper_target:.0f} steps",
            f"Servo 1   (GPIO16):    PWM={servo_pwm} ({'STOP' if servo_pwm == 90 else 'CW' if servo_pwm < 90 else 'CCW'})",
            f"Servo 2   (GPIO17):    PWM={servo_pwm} ({'STOP' if servo_pwm == 90 else 'CW' if servo_pwm < 90 else 'CCW'})",
            f"",
            f"Steps behind: {abs(gimbal.stepper_target - gimbal.stepper_current):.0f}",
            f"Servo est. rotation: {servo_deg:.1f}\u00b0 (no encoder, estimated)",
        ]
        for i, line in enumerate(lines):
            t = font.render(line, True, (140, 140, 150))
            screen.blit(t, (50, y_m + 22 + i * 20))

        pygame.display.flip()

    pygame.quit()

if __name__ == "__main__":
    main()
