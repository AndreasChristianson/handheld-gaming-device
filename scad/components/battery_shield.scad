// battery_shield.scad
// "18650 Battery Shield V3": one 18650 cell in a holder on a charger/boost board.
// USB-A 5 V out at one end; micro-USB charging input underneath near the other end, opening
// out the long edge (not the end); ON/OFF slide switch on that same long edge near the USB-A end;
// 5V/GND and 3V/GND pads along both long edges.
//
// Axes: X = along the board, 0 = the USB-A end edge
//       Y = across, 0 = the plain long edge; the slide switch and the micro-USB mouth are on the Y = shield_w edge
//       Z = up, 0 = PCB bottom; the cell is on top, micro-USB and the boost parts underneath
//
// Measured with calipers unless marked (est) = from the photos.

$fn = 64;

/* ---------- Measured ---------- */
shield_l = 99.5;
shield_w = 29.1;
shield_pcb_t = 1.5;
shield_h = 20.8;                  // PCB bottom to the top of the cell
shield_back_h = 3.5;              // (est) inductor / solder on the back
shield_holes_dx = 95.4;           // hole centres, along X (approx)
shield_holes_dy = 24.8;           // hole centres, across (approx)
shield_hole_d = 3.2;              // M3

// holder (from the photo, scaled to the measured board)
shield_holder_x = [12.4, 98.5];   // (est)
shield_holder_y = [4.0, 26.6];    // (est) off-centre toward the switch edge

// USB-A receptacle on top, hanging past the X = 0 edge
shield_usba = [14, 13.2, 6.6];    // X x Y (measured) x Z (std body)
shield_usba_over = 9.8;           // (est) past the board edge
shield_usba_y = 14.2;             // (est) centre

// micro-USB receptacle underneath, mouth out the Y = shield_w edge, near the X = shield_l end
shield_musb = [7.5, 5.0, 2.6];    // X (along the edge) x Y (depth) x Z (std)
shield_musb_x = shield_l - 10.2;  // (est) centre, from the bottom-side photos
shield_musb_over = 0.5;           // (est) mouth past the board edge
shield_musb_plug = [11, 8];       // charging cable's overmold, width x height

// charge indicator LEDs L1 + L2 (0603) underneath, side by side across the board
shield_leds = [[61, 16.1], [61, 18.5]];   // (est) X, Y centres, from the bottom-side photos

// slide switch on the Y = shield_w edge
shield_sw = [7, 4, 3];            // (est) X x Y x Z body on top
shield_sw_x = 11;                 // (est) centre from the USB-A end
shield_sw_out = 1.0;              // past the board edge

/* ---------- Derived ---------- */
shield_holes = [for (x = [(shield_l - shield_holes_dx)/2, (shield_l + shield_holes_dx)/2],
                     y = [(shield_w - shield_holes_dy)/2, (shield_w + shield_holes_dy)/2]) [x, y]];
shield_musb_zc = -shield_musb[2]/2;

/* ---------- Model ---------- */
module battery_shield() {
    color("#151515") difference() {
        cube([shield_l, shield_w, shield_pcb_t]);
        for (p = shield_holes) translate([p[0], p[1], -1]) cylinder(d = shield_hole_d, h = shield_pcb_t + 2);
    }
    // holder + cell (box keepout)
    color("#222") translate([shield_holder_x[0], shield_holder_y[0], shield_pcb_t])
        cube([shield_holder_x[1] - shield_holder_x[0], shield_holder_y[1] - shield_holder_y[0], shield_h - shield_pcb_t]);
    color("Silver") {
        translate([-shield_usba_over, shield_usba_y - shield_usba[1]/2, shield_pcb_t]) cube(shield_usba);
        translate([shield_musb_x - shield_musb[0]/2, shield_w + shield_musb_over - shield_musb[1], -shield_musb[2]]) cube(shield_musb);
    }
    color("#333") translate([shield_sw_x - shield_sw[0]/2, shield_w + shield_sw_out - shield_sw[1], shield_pcb_t]) cube(shield_sw);
    color("Red") for (p = shield_leds) translate([p[0] - 0.8, p[1] - 0.4, -0.5]) cube([1.6, 0.8, 0.5]);
    // back-side parts, inside the hole corners
    color("DimGray", 0.5) translate([6, 5, -shield_back_h]) cube([shield_l - 12, shield_w - 10, shield_back_h]);
}

shield_standalone = true;   // a file that includes this one sets it false
if (shield_standalone) battery_shield();
