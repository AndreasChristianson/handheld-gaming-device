// handheld.scad
// 3DS-style clamshell case for the ESP32 handheld.
//
// Base: controller sled bay (front), 18650 battery shield (back, charges through the back
//       wall), ESP32 (right wing),
//       buzzer + NeoPixel + power switch (left wing).
// Lid:  3.2" screen right of centre; a cup left of it takes the joystick cap when shut.
// Sled: the controller screws into a tray + cover (a small gamepad on its own). Screws:
//       2x M4x12 from below through the PCB holes into M4 inserts in the cover posts;
//       M3x14 from below through the tongue column into the cover. The sled drops
//       into the bay, 4 magnet pairs hold it, and a 1x6 2.54 mm header in its tongue plugs
//       into a socket in the bay floor. Undocked, a 6-wire Dupont extension joins the two.
//
// World frame (case shut): X = across (left to right), Y = depth (0 = front edge, hinge at
// the back), Z = up (0 = base bottom). The lid opens about the hinge axis [*, hinge_y, H_b].
//
// part = "assembly" | "base_top" | "base_bottom" | "lid_inner" | "lid_outer"
//      | "sled_tray" | "sled_cover" | "collide" | "fit" | "seat"
// Print parts come out in print orientation.
// Render: scad/case/render_all.sh (uses scad/render.sh for the provenance tags).

include <../components/msp3223_display.scad>
include <../components/mini_joystick.scad>
include <../components/hw394_esp32.scad>
include <../components/battery_shield.scad>
include <../components/kcd1_switch.scad>
include <../lib/provenance.scad>
display_standalone  = false;
joystick_standalone = false;
esp32_standalone    = false;
shield_standalone   = false;
kcd1_standalone     = false;

part       = "assembly";
open_angle = 150;   // assembly / collide: lid angle, 0 = shut
fit_i      = -1;    // fit: which check, -1 = all
seat_i     = 0;     // seat: which check
sled_lift  = 0;     // assembly: lift the sled (and controller) out of the bay by this much
$fn = 48;

/* ================= Parameters ================= */

// overall
W       = 172;     // X
D       = 95.5;    // Y, box depth; the hinge knuckles stand out behind it
H_b     = 32;      // base height (deck top)
H_l     = 16;      // lid height
R_c     = 8;       // plan corner radius
ch      = 1.2;     // outer edge chamfer
wall    = 2.4;
deck_t  = 2.0;
plate_t = 2.0;     // base bottom plate
lid_skin    = 1.2; // lid inner face, in front of the screen glass
lid_plate_t = 2.0; // lid outer plate

// fasteners
m3_clear  = 3.4;
m3_head_d = 6.2;
insert_d  = 4.1;   // heat-set pilot for 5 mm OD M3 inserts
insert_depth = 6;  // 4 mm insert + room for melt
m3_pilot  = 2.6;   // M3 machine screw cutting its own thread in plastic
// M4 (controller PCB holes)
m4_clear  = 4.5;
m4_head_d = 7.6;        // 7.0 socket head; inside the 8 mm standoffs over the recess
m4_head_h = 4.0;        // socket head; the recess was 3.2 (the M3's) and the heads stuck out
m4_recess = m4_head_h + 0.3;
m4_insert_d = 5.6;      // heat-set pilot for 6.3 mm OD M4 inserts
m4_insert_depth = 8;    // <= 6 mm insert + the M4 x 12's tip past it

// controller + sled
btn_recess  = 0.3;    // button tops below the deck
sled_wall   = 2.0;
sled_clr    = 0.4;    // PCB to tray wall
bay_clr     = 0.3;    // sled to bay
sled_floor_t = 4.4;
sled_standoff = 3.0;  // PCB bottom above the tray floor (back parts are 2.5)
cover_t     = 2.0;
cover_drop  = 3.0;    // cover top below the deck: the button caps stand this much proud of it
tongue      = [[30, 38], [70, 54]];   // controller frame: houses the plug and dock header
tongue_post_d = 6.5;                  // cover screw column (tray: M3 clearance, cover: insert)
// full round inside the tray walls (clear of the cover lip's outer face), clear of the PH2.0 plug
tongue_post = [tongue[0][0] + sled_wall + 0.2 + tongue_post_d/2 + 0.3,
               tongue[1][1] - sled_wall - 0.2 - tongue_post_d/2 - 0.3];
tongue_post_z = H_b - cover_drop - cover_t - 8;   // tray column top / cover post bottom
stick_hole_d = 26;    // printed at 32 (the est. full-tilt sweep): 3 mm a side too big
btn_hole_d  = ctl_btn_cap_d + 1.4;
btn_hole_in = 0.25;   // holes this much toward the diamond centre (printed on ctl_btn_r: too far out)
btn_hole_pos = [for (p = ctl_btn_pos) p + btn_hole_in * (ctl_btn_c - p) / norm(ctl_btn_c - p)];
motor_wire_notch = [52, 4];           // controller frame: X centre, width of the gap in the PCB ledge
led_window_d = 3;     // round windows over indicator LEDs (controller power, shield charge, ESP32 power)
motor_d = 9.8;  motor_t = 3.8;        // coin motor incl. its tape (measured)
motors  = [[20, 20], [70, 20]];       // controller frame, under the round ends
// tape + wire side down; the solder tab and the wires leave at the bottom, into a trench
motor_tab   = [2.2, 2.5];             // tab: out past the rim, width (measured)
motor_bend  = 2.5;                    // past the tab: the wires turn up here
motor_wire_a = [0, 180];              // trench direction per motor: toward the middle of the tray
motor_pocket_z = sled_floor_t - motor_t - 0.1;   // pocket bottom, above the tray bottom
mag_d = 6;     mag_t = 3;             // sled magnets (6 x 3)
sled_mags = [[20, 7], [20, 33], [70, 7], [70, 33]];
mag_recess = 0.6;                     // sled magnets sit this far up: softer pull
press_clr = 0.2;                      // press-fit pocket over the part diameter
press_rib = 0.15;                     // crush ribs reach this far inside the part diameter
mag_push_d = 1.5;                     // hole behind each magnet: push a wrong-way magnet back out
sled_round = 2.5;                     // sled tray's bottom edge radius

// press-fit pocket (magnets, buzzer): a loose bore with 3 crush ribs the part shaves to size
module press_pocket(d, h) difference() {
    cylinder(d = d + press_clr, h = h);
    for (a = [0 : 120 : 240]) rotate(a) translate([d/2 - press_rib + 0.3, 0, -1]) cylinder(d = 0.6, h = h + 2, $fn = 12);
}

// dock: 1x6 male header in the tongue, 1x6 female socket in the bay floor
dock_c      = [58.5, 47];             // controller frame, header runs along X
hdr_n       = 6;
hdr_len     = hdr_n * 2.54;
hdr_body    = 2.54;
hdr_pitch   = 2.54;
hdr_pin     = 0.64;                   // square pins
hdr_pin_dn  = 6.0;                    // male pins below the plastic
hdr_pin_up  = 3.0;                    // male pins above the plastic (wires solder here)
sock_hole_w = 1.0;                    // female contact opening
sock_hole_d = 6.0;                    // female contact depth
sock_pin_dn = 3.0;                    // female pins below the plastic (wires solder here)
sock_h      = 8.5;
sock_wall   = 1.0;
sock_clr    = 0.1;
dock_plate_t = 1.0;
hdr_well_h  = 2.5;                    // locating wall around the header plastic
hdr_well_clr = 0.15;                  // well over the header plastic: printed at 0.3, loose

// lid magnets (5 x 1.5)
lmag_d = 5;  lmag_t = 1.5;
lid_mags = [[12, 10], [W - 12, 10]];

// stick cup in the lid
cup_d    = ctl_cap_d + 3.3;
cup_wall = 1.6;

// hinge
kn_r   = 6;
kn_clr = 6.4;     // static clearance around the other part's knuckles
kn_sweep = 8.9;   // clearance for the knuckle teardrops as the lid turns
kn_gap = 0.4;
hinge_y = D - wall/2;
hinge_z = H_b;
// [x0, x1, owner]  B = base, L = lid
knuckles = [[3, 24, "B"], [24.4, 99.6, "L"], [100, 112, "B"], [112.4, 147.6, "L"], [148, 169, "B"]];
cable_bore_d = 7;
hinge_screw_head_depth = 6;    // M3x20: through the base knuckle, 0.6 past the insert in the lid knuckle

// ESP32: pins down, Dupont plugs under it
esp_bend = 3;
esp_x1   = 163.3;        // right edge of the board (its EN/VIN pin row)

// battery shield: flat on standoffs, micro-USB end at the right wall, its switch edge (and the
// micro-USB's mouth) against the back wall
shield_clr = 0.4;
shield_end_gap = 2.3;   // board end to the right wall: the board's back corner clears the corner radius
shield_standoff_d = 6.5;
shield_standoff_h = shield_back_h + 0.5;
shield_wire_gap = 3;    // min. above the cell, under the deck: hinge wires pass over it

// left wing
buzzer_c = [19, 40];  buzzer_d = 12;  buzzer_h = 8.5;
pixel_c  = [19, 16];  pixel_window_d = 3;   // X, Z of the LED centre on the front wall
// NeoPixel: break-away octagon board, LED facing the wall (measured: 9.2-9.8 across the flats,
// 1 mm PCB, 2.6 mm PCB + LED). Held in a vertical slot on the wall: it slides up from below to
// the slot's top stop, and a post on the base bottom keeps it from dropping.
pixel_flats = 9.8;    // largest across-flats
pixel_min   = 9.2;    // smallest across-flats: the lips must still overlap this
pixel_pcb_t = 1.0;
pixel_led   = [5, 1.6];   // 5050 LED: side, height off the PCB
pixel_slot_w = pixel_flats + 0.3;     // groove width
pixel_lip_w  = pixel_min - 1.2;       // opening between the lips (overlap >= 0.6 a side)
pixel_v_pcb  = pixel_led[1] + 0.2;    // PCB front face, from the wall's inner face
pixel_v_lip  = pixel_v_pcb + pixel_pcb_t + 0.2;
pixel_rail   = 1.2;                   // rail wall beside the groove
// power switch: KCD1 rocker behind the buzzer, rocking front to back, sunk in a pocket in the
// deck so the rocker stays under the deck top and the shut lid. Its clips grip a deck_t panel
// at the pocket's bottom; the floor under its tabs is relieved.
pwr_c       = [19, 68];
pwr_clr     = 0.3;                  // printed cut-out over the drawing's
pwr_drop    = kcd1_flange_t + kcd1_rocker_h + 0.5;   // panel top below the deck top
pwr_pocket_d = kcd1_flange_d + 1;
pwr_wall    = 1.6;
pwr_chamfer = 1.5;                  // pocket rim, for the thumb
pwr_relief  = 1.2;                  // floor pocket under the tabs

/* ================= Derived ================= */
split_y   = D - wall;            // back wall goes with the bottom/outer parts
deck_z0   = H_b - deck_t;
lid_z1    = H_b + H_l;
lid_split = lid_z1 - lid_plate_t;

ctl_o   = [W/2 - ctl_len/2, 5.7];
ctl_z0  = H_b - btn_recess - ctl_btn_top_z;   // controller PCB bottom
sled_z0 = ctl_z0 - sled_standoff - sled_floor_t;
cover_z0 = H_b - cover_drop - cover_t;
stick_xy = ctl_o + ctl_stick_c;

dock_pocket_top = sled_z0 + 6.1;
hdr_z0   = dock_pocket_top + dock_plate_t;    // male header plastic bottom
sock_top = dock_pocket_top - 0.1;
sock_z0  = sock_top - sock_h;
sleeve_top = sock_top - 0.5;
sleeve_od = [hdr_len + 2*(sock_clr + sock_wall), hdr_body + 2*(sock_clr + sock_wall)];
dock_pocket = sleeve_od + [0.5, 0.5];
assert(hdr_z0 - hdr_pin_dn < sock_top - 4.5, "dock pins engage the socket less than 4.5 mm");

// front edge clears the tongue's bay wall by the standoff overhang
shield_o = [W - wall - shield_end_gap - shield_l,
            ctl_o[1] + tongue[1][1] + bay_clr + 1.2 + shield_standoff_d/2 - (shield_w - shield_holes_dy)/2 + 0.1,
            plate_t + shield_standoff_h];
function shield_xy(p) = [shield_o[0] + p[0], shield_o[1] + p[1]];
shield_musb_c = [shield_o[0] + shield_musb_x, shield_o[2] + shield_musb_zc];   // X, Z on the back wall
shield_musb_open = shield_musb_plug + [1, 1];
shield_slot_top = shield_musb_c[1] + shield_musb_open[1]/2;
assert(shield_o[1] + shield_w + shield_sw_out + shield_clr <= split_y, "battery shield switch hits the back wall");
assert(shield_o[1] + (shield_w + shield_holes_dy)/2 + shield_standoff_d/2 <= split_y, "shield standoff hits the back wall");
assert(shield_o[2] + shield_h <= deck_z0 - shield_wire_gap, "no room above the cell for the hinge wires");

esp_z0  = plate_t + esp_bend + dupont_len + esp_hdr_body_h;   // PCB bottom
esp_y0  = wall + esp_usb_over;                                // USB-end PCB edge
function esp_xy(p) = [esp_x1 - p[1], esp_y0 + p[0]];
esp_usb_xz = [esp_x1 - esp_w/2, esp_z0 + esp_pcb_t + esp_usb[2]/2];
esp_usb_open = [13, 7.5];
assert(esp_usb_xz[1] + esp_usb_open[1]/2 < H_b - ch - 0.3, "ESP32 USB-C opening breaks the deck edge");

pwr_z = H_b - pwr_drop;             // panel top
assert(pwr_z + kcd1_pin_z0 >= plate_t - pwr_relief + 0.5, "power switch tabs reach the floor");

scr_x0 = stick_xy[0] + cup_d/2 + cup_wall + 0.3 + 1.2 + 0.2;   // display PCB, far edge
scr_y1 = D/2 + disp_pcb_w/2;                                   // display Y = 0 edge maps here
scr_zt = H_b + lid_skin + disp_front_z;                        // PCB back face
function scr_xy(p) = [scr_x0 + p[0], scr_y1 - p[1]];
win = [disp_va[0] + 1, disp_va[1] + 1];
win_c = [scr_x0 + disp_va_c[0], D/2];
assert(win[0] <= disp_black_l - 0.6, "screen window wider than the black glass: the LCD frame shows");
assert(scr_x0 + disp_pcb_l + 0.2 <= W - wall, "display does not fit beside the stick cup");

// [x, y, d]: the battery shield fills the back right, so the right-hand screws sit in front of
// it, slim to clear the ESP32's edge. Each sits far enough in that its cup (below) is a full
// ring inside the walls (corners on the corner arc's centre), except the front-right one:
// the ESP32 fills the space inboard of it, so it gets a wall pad instead (base_cup_pad2d)
base_bosses = [[R_c, R_c, 8], [7, 50, 8], [R_c, D - R_c, 8], [34, D - 7.5, 8], [58, D - 7, 8], [W - 6.8, 58.2, 6.2], [W - 5.5, 6.2, 6.2]];
// socket-head M3 (3 mm head): the counterbore runs 1.2 mm up into the cup above the floor,
// so the cup is a full ring around it
base_head_depth = 3.2;
base_cup_d = m3_head_d + 2*1.2;
base_cup_h = plate_t + 2;
assert(base_head_depth + 0.6 <= base_cup_h, "base screw counterbore leaves under 0.6 mm under the insert");
// signed distance from p to the cups' clip outline (interior(-0.05)): negative inside
function inner_sd(p) = let (o = wall + 0.05, r = R_c - o, c = [W/2, D/2], h = [W/2 - o - r, D/2 - o - r],
                            q = [abs(p[0] - c[0]) - h[0], abs(p[1] - c[1]) - h[1]])
    norm([max(q[0], 0), max(q[1], 0)]) + min(max(q[0], q[1]), 0) - r;
function cup_inside(p) = inner_sd(p) <= -base_cup_d/2 && p[1] + base_cup_d/2 <= split_y;
// a cup the wall would cut runs out through the wall to the outer face instead: the base
// bottom fills that stretch of wall up to the cup top, and the top shell's wall is notched
// to match, so the counterbore is still a full ring
module base_cup_pad2d(p) let (c = [min(max(p[0], R_c), W - R_c), min(max(p[1], R_c), D - R_c)],
                              v = p - c, n = norm(v), dir = n > 0.01 ? v / n
                                  : (p[0] < W/2 ? [-1, 0] : [1, 0]))
    intersection() {
        hull() for (s = [0, 20]) translate(p + s * dir) circle(d = base_cup_d);
        outline2d();
    }
lid_bosses  = [[7, 7], [W - 7, 7], [7, D - 10.5], [W - 7, D - 10.5], [86, 6], [61, D - 10.5]];
boss_d = 8;
esp_standoff_d = 5.2;   // clear of the WROOM module and the USB-C end parts

echo(str("Case: ", W, " x ", D + kn_r - wall/2, " x ", H_b + H_l, " mm shut; ESP32 USB-C centre z ", esp_usb_xz[1]));

/* ================= Helpers ================= */
module rrect(s, r) offset(r) offset(delta = -r) square(s);
module outline2d() rrect([W, D], R_c);
module box(p0, p1) translate(p0) cube(p1 - p0);

module chamfer_prism(z0, z1, chb, cht)
    hull() {
        translate([0, 0, z0]) linear_extrude(0.01) offset(delta = -chb) outline2d();
        translate([0, 0, z0 + chb]) linear_extrude(z1 - z0 - chb - cht) outline2d();
        translate([0, 0, z1 - 0.01]) linear_extrude(0.01) offset(delta = -cht) outline2d();
    }

// rounded rectangle in the XZ plane through a wall at y0..y1, centred on c = [x, z]
module xz_slot(c, s, r, y0, y1)
    translate([c[0], y1, c[1]]) rotate([90, 0, 0]) linear_extrude(y1 - y0)
        offset(r) square([s[0] - 2*r, s[1] - 2*r], center = true);

// controller-frame 2D -> world
module at_ctl() translate([ctl_o[0], ctl_o[1], 0]) children();

// sled outline, controller frame
module sled2d()
    union() {
        offset(r = sled_clr + sled_wall) ctl_outline2d();
        translate(tongue[0]) rrect(tongue[1] - tongue[0], 3);
    }

// along the hinge axis from x0 to x1
module axis_cyl(x0, x1, r) translate([x0, hinge_y, hinge_z]) rotate([0, 90, 0]) cylinder(r = r, h = x1 - x0);

// knuckle: cylinder plus a 45 deg teardrop toward its own part (dir = -1 base, +1 lid)
module knuckle(x0, x1, dir)
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0)
        translate([hinge_y, hinge_z]) hull() {
            circle(r = kn_r);
            translate([0, dir * kn_r * sqrt(2)]) square(0.01, center = true);
        }

// the other part's knuckles, plus the strips past the end knuckles (both parts clear
// those, so the back walls don't meet there as the lid turns)
module knuckle_cut(owner, r, grow = kn_gap) {
    for (k = knuckles) if (k[2] == owner) axis_cyl(k[0] - grow, k[1] + grow, r);
    axis_cyl(-1, knuckles[0][0] - grow, r);
    axis_cyl(knuckles[len(knuckles) - 1][1] + grow, W + 1, r);
}

// web from each [x, y, d] boss to every outer wall within boss_web_reach of its centre,
// stopping 0.5 mm into the wall (front part of the shell only: the back belongs to the other part)
boss_web_reach = 12;
module boss_webs2d(bosses) intersection() {
    for (p = bosses) let (r = p[2]/2)
        for (w = [[p[0] < boss_web_reach, [-1, p[1] - r], [p[0], p[1] + r]],
                  [W - p[0] < boss_web_reach, [p[0], p[1] - r], [W + 1, p[1] + r]],
                  [p[1] < boss_web_reach, [p[0] - r, -1], [p[0] + r, p[1]]],
                  [D - p[1] < boss_web_reach, [p[0] - r, p[1]], [p[0] + r, D + 1]]])
            if (w[0]) translate(w[1]) square(w[2] - w[1]);
    offset(delta = -wall + 0.5) outline2d();
    square([W, split_y]);
}

// interior of a shell part, for clipping bosses/ribs so they only merge into the walls
module interior(z0, z1, e = 0.01) translate([0, 0, z0]) linear_extrude(z1 - z0)
    intersection() { offset(delta = -wall + e) outline2d(); square([W, split_y]); }

module knuckle_bodies(owner, dir, grow = 0)
    for (k = knuckles) if (k[2] == owner)
        if (grow == 0) knuckle(k[0], k[1], dir);
        else minkowski() { knuckle(k[0], k[1], dir); cube(2 * grow, center = true); }

module lid_rot(a) translate([0, hinge_y, hinge_z]) rotate([-a, 0, 0]) translate([0, -hinge_y, -hinge_z]) children();

/* ================= Components in place ================= */
module controller_placed() at_ctl() translate([0, 0, ctl_z0]) mini_joystick(plug = true);

// header pins trimmed to 2 mm past the spacer: wires solder straight on
module display_placed() translate([scr_x0, scr_y1, scr_zt]) rotate([180, 0, 0]) msp3223_display(plugs = false, pin_len = disp_hdr_body_h + 2);

module esp32_placed() translate([esp_x1, esp_y0, esp_z0]) rotate([0, 0, 90]) hw394_esp32(plugs = true, bend = esp_bend);

module shield_placed() translate(shield_o) battery_shield();

module power_switch_placed() translate([pwr_c[0], pwr_c[1], pwr_z]) rotate(90) kcd1(panel_t = deck_t);

// crushed: the diameter after the press-fit ribs are shaved (for the fit check)
module buzzer_placed(crushed = false) color("#111") translate([buzzer_c[0], buzzer_c[1], deck_z0 - buzzer_h])
    cylinder(d = crushed ? buzzer_d - 2 * press_rib : buzzer_d, h = buzzer_h);

// (u, v, z) frame of the slot: u along the wall (X), v into the case from the wall's inner face
module at_pixel() translate([pixel_c[0], wall, pixel_c[1]]) children();

module pixel_placed() at_pixel() {
    color("White") translate([0, pixel_v_pcb, 0]) rotate([-90, 0, 0]) rotate(22.5) cylinder(d = pixel_flats / cos(22.5), h = pixel_pcb_t, $fn = 8);
    color("Ivory") translate([-pixel_led[0]/2, pixel_v_pcb - pixel_led[1], -pixel_led[0]/2]) cube([pixel_led[0], pixel_led[1], pixel_led[0]]);
}

// slot rails, inside the front wall: LED gap, PCB groove, lips; closed at the top, open below
module pixel_slot() at_pixel() {
    zb = -pixel_flats/2 - 0.5;   // rails start under the board
    zt = pixel_flats/2 + 0.2;    // top stop
    difference() {
        translate([-pixel_slot_w/2 - pixel_rail, -0.5, zb]) cube([pixel_slot_w + 2*pixel_rail, pixel_v_lip + 1 + 0.5, deck_z0 - pixel_c[1] - zb + 0.01]);
        // gap for the LED, open to the wall
        translate([-pixel_lip_w/2, 0.01, zb - 1]) cube([pixel_lip_w, pixel_v_pcb + 0.01, zt - zb + 1]);
        // PCB groove
        translate([-pixel_slot_w/2, pixel_v_pcb - 0.1, zb - 1]) cube([pixel_slot_w, pixel_pcb_t + 0.3, zt - zb + 1]);
        // between the lips: the back of the board (pads, wires)
        translate([-pixel_lip_w/2, pixel_v_pcb, zb - 1]) cube([pixel_lip_w, 10, zt - zb + 1]);
    }
}

// base-bottom post under the slot: the board rests on it
module pixel_post() at_pixel() {
    z0 = plate_t - 0.01 - pixel_c[1];
    translate([-2.5, pixel_v_pcb, z0]) cube([5, pixel_v_lip + 1 - pixel_v_pcb, -pixel_flats/2 - 0.3 - z0]);
}

// dock connector, both halves; positions in the controller frame (at_ctl), docked
module dock_pins(z0, h) for (i = [0 : hdr_n - 1])
    translate([(i - (hdr_n - 1)/2) * hdr_pitch, 0, z0 + h/2]) cube([hdr_pin, hdr_pin, h], center = true);

// male 1x6 in the sled tongue: plastic strip in the tray's well, long pins down through the
// shelf slot into the pocket, short pins up for the wires
module dock_header() translate([dock_c[0], dock_c[1], hdr_z0]) {
    color("#111") translate([0, 0, hdr_body/2]) cube([hdr_len, hdr_body, hdr_body], center = true);
    color("Gold") dock_pins(-hdr_pin_dn, hdr_pin_dn + hdr_body + hdr_pin_up);
}

// female 1x6 in the base sleeve: ends rest on the sleeve ledges, pins out the bottom into
// the wire exit
module dock_socket() translate([dock_c[0], dock_c[1], sock_z0]) {
    color("#111") difference() {
        translate([0, 0, sock_h/2]) cube([hdr_len, hdr_body, sock_h], center = true);
        // contact holes, wider than the male pins
        for (i = [0 : hdr_n - 1]) translate([(i - (hdr_n - 1)/2) * hdr_pitch, 0, sock_h - sock_hole_d / 2 + 0.5])
            cube([sock_hole_w, sock_hole_w, sock_hole_d + 1], center = true);
    }
    color("Gold") dock_pins(-sock_pin_dn, sock_pin_dn + 1);
}

// Material the dock halves need to stay put. part="seat" renders each region minus its part
// and must come out empty, so the shelf, well, sleeve and ledges can't be dropped unnoticed.
//   0: sled tray: shelf under the header strip (beside the pin slot) and the well around it;
//      docking pushes the header up; the well grips it
//   1: base bottom: ledges under the socket ends and the sleeve around it; docking pushes
//      the socket down onto the ledges
module dock_seat(i) at_ctl() translate([dock_c[0], dock_c[1], 0]) {
    if (i == 0) {
        translate([0, 0, hdr_z0 - 0.5]) linear_extrude(0.5) difference() {
            square([hdr_len, hdr_body], center = true);
            square([hdr_len + 1, 1.2], center = true);
        }
        // fixed sizes, not hdr_well_h: shrinking the well must fail this check
        translate([0, 0, hdr_z0 + 0.2]) linear_extrude(1.0) difference() {
            square([hdr_len + 0.3 + 1.2, hdr_body + 0.3 + 1.2], center = true);
            square([hdr_len + 0.4, hdr_body + 0.4], center = true);
        }
    } else {
        for (s = [-1, 1]) translate([s * (hdr_len/2 - 0.25), 0, sock_z0 - 0.35]) cube([0.5, hdr_body, 0.5], center = true);
        translate([0, 0, sock_z0 + 1]) linear_extrude(sleeve_top - sock_z0 - 1.5) difference() {
            square([hdr_len + 2*sock_clr + 1.2, hdr_body + 2*sock_clr + 1.2], center = true);
            square([hdr_len + 2*sock_clr + 0.1, hdr_body + 2*sock_clr + 0.1], center = true);
        }
    }
}

/* ================= Shells ================= */
// The split parts are cut from the solid prism and hollowed with a cavity that overshoots
// every open side: a cavity face lying on a split plane leaves a zero-thickness skin.

// cavity footprint, opened out through the back between the corner arcs
module cavity2d() {
    offset(delta = -wall) outline2d();
    translate([R_c, split_y - 3]) square([W - 2*R_c, wall + 4]);
}

// solid prism pieces: plate/back strip of the bottom and outer parts
module prism_part(z0, z1, p0, p1) intersection() { chamfer_prism(z0, z1, ch, ch); box(p0, p1); }

/* ================= Base: top shell ================= */
module base_top_body() {
    difference() {
        union() {
            difference() {
                prism_part(0, H_b, [-1, -1, plate_t], [W + 1, split_y, H_b + 1]);
                translate([0, 0, plate_t - 1]) linear_extrude(deck_z0 - plate_t + 1) cavity2d();
            }
            intersection() { base_top_features(); interior(plate_t, H_b); }
        }
        base_top_cuts();
    }
}

module base_top_features() {
            // bay walls
            translate([0, 0, sled_z0 + 0.1]) linear_extrude(deck_z0 - sled_z0 - 0.1 + 0.01)
                at_ctl() difference() { offset(r = bay_clr + 1.2) sled2d(); offset(r = bay_clr) sled2d(); }
            // screw bosses (inserts from below), webbed full width into the walls they stand near
            for (p = base_bosses) translate([p[0], p[1], plate_t + 2]) cylinder(d = p[2], h = deck_z0 - plate_t - 2 + 0.01);
            translate([0, 0, plate_t + 2]) linear_extrude(deck_z0 - plate_t - 2 + 0.01) boss_webs2d(base_bosses);
            // ESP32 standoffs
            for (h = esp_holes) let (p = esp_xy(h))
                translate([p[0], p[1], esp_z0 + esp_pcb_t]) cylinder(d = esp_standoff_d, h = deck_z0 - esp_z0 - esp_pcb_t + 0.01);
            // buzzer sleeve
            translate([buzzer_c[0], buzzer_c[1], deck_z0 - buzzer_h - 0.5]) cylinder(d = buzzer_d + 2.8, h = buzzer_h + 0.5 + 0.01);
            // NeoPixel slot on the front wall
            pixel_slot();
            // power switch pocket: its wall, closed at the bottom by the panel
            translate([pwr_c[0], pwr_c[1], pwr_z - deck_t]) cylinder(d = pwr_pocket_d + 2*pwr_wall, h = H_b - pwr_z + deck_t);
            // lid magnet bosses
            for (p = lid_mags) translate([p[0], p[1], deck_z0 - 1.5]) cylinder(d = lmag_d + 3, h = 1.51);
}

module base_top_cuts() {
        // sled bay
        translate([0, 0, sled_z0]) linear_extrude(H_b) at_ctl() offset(r = bay_clr) sled2d();
        // finger notch at the front of the sled
        hull() for (x = [-8, 8]) translate([W/2 + x, -1, H_b - 4]) rotate([-90, 0, 0]) cylinder(r = 3, h = ctl_o[1] + 2);
        translate([W/2 - 11, -1, H_b - 4]) cube([22, ctl_o[1] + 2, 10]);
        // ESP32 USB-C
        xz_slot(esp_usb_xz, esp_usb_open, 1.5, -1, wall + 1);
        // screw inserts
        for (p = base_bosses) translate([p[0], p[1], plate_t]) cylinder(d = insert_d, h = 2 + insert_depth);
        // wall notches over the base bottom's cup pads
        for (p = base_bosses) if (!cup_inside(p)) translate([0, 0, plate_t - 1]) linear_extrude(base_cup_h - plate_t + 1) base_cup_pad2d(p);
        // window in the deck over the ESP32's PWR LED (it faces up)
        let (p = esp_xy(esp_pwr_led)) translate([p[0], p[1], esp_z0 + esp_pcb_t + 0.6]) cylinder(d = led_window_d, h = H_b);
        // ESP32 M3 pilots
        for (h = esp_holes) let (p = esp_xy(h)) translate([p[0], p[1], esp_z0]) cylinder(d = m3_pilot, h = 7);
        // buzzer pocket + grille
        translate([buzzer_c[0], buzzer_c[1], deck_z0 - buzzer_h - 1]) press_pocket(buzzer_d, buzzer_h + 1);
        for (a = [0 : 60 : 359], r = [0, 3.2]) if (r > 0 || a == 0)
            translate([buzzer_c[0] + r*cos(a), buzzer_c[1] + r*sin(a), deck_z0 - 1]) cylinder(d = 1.6, h = deck_t + 2);
        // NeoPixel window
        translate([pixel_c[0], -1, pixel_c[1]]) rotate([-90, 0, 0]) cylinder(d = pixel_window_d, h = wall + 2);
        // power switch pocket (chamfered rim) and the panel cut-out at its bottom
        translate([pwr_c[0], pwr_c[1], pwr_z]) cylinder(d = pwr_pocket_d, h = H_b);
        translate([pwr_c[0], pwr_c[1], H_b - pwr_chamfer]) cylinder(d1 = pwr_pocket_d, d2 = pwr_pocket_d + 2*pwr_chamfer + 0.02, h = pwr_chamfer + 0.01);
        translate([pwr_c[0], pwr_c[1], pwr_z - deck_t - 1]) rotate(90) linear_extrude(deck_t + 2) kcd1_cutout2d(pwr_clr);
        // lid magnets
        for (p = lid_mags) translate([p[0], p[1], H_b - lmag_t - 0.2]) press_pocket(lmag_d, 2);
        for (p = lid_mags) translate([p[0], p[1], deck_z0 - 2]) cylinder(d = mag_push_d, h = 3);
        // hinge: lid knuckles + the base knuckles (they belong to the bottom part)
        knuckle_cut("L", kn_clr);
        knuckle_bodies("B", -1, grow = 0.2);
}

// The micro-USB sits under the board, too low for a hole above the floor, so the cable's
// overmold goes into the back wall through a notch open at the bottom edge. The full-width notch
// starts just inside the wall, clear of the standoff beside it; in front of it only the plug's
// metal passes, through a narrower gap in the alignment lip.
module shield_charge_slot() {
    xz_slot([shield_musb_c[0], (shield_slot_top - 1)/2], [shield_musb_open[0], shield_slot_top + 1], 2,
            split_y - 0.3, D + 1);
    xz_slot([shield_musb_c[0], (shield_slot_top - 1)/2], [shield_musb[0] + 1.5, shield_slot_top + 1], 0.5,
            shield_o[1] + shield_w + 0.1, split_y);
}

/* ================= Base: bottom plate + back wall + hinge ================= */
module sled_rim2d() difference() { offset(delta = -0.4) sled2d(); offset(delta = -2.0) sled2d(); }

module base_bottom_body() {
    difference() {
        union() {
            prism_part(0, H_b, [-1, -1, -1], [W + 1, D + 1, plate_t]);
            prism_part(0, H_b, [-1, split_y, -1], [W + 1, D + 1, H_b + 1]);
            knuckle_bodies("B", -1);
            pixel_post();
            // alignment lip inside the top shell's walls
            translate([0, 0, plate_t - 0.01]) linear_extrude(1.5)
                difference() { offset(delta = -wall - 0.3) outline2d(); offset(delta = -wall - 1.5) outline2d(); }
            // cups under the top shell's screw bosses: full rings around the socket-head counterbores
            intersection() {
                for (p = base_bosses) if (cup_inside(p)) translate([p[0], p[1], 0]) cylinder(d = base_cup_d, h = base_cup_h);
                interior(0, base_cup_h, -0.05);
            }
            for (p = base_bosses) if (!cup_inside(p))
                translate([0, 0, plate_t - 0.01]) linear_extrude(base_cup_h - plate_t + 0.01) base_cup_pad2d(p);
            // sled rim and magnet bosses
            translate([0, 0, plate_t - 0.01]) linear_extrude(sled_z0 - plate_t + 0.01) at_ctl() difference() {
                sled_rim2d();
                // wire notches: left and right ends, behind the tongue
                translate([-10, 12]) square([12, 8]);
                translate([ctl_len - 2, 12]) square([12, 8]);
            }
            for (m = sled_mags) at_ctl() translate([m[0], m[1], plate_t - 0.01]) cylinder(d = mag_d + 3, h = sled_z0 - plate_t + 0.01);
            // dock socket sleeve
            at_ctl() translate([dock_c[0], dock_c[1], (plate_t + sleeve_top)/2 - 0.01])
                difference() {
                    cube([sleeve_od[0], sleeve_od[1], sleeve_top - plate_t + 0.02], center = true);
                    // socket bore down to the socket bottom: below it the ends stay as ledges
                    translate([0, 0, sock_z0 - (plate_t + sleeve_top)/2 + 50]) cube([hdr_len + 2*sock_clr, hdr_body + 2*sock_clr, 100], center = true);
                }
            // webs from the sleeve's ends back into the sled rim behind it, up to the rim top;
            // the wires still leave between them through the wire exit
            at_ctl() for (s = [-1, 1])
                translate([dock_c[0] + s * (sleeve_od[0]/2 - 0.55), (dock_c[1] + sleeve_od[1]/2 + tongue[1][1] - 1.2)/2, (plate_t - 0.01 + sled_z0)/2])
                    cube([2.5, tongue[1][1] - 1.2 - dock_c[1] - sleeve_od[1]/2 + 0.02, sled_z0 - plate_t + 0.01], center = true);
            // battery shield standoffs (M3 inserts from the top)
            for (h = shield_holes) let (p = shield_xy(h))
                translate([p[0], p[1], plate_t - 0.01]) cylinder(d = shield_standoff_d, h = shield_standoff_h + 0.01);
        }
        for (h = shield_holes) let (p = shield_xy(h))
            translate([p[0], p[1], shield_o[2] - insert_depth]) cylinder(d = insert_d, h = insert_depth + 0.01);
        shield_charge_slot();
        // window in the floor under the shield's charge LEDs (they face down)
        let (a = shield_xy(shield_leds[0]), b = shield_xy(shield_leds[1]))
            hull() for (p = [a, b]) translate([p[0], p[1], -1]) cylinder(d = led_window_d, h = plate_t + 2);
        // knuckle sweep of the lid's knuckles through the back wall
        knuckle_cut("L", kn_sweep);
        // hinge screws: counterbore + clearance through the outer base knuckles
        axis_cyl(knuckles[0][0] - 1, knuckles[0][0] + hinge_screw_head_depth, m3_head_d/2);
        axis_cyl(knuckles[0][0] - 1, knuckles[0][1] + 1, m3_clear/2);
        axis_cyl(knuckles[4][1] - hinge_screw_head_depth, knuckles[4][1] + 1, m3_head_d/2);
        axis_cyl(knuckles[4][0] - 1, knuckles[4][1] + 1, m3_clear/2);
        // cable: bore in the middle base knuckle, opening into the base under the deck
        axis_cyl(knuckles[2][0] + 2, knuckles[2][1] + 0.01, cable_bore_d/2);
        box([knuckles[2][0] + 2, hinge_y - kn_r - 1, deck_z0 - 3.5], [knuckles[2][1] - 2, hinge_y, deck_z0]);
        // screws into the top shell
        for (p = base_bosses) {
            translate([p[0], p[1], -1]) cylinder(d = m3_clear, h = plate_t + 4);
            translate([p[0], p[1], -1]) cylinder(d = m3_head_d, h = 1 + base_head_depth);
        }
        // sled magnets
        for (m = sled_mags) at_ctl() translate([m[0], m[1], sled_z0 - mag_t - 0.1]) press_pocket(mag_d, mag_t + 1);
        for (m = sled_mags) at_ctl() translate([m[0], m[1], -1]) cylinder(d = mag_push_d, h = sled_z0);
        // relief under the power switch's tabs (they run along Y)
        translate([pwr_c[0] - (kcd1_pin[1] + 1.6)/2, pwr_c[1] - (kcd1_pin_xs[2] - kcd1_pin_xs[0] + 2)/2, plate_t - pwr_relief])
            cube([kcd1_pin[1] + 1.6, kcd1_pin_xs[2] - kcd1_pin_xs[0] + 2, pwr_relief + 0.01]);
        // sleeve: wire exit at the bottom, socket ledges at the ends stay
        at_ctl() translate([dock_c[0] - hdr_len/2 + 0.7, dock_c[1] - 5, plate_t - 0.01]) cube([hdr_len - 1.4, 10, sock_z0 - plate_t + 0.02]);
    }
}

// legend beside the floor window over the shield's charge LEDs (L1 red while charging,
// L2 green when full), inlaid like the tag and mirrored to read from below
charge_legend = ["RED CHARGE", "GREEN FULL"];
charge_legend_size = prov_min_stroke / prov_metrics(prov_font)[1];   // the thinnest stroke the tags allow
charge_legend_c = let (a = shield_xy(shield_leds[0])) [a[0], a[1] - 16.5];
module charge_legend3d() let (m = prov_metrics(prov_font), pitch = (m[3] + m[4] + prov_lead) * charge_legend_size)
    translate([charge_legend_c[0], charge_legend_c[1], 0]) rotate([0, 180, 0])
        translate([0, 0, -prov_depth]) linear_extrude(prov_depth)
            for (i = [0 : len(charge_legend) - 1])
                translate([0, (len(charge_legend) - 1) / 2 * pitch - i * pitch - (m[3] - m[4]) / 2 * charge_legend_size])
                    text(charge_legend[i], size = charge_legend_size, font = prov_font, halign = "center", valign = "baseline");

// between the sled magnets' push-out holes
module base_tag3d() translate([W/2, 25.75, 0]) rotate([0, 180, 0]) provenance(w = 110, h = 22, mode = "inlay");

module base_bottom()
    with_provenance(["tag", "legend"]) {
        base_bottom_body();
        base_tag3d();
        charge_legend3d();
    }

/* ================= Lid ================= */
module screen_frame2d()
    difference() {
        translate([scr_x0 - 0.2 - 1.2, D/2 - disp_lens_w/2 - 0.2 - 1.2]) square([disp_pcb_l + 0.4 + 2.4, disp_lens_w + 0.4 + 2.4]);
        translate([scr_x0 - 0.2, D/2 - disp_lens_w/2 - 0.2]) square([disp_pcb_l + 0.4 + 10, disp_lens_w + 0.4]);
    }

// SPARK inlaid in the lid's inner face, left of the screen. Drawn mirrored in Y: the face
// turns over as the lid opens, so it reads upright then.
lid_word_c = [40, 66];
module lid_word2d() translate(lid_word_c) mirror([0, 1]) spark_word2d();
module lid_word3d() translate([0, 0, H_b - 0.01]) linear_extrude(prov_depth + 0.01) lid_word2d();
// must stay empty: the word clear of the stick cup, the lid magnets, the screen window and the edge
module lid_word_clash2d() intersection() {
    lid_word2d();
    offset(r = art_part_margin) union() {
        translate(stick_xy) circle(d = cup_d);
        for (p = lid_mags) translate(p) circle(d = lmag_d + press_clr);
        translate(win_c) square([win[0] + 2*lid_skin, win[1] + 2*lid_skin], center = true);
        difference() { offset(delta = 5) outline2d(); offset(delta = -art_margin) outline2d(); }
    }
}

module lid_inner() with_provenance(["spark"]) { lid_inner_body(); lid_word3d(); }

module lid_inner_body() {
    difference() {
        union() {
            difference() {
                prism_part(H_b, lid_z1, [-1, -1, H_b - 1], [W + 1, split_y, lid_split]);
                translate([0, 0, H_b + lid_skin]) linear_extrude(H_l) cavity2d();
            }
            // stick cup
            translate([stick_xy[0], stick_xy[1], H_b]) cylinder(d = cup_d + 2*cup_wall, h = lid_split - H_b);
            // screen locating frame
            translate([0, 0, H_b + lid_skin - 0.01]) linear_extrude(scr_zt - 0.3 - H_b - lid_skin) intersection() {
                screen_frame2d();
                offset(delta = -wall + 0.01) outline2d();
            }
            // screw bosses (inserts from above)
            for (p = lid_bosses) translate([p[0], p[1], H_b]) cylinder(d = boss_d, h = lid_split - 2 - H_b);
            // magnet bosses
            for (p = lid_mags) translate([p[0], p[1], H_b]) cylinder(d = lmag_d + 3, h = lid_skin + 1);
        }
        translate([stick_xy[0], stick_xy[1], H_b - 1]) cylinder(d = cup_d, h = H_l);
        // screen window, 45 deg chamfer out to the face
        hull() {
            translate([win_c[0], win_c[1], H_b + lid_skin]) cube([win[0], win[1], 0.02], center = true);
            translate([win_c[0], win_c[1], H_b - 0.01]) cube([win[0] + 2*lid_skin, win[1] + 2*lid_skin, 0.02], center = true);
        }
        translate([win_c[0] - win[0]/2, win_c[1] - win[1]/2, H_b - 1]) cube([win[0], win[1], lid_skin + 2]);
        for (p = lid_bosses) translate([p[0], p[1], lid_split - 2 - insert_depth]) cylinder(d = insert_d, h = insert_depth + 1);
        for (p = lid_mags) translate([p[0], p[1], H_b - 0.01]) press_pocket(lmag_d, lmag_t + 0.2);
        for (p = lid_mags) translate([p[0], p[1], H_b + 1]) cylinder(d = mag_push_d, h = lid_skin + 2);
        // hinge
        knuckle_cut("B", kn_clr);
        knuckle_bodies("L", 1, grow = 0.2);
    }
}

module lid_outer_body() {
    difference() {
        union() {
            prism_part(H_b, lid_z1, [-1, -1, lid_split], [W + 1, D + 1, lid_z1 + 1]);
            prism_part(H_b, lid_z1, [-1, split_y, H_b - 1], [W + 1, D + 1, lid_z1 + 1]);
            knuckle_bodies("L", 1);
            // alignment lip inside the inner part's walls
            translate([0, 0, lid_split - 1.5]) linear_extrude(1.51)
                difference() { offset(delta = -wall - 0.3) outline2d(); offset(delta = -wall - 1.5) outline2d(); }
            // cups over the inner part's bosses
            intersection() {
                for (p = lid_bosses) translate([p[0], p[1], lid_split - 2]) cylinder(d = boss_d, h = lid_plate_t + 2);
                interior(lid_split - 2, lid_z1, -0.05);
            }
            // posts pressing the display PCB at its holes, pegs into the holes
            for (h = disp_holes) let (p = scr_xy(h)) translate([p[0], p[1], 0]) {
                translate([0, 0, scr_zt + 0.1]) cylinder(d = 6, h = lid_split - scr_zt - 0.1 + 0.01);
                translate([0, 0, scr_zt - 1.2]) cylinder(d = disp_hole_d - 0.4, h = 1.4);
            }
        }
        knuckle_cut("B", kn_sweep);
        // hinge screw inserts at the outer ends of the lid knuckles, screw clearance past them
        axis_cyl(knuckles[1][0] - 0.01, knuckles[1][0] + insert_depth, insert_d/2);
        axis_cyl(knuckles[1][0], knuckles[1][0] + insert_depth + 4, m3_clear/2);
        axis_cyl(knuckles[3][1] - insert_depth, knuckles[3][1] + 0.01, insert_d/2);
        axis_cyl(knuckles[3][1] - insert_depth - 4, knuckles[3][1], m3_clear/2);
        // cable bore into the lid
        axis_cyl(knuckles[3][0] - 0.01, knuckles[3][0] + 10, cable_bore_d/2);
        box([knuckles[3][0] + 1.5, hinge_y - kn_r - 1, H_b + lid_skin + 0.2], [knuckles[3][0] + 8.5, hinge_y, H_b + lid_skin + 6]);
        // screws into the inner part
        for (p = lid_bosses) {
            translate([p[0], p[1], lid_split - 3]) cylinder(d = m3_clear, h = 10);
            translate([p[0], p[1], lid_z1 - 3]) cylinder(d = m3_head_d, h = 4);
        }
    }
}

// 2D artwork inlaid flush into a face at height z that prints down on the bed
module inlay_down(z) translate([0, 0, z - prov_depth]) linear_extrude(prov_depth + 0.01) children();

// the lid-top artwork, one layer (and filament) per element; the provenance tag is on the
// base bottom and the sled
include <lid_art.scad>
lid_art_layers = ["sun", "spark", "landscape", "bolt"];
module lid_art3d(i) inlay_down(lid_z1) lid_art_layer2d(i);

// the deck artwork (bolt, button legend), inlaid in the base top and the sled cover
include <deck_art.scad>
module deck_bolt_top3d()   inlay_down(H_b) deck_bolt_top2d();
module btn_legend3d()      inlay_down(H_b) btn_legend_top2d();
module deck_art_cover3d()  inlay_down(cover_z0 + cover_t) deck_art_cover2d();

module base_top() with_provenance(["bolt", "buttons"]) { base_top_body(); deck_bolt_top3d(); btn_legend3d(); }
module sled_cover() with_provenance(["bolt"]) { sled_cover_body(); deck_art_cover3d(); }

module lid_outer()
    with_provenance(lid_art_layers) {
        lid_outer_body();
        lid_art3d(0); lid_art3d(1); lid_art3d(2); lid_art3d(3);
    }

/* ================= Sled ================= */
module sled_tray_body() {
    difference() {
        union() {
            // floor + walls up to the cover; the bottom edge rounded in 0.2 mm steps (the
            // outline is concave, so no hull)
            difference() {
                for (z = [0 : 0.2 : sled_round]) let (r = sled_round, zm = min(z + 0.1, r))
                    translate([0, 0, sled_z0 + z]) linear_extrude(cover_z0 - sled_z0 - z)
                        offset(delta = -(r - sqrt(r*r - (r - zm)*(r - zm)))) sled2d();
                translate([0, 0, sled_z0 + sled_floor_t]) linear_extrude(H_b) offset(delta = -sled_wall) sled2d();
            }
            // PCB edge ledge + standoffs at the holes
            translate([0, 0, sled_z0 + sled_floor_t - 0.01]) linear_extrude(sled_standoff + 0.01) intersection() {
                difference() {
                    offset(r = sled_clr + 0.01) ctl_outline2d();
                    offset(delta = -0.8) ctl_outline2d();
                    // gap for the 1x4 header on the PCB's back
                    translate([ctl_hdr_x, ctl_w]) square([ctl_hdr[0] + 1, 2 * (ctl_hdr[1] + 0.5)], center = true);
                    // gap for the coin motors' wires: under the PCB, out to the dock header in the tongue
                    translate([motor_wire_notch[0], ctl_w]) square([motor_wire_notch[1], 4], center = true);
                }
                offset(delta = -sled_wall + 0.01) sled2d();
            }
            // as wide as the PCB's clear zone (r 4) allows, wider than the head recess under them:
            // the recess ceiling is the standoff, not a 0.1 mm floor skin
            for (x = ctl_hole_xs) translate([x, ctl_hole_y, sled_z0 + sled_floor_t - 0.01]) cylinder(d = 8, h = sled_standoff + 0.01);
            translate([tongue_post[0], tongue_post[1], sled_z0 + 1]) cylinder(d = tongue_post_d, h = tongue_post_z - sled_z0 - 1);
            // dock pocket walls + header plate
            translate([dock_c[0], dock_c[1], (sled_z0 + hdr_z0)/2])
                cube([dock_pocket[0] + 2.4, dock_pocket[1] + 2.4, hdr_z0 - sled_z0], center = true);
            // well that grips the header's plastic strip
            translate([dock_c[0], dock_c[1], hdr_z0 - 0.01]) linear_extrude(hdr_well_h + 0.01) difference() {
                square([hdr_len + hdr_well_clr + 1.6, hdr_body + hdr_well_clr + 1.6], center = true);
                square([hdr_len + hdr_well_clr, hdr_body + hdr_well_clr], center = true);
            }
        }
        // all from below into inserts in the cover: M4 through the PCB holes, M3 up the tongue column
        for (x = ctl_hole_xs) translate([x, ctl_hole_y, sled_z0 - 1]) {
            cylinder(d = m4_clear, h = 30);
            cylinder(d = m4_head_d, h = 1 + m4_recess);
        }
        translate([tongue_post[0], tongue_post[1], sled_z0 - 1]) {
            cylinder(d = m3_clear, h = 30);
            cylinder(d = m3_head_d, h = 1 + 3.2);
        }
        // coin motors (from above), magnets (from below)
        for (i = [0 : len(motors) - 1]) translate([motors[i][0], motors[i][1], sled_z0 + motor_pocket_z]) {
            cylinder(d = motor_d + 0.6, h = motor_t + 1);
            // trench for the tab and the wire bend, open to the floor top so the wires come up
            rotate(motor_wire_a[i]) translate([0, -(motor_tab[1] + 1)/2, 0])
                cube([motor_d/2 + motor_tab[0] + motor_bend, motor_tab[1] + 1, motor_t + 1]);
        }
        for (m = sled_mags) translate([m[0], m[1], sled_z0 - 1]) press_pocket(mag_d, 1 + mag_t + mag_recess);
        for (m = sled_mags) translate([m[0], m[1], sled_z0 + 1]) cylinder(d = mag_push_d, h = sled_floor_t);
        // dock: pocket for the base sleeve, slot for the header pins
        translate([dock_c[0], dock_c[1], sled_z0 - 1]) linear_extrude(dock_pocket_top - sled_z0 + 1) square(dock_pocket, center = true);
        hull() {   // lead-in chamfer
            translate([dock_c[0], dock_c[1], sled_z0 - 0.01]) linear_extrude(0.01) offset(delta = 0.8) square(dock_pocket, center = true);
            translate([dock_c[0], dock_c[1], sled_z0 + 0.8]) linear_extrude(0.01) square(dock_pocket, center = true);
        }
        translate([dock_c[0], dock_c[1], dock_pocket_top - 0.01]) linear_extrude(dock_plate_t + 0.02) square([hdr_len + 0.4, 1.2], center = true);
    }
}

module sled_tray()
    with_provenance() {
        sled_tray_body();
        translate([45, 20, sled_z0]) rotate([0, 180, 0]) provenance(w = 38, h = 15, mode = "inlay", fields = "sha", sha_len = 6);
    }

module sled_cover_body() {
    difference() {
        union() {
            // top edge: 0.8 mm chamfer in 0.2 mm steps (the outline is concave, so no hull)
            for (i = [0 : 4]) translate([0, 0, cover_z0]) linear_extrude(cover_t - 0.8 + 0.2*i) offset(delta = -0.2*i) sled2d();
            // lip into the tray
            translate([0, 0, cover_z0 - 2]) linear_extrude(2.01)
                difference() { offset(delta = -sled_wall - 0.2) sled2d(); offset(delta = -sled_wall - 1.4) sled2d(); }
            // posts: onto the PCB at both holes, onto the tongue column (inside the tray walls)
            intersection() {
                union() {
                    for (x = ctl_hole_xs) translate([x, ctl_hole_y, ctl_z0 + ctl_pcb_t]) cylinder(d = 8.5, h = cover_z0 - ctl_z0 - ctl_pcb_t + 0.01);
                    translate([tongue_post[0], tongue_post[1], tongue_post_z + 0.1]) cylinder(d = tongue_post_d, h = cover_z0 - tongue_post_z - 0.1 + 0.01);
                }
                translate([0, 0, sled_z0]) linear_extrude(H_b) offset(delta = -sled_wall - 0.1) sled2d();
            }
        }
        // the stick-end post sits at the stick opening's edge: full round around the insert up to
        // 0.8 over its bore, trimmed to the opening above that
        difference() {
            translate([ctl_stick_c[0], ctl_stick_c[1], cover_z0 - 3]) cylinder(d = stick_hole_d, h = 10);
            for (x = ctl_hole_xs) translate([x, ctl_hole_y, 0]) cylinder(d = 8.5, h = ctl_z0 + ctl_pcb_t + m4_insert_depth + 0.8);
        }
        for (p = btn_hole_pos) translate([p[0], p[1], cover_z0 - 3]) cylinder(d = btn_hole_d, h = 10);
        // window over the controller's power LED
        translate([ctl_pwr_led[0], ctl_pwr_led[1], cover_z0 - 3]) cylinder(d = led_window_d, h = 10);
        for (x = ctl_hole_xs) translate([x, ctl_hole_y, ctl_z0 + ctl_pcb_t - 0.01]) cylinder(d = m4_insert_d, h = m4_insert_depth);
        translate([tongue_post[0], tongue_post[1], tongue_post_z + 0.09]) cylinder(d = insert_d, h = insert_depth);
    }
}

/* ================= Assembly / checks ================= */
module base_parts() { base_top_body(); base_bottom_body(); }
module lid_parts()  { lid_inner_body(); lid_outer_body(); }

module components_base(crushed = false) {
    esp32_placed(); shield_placed(); power_switch_placed(); buzzer_placed(crushed); pixel_placed(); at_ctl() dock_socket();
}

// coin motors upside down in their floor pockets: tab at the bottom, wires bending up at its end
module motors_placed() at_ctl() for (i = [0 : len(motors) - 1])
    translate([motors[i][0], motors[i][1], sled_z0 + motor_pocket_z]) rotate(motor_wire_a[i]) {
        color("Silver") cylinder(d = motor_d, h = motor_t);
        color("Tan") translate([0, -motor_tab[1]/2, 0]) cube([motor_d/2 + motor_tab[0], motor_tab[1], 0.6]);
        color("Red") translate([motor_d/2 + motor_tab[0] + 0.6, 0, 0.3]) cylinder(d = 0.8, h = motor_t + 1);
    }

// everything the sled carries, placed docked (add sled_lift to lift it with the sled)
module sled_components() { controller_placed(); at_ctl() dock_header(); motors_placed(); }

if (part == "assembly") {
    color("SlateGray") base_top_body();
    color("White") deck_bolt_top3d();
    color("Gold") btn_legend3d();
    color("DimGray") base_bottom_body();
    translate([0, 0, sled_lift]) {
        color("DarkSlateBlue") at_ctl() sled_tray_body();
        color("MidnightBlue") at_ctl() sled_cover_body();
        color("White") at_ctl() deck_art_cover3d();
        sled_components();
    }
    components_base();
    lid_rot(open_angle) {
        color("SlateGray") lid_inner_body();
        color("White") lid_word3d();
        color("DimGray") lid_outer_body();
        for (i = [0 : 3]) color(["Orange", "White", "Magenta", "Yellow"][i]) lid_art3d(i);
        display_placed();
    }
} else if (part == "collide") {
    // must render empty: lid against base at open_angle
    intersection() { base_parts(); lid_rot(open_angle) lid_parts(); }
} else if (part == "fit") {
    // each must render empty: parts against each other and against the components
    // (fit_i selects one, -1 = all)
    if (fit_i < 0 || fit_i == 0) intersection() { base_top_body(); base_bottom_body(); }
    if (fit_i < 0 || fit_i == 1) intersection() { lid_inner_body(); lid_outer_body(); }
    if (fit_i < 0 || fit_i == 2) intersection() { at_ctl() { sled_tray_body(); sled_cover_body(); } base_parts(); }
    if (fit_i < 0 || fit_i == 3) intersection() { at_ctl() sled_tray_body(); at_ctl() sled_cover_body(); }
    if (fit_i < 0 || fit_i == 4) intersection() { base_parts(); components_base(crushed = true); }
    if (fit_i < 0 || fit_i == 5) intersection() { at_ctl() { sled_tray_body(); sled_cover_body(); } sled_components(); }
    if (fit_i < 0 || fit_i == 6) intersection() { lid_parts(); display_placed(); }
    if (fit_i < 0 || fit_i == 7) intersection() { lid_parts(); sled_components(); }
    if (fit_i < 0 || fit_i == 8) intersection() { base_parts(); sled_components(); }
    if (fit_i < 0 || fit_i == 9) intersection() { sled_components(); components_base(); }
    // the deck bolt runs clear of the sled cover's openings
    if (fit_i < 0 || fit_i == 10) linear_extrude(1) deck_art_clash2d();
    // the button legend stays clear of the deck's openings and edges
    if (fit_i < 0 || fit_i == 11) linear_extrude(1) btn_legend_clash2d();
    // SPARK on the lid's inner face stays clear of its openings and edge
    if (fit_i < 0 || fit_i == 12) linear_extrude(1) lid_word_clash2d();
    // inlay layers of one part never overlap: each prints in its own filament
    if (fit_i < 0 || fit_i == 13) {
        for (i = [0 : 3], j = [0 : 3]) if (i < j) intersection() { lid_art3d(i); lid_art3d(j); }
        intersection() { deck_bolt_top3d(); btn_legend3d(); }
        intersection() { base_tag3d(); charge_legend3d(); }
    }
} else if (part == "seat") {
    // each must render empty: support a dock half needs, minus the part that provides it
    if (seat_i == 0) difference() { dock_seat(0); at_ctl() sled_tray_body(); }
    if (seat_i == 1) difference() { dock_seat(1); base_bottom_body(); }
} else if (part == "base_top") {
    translate([0, 0, H_b]) rotate([180, 0, 0]) base_top();
} else if (part == "base_bottom") {
    base_bottom();
} else if (part == "lid_inner") {
    translate([0, 0, -H_b]) lid_inner();
} else if (part == "lid_outer") {
    translate([0, 0, lid_z1]) rotate([180, 0, 0]) lid_outer();
} else if (part == "sled_tray") {
    translate([0, 0, -sled_z0]) sled_tray();
} else if (part == "sled_cover") {
    translate([0, 0, H_b]) rotate([180, 0, 0]) sled_cover();
}
