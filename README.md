# handheld-gaming-device

A 3D-printed clamshell case (3DS-style) for a homemade ESP32 handheld:

- **Display:** 3.2" IPS TFT, SPI, 240×320, capacitive touch (LCDwiki MSP3223, ILI9341V + FT6336U)
- **MCU:** ESP32-WROOM-32D dev board (HW-394, USB-C)
- **Controller:** NULLLAB Mini Joystick: thumbstick + A/B/X/Y over I²C (PH2.0 connector)
- **Power:** "18650 Battery Shield V3": one 18650 cell on a charger/boost board (micro-USB in, 5 V out)
- **Extras:** power switch (KCD1 round rocker), buzzer, NeoPixel status light, 2 coin vibration motors

The controller lives in a removable **sled**. Docked, it sits 3 mm below the deck (the button
caps stand proud of its cover), held by
magnets, and a pin header in the sled plugs into a socket in the bay. Pulled out, it is a
small wired gamepad on a 6-wire Dupont extension.

| Open | Sled out | Shut |
|---|---|---|
| ![open](docs/img/open.png) | ![sled out](docs/img/undocked.png) | ![shut](docs/img/closed.png) |

Shut: 172 × 100 × 48 mm. The lid stops at about 165°.

## Layout

```
scad/
  components/   reference models of the parts (from datasheets + calipers)
  case/         handheld.scad (all case parts), check.py, render_all.sh
  lib/          provenance tags, Dupont plug sizes
  render.sh     render one part with its provenance tag
docs/img/       renders
```

The `.scad` files are the source of truth; rendered `*.stl`/`*.png` under `scad/` are
git-ignored.

## Print

Commit, then `scad/case/render_all.sh` writes the STLs to `scad/case/stl/`, already in print
orientation. Every part fits a 220 × 220 bed. PLA, 0.2 mm layers, 3 walls, no supports.

| Part | Notes |
|---|---|
| `base_top` | deck + walls, prints deck-down; the deck artwork is inlaid in the deck |
| `base_bottom` | floor + back wall + base hinge knuckles; provenance tag inlaid underneath |
| `lid_inner` | screen bezel + stick cup, prints face-down; SPARK is inlaid in the face on the bed |
| `lid_outer` | lid back + lid hinge knuckles; the artwork is inlaid in the face on the bed |
| `sled_tray`, `sled_cover` | the controller sled; the cover carries the lower half of the deck bolt |

Parts with a tag or artwork render as the body plus one STL per inlaid element, so each
element can take its own filament:

| Part | Inlay STLs |
|---|---|
| `base_top` | `.bolt` (deck bolt), `.buttons` (button legend) |
| `base_bottom` | `.tag` (git tag), `.legend` (charge-LED legend) |
| `lid_inner` | `.spark` |
| `lid_outer` | `.sun`, `.spark`, `.landscape` (horizon, grid, bolt outline), `.bolt` |
| `sled_tray` | `.tag` |
| `sled_cover` | `.bolt` (lower half of the deck bolt) |

Load a part's STLs together in OrcaSlicer as one object with multiple parts and give each
part a filament (the same one twice skips the swaps).

The lid artwork (`scad/case/lid_art.scad`) is a synthwave sunset: a sun with the lightning
bolt across it (its own layer: give it the lid's filament for a cut-out look), setting behind
the horizon, and SPARK lying in the grid, which fans out from
its A. Every line and gap is at least 1.4 mm (3 extrusion lines).

The deck artwork (`scad/case/deck_art.scad`) is the lightning bolt down the middle: it starts
on the deck, crosses onto the sled cover and ends at the controller's power LED, lining up
when the sled is docked. In the back right, a button legend repeats the buttons at full size
as rings, lettered A at the top, then B, C, D clockwise. SPARK is on the lid's inner face,
left of the screen.

![Lid artwork](docs/img/lid_art.png)

**Print `sled_cover` first.** It takes about 15 minutes and checks the stick and button
positions, which are estimated from photos. Then check the whole design before a full print:
`scad/case/check.py` renders every part against every other part and component, and the lid
at 0–160°, and fails on any overlap or zero-thickness skin. It also fails if the dock
connector loses its supports: the well and shelf holding the male header in the sled tray,
and the sleeve and end ledges holding the female header in the base.

## Hardware

| Qty | Item | Where |
|---|---|---|
| 20 | M3 heat-set insert, 5 mm OD × 4 mm | base top (7), lid inner (6), lid knuckles (2), sled cover tongue post (1), battery standoffs in the base bottom (4) |
| 2 | M4 heat-set insert, 6.3 mm OD (5.6 mm pilot), ≤ 6 mm long | sled cover posts |
| 7 | M3 × 6 socket head | base bottom → top, from below (heads sit flush in 3.2 mm recesses) |
| 10 | M3 × 6 | lid outer → inner (6), battery shield → standoffs (4, from the top) |
| 2 | M4 × 12 | controller: both PCB holes → cover (from below) |
| 1 | M3 × 14 | sled tongue column → cover, from below |
| 2 | M3 × 20 | hinge pins, from the ends |
| 4 | M3 × 8 | ESP32 → standoffs under the deck, from below; they cut their own thread in 2.6 mm pilots |
| 8 | 6 × 3 mm magnet | sled bottom + bay floor (press in past the crush ribs, mind the polarity) |
| 4 | 5 × 1.5 mm magnet | lid latch: deck front corners + lid face (press in) |
| 1 + 1 | 1×6 2.54 mm male header, 1×6 female header | dock: male in the sled tongue (pins down), female in the bay sleeve |
| 1 | 6-wire male–female Dupont jumper | extension for playing with the sled out |
| 2 | coin vibration motor 10 × 3.8 | pockets in the sled tray floor |
| 1 | 12 × 8.5 mm buzzer | sleeve under the deck grille (left), press in past the crush ribs |
| 1 | NeoPixel (5050) on a ~9.5 mm break-away octagon board | slot behind the window in the front wall (left): LED toward the wall, slide it up into the slot before closing the case; a post on the base bottom holds it up |
| 1 | KCD1 round rocker switch, 20 mm cut-out, 3 pins (6 A 250 V AC / 10 A 125 V AC) | pocket in the deck, behind the buzzer: snap it in from the top (the key notch goes to the left); the rocker sits just under the deck top, so the lid shuts over it |

## Wiring

- **Power switch:** solder two wires to one of the shield's **5V / GND** pad pairs (the
  USB-A socket stays unused). Run 5V through the KCD1 to the ESP32 **VIN** pin, and GND to an
  ESP32 **GND** pin. Find the two KCD1 pins that close when it is switched on with a meter
  (usually the middle one and an end one) and leave the third one free. Solder the wires to the
  sides of the tabs: their tips end about 1 mm above a relief in the floor, too little for
  push-on spade connectors. Leave the shield's own slide switch **ON**; it is inside the case.
  Shutting the lid doesn't switch anything off.
- **Charging:** the shield's micro-USB opens out its long edge, so it faces the notch at the
  bottom of the back wall, near the right end. Fit the shield with its USB-A end to the left
  (the USB-A output stays inside). A normal micro-USB cable goes in through the notch; the
  device runs while it charges.
- **Programming:** the ESP32's USB-C faces the front-right opening. Switch it off first (or
  pull the cell) so VIN and USB aren't both powered.
- **Dock (suggested order, sled header and bay socket the same):** 1 GND, 2 3V3, 3 SDA,
  4 SCL, 5 motor +, 6 motor −. The controller's PH2.0 cable goes to pins 1–4. Both motors go
  in parallel on 5–6, low-side switched by a transistor with a flyback diode; don't drive them
  straight from a GPIO.
- **Screen:** trim the header pins about 2 mm past the plastic spacer and solder the wires
  straight on. They run through the hollow middle hinge knuckle into the base.

## Measurements to confirm

These come from photos or datasheet drawings, not calipers. They are marked `(est)` in
`scad/components/`:

- controller: joystick centre, button centres and cap size, hole positions along the board,
  stick tilt (sets the 32 mm hole around it)
- display: LCD offset along the board (`disp_lcd_x0`), header position
- ESP32: mounting-hole positions, BOOT/EN button positions
- power switch: KCD1 clip width and how far they reach (`kcd1_clip_w`, `kcd1_clip_out`),
  from the drawing; the deck is 2 mm thick where the clips grip it
- battery shield: holder position on the board, USB-A overhang, slide-switch position,
  height of the parts on the back (the standoffs are 4 mm tall), micro-USB and charge-LED
  positions
