// hw394_esp32.scad
// HW-394 ESP32 dev board: ESP32-WROOM-32D, USB-C, 2 x 15 pins, 4 corner holes.
//
// Axes (component side up, USB-C on the left):
//   X = along the board, 0 = USB-C end PCB edge
//   Y = across, 0 = the EN/VIN pin row side
//   Z = up, 0 = PCB bottom face; header pins point -Z
//
// Measured: 51.5 x 28.3 PCB, 53 incl. the USB-C overhang, 12.7 total height incl. pins.
// (est) = from the photos.

include <../lib/dupont.scad>

$fn = 32;

/* ---------- Measured ---------- */
esp_l     = 51.5;
esp_w     = 28.3;
esp_total_h = 12.7;
esp_usb_over = 53 - esp_l;   // USB-C shell past the PCB edge

/* ---------- Estimated ---------- */
esp_pcb_t  = 1.6;
esp_usb    = [7.5, 9.0, 3.2];     // USB-C receptacle X x Y x Z (std)
esp_mod    = [25.5, 18, 3.1];     // WROOM-32D module (std)
esp_hole_d = 3.2;                 // M3
esp_hole_inset = 2.4;             // (est)
esp_pins   = 15;
esp_row_gap = 25.4;               // (est) 1" between the pin rows
esp_pin_x0  = 8.0;                // (est) first pin from the USB edge
esp_hdr_body_h = 2.5;
esp_btns   = [[6.5, 5.5], [6.5, 22.8]];   // (est) EN, BOOT, inboard of the USB-C
esp_pwr_led = [21, 13.3];         // (est, photo) red PWR LED, beside the module's USB end

/* ---------- Derived ---------- */
esp_top_h   = max(esp_usb[2], esp_mod[2]);
esp_pin_len = esp_total_h - esp_pcb_t - esp_top_h;   // below the PCB
esp_row_y   = [(esp_w - esp_row_gap)/2, (esp_w + esp_row_gap)/2];
esp_usb_c   = [-esp_usb_over, esp_w/2, esp_pcb_t + esp_usb[2]/2];   // mouth centre
function esp_dupont_z(bend = dupont_bend) = -(esp_hdr_body_h + dupont_len + bend);
esp_holes   = [for (x = [esp_hole_inset, esp_l - esp_hole_inset], y = [esp_hole_inset, esp_w - esp_hole_inset]) [x, y]];

/* ---------- Model ---------- */
module hw394_esp32(plugs = true, bend = dupont_bend) {
    color("#1b1b1b") difference() {
        cube([esp_l, esp_w, esp_pcb_t]);
        for (p = esp_holes) translate([p[0], p[1], -1]) cylinder(d = esp_hole_d, h = esp_pcb_t + 2);
    }
    // module, antenna end away from the USB
    color("Silver") translate([esp_l - esp_mod[0], (esp_w - esp_mod[1])/2, esp_pcb_t]) cube(esp_mod);
    color("LightGray") translate([-esp_usb_over, (esp_w - esp_usb[1])/2, esp_pcb_t]) cube(esp_usb);
    color("WhiteSmoke") for (b = esp_btns) translate([b[0] - 1.5, b[1] - 1.5, esp_pcb_t]) cube([3, 3, 1.5]);
    color("Red") translate([esp_pwr_led[0] - 0.8, esp_pwr_led[1] - 0.4, esp_pcb_t]) cube([1.6, 0.8, 0.5]);
    // headers
    for (y = esp_row_y) {
        color("Black") translate([esp_pin_x0 - 1.27, y - 1.27, -esp_hdr_body_h]) cube([esp_pins * 2.54, 2.54, esp_hdr_body_h]);
        color("Gold") for (i = [0 : esp_pins - 1])
            translate([esp_pin_x0 + i*2.54 - 0.32, y - 0.32, -esp_pin_len]) cube([0.64, 0.64, esp_pin_len + esp_pcb_t]);
        if (plugs) color("DimGray", 0.5)
            translate([esp_pin_x0 - 1.27, y - 1.27, esp_dupont_z(bend)]) cube([esp_pins * 2.54, 2.54, -esp_dupont_z(bend) - esp_hdr_body_h]);
    }
}

esp32_standalone = true;   // a file that includes this one sets it false
if (esp32_standalone) hw394_esp32();
