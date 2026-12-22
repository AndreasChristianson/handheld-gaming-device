// deck_art.scad: the deck artwork, inlaid flush in the base top and the sled cover. 2D, in
// the world frame seen from above: X right, Y toward the hinge. Included by handheld.scad
// after lid_art.scad (bolt_pts, art_font, art_stroke).
//
// - the lightning bolt strikes down the middle: from the back of the deck, across the
//   sled cover's tongue, between the stick and the buttons, its tip at the power LED window;
//   one shape split over the two parts, so it lines up when the sled is docked
// - SPARK in the back right quadrant

deck_bolt_scale_x = 0.8;
deck_bolt_y = [85, ctl_o[1] + ctl_pwr_led[1] + led_window_d / 2 + 1.5];   // top, tip
// the bolt's tip (bolt_pts x = -6) points at the LED window
deck_bolt_cx = ctl_o[0] + ctl_pwr_led[0] + 6 * deck_bolt_scale_x;

deck_word_c = [134, 73];
deck_word_w = 56;

art_part_margin = 1.2;   // clear of the cover's openings
art_cover_margin = 0.9;  // inside the cover's 0.8 mm top chamfer
art_bay_margin = 0.4;    // the deck's bay edge is square: the bolt runs nearly to it

module deck_bolt() let (h = deck_bolt_y[0] - deck_bolt_y[1])
    translate([deck_bolt_cx, (deck_bolt_y[0] + deck_bolt_y[1]) / 2]) scale([deck_bolt_scale_x, h / 60]) polygon(bolt_pts);

module deck_word()
    translate(deck_word_c) resize([deck_word_w, 0], auto = true)
        text(art_word, size = 15, font = art_font, halign = "center", valign = "center");

module deck_art2d() { deck_bolt(); deck_word(); }

// the cover's openings, controller frame
module cover_holes2d() {
    translate(ctl_stick_c) circle(d = stick_hole_d);
    for (p = ctl_btn_pos) translate(p) circle(d = btn_hole_d);
    translate(ctl_pwr_led) circle(d = led_window_d);
}

// base-top share: the deck, inside its edge chamfer, clear of the bay opening
module deck_art_top2d() intersection() {
    deck_art2d();
    difference() {
        offset(delta = -art_margin) outline2d();
        at_ctl() offset(delta = bay_clr + art_bay_margin) sled2d();
    }
}

// sled-cover share, in the controller frame: inside its chamfer, clear of its openings
module deck_art_cover2d() intersection() {
    translate(-ctl_o) deck_art2d();
    difference() {
        offset(delta = -art_cover_margin) sled2d();
        offset(r = art_part_margin) cover_holes2d();
    }
}

// must stay empty: the bolt runs clear of the cover's openings by art_part_margin
module deck_art_clash2d() intersection() { translate(-ctl_o) deck_bolt(); offset(r = art_part_margin) cover_holes2d(); }
