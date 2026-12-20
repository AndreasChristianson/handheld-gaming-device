// ss5gl_switch.scad
// Omron SS-5GL subminiature basic switch, hinge lever (Omron SS datasheet).
//
// Axes: X = along the body, 0 = the lever's hinge end
//       Y = across, 0 = one side face (body is ss_t thick)
//       Z = up, 0 = mounting-hole centre line; the lever is on top (+Z)

$fn = 32;

ss_l     = 19.8;
ss_t     = 6.4;
ss_h     = 10.2;
ss_hole_z_below = 2.9;    // hole centres above the body bottom
ss_hole_d  = 2.35;
ss_hole_xs = [5.15, 14.65];   // 9.5 apart, centred
ss_lever_len = 14.5;
ss_lever_w   = 3.6;        // (est)
ss_fp = 13.6;              // free position, max, above the hole line
ss_op = 8.8;               // operating position (+-0.8)
ss_ot = 1.0;               // overtravel, min
ss_tip_x = 1.6 + ss_lever_len;   // (est) lever tip from the hinge end

ss_body_z0 = -ss_hole_z_below;
ss_body_top = ss_h - ss_hole_z_below;   // 7.3

module ss5gl(pressed_to = undef) {
    tip_z = is_undef(pressed_to) ? ss_fp : pressed_to;
    color("#222") difference() {
        translate([0, 0, ss_body_z0]) cube([ss_l, ss_t, ss_h]);
        for (x = ss_hole_xs) translate([x, -1, 0]) rotate([-90, 0, 0]) cylinder(d = ss_hole_d, h = ss_t + 2);
    }
    // lever: hinged at the top of the X = 0 end
    color("Silver") translate([1.0, (ss_t - ss_lever_w)/2, ss_body_top])
        rotate([0, -atan2(tip_z - ss_body_top, ss_tip_x - 1.0), 0]) cube([ss_tip_x - 1.0, ss_lever_w, 0.3]);
    // terminals
    color("Gold") for (x = [1.6, ss_l/2, ss_l - 1.6]) translate([x - 1.6, ss_t/2 - 0.25, ss_body_z0 - 3.5]) cube([3.2, 0.5, 3.5]);
}

ss5gl_standalone = true;   // a file that includes this one sets it false
if (ss5gl_standalone) ss5gl();
