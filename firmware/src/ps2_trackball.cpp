#include "ps2_trackball.h"

PS2Trackball trackball;

// C-linkage ISR trampoline
static void IRAM_ATTR clkISR() {
    trackball.onClockFalling();
}

// ---------- PS/2 bit-bang host helpers ----------

void PS2Trackball::sendByte(uint8_t b) {
    // Inhibit communication: pull CLK low for >100 µs
    pinMode(TRACKBALL_CLK_PIN, OUTPUT);
    digitalWrite(TRACKBALL_CLK_PIN, LOW);
    delayMicroseconds(120);

    // Pull DATA low (start bit)
    pinMode(TRACKBALL_DATA_PIN, OUTPUT);
    digitalWrite(TRACKBALL_DATA_PIN, LOW);

    // Release CLK — device will start clocking
    pinMode(TRACKBALL_CLK_PIN, INPUT_PULLUP);

    // Clock out 8 data bits (LSB first) + parity + stop
    uint8_t parity = 1;
    for (int i = 0; i < 8; i++) {
        while (digitalRead(TRACKBALL_CLK_PIN) == HIGH) {}  // wait CLK low
        uint8_t bit = (b >> i) & 1;
        digitalWrite(TRACKBALL_DATA_PIN, bit);
        parity ^= bit;
        while (digitalRead(TRACKBALL_CLK_PIN) == LOW) {}   // wait CLK high
    }

    // Parity bit
    while (digitalRead(TRACKBALL_CLK_PIN) == HIGH) {}
    digitalWrite(TRACKBALL_DATA_PIN, parity);
    while (digitalRead(TRACKBALL_CLK_PIN) == LOW) {}

    // Stop bit — release DATA
    while (digitalRead(TRACKBALL_CLK_PIN) == HIGH) {}
    pinMode(TRACKBALL_DATA_PIN, INPUT_PULLUP);
    while (digitalRead(TRACKBALL_CLK_PIN) == LOW) {}

    // Wait for device ACK (DATA low)
    while (digitalRead(TRACKBALL_DATA_PIN) == HIGH) {}
    while (digitalRead(TRACKBALL_CLK_PIN) == HIGH) {}
    while (digitalRead(TRACKBALL_CLK_PIN) == LOW) {}
}

void PS2Trackball::sendCommand(uint8_t cmd) {
    sendByte(cmd);
    // Device will respond with 0xFA (ACK) — consumed by ISR
    delay(20);
}

// ---------- Initialisation ----------

void PS2Trackball::begin() {
    pinMode(TRACKBALL_CLK_PIN, INPUT_PULLUP);
    pinMode(TRACKBALL_DATA_PIN, INPUT_PULLUP);

    delay(1000);  // let the trackball power up and send its BAT result

    // Reset
    sendCommand(0xFF);
    delay(500);

    // Enable data reporting
    sendCommand(0xF4);
    delay(100);

    // Attach interrupt on falling edge of CLK
    _bitCount   = 0;
    _packetIdx  = 0;
    _packetReady = false;
    _accumDx = 0;
    _accumDy = 0;

    attachInterrupt(digitalPinToInterrupt(TRACKBALL_CLK_PIN), clkISR, FALLING);
}

// ---------- ISR: receive one bit per falling CLK edge ----------

void IRAM_ATTR PS2Trackball::onClockFalling() {
    uint8_t bit = digitalRead(TRACKBALL_DATA_PIN);

    if (_bitCount == 0) {
        // Start bit (should be 0) — just skip
        _frameByte = 0;
        _bitCount++;
        return;
    }

    if (_bitCount <= 8) {
        // Data bits, LSB first
        _frameByte |= (bit << (_bitCount - 1));
        _bitCount++;
        return;
    }

    if (_bitCount == 9) {
        // Parity bit — ignore for now
        _bitCount++;
        return;
    }

    // _bitCount == 10 → stop bit, frame complete
    _bitCount = 0;

    // Store into 3-byte packet
    _packet[_packetIdx++] = _frameByte;

    if (_packetIdx >= 3) {
        _packetIdx = 0;

        uint8_t status = _packet[0];
        int16_t dx = _packet[1];
        int16_t dy = _packet[2];

        // Sign-extend using bits 4,5 of status byte
        if (status & 0x10) dx |= 0xFF00;
        if (status & 0x20) dy |= 0xFF00;

        _accumDx += dx;
        _accumDy += dy;
        _packetReady = true;
    }
}

// ---------- Polling read ----------

bool PS2Trackball::read(int &dx, int &dy) {
    if (!_packetReady) return false;

    noInterrupts();
    dx = _accumDx;
    dy = _accumDy;
    _accumDx = 0;
    _accumDy = 0;
    _packetReady = false;
    interrupts();

    return true;
}
