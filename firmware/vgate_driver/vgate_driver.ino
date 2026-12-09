// V-Gate pulse motor driver — 3 Hall sensors -> 3 kick coils
// Board: Arduino Nano / Uno (5 V logic)
//
// Each post's Hall sensor sees the last magnets of the V arms as they reach the gate.
// On that edge we wait DELAY, then fire that post's coil for PULSE to kick the rotor past.
// Two pots tune delay and pulse width live; Serial prints RPM.
//
// Safety: pulse width is capped, each coil has a minimum off-time,
// and all coils shut off if the rotor stalls (no Hall edges for STALL_MS).

const uint8_t HALL_PIN[3] = {2, 3, 4};    // A3144 outputs (open collector, active LOW)
const uint8_t COIL_PIN[3] = {9, 10, 11};  // MOSFET gates (IRLZ44N or similar logic-level)
const uint8_t POT_DELAY   = A0;           // 0..MAX_DELAY_US
const uint8_t POT_PULSE   = A1;           // MIN..MAX_PULSE_US
const uint8_t LED         = 13;

const unsigned long MAX_DELAY_US  = 20000;  // 20 ms
const unsigned long MIN_PULSE_US  = 500;
const unsigned long MAX_PULSE_US  = 15000;  // hard cap — protects coils and MOSFETs
const unsigned long MIN_OFF_US    = 20000;  // min time between pulses on one coil
const unsigned long STALL_MS      = 2000;
const unsigned long DEBOUNCE_US   = 1500;
const uint8_t       EDGES_PER_REV = 3;      // 1 gate per post per rev -> 3 edges per rev total

enum State : uint8_t { IDLE, WAITING, FIRING };

struct Channel {
  State state = IDLE;
  bool lastHall = HIGH;
  unsigned long edgeUs = 0;     // time of trigger edge
  unsigned long startUs = 0;    // pulse start
  unsigned long endUs = 0;      // last pulse end
  unsigned long lowUs = 0;      // last time the sensor read LOW
  unsigned long periodUs = 0;   // time between gate passes for this post
};

Channel ch[3];
unsigned long delayUs = 2000, pulseUs = 3000;
unsigned long lastEdgeMs = 0, lastReportMs = 0;
unsigned long edgeCount = 0;
bool stalled = true;

void coilOff(uint8_t i) { digitalWrite(COIL_PIN[i], LOW); }

void setup() {
  for (uint8_t i = 0; i < 3; i++) {
    pinMode(HALL_PIN[i], INPUT_PULLUP);
    pinMode(COIL_PIN[i], OUTPUT);
    coilOff(i);
    ch[i].lastHall = digitalRead(HALL_PIN[i]);
  }
  pinMode(LED, OUTPUT);
  Serial.begin(115200);
  Serial.println(F("V-Gate driver ready. Spin the rotor by hand to start."));
}

void readPots() {
  static unsigned long lastMs = 0;
  if (millis() - lastMs < 50) return;
  lastMs = millis();
  delayUs = map(analogRead(POT_DELAY), 0, 1023, 0, MAX_DELAY_US);
  pulseUs = map(analogRead(POT_PULSE), 0, 1023, MIN_PULSE_US, MAX_PULSE_US);
}

void loop() {
  unsigned long now = micros();
  readPots();

  for (uint8_t i = 0; i < 3; i++) {
    Channel &c = ch[i];
    bool h = digitalRead(HALL_PIN[i]);

    // Falling edge after a quiet spell = start of a gate pass.
    // Several end-of-arm magnets pass each sensor, so ignore edges that come
    // soon after the last LOW reading (quiet = 1/4 of last period, min 5 ms).
    unsigned long quiet = max(5000UL, c.periodUs / 4);
    if (h == LOW && c.lastHall == HIGH && now - c.lowUs > quiet && now - c.edgeUs > DEBOUNCE_US) {
      if (c.edgeUs) c.periodUs = now - c.edgeUs;
      c.edgeUs = now;
      lastEdgeMs = millis();
      edgeCount++;
      stalled = false;
      if (c.state == IDLE && now - c.endUs > MIN_OFF_US) c.state = WAITING;
    }
    if (h == LOW) c.lowUs = now;
    c.lastHall = h;

    switch (c.state) {
      case WAITING:
        if (now - c.edgeUs >= delayUs) {
          digitalWrite(COIL_PIN[i], HIGH);
          c.startUs = now;
          c.state = FIRING;
        }
        break;
      case FIRING:
        if (now - c.startUs >= pulseUs) {
          coilOff(i);
          c.endUs = now;
          c.state = IDLE;
        }
        break;
      default: break;
    }
  }

  // stall protection
  if (!stalled && millis() - lastEdgeMs > STALL_MS) {
    stalled = true;
    for (uint8_t i = 0; i < 3; i++) { coilOff(i); ch[i].state = IDLE; }
    Serial.println(F("Stalled - coils off. Spin by hand to restart."));
  }
  digitalWrite(LED, !stalled);

  // report once a second
  if (millis() - lastReportMs >= 1000) {
    unsigned long dt = millis() - lastReportMs;
    lastReportMs = millis();
    float rpm = (edgeCount / (float)EDGES_PER_REV) * 60000.0 / dt;
    edgeCount = 0;
    Serial.print(F("RPM ")); Serial.print(rpm, 0);
    Serial.print(F("  delay_us ")); Serial.print(delayUs);
    Serial.print(F("  pulse_us ")); Serial.println(pulseUs);
  }
}
