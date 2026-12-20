// components.scad
// All four component models side by side at true scale, plugs/keepouts shown
// translucent, for checking against the real parts.

include <msp3223_display.scad>
include <mini_joystick.scad>
include <hw394_esp32.scad>
include <battery_shield.scad>
display_standalone  = false;
joystick_standalone = false;
esp32_standalone    = false;
shield_standalone   = false;

msp3223_display();
translate([0, -60, 0]) mini_joystick();
translate([110, 0, 0]) hw394_esp32();
translate([110, -60, 0]) battery_shield();
