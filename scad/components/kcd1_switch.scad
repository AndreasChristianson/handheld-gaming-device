// kcd1_switch.scad
// KCD1 round rocker switch, 20 mm panel cut-out, 3 pins (Daier KCD1-8-101 drawing;
// 6 A 250 V AC / 10 A 125 V AC). Snaps into the panel on two spring clips.
//
// Axes: X = rocking direction; the clips and the pin row run along it
//       Y = across; the anti-rotation key is on +Y
//       Z = up, 0 = panel top (the flange's underside)

$fn = 48;

kcd1_flange_d = 22.8;
kcd1_flange_t = 2.0;            // at the centre, 1.0 at the rim (from the drawing)
kcd1_rocker_d = 19.4;
kcd1_rocker_h = 4.0;            // above the flange top, high side (measured 6.0 from the panel face)
kcd1_neck     = [18, 20, 4.9];  // under the flange: Ø20 with flats 18 across X, depth
kcd1_body     = [16.5, 11.8];   // lower body, down to kcd1_body_z0
kcd1_body_z0  = -14.6;
kcd1_pin_z0   = kcd1_flange_t - 25.3;
kcd1_pin      = [0.8, 4.8];     // quick-connect tabs, 14 mm apart
kcd1_pin_xs   = [-7, 0, 7];
kcd1_clip_w   = 5.0;            // (est) spring clip width
kcd1_clip_out = 11.5;           // clip reach from the centre at rest, about 3.6 below the flange
kcd1_key      = [2.1, 11];      // anti-rotation key: width, reach from the centre

// panel cut-out (drawing): Ø20, 5.2 wide clip slots to 20.5 across, key notch 2.1 wide to 11
// from the centre; clr opens it up for printing
module kcd1_cutout2d(clr = 0) {
    circle(d = 20 + clr);
    square([20.5 + clr, 5.2 + clr], center = true);
    translate([-(kcd1_key[0] + clr)/2, 0]) square([kcd1_key[0] + clr, kcd1_key[1] + clr/2]);
}

// on: which end of the rocker is down. panel_t: the clips lie flat against the cut-out's
// edges through a panel this thick, so only the part below it is drawn there.
module kcd1(on = true, panel_t = 0) {
    color("#222") {
        // flange, chamfered from 2 mm at the centre to 1 mm at the rim
        cylinder(d = kcd1_flange_d, h = 1);
        translate([0, 0, 1]) cylinder(d1 = kcd1_flange_d, d2 = kcd1_rocker_d, h = kcd1_flange_t - 1);
        // rocker: rises to its high end, 5 mm off the centre
        translate([0, 0, kcd1_flange_t]) intersection() {
            cylinder(d = kcd1_rocker_d, h = kcd1_rocker_h);
            mirror([on ? 0 : 1, 0, 0]) hull() {
                translate([kcd1_rocker_d/2, -kcd1_rocker_d/2, 0]) cube([0.01, kcd1_rocker_d, 0.6]);
                translate([-5, -kcd1_rocker_d/2, 0]) cube([0.01, kcd1_rocker_d, kcd1_rocker_h]);
                translate([-kcd1_rocker_d/2, -kcd1_rocker_d/2, 0]) cube([0.01, kcd1_rocker_d, kcd1_rocker_h - 1]);
            }
        }
        // neck through the panel, key on +Y just under the flange
        translate([0, 0, -kcd1_neck[2]]) intersection() {
            cylinder(d = kcd1_neck[1], h = kcd1_neck[2] + 0.01);
            translate([-kcd1_neck[0]/2, -kcd1_neck[1]/2, 0]) cube([kcd1_neck[0], kcd1_neck[1], kcd1_neck[2] + 0.01]);
        }
        translate([-kcd1_key[0]/2, 0, -1]) cube([kcd1_key[0], kcd1_key[1] - 0.2, 1.01]);
        translate([-kcd1_body[0]/2, -kcd1_body[1]/2, kcd1_body_z0]) cube([kcd1_body[0], kcd1_body[1], -kcd1_body_z0 - kcd1_neck[2] + 0.01]);
    }
    // spring clips on both X ends: from the body's bottom out to their reach, back in under the flange
    color("#444") for (s = [-1, 1]) hull() {
        translate([s * (kcd1_body[0]/2 + 0.2), 0, -10.3]) cube([0.6, kcd1_clip_w, 0.1], center = true);
        translate([s * (kcd1_clip_out - 0.3), 0, -3.6]) cube([0.6, kcd1_clip_w, 0.1], center = true);
        translate([s * (10.6 - 0.3), 0, -panel_t - 0.05]) cube([0.6, kcd1_clip_w, 0.1], center = true);
    }
    color("Silver") for (x = kcd1_pin_xs)
        translate([x - kcd1_pin[0]/2, -kcd1_pin[1]/2, kcd1_pin_z0]) cube([kcd1_pin[0], kcd1_pin[1], kcd1_body_z0 - kcd1_pin_z0 + 0.01]);
}

kcd1_standalone = true;   // a file that includes this one sets it false
if (kcd1_standalone) kcd1();
