#!/usr/bin/env python3
"""Interference checks for handheld.scad: every check must come out empty.

  scad/case/check.py              # all fit checks + the lid at several angles
  scad/case/check.py fit 4        # one fit check
  scad/case/check.py collide 160  # lid against base at one angle

Prints the intersection volume (mm^3) and bounding box of anything that overlaps.
Also renders each print part and fails it if it has a zero-thickness skin: an up face and
a down face at the same height over the same spot (a cavity face that sat on a split
plane during the booleans).
Seat checks run the other way: each renders the support a dock connector half needs minus
the part that should provide it, so removing the header well or the socket ledges fails.
"""
import concurrent.futures as cf
import os
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "handheld.scad")
FIT_NAMES = [
    "base_top x base_bottom", "lid_inner x lid_outer", "sled x base", "sled_tray x sled_cover",
    "base x components", "sled x controller", "lid x display", "lid (shut) x controller",
    "base x controller", "sled components x base components", "deck bolt x sled cover openings",
    "button legend x deck openings", "lid SPARK x lid openings", "inlay layers x each other",
]
SEAT_NAMES = ["dock header held by the sled tray", "dock socket held by the base bottom"]
ANGLES = [0, 30, 60, 90, 120, 150, 160]
PARTS = ["base_top", "base_bottom", "lid_inner", "lid_outer", "sled_tray", "sled_cover"]


def stl_stats(path):
    """Volume and bounding box of a binary or ASCII STL."""
    with open(path, "rb") as f:
        data = f.read()
    tris = []
    if data[:5] == b"solid" and b"facet" in data[:400]:
        verts = [tuple(map(float, l.split()[1:4])) for l in data.decode().splitlines() if l.strip().startswith("vertex")]
        tris = [verts[i:i + 3] for i in range(0, len(verts), 3)]
    else:
        n = struct.unpack("<I", data[80:84])[0]
        for i in range(n):
            v = struct.unpack("<12f", data[84 + 50 * i: 84 + 50 * i + 48])
            tris.append([v[3:6], v[6:9], v[9:12]])
    vol = 0.0
    lo, hi = [1e9] * 3, [-1e9] * 3
    for a, b, c in tris:
        vol += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
        for p in (a, b, c):
            lo = [min(lo[i], p[i]) for i in range(3)]
            hi = [max(hi[i], p[i]) for i in range(3)]
    return abs(vol), lo, hi


def load_tris(path):
    with open(path, "rb") as f:
        data = f.read()
    if data[:5] == b"solid" and b"facet" in data[:400]:
        verts = [tuple(map(float, l.split()[1:4])) for l in data.decode().splitlines() if l.strip().startswith("vertex")]
        return [verts[i:i + 3] for i in range(0, len(verts), 3)]
    n = struct.unpack("<I", data[80:84])[0]
    return [[struct.unpack("<12f", data[84 + 50 * i + 12: 84 + 50 * i + 48])[j:j + 3] for j in (0, 3, 6)] for i in range(n)]


def skins(tris, step=0.5):
    """Grid points covered by both an up and a down horizontal face at the same z."""
    cover = {}
    for a, b, c in tris:
        if abs(a[2] - b[2]) > 1e-4 or abs(a[2] - c[2]) > 1e-4:
            continue
        nz = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
        if abs(nz) < 1e-9:
            continue
        z = round(a[2], 3)
        xs, ys = [p[0] for p in (a, b, c)], [p[1] for p in (a, b, c)]
        for i in range(int(min(xs) / step), int(max(xs) / step) + 1):
            for j in range(int(min(ys) / step), int(max(ys) / step) + 1):
                px, py = (i + 0.5) * step, (j + 0.5) * step
                d1 = (b[0] - a[0]) * (py - a[1]) - (b[1] - a[1]) * (px - a[0])
                d2 = (c[0] - b[0]) * (py - b[1]) - (c[1] - b[1]) * (px - b[0])
                d3 = (a[0] - c[0]) * (py - c[1]) - (a[1] - c[1]) * (px - c[0])
                if (d1 >= 0 and d2 >= 0 and d3 >= 0) or (d1 <= 0 and d2 <= 0 and d3 <= 0):
                    cover.setdefault((i, j, z), set()).add(nz > 0)
    return [k for k, v in cover.items() if len(v) == 2]


def run_part(p):
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, "x.stl")
        r = subprocess.run(["openscad", "--backend=Manifold", "-o", out, "-D", f'part="{p}"', SCAD], capture_output=True, text=True)
        if r.returncode != 0 or not os.path.exists(out):
            return f"ERROR part {p}\n{r.stdout}{r.stderr}"
        bad = skins(load_tris(out))
        if bad:
            zs = sorted({k[2] for k in bad})
            return f"FAIL  part {p}: zero-thickness skin over {len(bad) * 0.25:.0f} mm^2 at z {zs[:6]}"
        return f"ok    part {p} (no skins)"


def run(label, defs):
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, "x.stl")
        args = ["openscad", "--backend=Manifold", "-o", out] + sum((["-D", x] for x in defs), []) + [SCAD]
        r = subprocess.run(args, capture_output=True, text=True)
        log = r.stdout + r.stderr
        if "top level object is empty" in log or not os.path.exists(out):
            if r.returncode != 0 and "empty" not in log:
                return f"ERROR {label}\n{log}"
            return f"ok    {label}"
        vol, lo, hi = stl_stats(out)
        if vol < 0.01:
            return f"ok    {label} (touching only)"
        box = " .. ".join("[" + ", ".join(f"{v:.1f}" for v in p) + "]" for p in (lo, hi))
        return f"FAIL  {label}: {vol:.2f} mm^3 in {box}"


def main():
    jobs = []
    if len(sys.argv) >= 3 and sys.argv[1] == "fit":
        i = int(sys.argv[2])
        jobs.append((f"fit {i} {FIT_NAMES[i]}", ['part="fit"', f"fit_i={i}"]))
    elif len(sys.argv) >= 3 and sys.argv[1] == "collide":
        a = sys.argv[2]
        jobs.append((f"lid at {a} deg", ['part="collide"', f"open_angle={a}"]))
    else:
        jobs += [(f"fit {i} {n}", ['part="fit"', f"fit_i={i}"]) for i, n in enumerate(FIT_NAMES)]
        jobs += [(f"lid at {a} deg", ['part="collide"', f"open_angle={a}"]) for a in ANGLES]
        jobs += [(f"seat {i} {n}", ['part="seat"', f"seat_i={i}"]) for i, n in enumerate(SEAT_NAMES)]
    with cf.ThreadPoolExecutor(max_workers=os.cpu_count()) as ex:
        results = list(ex.map(lambda j: run(*j), jobs))
        if len(sys.argv) < 2:
            results += list(ex.map(run_part, PARTS))
    print("\n".join(results))
    sys.exit(1 if any(not r.startswith("ok") for r in results) else 0)


if __name__ == "__main__":
    main()
