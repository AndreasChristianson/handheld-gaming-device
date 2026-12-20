# handheld-gaming-device

A 3D-printed clamshell case (3DS-style) for a homemade ESP32 handheld:

- **Display:** 3.2" IPS TFT, SPI, 240×320, capacitive touch (LCDwiki MSP3223, ILI9341V + FT6336U)
- **MCU:** ESP32-WROOM-32D dev board (HW-394, USB-C)
- **Controller:** NULLLAB Mini Joystick — thumbstick + A/B/X/Y over I²C (PH2.0 connector)
- **Power:** rechargeable USB power bank

The controller is meant to be removable: it snaps into the bottom half of the case,
or comes out and runs on its cable.

## Layout

```
scad/     # OpenSCAD sources: component models and case parts (shared code in scad/lib/)
```

The `.scad` files are the source of truth; rendered `*.stl`/`*.png` under `scad/` are
git-ignored. Render a part with `scad/render.sh path/to/part.scad [out.stl]`.
