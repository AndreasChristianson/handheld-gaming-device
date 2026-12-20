// power_bank.scad
// Tube ("lipstick") USB power bank: USB-A 5 V out and USB-C 5 V in, both on one end.
//
// Axes: X = along the tube, 0 = the port end face, tube runs +X
//       Y/Z = across, axis at Y = 0, Z = 0; the USB-A is above the USB-C (+Z)
//
// Measured: 21.8 dia x 91.9. (est) = from the photo of the port end.

$fn = 64;

bank_d = 21.8;
bank_l = 91.9;

bank_a   = [12.5, 5.0];   // USB-A receptacle opening, Y x Z (std)
bank_a_z = 3.5;           // (est) its centre above the axis
bank_c   = [9.0, 3.2];    // USB-C receptacle opening (std)
bank_c_z = -5.0;          // (est)

// Plugs, as keepouts out past the port end (-X)
bank_a_plug   = [16, 8, 25];    // USB-A plug overmold: Y, Z, length incl. strain relief (straight plug)
bank_a_plug_ra = [16, 8, 12];   // right-angle USB-A plug, length before the cable turns
bank_c_plug   = [12.5, 7, 22];  // charging cable's USB-C overmold

module power_bank(plugs = true, right_angle = false) {
    color("#1c1c1c") rotate([0, 90, 0]) cylinder(d = bank_d, h = bank_l);
    color("WhiteSmoke") translate([-0.01, 0, 0]) rotate([0, 90, 0]) cylinder(d = bank_d - 1.5, h = 0.5);
    color("Silver") {
        translate([-0.02, -bank_a[0]/2, bank_a_z - bank_a[1]/2]) cube([0.2, bank_a[0], bank_a[1]]);
        translate([-0.02, -bank_c[0]/2, bank_c_z - bank_c[1]/2]) cube([0.2, bank_c[0], bank_c[1]]);
    }
    if (plugs) color("DimGray", 0.5) {
        a = right_angle ? bank_a_plug_ra : bank_a_plug;
        translate([-a[2], -a[0]/2, bank_a_z - a[1]/2]) cube([a[2], a[0], a[1]]);
    }
}

bank_standalone = true;   // a file that includes this one sets it false
if (bank_standalone) power_bank();
