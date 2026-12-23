// deck_art.scad: the deck artwork, inlaid flush in the base top and the sled cover. 2D, in
// the world frame seen from above: X right, Y toward the hinge. Included by handheld.scad
// after lid_art.scad (bolt_pts, art_font, art_stroke).
//
// - the lightning bolt strikes down the middle: from the back of the deck, across the
//   sled cover's tongue, between the stick and the buttons, its tip at the power LED window;
//   one shape split over the two parts, so it lines up when the sled is docked
// - the button legend in the back right: rings the size and layout of the button caps,
//   lettered A-D clockwise from the top
// - SPARK itself is on the lid's inner face (handheld.scad, lid_word2d)

deck_bolt_scale_x = 0.8;
deck_bolt_y = [85, ctl_o[1] + ctl_pwr_led[1] + led_window_d / 2 + 1.5];   // top, tip
// the bolt's tip (bolt_pts x = -6) points at the LED window
deck_bolt_cx = ctl_o[0] + ctl_pwr_led[0] + 6 * deck_bolt_scale_x;

spark_word_w = 56;

art_part_margin = 1.2;   // clear of the cover's openings
art_cover_margin = 0.9;  // inside the cover's 0.8 mm top chamfer
art_bay_margin = 0.4;    // the deck's bay edge is square: the bolt runs nearly to it

module deck_bolt() let (h = deck_bolt_y[0] - deck_bolt_y[1])
    translate([deck_bolt_cx, (deck_bolt_y[0] + deck_bolt_y[1]) / 2]) scale([deck_bolt_scale_x, h / 60]) polygon(bolt_pts);

// SPARK, centred on the origin
module spark_word2d() resize([spark_word_w, 0], auto = true)
    text(art_word, size = 15, font = art_font, halign = "center", valign = "center");

// button legend, clockwise from 12 o'clock (+Y): a ring the size of each button cap, in the
// buttons' diamond, lettered inside. Letters as the charge legend, rings at the same stroke.
btn_legend = ["A", "B", "C", "D"];
btn_legend_c = [150, 62];
btn_legend_size = charge_legend_size;
module btn_legend2d() let (m = prov_metrics(prov_font))
    for (i = [0 : 3]) translate(btn_legend_c + ctl_btn_r * [sin(90 * i), cos(90 * i)]) {
        difference() { circle(d = ctl_btn_cap_d); circle(d = ctl_btn_cap_d - 2 * prov_min_stroke); }
        translate([0, -(m[3] - m[4]) / 2 * btn_legend_size])
            text(btn_legend[i], size = btn_legend_size, font = prov_font, halign = "center", valign = "baseline");
    }

// the cover's openings, controller frame
module cover_holes2d() {
    translate(ctl_stick_c) circle(d = stick_hole_d);
    for (p = btn_hole_pos) translate(p) circle(d = btn_hole_d);
    translate(ctl_pwr_led) circle(d = led_window_d);
}

// base-top share: the deck, inside its edge chamfer, clear of the bay opening
module deck_top_clip2d() {
    difference() {
        offset(delta = -art_margin) outline2d();
        at_ctl() offset(delta = bay_clr + art_bay_margin) sled2d();
    }
}

module deck_bolt_top2d() intersection() { deck_bolt(); deck_top_clip2d(); }
module btn_legend_top2d() intersection() { btn_legend2d(); deck_top_clip2d(); }

// sled-cover share, in the controller frame: inside its chamfer, clear of its openings
module deck_art_cover2d() intersection() {
    translate(-ctl_o) deck_bolt();
    difference() {
        offset(delta = -art_cover_margin) sled2d();
        offset(r = art_part_margin) cover_holes2d();
    }
}

// must stay empty: the button legend whole on the deck, clear of the bay, the ESP32 LED
// window, the lid magnets and the deck edge
module btn_legend_clash2d() intersection() {
    btn_legend2d();
    offset(r = art_part_margin) union() {
        at_ctl() offset(r = bay_clr) sled2d();
        translate(esp_xy(esp_pwr_led)) circle(d = led_window_d);
        for (p = lid_mags) translate(p) circle(d = lmag_d + press_clr);
        difference() { offset(delta = 5) outline2d(); offset(delta = -art_margin) outline2d(); }
    }
}

// must stay empty: the bolt runs clear of the cover's openings by art_part_margin
module deck_art_clash2d() intersection() { translate(-ctl_o) deck_bolt(); offset(r = art_part_margin) cover_holes2d(); }
