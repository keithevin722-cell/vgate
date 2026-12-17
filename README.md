# V-Gate Magnet Wheel

3D-printed V-gate rotor for 1/4" (6.35 mm) cube magnets, plus a frame with 3 adjustable stator posts, kick-coil bobbins and Hall sensor slots, so it can run as a pulse motor.

**Build log:** https://keithevin722-cell.github.io/vgate/ — live change history, before/after renders and a 3D part viewer.

![assembly](assembly.png)

## Files

| File | What |
|---|---|
| `magnet_v_wheel.scad` | Rotor: one V wrapped around the rim (apex + 2 helical arms, 6" / 152.4 mm, 91 magnets by default at 10 mm pitch) |
| `frame.scad` | Base, stator post, coil bobbin, assembly view (`part = "base" / "post" / "bobbin" / "assembly"`) |
| `stl/` | Ready-to-print STLs at default settings |
| `firmware/vgate_driver/` | Arduino sketch: 3 Hall sensors → 3 timed coil pulses, tuning pots, RPM on Serial |
| `docs/driver.md` | Wiring, coil winding and tuning guide |

## Print list

- 1× `magnet_v_wheel.stl` — flat, no supports
- 1× `test_ring.stl` — print first, check the sleeve fit on the rim
- 1× `sleeve.stl` — upright, PETG, 2 perimeters (~1 mm wall), no top/bottom
- 1× `base.stl` — flat; 231 × 231 mm, pre-rotated to fit a 235 mm bed
- 3× `post.stl` — print on its back (face up) for clean pockets
- 3× `bobbin.stl`

## Hardware

- 91× 1/4" cube magnets (rotor; raise `pitch` to use fewer) + 3 (stators)
- 2× 608 bearings, 8 mm rod ~120 mm, 1 washer (spacer under wheel hub)
- 6× M3 screws (self-tap into base, or 4.2 mm holes for heat inserts)
- 3× M6 bolt / 6 mm steel rod ~14 mm as coil cores, magnet wire (~28–30 AWG)
- 3× Hall sensors (TO-92, e.g. A3144), logic-level MOSFET + flyback diode per coil

## Notes

- Air gap: slots allow ±4 mm around the 3 mm default; start wide and close in.
- `post_offset` / `post_spread` rotate the posts off 120° to stagger the sticky points (less cogging).
- Magnets alone won't keep it turning — each stator has a sticky point at the gap. The coils are timed by the Hall sensors to kick the rotor past it.
- Magnet retention: drop magnets into the pockets (no glue needed), then slide `sleeve.stl` down over the chamfered top edge until it seats on the bottom lip. Fit is set by `sleeve_clr` in `magnet_v_wheel.scad` — tune it with `test_ring.stl`. A few dots of CA on the top edge stop it creeping.
- The sleeve adds ~1.15 mm between magnets and stators; `air_gap` in `frame.scad` is measured from the sleeve surface.
