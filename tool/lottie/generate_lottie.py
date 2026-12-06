#!/usr/bin/env python3
"""Generates every Halden Lottie illustration in assets/lottie/.

Usage (from the repo root):  python3 tool/lottie/generate_lottie.py

Stdlib only. Each function below builds one composition out of native
shapes (ellipse, rect, polystar, short paths, strokes, trim paths and
repeaters). No masks, mattes, effects, gradients, expressions, images,
text or precomps. Every composition is 240x240 @ 30 fps.

Stable keypath names (recoloured at runtime by HaldenLottie):
  theme_primary    forest fills/strokes        -> off-white on dark
  stroke_main      forest strokes              -> off-white on dark
  theme_secondary  sage fills/strokes          -> off-white @ 45% on dark
  surface_bg       mist backdrop fills/strokes -> off-white @ 12% on dark
  accent_fill      mint fills                  (unchanged)
  accent_stroke    mint strokes                (unchanged)
  check_stroke     forest check on mint disc   (unchanged)
Fill/stroke opacities are always 100; fades are animated on group or layer
transforms so the runtime opacity delegates never fight the animation.
"""

import json
import math
import os

W = H = 240
FR = 30
CX = CY = 120

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
OUT_DIR = os.path.join(ROOT, 'assets', 'lottie')

# Brand palette (0..1 RGBA).
def _hex(h):
    h = h.lstrip('#')
    return [round(int(h[i:i + 2], 16) / 255, 3) for i in (0, 2, 4)] + [1]

FOREST = _hex('16423C')
FOREST_DEEP = _hex('0F312C')
SAGE = _hex('4F6F68')
MIST = _hex('E2E6E1')
MINT = _hex('5FBF8F')

# Name -> colour. The name doubles as the runtime keypath.
COLORS = {
    'theme_primary': FOREST,
    'stroke_main': FOREST,
    'theme_secondary': SAGE,
    'surface_bg': MIST,
    'accent_fill': MINT,
    'accent_stroke': MINT,
    'check_stroke': FOREST_DEEP,
}

# Easing. EASE_OUT is the house curve for entrances/one-shots, EASE_IO the
# calm breathing curve for loops, LINEAR for continuous spins and densely
# pre-eased samples.
EASE_OUT = ({'x': [0.23], 'y': [1]}, {'x': [0.32], 'y': [1]})
EASE_IO = ({'x': [0.45], 'y': [0]}, {'x': [0.55], 'y': [1]})
LINEAR = ({'x': [0.33], 'y': [0.33]}, {'x': [0.67], 'y': [0.67]})


# ---------------------------------------------------------------------------
# Low-level builders
# ---------------------------------------------------------------------------

def rnd(v):
    """Recursively clamps floats to 2 decimals (ints stay ints)."""
    if isinstance(v, float):
        r = round(v, 2)
        return int(r) if r == int(r) else r
    if isinstance(v, list):
        return [rnd(x) for x in v]
    if isinstance(v, dict):
        return {k: rnd(x) for k, x in v.items()}
    return v


def static(v):
    return {'a': 0, 'k': v}


def anim(keys, ease=EASE_OUT):
    """keys: list of (frame, value) or (frame, value, ease)."""
    out = []
    for n, key in enumerate(keys):
        t, val = key[0], key[1]
        e = key[2] if len(key) > 2 else ease
        if not isinstance(val, list):
            val = [val]
        k = {'t': t, 's': val}
        if n < len(keys) - 1:
            k['o'], k['i'] = e[0], e[1]
        out.append(k)
    return {'a': 1, 'k': out}


def prop(v):
    if isinstance(v, dict) and 'a' in v:
        return v
    return static(v)


def tr(p=(0, 0), a=(0, 0), s=(100, 100), r=0, o=100):
    return {
        'ty': 'tr', 'nm': 'Transform',
        'p': prop(list(p) if isinstance(p, tuple) else p),
        'a': prop(list(a) if isinstance(a, tuple) else a),
        's': prop(list(s) if isinstance(s, tuple) else s),
        'r': prop(r), 'o': prop(o),
        'sk': static(0), 'sa': static(0),
    }


def group(nm, items, **t):
    return {'ty': 'gr', 'nm': nm, 'it': items + [tr(**t)]}


def fill(name):
    return {'ty': 'fl', 'nm': name, 'c': static(COLORS[name]),
            'o': static(100), 'r': 1}


def stroke(name, w, cap=2, join=2):
    return {'ty': 'st', 'nm': name, 'c': static(COLORS[name]),
            'o': static(100), 'w': prop(w), 'lc': cap, 'lj': join, 'ml': 4}


def ellipse(size, p=(0, 0), nm='ellipse'):
    return {'ty': 'el', 'nm': nm, 'd': 1,
            'p': prop(list(p) if isinstance(p, tuple) else p),
            's': prop(list(size) if isinstance(size, tuple) else size)}


def rect(size, p=(0, 0), r=0, nm='rect'):
    return {'ty': 'rc', 'nm': nm, 'd': 1,
            'p': prop(list(p) if isinstance(p, tuple) else p),
            's': prop(list(size) if isinstance(size, tuple) else size),
            'r': prop(r)}


def trim(s=0, e=100, o=0):
    return {'ty': 'tm', 'nm': 'trim', 's': prop(s), 'e': prop(e),
            'o': prop(o), 'm': 1}


def repeater(count, rot=0, p=(0, 0), so=100, eo=100):
    return {'ty': 'rp', 'nm': 'repeater', 'c': static(count),
            'o': static(0), 'm': 1,
            'tr': {'ty': 'tr', 'p': static(list(p)), 'a': static([0, 0]),
                   's': static([100, 100]), 'r': static(rot),
                   'so': static(so), 'eo': static(eo)}}


def path_data(v, i=None, o=None, closed=False):
    n = len(v)
    return {'c': closed, 'v': v,
            'i': i or [[0, 0]] * n, 'o': o or [[0, 0]] * n}


def path(data, nm='path'):
    """data: a path_data dict, or an animated prop of them."""
    ks = data if 'a' in data else static(data)
    return {'ty': 'sh', 'nm': nm, 'ks': ks}


def ks(p=(CX, CY), a=(0, 0), s=(100, 100), r=0, o=100):
    return {'o': prop(o), 'r': prop(r),
            'p': prop(list(p) if isinstance(p, tuple) else p),
            'a': prop(list(a) if isinstance(a, tuple) else a),
            's': prop(list(s) if isinstance(s, tuple) else s)}


class Comp:
    def __init__(self, name, frames):
        self.name, self.op, self.layers = name, frames, []

    def _add(self, layer, parent):
        layer['ind'] = len(self.layers) + 1
        if parent is not None:
            layer['parent'] = parent
        self.layers.append(layer)
        return layer['ind']

    def null(self, nm, transform=None, parent=None):
        return self._add({'ddd': 0, 'ty': 3, 'nm': nm, 'sr': 1,
                          'ks': transform or ks(), 'ao': 0, 'ip': 0,
                          'op': self.op, 'st': 0, 'bm': 0}, parent)

    def shapes(self, nm, shapes, transform=None, parent=None):
        """Adds a shape layer. Layers added later draw BEHIND earlier ones."""
        return self._add({'ddd': 0, 'ty': 4, 'nm': nm, 'sr': 1,
                          'ks': transform or ks(p=(0, 0)), 'ao': 0,
                          'shapes': shapes, 'ip': 0, 'op': self.op,
                          'st': 0, 'bm': 0}, parent)

    def json(self):
        return rnd({'v': '5.7.4', 'fr': FR, 'ip': 0, 'op': self.op,
                    'w': W, 'h': H, 'nm': self.name, 'ddd': 0,
                    'assets': [], 'layers': self.layers})


# ---------------------------------------------------------------------------
# Geometry helpers
# ---------------------------------------------------------------------------

def param_path(f, df, t0, t1, steps, closed=False):
    """Cubic Hermite approximation of a parametric curve."""
    dt = (t1 - t0) / steps
    v, i, o = [], [], []
    for n in range(steps + 1):
        t = t0 + n * dt
        x, y = f(t)
        dx, dy = df(t)
        v.append([x, y])
        o.append([dx * dt / 3, dy * dt / 3])
        i.append([-dx * dt / 3, -dy * dt / 3])
    return path_data(v, i, o, closed)


def smooth_path(pts, tension=1.0):
    """Catmull-Rom style open path through pts (ends have no handles)."""
    n = len(pts)
    i, o = [[0, 0]], [[0, 0]]
    for k in range(1, n - 1):
        tx = (pts[k + 1][0] - pts[k - 1][0]) / 6 * tension
        ty = (pts[k + 1][1] - pts[k - 1][1]) / 6 * tension
        o.append([tx, ty])
        i.append([-tx, -ty])
    if n > 1:
        i.append([0, 0])
        o.append([0, 0])
        o[0] = [(pts[1][0] - pts[0][0]) / 3 * 0.5, (pts[1][1] - pts[0][1]) / 3 * 0.5]
        i[-1] = [(pts[-2][0] - pts[-1][0]) / 3 * 0.5, (pts[-2][1] - pts[-1][1]) / 3 * 0.5]
    return path_data([list(p) for p in pts], i, o)


def cubic_bezier_ease(x1, y1, x2, y2, x):
    """Solves a CSS cubic-bezier easing for progress x."""
    lo, hi = 0.0, 1.0
    for _ in range(40):
        t = (lo + hi) / 2
        bx = 3 * (1 - t) ** 2 * t * x1 + 3 * (1 - t) * t ** 2 * x2 + t ** 3
        if bx < x:
            lo = t
        else:
            hi = t
    t = (lo + hi) / 2
    return 3 * (1 - t) ** 2 * t * y1 + 3 * (1 - t) * t ** 2 * y2 + t ** 3


def ease_inverse(x1, y1, x2, y2, y):
    """Progress x at which the easing curve reaches value y."""
    lo, hi = 0.0, 1.0
    for _ in range(40):
        m = (lo + hi) / 2
        if cubic_bezier_ease(x1, y1, x2, y2, m) < y:
            lo = m
        else:
            hi = m
    return (lo + hi) / 2


def smoothstep(x):
    x = max(0.0, min(1.0, x))
    return x * x * (3 - 2 * x)


def ik2(a, b, l1, l2, bend_up=True):
    """Two-bone IK: joint between a and b with segment lengths l1, l2.
    bend_up chooses the solution with the smaller screen y."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    d = max(1e-6, min(math.hypot(dx, dy), l1 + l2 - 1e-3))
    ca = (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)
    ang = math.acos(max(-1.0, min(1.0, ca)))
    base = math.atan2(dy, dx)
    cands = [(a[0] + l1 * math.cos(base + s * ang),
              a[1] + l1 * math.sin(base + s * ang)) for s in (1, -1)]
    cands.sort(key=lambda p: p[1])
    return cands[0] if bend_up else cands[1]


def lerp(a, b, t):
    return a + (b - a) * t


def lerp_pt(a, b, t):
    return (lerp(a[0], b[0], t), lerp(a[1], b[1], t))


# ---------------------------------------------------------------------------
# The Halden flame (traced logo path, normalised to height 1.0).
# ---------------------------------------------------------------------------

FLAME_OUTER = [
    (0.4166, 0.9705),
    [(0.4886, 0.9599), (0.5541, 0.9307), (0.6151, 0.8820)],
    [(0.7724, 0.7566), (0.7975, 0.5392), (0.6759, 0.3572)],
    [(0.6384, 0.3011), (0.6024, 0.2616), (0.4947, 0.1579)],
    [(0.4358, 0.1011), (0.4030, 0.0675), (0.3803, 0.0404)],
    [(0.3743, 0.0334), (0.3691, 0.0276), (0.3686, 0.0276)],
    [(0.3680, 0.0276), (0.3639, 0.0364), (0.3593, 0.0474)],
    [(0.3071, 0.1734), (0.2909, 0.3145), (0.3125, 0.4533)],
    [(0.3142, 0.4641), (0.3154, 0.4732), (0.3153, 0.4734)],
    [(0.3150, 0.4736), (0.3083, 0.4705), (0.3003, 0.4664)],
    [(0.2530, 0.4428), (0.2228, 0.4039), (0.2064, 0.3462)],
    [(0.2034, 0.3354), (0.1974, 0.3066), (0.1974, 0.3029)],
    [(0.1974, 0.3001), (0.1297, 0.3661), (0.1126, 0.3855)],
    [(0.0263, 0.4838), (-0.0030, 0.5882), (0.0212, 0.7092)],
    [(0.0505, 0.8557), (0.1717, 0.9582), (0.3322, 0.9724)],
    [(0.3505, 0.9739), (0.4005, 0.9729), (0.4166, 0.9705)],
]

FLAME_CORE = [
    (0.4187, 0.9041),
    [(0.4589, 0.8971), (0.4914, 0.8809), (0.5159, 0.8557)],
    [(0.5279, 0.8433), (0.5329, 0.8362), (0.5395, 0.8220)],
    [(0.5603, 0.7776), (0.5555, 0.7254), (0.5266, 0.6771)],
    [(0.5079, 0.6461), (0.4868, 0.6217), (0.4189, 0.5522)],
    [(0.3746, 0.5067), (0.3689, 0.5014), (0.3683, 0.5042)],
    [(0.3666, 0.5099), (0.3671, 0.5454), (0.3691, 0.5588)],
    [(0.3711, 0.5725), (0.3759, 0.5934), (0.3796, 0.6038)],
    [(0.3807, 0.6070), (0.3813, 0.6099), (0.3811, 0.6103)],
    [(0.3796, 0.6116), (0.3633, 0.6025), (0.3570, 0.5968)],
    [(0.3487, 0.5893), (0.3374, 0.5728), (0.3309, 0.5586)],
    (0.3262, 0.5483),
    (0.3183, 0.5600),
    [(0.3080, 0.5750), (0.3011, 0.5838), (0.2770, 0.6125)],
    [(0.2172, 0.6836), (0.2009, 0.7172), (0.2008, 0.7697)],
    [(0.2008, 0.7907), (0.2022, 0.7989), (0.2092, 0.8168)],
    [(0.2343, 0.8820), (0.3257, 0.9200), (0.4187, 0.9041)],
]

# Flame origin: horizontal centre of the mark, bottom of the artwork.
FLAME_OX, FLAME_OY = 0.383, 0.974
FLAME_CENTER_Y = 0.5  # vertical centre (fraction of height above the base)


def _flame_path(segments, h):
    """Converts a moveTo/cubicTo/lineTo list into Lottie vertex data with
    the origin at the flame's base centre, scaled to height h."""
    def m(p):
        return [(p[0] - FLAME_OX) * h, (p[1] - FLAME_OY) * h]

    start = segments[0]
    verts, ins, outs = [m(start)], [[0, 0]], [[0, 0]]
    cur = start
    for seg in segments[1:]:
        if isinstance(seg, tuple):  # lineTo
            c1, c2, end = cur, seg, seg
        else:
            c1, c2, end = seg
        mc1, mc2, me = m(c1), m(c2), m(end)
        mcur = verts[-1]
        outs[-1] = [mc1[0] - mcur[0], mc1[1] - mcur[1]]
        closing = abs(end[0] - start[0]) < 1e-4 and abs(end[1] - start[1]) < 1e-4
        if closing:
            ins[0] = [mc2[0] - verts[0][0], mc2[1] - verts[0][1]]
            break
        verts.append(me)
        ins.append([mc2[0] - me[0], mc2[1] - me[1]])
        outs.append([0, 0])
        cur = end
    return path_data(verts, ins, outs, closed=True)


def flame_shapes(h, body='theme_primary', core='accent_fill', core_scale=None,
                 core_opacity=100, body_scale=None):
    """Flame group items (origin = base centre). Optional animated scales."""
    core_anchor = [(0.37 - FLAME_OX) * h, (0.905 - FLAME_OY) * h]
    core_grp = group('flame_core', [path(_flame_path(FLAME_CORE, h), 'core'),
                                    fill(core)],
                     p=core_anchor, a=core_anchor,
                     s=core_scale or [100, 100], o=core_opacity)
    body_grp = group('flame_body', [path(_flame_path(FLAME_OUTER, h), 'body'),
                                    fill(body)],
                     s=body_scale or [100, 100])
    return [core_grp, body_grp]


def backdrop(c, size=200, nm='backdrop', scale=None, opacity=100):
    c.shapes(nm, [group('disc', [ellipse([size, size]), fill('surface_bg')],
                        s=scale or [100, 100], o=opacity)],
             transform=ks(p=(CX, CY)))


# ---------------------------------------------------------------------------
# Brand moments
# ---------------------------------------------------------------------------

def splash_flame():
    op = 90
    c = Comp('splash_flame', op)
    h = 124
    base_y = CY + FLAME_CENTER_Y * h - 0.03 * h
    root = c.null('flame_root', ks(p=(CX, base_y)))
    breath = anim([(0, [100, 100], EASE_IO), (45, [101.2, 102.4], EASE_IO),
                   (90, [100, 100])])
    core = anim([(0, [100, 100], EASE_IO), (45, [108, 110], EASE_IO),
                 (90, [100, 100])])
    c.shapes('flame', flame_shapes(h, core_scale=core, body_scale=breath),
             parent=root)
    # Soft breathing glow: inner disc plus a fading outer halo.
    backdrop(c, 170, 'glow_inner',
             scale=anim([(0, [96, 96], EASE_IO), (45, [102, 102], EASE_IO),
                         (90, [96, 96])]))
    backdrop(c, 214, 'glow_outer',
             scale=anim([(0, [92, 92], EASE_IO), (45, [100, 100], EASE_IO),
                         (90, [92, 92])]),
             opacity=anim([(0, 0, EASE_IO), (45, 45, EASE_IO), (90, 0)]))
    return c


def celebration():
    op = 72
    c = Comp('celebration', op)
    h = 112
    base_y = CY + FLAME_CENTER_Y * h - 0.03 * h
    root = c.null('flame_root', ks(
        p=anim([(0, [CX, base_y + 22]), (26, [CX, base_y])]),
        s=anim([(0, [88, 88]), (26, [100, 100])]),
        o=anim([(0, 0), (16, 100)])))
    core = anim([(6, [0, 0]), (30, [100, 100])])
    c.shapes('flame', flame_shapes(h, core_scale=core), parent=root)

    burst = 16
    spark = group('spark', [
        rect(anim([(burst, [4, 14]), (burst + 30, [5, 5])]),
             p=anim([(burst, [0, -46]), (burst + 30, [0, -94])]), r=2.5),
        fill('accent_fill')])
    sparks = group('sparks', [spark, repeater(12, rot=30)],
                   o=anim([(burst - 1, 0), (burst, 100), (burst + 30, 100),
                           (op - 6, 45)]))
    c.shapes('burst', [sparks], transform=ks(p=(CX, CY + 4)))

    ring = group('ring', [ellipse([120, 120]), stroke('accent_stroke', 2)],
                 s=anim([(burst, [60, 60]), (burst + 34, [158, 158])]),
                 o=anim([(burst, 0), (burst + 6, 70), (burst + 34, 0)]))
    c.shapes('ring', [ring], transform=ks(p=(CX, CY + 4)))
    backdrop(c, 168, scale=anim([(0, [70, 70]), (30, [100, 100])]),
             opacity=anim([(0, 0), (20, 100)]))
    return c


def personalizing():
    op = 120
    c = Comp('personalizing', op)
    h = 58
    root = c.null('flame_root', ks(p=(CX, CY + FLAME_CENTER_Y * h - 0.03 * h)))
    breath = anim([(0, [100, 100], EASE_IO), (60, [103, 105], EASE_IO),
                   (120, [100, 100])])
    c.shapes('flame', flame_shapes(h, body_scale=breath), parent=root)

    outer = group('outer_arc', [
        ellipse([176, 176]), trim(0, 22, anim([(0, 0, LINEAR), (120, 360)])),
        stroke('stroke_main', 6)])
    inner = group('inner_arc', [
        ellipse([116, 116]),
        trim(0, anim([(0, 18, EASE_IO), (60, 36, EASE_IO), (120, 18)]),
             anim([(0, 200, LINEAR), (120, -160)])),
        stroke('accent_stroke', 6)])
    c.shapes('arcs', [outer, inner], transform=ks())
    ticks = group('ticks', [
        group('tick', [rect([3, 9], p=(0, -73), r=1.5), fill('theme_secondary')]),
        repeater(4, rot=90)], o=60)
    tracks = group('tracks', [
        group('outer_track', [ellipse([176, 176]), stroke('surface_bg', 6)]),
        group('inner_track', [ellipse([116, 116]), stroke('surface_bg', 6)])])
    c.shapes('compass', [ticks, tracks], transform=ks())
    return c


def tension():
    op = 90
    c = Comp('tension', op)

    def coil(length, amp, loops=6):
        a = length / (2 * math.pi * loops)
        d = amp
        x0 = -length / 2

        def f(t):
            return (x0 + a * t - d * 0.32 * math.sin(t), -d * math.cos(t))

        def df(t):
            return (a - d * 0.32 * math.cos(t), d * math.sin(t))

        return param_path(f, df, 0, 2 * math.pi * loops, loops * 4)

    states = [(0, 116, 30), (34, 96, 34), (44, 99, 33), (52, 95, 34.5),
              (60, 98, 33.5), (90, 116, 30)]
    eases = [EASE_IO, LINEAR, LINEAR, LINEAR, EASE_IO, None]
    coil_anim = anim([(t, [coil(L, A)], e) if e else (t, [coil(L, A)])
                      for (t, L, A), e in zip(states, eases)])
    c.shapes('coil', [group('coil', [path(coil_anim, 'coil'),
                                     stroke('stroke_main', 4)])],
             transform=ks())

    def plate(side):
        pos = anim([(t, [side * (L / 2 + 9), 0], e) if e else
                    (t, [side * (L / 2 + 9), 0])
                    for (t, L, A), e in zip(states, eases)])
        return group('plate', [rect([7, 92], r=3.5), fill('theme_primary')],
                     p=pos)

    c.shapes('plates', [plate(-1), plate(1)], transform=ks())
    backdrop(c, 200)
    return c


def harmonic():
    op = 120
    c = Comp('harmonic', op)
    x0, x1, periods = 46, 194, 2

    def wave(amp, phase, dy=0):
        k = 2 * math.pi * periods / (x1 - x0)

        def f(t):
            return (t, CY + dy - amp * math.sin(k * (t - x0) + phase))

        def df(t):
            return (1, -amp * k * math.cos(k * (t - x0) + phase))

        return param_path(f, df, x0, x1, periods * 4)

    a_keys = [(0, wave(24, 0, -2), EASE_IO), (54, wave(14, 0, -6)),
              (84, wave(14, 0, -6), EASE_IO), (120, wave(24, 0, -2))]
    b_keys = [(0, wave(24, math.pi, 2), EASE_IO), (54, wave(14, 0.0, 8)),
              (84, wave(14, 0.0, 8), EASE_IO), (120, wave(24, math.pi, 2))]

    def keys(src):
        out = []
        for n, k in enumerate(src):
            e = k[2] if len(k) > 2 else (EASE_IO if n < len(src) - 1 else None)
            out.append((k[0], [k[1]], e) if e else (k[0], [k[1]]))
        return anim(out)

    c.shapes('waves', [
        group('wave_mint', [path(keys(b_keys)), stroke('accent_stroke', 4.5)]),
        group('wave_forest', [path(keys(a_keys)), stroke('stroke_main', 4.5)]),
    ][::-1], transform=ks(p=(0, 0)))
    backdrop(c, 200)
    return c


def ninety_day_curve():
    op = 90
    c = Comp('ninety_day_curve', op)
    nodes = [(50, 170), (96, 152), (142, 120), (184, 72)]
    t0, t1 = 6, 54
    curve = smooth_path(nodes, tension=1.0)

    # Arc-length fractions of each node so dots appear as the line reaches them.
    seg = [math.dist(nodes[k], nodes[k + 1]) for k in range(len(nodes) - 1)]
    total = sum(seg)
    fracs = [sum(seg[:k]) / total for k in range(len(nodes))]
    io = (0.45, 0, 0.55, 1)
    times = [t0 + (t1 - t0) * ease_inverse(*io, f) for f in fracs]

    c.shapes('curve', [group('curve', [
        path(curve), trim(0, anim([(t0, 0, EASE_IO), (t1, 100)])),
        stroke('stroke_main', 4.5)])], transform=ks(p=(0, 0)))

    dots = []
    for k, (x, y) in enumerate(nodes[:3]):
        t = times[k]
        dots.append(group('node_%d' % k, [ellipse([12, 12]), fill('theme_primary')],
                          p=(x, y), s=anim([(t - 2, [0, 0]), (t + 10, [100, 100])])))
    tx, ty = nodes[3]
    t = times[3]
    target = [
        group('target_core', [ellipse([18, 18]), fill('accent_fill')], p=(tx, ty),
              s=anim([(t - 2, [0, 0]), (t + 12, [100, 100])])),
        group('target_ring', [ellipse([36, 36]), stroke('accent_stroke', 2.5)],
              p=(tx, ty), s=anim([(t, [40, 40]), (t + 20, [100, 100])]),
              o=anim([(t, 0), (t + 8, 100)])),
        group('target_halo', [ellipse([52, 52]), fill('surface_bg')], p=(tx, ty),
              s=anim([(t + 2, [0, 0]), (t + 26, [100, 100])])),
    ]
    c.shapes('nodes', dots + target, transform=ks(p=(0, 0)))

    ticks = []
    for k, (x, _) in enumerate(nodes):
        ticks.append(group('tick_%d' % k, [rect([3, 8], p=(x, 186), r=1.5),
                                           fill('theme_secondary')]))
    base = group('baseline', [rect([168, 3], p=(CX, 186), r=1.5),
                              fill('theme_secondary')])
    c.shapes('axis', [group('axis', ticks + [base],
                            o=anim([(0, 0), (12, 55)]))],
             transform=ks(p=(0, 0)))
    return c


def star_burst():
    op = 60
    c = Comp('star_burst', op)
    star = {'ty': 'sr', 'nm': 'star', 'sy': 1, 'd': 1, 'pt': static(5),
            'p': static([0, 0]), 'r': static(0), 'ir': static(22),
            'is': static(8), 'or': static(48), 'os': static(14)}
    c.shapes('star', [group('star', [star, fill('accent_fill')], p=(0, 4),
                            s=anim([(2, [0, 0]), (30, [100, 100])]),
                            r=anim([(2, -24), (34, 0)]))],
             transform=ks())

    def ring_of(count, size, r0, r1, t, name, offset=0):
        dot = group('dot', [ellipse([size, size],
                                    p=anim([(t, [0, -r0]), (t + 28, [0, -r1])])),
                            fill(name)])
        return group('burst_%s' % name, [dot, repeater(count, rot=360 / count)],
                     r=offset,
                     o=anim([(t - 1, 0), (t, 100), (t + 16, 100), (t + 30, 0)]))

    c.shapes('burst', [ring_of(8, 7, 50, 88, 12, 'theme_primary'),
                       ring_of(8, 5, 46, 72, 16, 'accent_fill', offset=22.5)],
             transform=ks(p=(CX, CY + 2)))
    backdrop(c, 176, scale=anim([(0, [76, 76]), (28, [100, 100])]),
             opacity=anim([(0, 0), (16, 100)]))
    return c


def success():
    op = 54
    c = Comp('success', op)
    check = path_data([[-23, 1], [-7, 17], [24, -15]])
    c.shapes('check', [group('check', [
        path(check), trim(0, anim([(16, 0, EASE_IO), (38, 100)])),
        stroke('check_stroke', 9)])], transform=ks())
    c.shapes('disc', [group('disc', [ellipse([112, 112]), fill('accent_fill')],
                            s=anim([(0, [0, 0]), (24, [100, 100])]))],
             transform=ks())
    c.shapes('halo', [group('halo', [ellipse([168, 168]), fill('accent_fill')],
                            s=anim([(6, [55, 55]), (40, [100, 100])]),
                            o=anim([(6, 0), (20, 18)]))],
             transform=ks())
    return c


def empty_state():
    op = 120
    c = Comp('empty_state', op)
    float_p = anim([(0, [CX, CY - 2], EASE_IO), (60, [CX, CY - 9], EASE_IO),
                    (120, [CX, CY - 2])])
    float_r = anim([(0, -3, EASE_IO), (60, 2, EASE_IO), (120, -3)])
    root = c.null('card_float', ks(p=float_p, r=float_r))

    sparkles = []
    for k, (x, y, d, t) in enumerate([(54, -66, 7, 0), (66, -48, 4, 40),
                                      (-62, 40, 5, 80)]):
        sparkles.append(group('sparkle_%d' % k, [ellipse([d, d]), fill('accent_fill')],
                              p=(x, y),
                              o=anim([(t, 0, EASE_IO), (t + 20, 100, EASE_IO),
                                      (t + 40, 0)] if t + 40 <= op else
                                     [(0, 60, EASE_IO), (t - 80, 0, EASE_IO),
                                      (t, 0, EASE_IO), (t + 20, 100, EASE_IO),
                                      (op, 60)])))
    c.shapes('sparkles', sparkles, parent=root)

    ribbon = path_data([[16, -50], [16, -24], [24, -30], [32, -24], [32, -50]],
                       closed=True)
    card = [
        group('ribbon', [path(ribbon), stroke('accent_stroke', 3)],
              p=(24, -37), a=(24, -37),
              s=anim([(0, [100, 100], EASE_IO), (60, [108, 108], EASE_IO),
                      (120, [100, 100])])),
        group('line_1', [rect([42, 5], p=(-9, 22), r=2.5), fill('theme_secondary')],
              o=70),
        group('line_2', [rect([28, 5], p=(-16, 34), r=2.5), fill('theme_secondary')],
              o=45),
        group('card', [rect([84, 110], r=14), stroke('stroke_main', 3.5)]),
    ]
    c.shapes('card', card, parent=root)

    shadow = group('shadow', [ellipse([84, 10]), fill('theme_secondary')],
                   p=(CX, 196),
                   s=anim([(0, [100, 100], EASE_IO), (60, [84, 84], EASE_IO),
                           (120, [100, 100])]),
                   o=anim([(0, 22, EASE_IO), (60, 12, EASE_IO), (120, 22)]))
    c.shapes('shadow', [shadow], transform=ks(p=(0, 0)))
    backdrop(c, 196)
    return c


# ---------------------------------------------------------------------------
# Posture loops: a calm, abstract side-view figure on a mat.
# ---------------------------------------------------------------------------

MAT_Y = 164          # mat centre line
MAT_TOP = MAT_Y - 5  # top surface
TORSO_W, LIMB_W, ARM_W, HEAD_D = 19, 12.5, 10, 23
TORSO, THIGH, SHIN, ARM = 62, 46, 44, 54
LYING_Y = MAT_TOP - TORSO_W / 2 - 0.5
OP_POSTURE = 120


def u_of_frame(f):
    """Pose progress: rest, ease to peak, hold, ease back, rest."""
    if f <= 12:
        return 0.0
    if f <= 54:
        return smoothstep((f - 12) / 42)
    if f <= 72:
        return 1.0
    if f <= 114:
        return 1 - smoothstep((f - 72) / 42)
    return 0.0


SAMPLE_FRAMES = [0, 12] + list(range(18, 55, 6)) + [72] + \
    list(range(78, 115, 6)) + [120]


def posture_comp(name, pose, scale=100, far='theme_secondary'):
    """pose(u) -> dict(chain_name -> points | (x, y) for head/core)."""
    c = Comp(name, OP_POSTURE)
    root = c.null('figure', ks(p=(CX, CY), a=(CX, CY), s=(scale, scale)))
    samples = [(f, pose(u_of_frame(f))) for f in SAMPLE_FRAMES]
    first = samples[0][1]

    def chain_anim(key, smooth=False):
        keys = []
        for n, (f, p) in enumerate(samples):
            pts = [list(q) for q in p[key]]
            data = smooth_path(pts, 0.8) if smooth else path_data(pts)
            keys.append((f, [data], LINEAR) if n < len(samples) - 1 else (f, [data]))
        return anim(keys)

    def point_anim(key):
        keys = []
        for n, (f, p) in enumerate(samples):
            keys.append((f, list(p[key]), LINEAR) if n < len(samples) - 1
                        else (f, list(p[key])))
        return anim(keys)

    # Draw order (front first). Chains present in the pose dict are optional.
    if 'core' in first:
        c.shapes('core', [group('core', [ellipse([9, 9]), fill('accent_fill')],
                                p=point_anim('core'),
                                o=anim([(0, 0, EASE_IO), (40, 0, EASE_IO),
                                        (54, 100, EASE_IO), (72, 100, EASE_IO),
                                        (88, 0)]))],
                 parent=root)
    if 'arm' in first:
        c.shapes('arm', [group('arm', [path(chain_anim('arm')),
                                       stroke('theme_primary', ARM_W)])],
                 parent=root)
    c.shapes('leg_near', [group('leg_near', [path(chain_anim('leg_near')),
                                             stroke('theme_primary', LIMB_W)])],
             parent=root)
    c.shapes('torso', [
        group('head', [ellipse([HEAD_D, HEAD_D]), fill('theme_primary')],
              p=point_anim('head')),
        group('torso', [path(chain_anim('torso', smooth=True)),
                        stroke('theme_primary', TORSO_W)])], parent=root)
    if 'leg_far' in first:
        c.shapes('leg_far', [group('leg_far', [path(chain_anim('leg_far')),
                                               stroke(far, LIMB_W)])],
                 parent=root)
    if 'arm_far' in first:
        c.shapes('arm_far', [group('arm_far', [path(chain_anim('arm_far')),
                                               stroke(far, ARM_W)])],
                 parent=root)
    mat = (rect([128, 204], p=(CX, CY), r=18) if first.get('mat') == 'vertical'
           else rect([196, 10], p=(CX, MAT_Y), r=5))
    c.shapes('mat', [group('mat', [mat, fill('surface_bg')])],
             transform=ks(p=(0, 0)))
    return c


def _lying_upper(shoulder, pelvis, mid=None):
    head = (shoulder[0] - HEAD_D / 2 - 13, MAT_TOP - HEAD_D / 2 - 0.5)
    torso = [shoulder, mid, pelvis] if mid else [shoulder, lerp_pt(shoulder, pelvis, 0.5), pelvis]
    return head, torso


def pelvic_tilt_pose(u):
    shoulder = (70, LYING_Y)
    lumbar = (101, lerp(LYING_Y - 6, LYING_Y + 0.5, u))
    pelvis = (132, lerp(LYING_Y, LYING_Y - 6, u))
    ankle = (180, MAT_TOP - 6)
    knee = ik2(pelvis, ankle, THIGH, SHIN)
    head, torso = _lying_upper(shoulder, pelvis, lumbar)
    return {
        'head': head, 'torso': torso,
        'leg_near': [pelvis, knee, ankle, (ankle[0] + 13, MAT_TOP - 4)],
        'arm': [(shoulder[0] + 2, LYING_Y + 3), (shoulder[0] + ARM, MAT_TOP - 5)],
        'core': (pelvis[0] - 6, pelvis[1] + 1),
    }


def glute_bridge_pose(u):
    shoulder = (66, LYING_Y)
    a = math.radians(lerp(0, 27, u))
    pelvis = (shoulder[0] + TORSO * math.cos(a), shoulder[1] - TORSO * math.sin(a))
    ankle = (172, MAT_TOP - 6)
    knee = ik2(pelvis, ankle, THIGH, SHIN)
    head, torso = _lying_upper(shoulder, pelvis)
    return {
        'head': head, 'torso': torso,
        'leg_near': [pelvis, knee, ankle, (ankle[0] + 13, MAT_TOP - 4)],
        'arm': [(shoulder[0] + 2, MAT_TOP - 5), (shoulder[0] + ARM, MAT_TOP - 5)],
        'core': (pelvis[0] - 7, pelvis[1] + 1),
    }


def butterfly_pose(u):
    """Seen from above (a side view cannot show knees opening): soles
    together, knees fall open to the sides."""
    pelvis_y, foot_y = 130, 180
    phi = math.radians(lerp(10, 72, u))

    def leg(side):
        hip = (CX + side * 6, pelvis_y)
        foot = (CX + side * 3, foot_y)
        # Knee in the plane through the hip-foot axis, then rotated outward.
        k_plane = ik2((0, 0), (foot_y - pelvis_y, 0), THIGH, SHIN)
        along, radial = k_plane[0], -k_plane[1]
        knee = (CX + side * (6 + radial * math.sin(phi)), pelvis_y + along)
        return [hip, knee, foot]

    shoulder_y = pelvis_y - TORSO + 6
    return {
        'head': (CX, shoulder_y - HEAD_D / 2 - 9),
        'torso': [(CX, shoulder_y), (CX, (shoulder_y + pelvis_y) / 2), (CX, pelvis_y)],
        'leg_near': leg(1),
        'leg_far': leg(-1),
        'arm': [(CX + 12, shoulder_y + 2), (CX + 21, shoulder_y + 50)],
        'arm_far': [(CX - 12, shoulder_y + 2), (CX - 21, shoulder_y + 50)],
        'core': (CX, pelvis_y - 4),
        'mat': 'vertical',
    }


def heel_slide_pose(u):
    shoulder = (52, LYING_Y)
    pelvis = (114, LYING_Y)
    heel_y = MAT_TOP - 6
    ankle = (lerp(160, 114 + THIGH + SHIN - 3, u), heel_y)
    knee = ik2(pelvis, ankle, THIGH, SHIN)
    foot_ang = math.radians(lerp(12, -38, u))  # flat -> toes up
    toe = (ankle[0] + 13 * math.cos(foot_ang), ankle[1] + 13 * math.sin(foot_ang))
    far_ankle = (158, heel_y)
    far_knee = ik2(pelvis, far_ankle, THIGH, SHIN)
    head, torso = _lying_upper(shoulder, pelvis)
    return {
        'head': head, 'torso': torso,
        'leg_near': [pelvis, knee, ankle, toe],
        'leg_far': [pelvis, far_knee, far_ankle, (far_ankle[0] + 12, MAT_TOP - 4)],
        'arm': [(shoulder[0] + 2, LYING_Y + 3), (shoulder[0] + ARM, MAT_TOP - 5)],
    }


def childs_pose(u):
    """Tabletop sinking back into child's pose (facing left)."""
    knee = (130, MAT_TOP - 6.5)
    ankle = (174, MAT_TOP - 6)
    toe = (187, MAT_TOP - 4)
    arm = 47
    a = math.radians(lerp(0, 66, u))
    hip = (knee[0] + THIGH * math.sin(a), knee[1] - THIGH * math.cos(a))
    hand = (lerp(knee[0] - TORSO + 2, 60, u), MAT_TOP - 5)
    shoulder = ik2(hip, hand, TORSO, arm)
    d = math.dist(hip, shoulder)
    dx, dy = (shoulder[0] - hip[0]) / d, (shoulder[1] - hip[1]) / d
    px, py = -dy, dx
    if py < 0:  # perpendicular pointing toward the mat (belly side)
        px, py = -px, -py
    head = (shoulder[0] + dx * 17 + px * lerp(5, 4, u),
            shoulder[1] + dy * 17 + py * lerp(5, 4, u))
    head = (head[0], min(head[1], MAT_TOP - HEAD_D / 2 - 0.5))
    mid = lerp_pt(hip, shoulder, 0.5)
    mid = (mid[0] - px * 3, mid[1] - py * 3)  # softly rounded back
    return {
        'head': head, 'torso': [shoulder, mid, hip],
        'leg_near': [hip, knee, ankle, toe],
        'arm': [shoulder, hand],
    }


def posture_pelvic_tilts():
    return posture_comp('posture_pelvic_tilts', pelvic_tilt_pose)


def posture_glute_bridge():
    return posture_comp('posture_glute_bridge', glute_bridge_pose)


def posture_supine_butterfly():
    return posture_comp('posture_supine_butterfly', butterfly_pose, scale=112,
                        far='theme_primary')


def posture_heel_slides():
    return posture_comp('posture_heel_slides', heel_slide_pose)


def posture_childs_pose():
    return posture_comp('posture_childs_pose', childs_pose)


ANIMATIONS = [
    splash_flame, celebration, personalizing, tension, harmonic,
    ninety_day_curve, star_burst, success, empty_state,
    posture_pelvic_tilts, posture_glute_bridge, posture_supine_butterfly,
    posture_heel_slides, posture_childs_pose,
]


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    for build in ANIMATIONS:
        comp = build()
        data = json.dumps(comp.json(), separators=(',', ':'))
        out = os.path.join(OUT_DIR, comp.name + '.json')
        with open(out, 'w', encoding='utf-8') as fh:
            fh.write(data)
        print('%-30s %6.1f KB  %.2fs' % (comp.name + '.json', len(data) / 1024,
                                         comp.op / FR))


if __name__ == '__main__':
    main()
