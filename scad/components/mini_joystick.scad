// mini_joystick.scad
// NULLLAB Mini Joystick: thumbstick + A/B/X/Y buttons over I2C, PH2.0 4-pin plug.
// https://github.com/nulllaborg/mini-joystick-module
//
// Axes (landscape, as it sits in the case: stick on the left, buttons on the right):
//   X = along the board, 0 = stick-end edge
//   Y = across, 0 = mounting-hole side edge; the PH2.0 connector is on the Y = 40 edge
//   Z = up, 0 = PCB bottom face
//
// Measured with calipers unless marked (est) = from the photos.

$fn = 64;

/* ---------- Measured ---------- */
ctl_len   = 90;     // X, stadium outline (round ends, r = width/2)
ctl_w     = 40;     // Y
ctl_pcb_t = 1.5;
ctl_back_h = 2.5;   // tallest part / solder on the back

// thumbstick
ctl_stick_c      = [20, 20];   // (est) centred in the round end
ctl_cap_d        = 24.2;
ctl_cap_bottom_z = 14.5;
ctl_cap_top_z    = 27;
ctl_stick_body   = [17, 17, 9];   // (est) gimbal housing under the cap, Z above the PCB top
ctl_stick_tilt   = 20;            // (est) max tilt, degrees, for the cap sweep
ctl_stick_pivot_z = ctl_pcb_t + 5;  // (est) pivot height

// buttons: 12 mm tact switches with round caps
ctl_btn_top_z = 13.8;
ctl_btn_cap_d = 12;      // (est)
ctl_btn_body  = 12;      // switch body, square
ctl_btn_body_h = 4.3;
ctl_btn_c     = [68.5, 20];   // centre of the diamond: blue (X) measured ~34 mm from the button-end edge
ctl_btn_r     = 12.5;         // (est) centre-to-button distance; 13.5 printed with every cap sitting toward the
                              // diamond centre in its hole (by 0.6-1.5 mm in the photo)
// [name, colour, offset from the diamond centre]
ctl_buttons = [
    ["X", "RoyalBlue", [-ctl_btn_r, 0]],
    ["A", "Red",       [0, -ctl_btn_r]],
    ["Y", "Gold",      [0,  ctl_btn_r]],
    ["B", "Gainsboro", [ ctl_btn_r, 0]],
];

// mounting holes
ctl_hole_d  = 4.5;
ctl_hole_y  = 7.6;        // centre from the Y = 0 edge (5.8 edge gap + r, and 30.5 to the far side)
ctl_hole_xs = [33, 57];

// "Power" LED (0603) on top, between the mounting holes, in line with them
ctl_pwr_led = [44, ctl_hole_y];   // (est) from the top-down photo

// PH2.0 4-pin, side entry; the plug comes in from +Y
ctl_conn_x   = 44.8;
ctl_conn     = [9.9, 6.0, 4.5];   // (est) housing X x Y x Z
ctl_plug_out = 12;                // plug + wire bend past the board edge

// 1x4 2.54 mm header on the back (G V SDA SCL), at the Y = 40 edge beside the PH2.0
ctl_hdr_x  = 33.5;                // centre: spans 28.5-38.5 from the stick-end edge
ctl_hdr    = [10, 2.6, 2.5];      // X x Y (est) x Z below the PCB
ctl_hdr_over = 0.3;               // (est) overhang past the board edge

/* ---------- Derived ---------- */
ctl_top_z      = ctl_pcb_t;
ctl_stick_sweep_d = ctl_cap_d + 2 * (ctl_cap_top_z - ctl_stick_pivot_z) * sin(ctl_stick_tilt);
ctl_btn_pos    = [for (b = ctl_buttons) ctl_btn_c + b[2]];

/* ---------- Model ---------- */
module ctl_outline2d() hull() for (x = [ctl_w/2, ctl_len - ctl_w/2]) translate([x, ctl_w/2]) circle(d = ctl_w);

module ctl_pcb()
    color("#3a3d42") difference() {
        linear_extrude(ctl_pcb_t) ctl_outline2d();
        for (x = ctl_hole_xs) translate([x, ctl_hole_y, -1]) cylinder(d = ctl_hole_d, h = ctl_pcb_t + 2);
    }

module ctl_stick() {
    c = ctl_stick_c;
    color("#111") translate([c[0] - ctl_stick_body[0]/2, c[1] - ctl_stick_body[1]/2, ctl_top_z]) cube(ctl_stick_body);
    color("#222") translate([c[0], c[1], ctl_top_z]) cylinder(d = 5, h = ctl_cap_bottom_z);
    color("#1a1a1a") translate([c[0], c[1], ctl_cap_bottom_z]) {
        cylinder(d1 = ctl_cap_d - 4, d2 = ctl_cap_d, h = 4);
        translate([0, 0, 4]) cylinder(d = ctl_cap_d, h = ctl_cap_top_z - ctl_cap_bottom_z - 4);
    }
}

module ctl_buttons_model()
    for (b = ctl_buttons) {
        p = ctl_btn_c + b[2];
        color("#222") translate([p[0] - ctl_btn_body/2, p[1] - ctl_btn_body/2, ctl_top_z]) cube([ctl_btn_body, ctl_btn_body, ctl_btn_body_h]);
        color(b[1]) translate([p[0], p[1], ctl_top_z + ctl_btn_body_h]) cylinder(d = ctl_btn_cap_d, h = ctl_btn_top_z - ctl_top_z - ctl_btn_body_h);
    }

module ctl_connector(plug)
    translate([ctl_conn_x - ctl_conn[0]/2, ctl_w - ctl_conn[1], ctl_top_z]) {
        color("Ivory") cube(ctl_conn);
        if (plug) color("DimGray", 0.5) translate([0.5, ctl_conn[1], 0]) cube([ctl_conn[0] - 1, ctl_plug_out, ctl_conn[2]]);
    }

// solder/parts on the back; the mounting holes keep a 4 mm radius clear
module ctl_back() color("#555", 0.4) translate([0, 0, -ctl_back_h]) linear_extrude(ctl_back_h) difference() {
    offset(-3) ctl_outline2d();
    for (x = ctl_hole_xs) translate([x, ctl_hole_y]) circle(r = 4);
}

module ctl_pin_header()
    color("#111") translate([ctl_hdr_x - ctl_hdr[0]/2, ctl_w + ctl_hdr_over - ctl_hdr[1], -ctl_hdr[2]]) cube(ctl_hdr);

module ctl_power_led()
    color("Red") translate([ctl_pwr_led[0] - 0.8, ctl_pwr_led[1] - 0.4, ctl_top_z]) cube([1.6, 0.8, 0.5]);

module mini_joystick(plug = true) {
    ctl_pcb();
    ctl_power_led();
    ctl_back();
    ctl_pin_header();
    ctl_stick();
    ctl_buttons_model();
    ctl_connector(plug);
}

joystick_standalone = true;   // a file that includes this one sets it false
if (joystick_standalone) mini_joystick();
