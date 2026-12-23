// lid_art.scad: the lid-top artwork, a synthwave sunset. 2D, in the lid-top frame as seen
// from above with the case shut: X right, Y toward the hinge. Included by handheld.scad;
// needs W, outline2d() and lid_bosses from there.
//
// - the sun: a disc with the lightning bolt cut out, slit across the bottom, setting
//   behind the horizon
// - SPARK lies on the ground in perspective, under the grid that fans out from its A
//
// Every stroke and every gap is at least art_stroke (3 extrusion lines): narrower ones
// print lumpy as an inlay (see scad/lib/provenance.scad).

art_stroke = 1.4;
art_font   = "Arial Rounded MT Bold";

art_hy     = 46;            // horizon
art_floor  = 15;            // the grid's front edge (clear of the front screw heads)
art_x0     = 0;             // grid and horizon span: the full lid width, clipped by the keep-out
art_x1     = W;
art_sun    = [W / 2, 22];   // sun centre X (over the A), radius; the centre sits on the horizon + art_sun_up
art_sun_up = 5;
art_word   = "SPARK";
art_word_size = 15;
art_ground = [26, 34.5, 39.5, 43];   // ground lines behind the front edge, closer toward the horizon
// the word fills the grid's front row (front edge to the first ground line past it), with
// art_word_pad clear above and below; it spans art_word_cells cells either side of the A
art_word_pad = 1.6;
art_word_cells = 3;
art_word_y = [art_floor + art_stroke + art_word_pad, 34.5 - art_stroke / 2 - art_word_pad];
art_word_ym = (art_word_y[0] + art_word_y[1]) / 2;

// keep-out: inside the edge chamfer, 5.5 mm around the screw heads
art_margin = ch;   // the art runs out to the edge chamfer
art_hole_clear = 11;

// the A of SPARK: the vanishing point the grid fans from, and the word's centre line
art_vx = W / 2;

// the grid's rays leave the horizon art_ray_top apart and reach art_ray_bot apart
// art_ray_depth below it; the perspective scale at height y follows the same law
art_ray_top = 7;
art_ray_bot = 20;
art_ray_depth = 30;
function art_spread(y) = art_ray_top + (art_ray_bot - art_ray_top) * (art_hy - y) / art_ray_depth;
// the cut the word sits in: its sides lie on the rays art_word_cells out from the A,
// which stay as its border
art_cut_half = art_word_cells * art_spread(art_word_ym) - art_stroke / 2;
art_word_w = 2 * (art_cut_half - 2.5);

bolt_pts = [[6, 30], [-6, 2], [2, 2], [-6, -30], [10, 6], [1, 6], [8, 30]];   // 60 tall

// the bolt strikes from the top of the sun down through the horizon into the grid,
// stopping above the word's row; dark throughout, with a light outline below the sun
art_bolt_y = [art_hy + art_sun_up + art_sun[1] - 3, 36];   // top, bottom
module art_bolt() let (h = art_bolt_y[0] - art_bolt_y[1])
    translate([art_sun[0], (art_bolt_y[0] + art_bolt_y[1]) / 2]) scale([0.65, h / 60]) polygon(bolt_pts);
module art_bolt_outline() difference() { offset(r = art_stroke, $fn = 16) art_bolt(); art_bolt(); }

module art_sun() {
    r = art_sun[1];
    translate([art_sun[0], art_hy + art_sun_up]) difference() {
        circle(r = r, $fn = 120);
        // slits toward the horizon; bars between them stay >= art_stroke
        for (i = [0 : 1]) translate([-r - 1, -art_sun_up + art_stroke * 1.2 + i * 3.2])
            square([2 * r + 2, art_stroke + 0.3 - i * 0.3]);
        // below the horizon: set
        translate([-r - 1, -r - art_sun_up - 1]) square([2 * r + 2, r + 1]);
    }
}

// the word, in ground coordinates: centred on the A, filling the band
module art_word_flat()
    translate([art_vx, (art_word_y[0] + art_word_y[1]) / 2])
        resize([art_word_w, art_word_y[1] - art_word_y[0]])
            text(art_word, size = art_word_size, font = art_font, halign = "center", valign = "center");

// perspective: each thin slice is stretched about the vanishing line by how far the grid
// has spread at that height, relative to the word's middle
function art_persp_x(x, y) = art_vx + (x - art_vx) * art_spread(y) / art_spread(art_word_ym);
module art_perspective(y0, y1, step = 0.25) {
    for (y = [y0 : step : y1]) let (m = art_spread(y + step / 2) / art_spread(art_word_ym))
        translate([art_vx, 0]) scale([m, 1]) translate([-art_vx, 0])
            intersection() { children(); translate([-500, y]) square([1000, step + 0.01]); }
}
module art_word() art_perspective(art_word_y[0] - 1, art_word_y[1] + 1) art_word_flat();
module art_word_cut() let (y0 = art_floor + art_stroke, y1 = 34.5 - art_stroke / 2)
    polygon([[art_persp_x(art_vx - art_cut_half, y0), y0], [art_persp_x(art_vx + art_cut_half, y0), y0],
             [art_persp_x(art_vx + art_cut_half, y1), y1], [art_persp_x(art_vx - art_cut_half, y1), y1]]);

module art_grid() {
    // horizon
    translate([art_x0, art_hy - art_stroke / 2]) square([art_x1 - art_x0, art_stroke + 0.4]);
    intersection() {
        translate([art_x0, art_floor]) square([art_x1 - art_x0, art_hy - art_floor]);
        union() {
            for (y = art_ground) translate([0, y - art_stroke / 2]) square([W, art_stroke]);
            // rays from the A
            for (k = [-13 : 13]) hull() {
                translate([art_vx + k * art_ray_top, art_hy]) circle(d = art_stroke, $fn = 16);
                translate([art_vx + k * art_ray_bot, art_hy - art_ray_depth]) circle(d = art_stroke, $fn = 16);
            }
        }
    }
}

module art_keepout() difference() {
    offset(delta = -art_margin) outline2d();
    for (p = lid_bosses) translate(p) circle(d = art_hole_clear);
}

// one element per layer, so each can take its own filament; they only touch at edges.
// 0 sun: the light above the horizon bar (with the bolt's outline there)
// 1 spark: the word
// 2 landscape: the rest of the light (horizon, grid, the bolt's outline below the horizon)
// 3 bolt: the bolt itself, cut out of the others
module art_sky2d() translate([-1, art_hy + art_stroke / 2 + 0.4]) square([W + 2, D]);
module lid_art_layer2d(i) {
    if (i == 0) intersection() { art_light2d(); art_sky2d(); }
    if (i == 1) intersection() { art_keepout(); art_word(); }
    if (i == 2) difference() { art_light2d(); art_sky2d(); art_word(); }
    if (i == 3) intersection() { art_keepout(); art_bolt(); }
}

// everything light: the sun, the word, the grid and the bolt's outline, the bolt cut out
module art_light2d() intersection() {
    art_keepout();
    difference() {
        union() {
            art_sun();
            art_word();
            // the word's row of the grid is cleared; its front edge stays whole
            difference() { art_grid(); art_word_cut(); }
            translate([art_x0, art_floor]) square([art_x1 - art_x0, art_stroke]);
            art_bolt_outline();
        }
        art_bolt();
    }
}
