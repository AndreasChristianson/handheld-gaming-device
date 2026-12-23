// msp3223_display.scad
// LCDwiki MSP3223: 3.2" IPS TFT, SPI, 240x320, capacitive touch (ILI9341V + FT6336U).
// Dimensions from the LCDwiki MSP3222/MSP3223 specification V1.0 outline drawing.
//
// Axes (looking at the screen, landscape, pin header on the right):
//   X = along the long side, 0 = far edge, 90.5 = header edge
//   Y = across, 0 = bottom edge
//   Z = up, 0 = PCB back face; the touch glass faces +Z
//
// (est) = read off the drawing, not labelled unambiguously there.
//
// Preview:  openscad -o msp3223_display.png --render --viewall --autocenter \
//             --imgsize=950,850 --colorscheme=Tomorrow msp3223_display.scad

include <../lib/dupont.scad>

$fn = 48;

/* ---------- Datasheet dimensions ---------- */
disp_pcb_l = 90.5;    // X
disp_pcb_w = 55.04;   // Y
disp_pcb_t = 1.6;

disp_hole_d     = 3.2;
disp_hole_inset = 3.0;     // hole centres from the PCB edges (84.5 x 49.04 apart)
disp_hole_pad_d = 4.7;     // copper ring: keep screw heads/standoffs within this

// LCD + backlight, on the front of the PCB
disp_lcd_l  = 77.7;
disp_lcd_w  = 55.04;
disp_lcd_t  = 2.4 + 0.5;   // glass + adhesive
disp_lcd_x0 = 5.5;         // (est, photo) LCD edge from the far PCB edge: clear of the far holes' pads

// touch lens (cover glass), on the LCD
disp_lens_l = 77.9;
disp_lens_w = 55.24;
disp_lens_t = 1.35 + 0.5;  // glass + adhesive

// viewing area of the touch lens and LCD active area, from the lens/LCD far edge
disp_va   = [65.4, 49.2];  disp_va_x0 = 2.92;   // 9.59 at the header end
disp_aa   = [64.8, 48.6];  disp_aa_x0 = 3.0;    // 9.89 at the header end

// Measured: the black screen glass (VA plus its border) on the real panel is 68 wide; through
// the first printed window ~1 mm of the white LCD frame showed past its far edge, so it sits
// ~1.8 mm further toward the header than the datasheet VA (window far edge at 7.82)
disp_black_l  = 68;     // measured
disp_black_x0 = 8.8;    // (est, photo) far edge from the far PCB edge

// 14-pin 2.54 mm header on the back, straight pins pointing -Z
disp_hdr_n      = 14;
disp_hdr_x      = disp_pcb_l - 5.84;   // (est) pin row from the header edge
disp_hdr_body_h = 2.5;                 // plastic spacer
disp_hdr_pin    = 8.38;                // pin tips below the PCB back face
disp_smd_h      = 2.2;                 // max SMD part height on the back

// Micro SD socket on the back (from the photo of the back)
disp_sd     = [16.6, 16, 1.9];    // (est) X x Y x Z
disp_sd_pos = [35.5, 37.6];       // (est) corner nearest the origin

/* ---------- Derived (used by the case) ---------- */
disp_lens_x0 = disp_lcd_x0 + (disp_lcd_l - disp_lens_l)/2;
disp_lens_y0 = (disp_pcb_w - disp_lens_w)/2;
disp_front_z = disp_pcb_t + disp_lcd_t + disp_lens_t;    // 6.35 per the datasheet
disp_va_c    = [disp_black_x0 + disp_black_l/2, disp_pcb_w/2];   // VA centre: middle of the black glass
disp_holes   = [for (x = [disp_hole_inset, disp_pcb_l - disp_hole_inset],
                     y = [disp_hole_inset, disp_pcb_w - disp_hole_inset]) [x, y]];
disp_hdr_span = (disp_hdr_n - 1) * 2.54;
disp_dupont_z = -(disp_hdr_body_h + dupont_len + dupont_bend);   // lowest point with plugs on

/* ---------- Model ---------- */
module disp_pcb()
    color("#222") difference() {
        cube([disp_pcb_l, disp_pcb_w, disp_pcb_t]);
        for (p = disp_holes) translate([p[0], p[1], -1]) cylinder(d = disp_hole_d, h = disp_pcb_t + 2);
    }

module disp_glass() {
    color("WhiteSmoke") translate([disp_lcd_x0, 0, disp_pcb_t]) cube([disp_lcd_l, disp_lcd_w, disp_lcd_t]);
    color("#111") translate([disp_lens_x0, disp_lens_y0, disp_pcb_t + disp_lcd_t]) cube([disp_lens_l, disp_lens_w, disp_lens_t]);
    // viewing area
    color("SteelBlue") translate([disp_va_c[0] - disp_va[0]/2, (disp_pcb_w - disp_va[1])/2, disp_front_z - 0.01])
        cube([disp_va[0], disp_va[1], 0.02]);
}

module disp_header(plugs, pin_len = disp_hdr_pin) {
    y0 = (disp_pcb_w - disp_hdr_span)/2;
    color("Black") translate([disp_hdr_x - 1.27, y0 - 1.27, -disp_hdr_body_h]) cube([2.54, disp_hdr_span + 2.54, disp_hdr_body_h]);
    color("Gold") for (i = [0 : disp_hdr_n - 1])
        translate([disp_hdr_x - 0.32, y0 + i*2.54 - 0.32, -pin_len]) cube([0.64, 0.64, pin_len + disp_pcb_t]);
    if (plugs) color("DimGray", 0.5)
        translate([disp_hdr_x - 1.27, y0 - 1.27, disp_dupont_z]) cube([2.54, disp_hdr_span + 2.54, -disp_dupont_z - disp_hdr_body_h]);
}

module disp_back_parts() {
    color("Silver") translate([disp_sd_pos[0], disp_sd_pos[1], -disp_sd[2]]) cube(disp_sd);
    color("#333", 0.4) translate([12, 4, -disp_smd_h]) cube([disp_sd_pos[0] - 14, disp_pcb_w - 8, disp_smd_h]);
}

// pin_len: pin tips below the PCB back; trim them to solder wires straight on
module msp3223_display(plugs = true, pin_len = disp_hdr_pin) {
    disp_pcb();
    disp_glass();
    disp_header(plugs, pin_len);
    disp_back_parts();
}

display_standalone = true;   // a file that includes this one sets it false
if (display_standalone) msp3223_display();
