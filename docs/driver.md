# Coil driver

## Parts (per post, ×3)

- A3144 Hall sensor (unipolar, triggers on a magnet's **south** pole)
- Logic-level N-MOSFET: IRLZ44N (or IRL540N, FQP30N06L)
- Flyback diode: UF4007 / 1N5819 / 1N4007, across the coil
- 220 Ω gate resistor, 10 kΩ gate pull-down

Shared: Arduino Nano, two 10 kΩ pots, 6–12 V supply for the coils (≥2 A), 1000 µF cap across the coil supply.

## Wiring

```
Coil supply +V ──┬──────────────┐
                 │              │
              [coil]        diode (stripe to +V)
                 │              │
                 └──────┬───────┘
                        │
                     Drain
 Nano D9/D10/D11 ─220Ω─ Gate   (10k Gate→GND)
                     Source
                        │
 GND (coil supply) ─────┴───── Nano GND   ← grounds must be tied

 A3144:  pin1 VCC → 5V   pin2 GND → GND   pin3 OUT → D2 / D3 / D4 (internal pull-up on)

 Pots:   ends → 5V and GND, wipers → A0 (delay) and A1 (pulse width)
```

Post 1 → Hall D2, coil D9 · Post 2 → Hall D3, coil D10 · Post 3 → Hall D4, coil D11

## Coil

- Wind 28–30 AWG magnet wire on a printed bobbin, ~300–500 turns, with an M6 bolt or 6 mm steel rod as the core.
- Aim for about 3–8 Ω. At 12 V that's roughly 1.5–4 A per pulse. The firmware caps a pulse at 15 ms.
- Polarity: the coil face should **repel** the V magnets. If it slows the rotor, swap the coil leads.

## Tuning

1. Upload `firmware/vgate_driver/vgate_driver.ino` and open Serial Monitor at 115200.
2. Turn both pots to minimum. Spin the rotor by hand.
3. Turn up pulse width until the rotor keeps going. Then adjust delay for the highest RPM at the lowest pulse width.
4. If the Hall sensor never triggers, flip the sensor around, or note that the A3144 only sees south poles. A bipolar or latching sensor (e.g. SS441A) works too.
5. If it stalls for 2 s, the coils switch off. Spin it by hand to restart.

## No-Arduino version

To drive one post without the Arduino, wire the Hall output straight to the MOSFET gate with a 1 kΩ pull-up to 5 V, plus an inverter (A3144 is active-low), e.g. a 2N3904 stage. The coil then stays on for as long as the magnet sits over the sensor, so set the pulse length by where the Hall sits. It's simpler but you can't tune it.
