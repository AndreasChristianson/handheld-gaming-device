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

// button labels on the sled cover, clockwise from 12 o'clock (+Y). The holes leave no room
// beside a button toward the cover's edge, so each label sits in the gap 45 deg clockwise of
// its button. Same face and size as the charge legend: 3-line strokes.
btn_labels = [["A", 90], ["B", 0], ["C", -90], ["D", 180]];   // label, button direction
btn_label_r = 17;
btn_label_size = charge_legend_size;
module btn_labels2d() let (m = prov_metrics(prov_font))
    for (l = btn_labels) translate(ctl_btn_c + btn_label_r * [cos(l[1] - 45), sin(l[1] - 45)])
        translate([0, -(m[3] - m[4]) / 2 * btn_label_size])
            text(l[0], size = btn_label_size, font = prov_font, halign = "center", valign = "baseline");

// sled-cover share, in the controller frame: inside its chamfer, clear of its openings
module deck_art_cover2d() {
    intersection() {
        translate(-ctl_o) deck_art2d();
        difference() {
            offset(delta = -art_cover_margin) sled2d();
            offset(r = art_part_margin) cover_holes2d();
        }
    }
    btn_labels2d();
}

// must stay empty: the labels inside the cover's chamfer, clear of its openings and the bolt
module btn_labels_clash2d() intersection() {
    btn_labels2d();
    union() {
        offset(r = art_part_margin) cover_holes2d();
        offset(r = art_part_margin) translate(-ctl_o) deck_bolt();
        difference() { offset(delta = 5) sled2d(); offset(delta = -art_cover_margin) sled2d(); }
    }
}

// must stay empty: the bolt runs clear of the cover's openings by art_part_margin
module deck_art_clash2d() intersection() { translate(-ctl_o) deck_bolt(); offset(r = art_part_margin) cover_holes2d(); }
