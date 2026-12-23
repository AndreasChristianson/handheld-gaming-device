// d2f_switch.scad
// Omron D2F-L / D2F-01L ultra-subminiature basic switch, hinge lever (Omron D2F datasheet,
// cat. B036). Same body and lever for every rating; only the contacts differ.
//
// Axes: X = along the body, 0 = the lever's hinge end
//       Y = across, 0 = one side face (body is d2f_t thick)
//       Z = up, 0 = mounting-hole centre line; the lever is on top (+Z)

$fn = 32;

d2f_l = 12.8;
d2f_t = 5.8;
d2f_h = 6.5;
d2f_hole_z_below = 1.3;        // (est) hole centres above the body bottom: 5.2 below the top in the photo
d2f_hole_d  = 2.1;
d2f_hole_xs = [3.15, 9.65];    // 6.5 apart, centred
d2f_lever_x0 = 1.0;            // (est) hinge
d2f_tip_x    = 14.7;           // (est) lever tip, about 1.9 past the body end in the photo
d2f_lever_w  = 3.0;            // (est)
d2f_lever_t  = 0.3;
// Datasheet heights are at the actuation point A, above the hole line: FP 10 max,
// OP 6.8 +- 1.5, OT 0.55 min. The plunger presses the tip, which sits a little higher.
d2f_tip_fp = 10.5;             // (est) free tip height
d2f_tip_op = 7.2;              // (est) tip height where it clicks

d2f_body_z0  = -d2f_hole_z_below;
d2f_body_top = d2f_h - d2f_hole_z_below;    // 5.2

// tip_z: lever tip (its top face) height above the hole line; undef = free
module d2f(tip_z = undef) {
    tz = is_undef(tip_z) ? d2f_tip_fp : tip_z;
    run = d2f_tip_x - d2f_lever_x0;
    rise = tz - d2f_body_top;
    color("#222") difference() {
        translate([0, 0, d2f_body_z0]) cube([d2f_l, d2f_t, d2f_h]);
        for (x = d2f_hole_xs) translate([x, -1, 0]) rotate([-90, 0, 0]) cylinder(d = d2f_hole_d, h = d2f_t + 2);
    }
    // lever: hinged at the top of the X = 0 end, top face reaching tz at the tip
    color("Silver") translate([d2f_lever_x0, (d2f_t - d2f_lever_w)/2, d2f_body_top])
        rotate([0, -atan2(rise, run), 0]) translate([0, 0, -d2f_lever_t])
            cube([sqrt(run*run + rise*rise), d2f_lever_w, d2f_lever_t]);
    // PCB terminals (COM, NO, NC)
    color("Gold") for (x = [1.3, d2f_l/2, d2f_l - 1.3]) translate([x - 0.45, d2f_t/2 - 0.2, d2f_body_z0 - 3.5]) cube([0.9, 0.4, 3.5]);
}

d2f_standalone = true;   // a file that includes this one sets it false
if (d2f_standalone) d2f();
