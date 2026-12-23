// provenance.scad
// Provenance tag for functional parts: the .scad file and the git commit it
// was rendered from (the tag drops the ".scad": every tagged file is one), so a printed part can be traced back to its pattern
// years later. When there's room, the tag also gets the repo-relative path
// and then the repo.
//
// The values are filled in at render time by scad/render.sh, which passes
// them with -D. A plain `openscad -o` render gets the placeholders below,
// which makes an untagged print obvious.
//
// Use:
//   include <../lib/provenance.scad>
//   with_provenance() {
//       part();                                   // the body
//       translate(...) provenance(w = 90, h = 16);  // the placed tag
//   }
// provenance() fills a w x h area centred on the origin. The text lies in
// XY and reads from +Z; the face it sits on is Z=0. The tag is its own
// part so it can print in a second filament: render.sh writes the body and
// the tag as two STLs (load both in Orca as one multi-part object). Give
// both parts the same filament to skip the swaps.
//
// Modes:
//   emboss - raised prov_depth above the face, on a face that prints facing
//            up (the default)
//   inlay  - flush, prov_depth into the face, for a face that prints DOWN on
//            the bed. Crispest text (it's the first layers); each text layer
//            costs a filament change.
//
// Legibility comes from the stroke width: the thinnest stroke has to be at
// least three extrusion lines wide (prov_min_stroke); two lines printed lumpy
// and one prints as a wiggly bead. The thinnest stroke is usually a
// horizontal bar (the bars of E, F, Z, 2, 7, and _), not a vertical stem;
// measuring stems alone overstated it by ~25% and printed bars as 1-2 lines. The tag is file + SHA, and stops the render if
// that can't reach prov_min_stroke in the given area. The path, and then the
// repo, are added only if the text still reaches prov_extra_stroke with
// them, so they never shrink the essentials to the bare minimum.
//
// prov_fields = "sha" tags with the SHA alone, for a part with only one
// pattern in the repo (or one obvious one): fewer, bigger characters. Set it
// for the whole file, or per tag with provenance(..., fields = "sha").
//
// sha_len (prov_sha_len, or per tag) cuts the SHA to that many characters,
// the dirty "+" included (so 5 gives ABCDE, or ABCD+), for a tag too
// narrow for the full short SHA: 7 characters need ~41 mm at the minimum
// stroke. Git takes 4 or more as an abbreviation. 0 keeps it whole.

prov_repo  = "github.com/AndreasChristianson/handheld-gaming-device";
scad_path  = "untagged.scad";   // set by render.sh
git_sha    = "nosha";           // set by render.sh; a trailing + means dirty

prov_part  = "all";     // "all" (preview) | "body" | a layer name ("tag"), set by render.sh
prov_mode  = "emboss";  // "emboss" | "inlay"
prov_depth = 0.6;       // 3 layers at 0.2; use 0.8 for light text on a dark part
prov_font  = "JetBrains Mono:style=ExtraBold";
prov_fields = "auto";   // "auto" (file + SHA, more if it fits) | "sha"
prov_line   = 0.45;     // extrusion line width (0.4 nozzle)
prov_min_stroke  = 3 * prov_line;   // 1.35: 3 lines
prov_extra_stroke = 4 * prov_line;  // 1.8: the path and repo only go on at this or more
prov_max_stroke  = 4 * prov_line;   // caps the size in a big area
prov_upper       = "auto";  // true | false | "auto": caps when the stroke is
prov_upper_below = 1.2;     //   thinner than this; the SHA is always caps
prov_lead  = 0.25;      // gap between lines, per unit of text size
prov_sha_len = 0;       // 0: the SHA as given; n: cut to n characters

// Monospace fonts only (the fit assumes a fixed advance). Per unit of
// OpenSCAD text size: [font, thinnest stroke, advance, above baseline,
// below baseline].
// Add a font with scad/lib/font_metrics.sh.
prov_fonts = [
    ["JetBrains Mono:style=ExtraBold", 0.194, 0.833, 1.153, 0.250],
    ["JetBrains Mono:style=Bold", 0.157, 0.833, 1.153, 0.250],
    ["Overpass Mono:style=Bold", 0.130, 0.856, 0.999, 0.298],
    ["Atkinson Hyperlegible Mono:style=ExtraBold", 0.190, 0.878, 1.064, 0.285],
    ["Atkinson Hyperlegible Mono:style=Bold", 0.165, 0.878, 1.043, 0.279],
    ["Liberation Mono:style=Bold", 0.065, 0.833, 1.007, 0.294],
];

function prov_metrics(font) =
    let (rows = [for (r = prov_fonts) if (r[0] == font) r])
    assert(len(rows) > 0, str("provenance: no metrics for font \"", font,
                              "\"; measure it with scad/lib/font_metrics.sh"))
    rows[0];

function prov_upcase(s) = chr([for (c = s) let (o = ord(c)) o >= 97 && o <= 122 ? o - 32 : o]);

// p without a trailing ".scad"
function prov_noext(p) =
    let (n = len(p))
    n > 5 && chr([for (i = [n - 5 : n - 1]) ord(p[i])]) == ".scad"
        ? chr([for (i = [0 : n - 6]) ord(p[i])]) : p;

// git_sha cut to n characters (n > 0), keeping a trailing "+"
function prov_sha(n) =
    let (s = git_sha, l = len(s), dirty = s[l - 1] == "+",
         keep = dirty ? n - 1 : n)
    n <= 0 || l <= n ? s
        : str(chr([for (i = [0 : keep - 1]) ord(s[i])]), dirty ? "+" : "");

function prov_basename(p) =
    let (slashes = search("/", p, 0)[0])
    len(slashes) == 0 ? p : chr([for (i = [max(slashes) + 1 : len(p) - 1]) ord(p[i])]);

// Text size that fits lines in w x h, capped at prov_max_stroke.
function prov_fit(lines, w, h, m) =
    let (n = len(lines),
         longest = max([for (l = lines) len(l)]),
         line_h = m[3] + m[4])
    min(w / (longest * m[2]),
        h / (line_h + (n - 1) * (line_h + prov_lead)),
        prov_max_stroke / m[1]);

// The richest layout whose stroke is enough for its fields: [lines, size],
// or undef. Each field set is tried stacked and on one line.
function prov_layout(w, h, m, fields = prov_fields, sha_len = prov_sha_len) =
    let (sha  = prov_upcase(prov_sha(sha_len)),
         path = prov_noext(scad_path),
         sets = fields == "sha" ? [[sha]]
              : [[prov_repo, path, sha], [path, sha], [prov_basename(path), sha]],
         fits = [for (f = sets)
                     let (one = [len(f) == 1 ? f[0]
                               : len(f) == 2 ? str(f[0], " ", f[1]) : str(f[0], " ", f[1], " ", f[2])],
                          s_stack = prov_fit(f, w, h, m),
                          s_one   = prov_fit(one, w, h, m))
                     s_stack >= s_one ? [f, s_stack] : [one, s_one]],
         need = fields == "sha" ? [prov_min_stroke]
              : [prov_extra_stroke, prov_extra_stroke, prov_min_stroke],
         ok = [for (i = [0 : len(fits) - 1]) if (fits[i][1] * m[1] >= need[i]) fits[i]])
    len(ok) > 0 ? ok[0] : undef;

module provenance(w, h, mode = prov_mode, depth = prov_depth, font = prov_font,
                  halign = "center", fields = prov_fields, sha_len = prov_sha_len) {
    m = prov_metrics(font);
    layout = let (l = prov_layout(w, h, m, fields, sha_len))
        assert(!is_undef(l),
               str("provenance: ", w, " x ", h, " mm is too small for \"",
                   fields == "sha" ? "" : str(prov_basename(prov_noext(scad_path)), " "),
                   prov_upcase(prov_sha(sha_len)), "\" at a ",
                   prov_min_stroke, " mm stroke in ", font))
        l;
    lines = layout[0];
    size  = layout[1];
    stroke = size * m[1];
    upper = prov_upper == "auto" ? stroke < prov_upper_below : prov_upper;
    pitch = (m[3] + m[4] + prov_lead) * size;
    echo(str("provenance: ", lines, " size ", size, " stroke ", stroke, upper ? " caps" : ""));
    // emboss sinks 0.01 into the face so it touches the body
    translate([0, 0, mode == "inlay" ? -depth : -0.01])
        linear_extrude(depth + (mode == "inlay" ? 0 : 0.01))
            for (i = [0 : len(lines) - 1])
                // centre each line on its cap/descender box, not the baseline
                translate([0, (len(lines) - 1) / 2 * pitch - i * pitch - (m[3] - m[4]) / 2 * size])
                    text(upper ? prov_upcase(lines[i]) : lines[i], size = size, font = font,
                         halign = halign, valign = "baseline");
}

// children(0): the part; children(1..): its placed provenance() tag and any
// other inlays, named by layers (one name per child, in order). The body is
// cut by all of them (a flush pocket for an inlay), so none overlap. Each
// layer renders on its own (prov_part = its name) so it can take its own
// filament; render.sh writes it as out.<name>.stl. The layers must not
// overlap each other either.
module with_provenance(layers = ["tag"]) {
    assert(len(layers) == $children - 1, "with_provenance: one layer name per inlay child");
    if (prov_part == "body") echo(str("prov_layers=", prov_join(layers)));
    if (prov_part == "all" || prov_part == "body")
        difference() { children(0); for (i = [1 : $children - 1]) children(i); }
    for (i = [0 : len(layers) - 1]) if (prov_part == "all" || prov_part == layers[i]) color("white") children(i + 1);
}
function prov_join(l, i = 0) = i >= len(l) ? "" : str(i > 0 ? "," : "", l[i], prov_join(l, i + 1));
