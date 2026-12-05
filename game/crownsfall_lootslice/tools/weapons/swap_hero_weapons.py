"""Fit the owner-approved Tripo weapons into each hero's hands (free; no generation).

python swap_hero_weapons.py -- <hero> <armed source .blend> <out .glb> <out .blend>
hero: knight | mage | rogue | cleric

Owner 12-04/12-05: the earlier fit copied the placeholders and left weapons floating off the back of the hand and the
shields standing off the arm; hold them the way Path of Exile characters do. Everything here is measured from the
hero's own body mesh in the rest pose, in each hand bone's frame (Meshy rig, units = cm):
  * Hand frame: fingers run along +Y; the palm faces the side the thumb sticks out to (+-X); the thumb and index
    finger sit on one Z edge (sz). A grip handle runs across the palm along Z.
  * Fist: the rig has no finger bones, so the fingers of a holding hand are bent in the mesh around the handle
    (each finger wraps a circle of handle radius + finger half-thickness about the handle axis at the knuckle line)
    and the thumb closes over it. Vertices stay skinned to the hand bone.
  * Long weapons (sword, mace, daggers): the handle passes through the fist centre, the blade / head leaves on the
    thumb-index side, the blade's edge lines up with the knuckles (hand +Y), and the fist sits just under the guard.
  * Staff: same fist; the staff's animated grip bone (MAGE_Staff_Grip, keyed to keep the staff upright) is moved
    into the fist so the staff pivots in the hand.
  * Shields: strapped flush on the outer (back-of-hand) side of the forearm, the forearm across the shield's back
    just above centre, the hand's grip axis along the shield's vertical; skinned to the forearm.
  * Held idle (PoE): the Idle clip's arms are re-posed (its breathing kept as offsets): weapon arm relaxed with a
    soft elbow, shield arm bent so the shield rides upright at the front-left, rogue daggers held low and forward.
    In game the arm-carry layer copies the Idle's first frame onto Walk / Run, so locomotion holds the same pose.
Mesh names stay what the game keys on (knight WEAPON_Blade / Crossguard / Handle / Tip, SHIELD_Shell, MAGE_Staff,
WEAPON_DaggerR/L, WEAPON_Mace, SHIELD_Sun). Tripo models: +Z is the tip / head, +X the shield face.
"""
import bpy, bmesh, sys, os, math
from mathutils import Vector, Matrix, Quaternion

HERE = os.path.dirname(os.path.abspath(__file__))
MODELS = os.path.normpath(os.path.join(HERE, "..", "..", "models", "weapons"))

# kind, model, target length (m), mesh names, height splits (fraction of length) for the knight's hit segment
WEAPONS = {
    "knight": [("long", "RightHand", "a1_relic_longsword.glb", 1.05, ["WEAPON_Blade", "WEAPON_Crossguard", "WEAPON_Handle", "WEAPON_Tip"],
                {"WEAPON_Handle": (0.0, 0.175), "WEAPON_Crossguard": (0.175, 0.29), "WEAPON_Blade": (0.29, 0.9), "WEAPON_Tip": (0.9, 1.01)}),
               ("shield", "LeftHand", "a2_relic_knight_shield.glb", 0.76, ["SHIELD_Shell", "SHIELD_Border", "SHIELD_Boss", "SHIELD_Front"], {"SHIELD_Shell": None})],
    "mage":   [("staff", "RightHand", "c3_echo_staff.glb", 1.70, ["MAGE_Staff"], {"MAGE_Staff": None})],
    "rogue":  [("long", "RightHand", "b4_rift_dagger.glb", 0.59, ["WEAPON_DaggerR"], {"WEAPON_DaggerR": None}),
               ("long", "LeftHand", "b4_rift_dagger.glb", 0.59, ["WEAPON_DaggerL"], {"WEAPON_DaggerL": None})],
    "cleric": [("long", "RightHand", "a5_relic_mace.glb", 0.80, ["WEAPON_Mace"], {"WEAPON_Mace": None}),
               ("shield", "LeftHand", "a6_relic_sun_shield.glb", 0.58, ["SHIELD_Sun"], {"SHIELD_Sun": None})],
}
# where the fist closes (fraction of length from the pommel / foot) and the handle radius under the fingers (m),
# measured from each model's radius profile: sword handle 7.5-17.5 % (pommel below, guard above), mace shaft above
# the pommel, dagger handle 15-32 %, staff a little below its middle (shaft core; the spiral wisps pass the hand)
GRIPS = {"a1_relic_longsword.glb": (0.135, 0.016), "a5_relic_mace.glb": (0.20, 0.017),
         "b4_rift_dagger.glb": (0.245, 0.014), "c3_echo_staff.glb": (0.42, 0.018)}
FINGER_HALF = 1.1            # cm, finger half-thickness (fist radius = handle radius + this)
SHIELD_GRIP_R = 1.0            # cm, the shield's leather grip bar inside the off-hand fist
# blade flattening: (blend start, full from, kept thickness) as fractions of length above the guard
BLADE_THIN = {"a1_relic_longsword.glb": (0.28, 0.33, 0.42)}
IDLE_ARM_BREATH = 1.5        # held-idle arms: breathing amplitude vs the library idle
GUARD_CLEAR = 4.5            # cm, index finger's distance under the guard

# Held Idle pose (Idle frame 0), character space: +X his left, -Y forward, +Z up. Per arm: upper-arm direction,
# forearm direction, and where the thumb (grip axis toward the blade / shield top) should point.
F = lambda x, y, z: Vector((x, y, z)).normalized()
POSES = {
    # knight: relaxed one-hand carry (arm hanging, small elbow bend, wrist tipped toward the pinky so the blade
    # runs forward and a little down at hip height, edge down) -- the 4th entry is the blade direction
    "knight": {"Right": (F(-0.18, 0.10, -0.98), F(-0.10, -0.22, -0.97), F(-0.22, -0.93, -0.30), F(-0.22, -0.93, -0.30)),
               "Left": (F(0.20, -0.20, -0.96), F(-0.45, -0.86, 0.22), F(0.0, 0.10, 1.0))},
    "cleric": {"Right": (F(-0.16, -0.10, -0.98), F(-0.10, -0.55, -0.83), F(0.0, -0.80, 0.60)),
               "Left": (F(0.20, -0.20, -0.96), F(-0.45, -0.86, 0.22), F(0.0, 0.10, 1.0))},
    "rogue":  {"Right": (F(-0.20, -0.12, -0.97), F(-0.12, -0.80, -0.58), F(0.0, -0.55, 0.83)),
               "Left": (F(0.20, -0.12, -0.97), F(0.12, -0.80, -0.58), F(0.0, -0.55, 0.83))},
}


def arm_world(hero, bone):
    return hero.matrix_world @ hero.data.bones[bone].matrix_local


def bone_verts(body, hero, bone, minw=0.5):
    """Body vertex indices skinned mostly to `bone`, with their rest positions in that bone's frame (cm)."""
    inv = arm_world(hero, bone).inverted() @ body.matrix_world
    gi = {g.index: g.name for g in body.vertex_groups}
    out = []
    for v in body.data.vertices:
        if v.groups:
            g = max(v.groups, key=lambda x: x.weight)
            if gi.get(g.group) == bone and g.weight > minw:
                out.append((v.index, inv @ v.co))
    return out


class Hand:
    """Grip frame of one hand, measured from the mesh in the hand bone's rest frame."""
    def __init__(self, body, hero, bone):
        self.bone = bone
        pts = bone_verts(body, hero, bone)
        self.idx = [i for i, _ in pts]
        P = [p for _, p in pts]
        ymax = max(p.y for p in P)
        core = [p for p in P if 0.3 * ymax < p.y < 0.65 * ymax]
        xs = sorted(p.x for p in core)
        lo, hi = xs[len(xs) // 20], xs[-len(xs) // 20 - 1]
        # the thumb sticks out on the palm side
        fx = sum(p.x for p in P if p.y > 0.75 * ymax) / max(1, sum(1 for p in P if p.y > 0.75 * ymax))
        # the thumb makes the palm region reach far past the fingers on the palm side
        self.sx = 1 if (hi - fx) > (fx - lo) else -1
        thumb = [p for p in P if self.sx * (p.x - (lo + hi) / 2) > 0.28 * (hi - lo) and p.y < 0.72 * ymax]
        fingers = [p for p in P if p.y > 0.75 * ymax]
        tz = sum(p.z for p in thumb) / len(thumb); fz = sum(p.z for p in fingers) / len(fingers)
        self.sz = 1 if tz > fz else -1
        self.y0 = 0.64 * ymax                                   # knuckle line
        palm = [p for p in P if 0.4 * ymax < p.y < self.y0 and self.sx * (p.x - (lo + hi) / 2) < 0.28 * (hi - lo)]
        self.xm = sum(p.x for p in palm) / len(palm)            # palm / finger mid-plane
        fz_all = [p.z for p in P if p.y > self.y0]
        self.zc = (min(fz_all) + max(fz_all)) / 2               # middle of the four fingers across the palm
        self.zmin, self.zmax = min(fz_all), max(fz_all)
        self.ymax = ymax
        self.thumb_idx = set(i for i, p in pts if self.sx * (p.x - (lo + hi) / 2) > 0.28 * (hi - lo) and p.y < 0.72 * ymax)
        self.R = None

    def centre(self):
        """Handle axis point (hand frame, cm)."""
        return Vector((self.xm + self.sx * self.R, self.y0 - 0.4, self.zc))

    def curl(self, body, hero, handle_r):
        """Bend the fingers around a handle of radius handle_r (cm) on the Z axis through centre(), close the thumb."""
        self.R = handle_r + FINGER_HALF
        M = arm_world(hero, self.bone).inverted() @ body.matrix_world
        Mi = M.inverted()
        C = self.centre()
        vs = body.data.vertices
        n = 0
        for i in self.idx:
            p = M @ vs[i].co
            if i in self.thumb_idx:
                # thumb: swing it across the front of the handle (around the hand's Y axis at its root)
                root = Vector((self.xm + self.sx * 1.0, 0.0, self.zc + self.sz * 2.5))
                rel = p - Vector((root.x, p.y, root.z))
                ang = -self.sx * self.sz * math.radians(55) * min(1.0, max(0.0, (p.y - 0.2 * self.ymax) / (0.3 * self.ymax)))
                q = Quaternion((0, 1, 0), ang)
                p = Vector((root.x, p.y, root.z)) + q @ rel
                vs[i].co = Mi @ p
                continue
            if p.y <= self.y0:
                continue
            s = p.y - self.y0
            rad = self.R - self.sx * (p.x - self.xm)            # back of the finger lies outside
            th = min(s / self.R, math.radians(250))
            nx = C.x - self.sx * rad * math.cos(th)
            ny = self.y0 + rad * math.sin(th)
            # a closing fist draws the fanned fingers together across the palm
            k = min(1.0, th / math.radians(90))
            nz = self.zc + (p.z - self.zc) * (1.0 - 0.3 * k)
            vs[i].co = Mi @ Vector((nx, ny, nz))
            n += 1
        return n


def load_model(model):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, model))
    new = [o for o in bpy.data.objects if o not in before]
    nm = [o for o in new if o.type == 'MESH'][0]
    nm.data = nm.data.copy()
    nm.data.transform(nm.matrix_world)
    nm.matrix_world = Matrix.Identity(4)
    for o in new:
        if o != nm:
            bpy.data.objects.remove(o, do_unlink=True)
    return nm


def profile(nv, z0, L, n=60):
    """Per-slice centre and radius along the model's Z (metres)."""
    out = []
    for k in range(n):
        a, b = z0 + L * k / n, z0 + L * (k + 1) / n
        sl = [v for v in nv if a <= v.z < b]
        if not sl:
            out.append(None); continue
        cx = sum(v.x for v in sl) / len(sl); cy = sum(v.y for v in sl) / len(sl)
        r = sorted(math.hypot(v.x - cx, v.y - cy) for v in sl)[int(len(sl) * 0.9) - 1 if len(sl) > 1 else 0]
        out.append((cx, cy, (a + b) / 2, r))
    return out


def handle_span(prof, L, frac=0.45):
    """The grip: the thin run of slices in the bottom part of the weapon (pommel excluded)."""
    lower = [(k, p) for k, p in enumerate(prof) if p and p[2] - prof[0][2] < frac * L]
    rmin = min(p[3] for _, p in lower)
    thin = [k for k, p in lower if p[3] < 1.5 * rmin]
    kmin = min(lower, key=lambda kp: kp[1][3])[0]
    run = [kmin]
    while run[0] - 1 in thin: run.insert(0, run[0] - 1)
    while run[-1] + 1 in thin: run.append(run[-1] + 1)
    return prof[run[0]][2], prof[run[-1]][2], rmin


def width_axis(nv, z0, L):
    """Edge direction. Tripo blades come out nearly square in section, so read it from the crossguard (the widest
    band in the lower half), which spans the same way as the blade's edges."""
    bands = [(k, [v for v in nv if z0 + L * k / 40 <= v.z < z0 + L * (k + 1) / 40]) for k in range(4, 20)]
    k, _ = max(bands, key=lambda kb: (max(v.x for v in kb[1]) - min(v.x for v in kb[1])) * (max(v.y for v in kb[1]) - min(v.y for v in kb[1])) if kb[1] else 0)
    blade = [v for v in nv if z0 + L * (k - 1) / 40 <= v.z < z0 + L * (k + 2) / 40]
    cx = sum(v.x for v in blade) / len(blade); cy = sum(v.y for v in blade) / len(blade)
    sxx = sum((v.x - cx) ** 2 for v in blade); syy = sum((v.y - cy) ** 2 for v in blade)
    sxy = sum((v.x - cx) * (v.y - cy) for v in blade)
    ang = 0.5 * math.atan2(2 * sxy, sxx - syy)
    return Vector((math.cos(ang), math.sin(ang), 0.0))


def shield_grip(hand, Mh, n, back_pt):
    """Leather grip bar inside the off-hand fist plus two straps back to the shield (world space, metres)."""
    leather = bpy.data.materials.get("ShieldGripLeather") or bpy.data.materials.new("ShieldGripLeather")
    leather.use_nodes = True
    bsdf = leather.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (0.17, 0.10, 0.06, 1); bsdf.inputs["Roughness"].default_value = 0.75
    c = Mh @ hand.centre()
    zw = (Mh.to_3x3().normalized() @ Vector((0, 0, 1))).normalized()
    half = ((hand.zmax - hand.zmin) / 2 + 2.0) * CM
    r = (SHIELD_GRIP_R + 0.15) * CM
    bm = bmesh.new()
    side = n.cross(zw).normalized()
    ring = 10
    rings = []
    for e in (-1, 1):
        o = c + zw * (e * half)
        rings.append([bm.verts.new(o + (n * math.cos(2 * math.pi * k / ring) + side * math.sin(2 * math.pi * k / ring)) * r) for k in range(ring)])
    for k in range(ring):
        bm.faces.new((rings[0][k], rings[0][(k + 1) % ring], rings[1][(k + 1) % ring], rings[1][k]))
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[1])
    for e in (-1, 1):                                   # straps: bar end -> shield back
        a = c + zw * (e * (half - 0.8 * CM))
        d = (back_pt - a).dot(n)
        b = a + n * d
        w = zw * (0.8 * CM); t = side * (0.25 * CM)
        vs = [bm.verts.new(p) for p in (a - w - t, a + w - t, a + w + t, a - w + t, b - w - t, b + w - t, b + w + t, b - w + t)]
        for f in ((0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
            bm.faces.new([vs[i] for i in f])
    me = bpy.data.meshes.new("SHIELD_Grip"); bm.to_mesh(me); bm.free()
    me.materials.append(leather)
    o = bpy.data.objects.new("SHIELD_Grip", me); bpy.context.scene.collection.objects.link(o)
    return o


def frame_matrix(cols):
    return Matrix((cols[0], cols[1], cols[2])).transposed()


def split_and_skin(nm, parts, z0, L, place, hero, group, made):
    for pname, span in parts.items():
        o = nm.copy(); o.data = nm.data.copy(); bpy.context.scene.collection.objects.link(o)
        if span is not None:
            lo, hi = z0 + span[0] * L, z0 + span[1] * L
            bm = bmesh.new(); bm.from_mesh(o.data)
            kill = [f for f in bm.faces if not (lo <= f.calc_center_median().z < hi)]
            bmesh.ops.delete(bm, geom=kill, context='FACES')
            bm.to_mesh(o.data); bm.free()
        o.data.transform(place)
        made.append((pname, o, group))


# ---------------------------------------------------------------------------------------------------------------
argv = sys.argv[sys.argv.index("--") + 1:]
hero_name, src, out_glb, out_blend = argv[:4]
bpy.ops.wm.open_mainfile(filepath=src)
hero = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
body = bpy.data.objects["char1"]
for stray in [o for o in bpy.data.objects if o.name.startswith("Icosphere")]:
    bpy.data.objects.remove(stray, do_unlink=True)
bpy.context.view_layer.update()
CM = 0.01 * hero.matrix_world.to_scale()[0] / 0.01      # hand-frame unit in metres (Meshy armature: 1 unit = 1 cm)

made = []
HANDS = {}
SOCKETS = []        # (slot, bone, socket world matrix)
HELD = []           # (stem, object in grip frame, markers {name: point})
for kind, hand_bone, model, target, old_names, parts in WEAPONS[hero_name]:
    old_axis = None
    if kind == "staff":
        # the staff's grip-bone keys hold the OLD staff upright: keep its direction (head end = the far end)
        import numpy as np
        o = bpy.data.objects[old_names[0]]
        A = np.array([list(o.matrix_world @ v.co) for v in o.data.vertices])
        c = A.mean(0); u, sv, vt = np.linalg.svd(A - c, full_matrices=False)
        ax = Vector(vt[0]); palm = arm_world(hero, hand_bone).translation
        pr = (A - c) @ vt[0]; g0 = (palm - Vector(c)).dot(ax)
        old_axis = ax if (pr.max() - g0) >= (g0 - pr.min()) else -ax
    for n in old_names:
        if n in bpy.data.objects:
            bpy.data.objects.remove(bpy.data.objects[n], do_unlink=True)
    hand = HANDS.get(hand_bone) or Hand(body, hero, hand_bone)
    HANDS[hand_bone] = hand
    Mh = arm_world(hero, hand_bone)                       # hand frame (cm) -> world (m)
    nm = load_model(model)
    nv = [v.co.copy() for v in nm.data.vertices]
    z0 = min(v.z for v in nv); z1 = max(v.z for v in nv); L = z1 - z0
    if model in BLADE_THIN:
        # flatten the (near-square) Tripo blade across its flats so the edges read as edges
        za, zb, keep = BLADE_THIN[model]
        w = width_axis(nv, z0, L); t = Vector((0, 0, 1)).cross(w)
        cen = {}
        for v in nm.data.vertices:
            f = min(1.0, max(0.0, ((v.co.z - z0) / L - za) / (zb - za)))
            if f > 0:
                k = int((v.co.z - z0) / L * 50)
                if k not in cen:
                    sl = [u for u in nv if abs((u.z - z0) / L * 50 - k - 0.5) < 1.0]
                    cen[k] = sum((u.dot(t) for u in sl)) / len(sl)
                d = v.co.dot(t) - cen[k]
                v.co -= t * d * (1.0 - keep) * f
        nv = [v.co.copy() for v in nm.data.vertices]
    s = target / L                                         # model metres -> world metres
    sc = s / CM                                            # model metres -> hand-frame cm

    if kind in ("long", "staff"):
        prof = profile(nv, z0, L)
        gf, hr_w = GRIPS[model]
        grip_z = z0 + gf * L
        hr = hr_w / s                                       # world metres -> model metres
        sl = [p for p in prof if p and abs(p[2] - grip_z) < 0.02 * L] or [min((p for p in prof if p), key=lambda p: abs(p[2] - grip_z))]
        gx = sum(p[0] for p in sl) / len(sl); gy = sum(p[1] for p in sl) / len(sl)
        hand.curl(body, hero, hr * sc)
        print("%-7s %-10s fist R %.1f cm, handle r %.1f cm, grip at %.2f of length, sx %+d sz %+d" %
              (hero_name, hand_bone, hand.R, hr * sc, (grip_z - z0) / L, hand.sx, hand.sz))
        w = width_axis(nv, z0, L)
        E = frame_matrix((w, Vector((0, 0, 1)).cross(w), Vector((0, 0, 1))))
        f1 = Vector((0, 1, 0)); f3 = Vector((0, 0, hand.sz))
        Fm = frame_matrix((f1, f3.cross(f1), f3))
        local = Matrix.Translation(hand.centre()) @ (Fm @ E.transposed()).to_4x4() @ Matrix.Scale(sc, 4) @ Matrix.Translation(-Vector((gx, gy, grip_z)))
        place = Mh @ local
        group = hand_bone
        # grip frame: origin in the fist, +Z toward the tip, +X along the edge (world metres)
        socket_w = Mh @ Matrix.Translation(hand.centre()) @ Fm.to_4x4() @ Matrix.Scale(1.0 / CM, 4)
        canon = Matrix.Scale(s, 4) @ E.transposed().to_4x4() @ Matrix.Translation(-Vector((gx, gy, grip_z)))
        guard = parts.get("WEAPON_Crossguard") if isinstance(parts, dict) else None
        hilt_f = (guard[0] + guard[1]) / 2 if guard else gf + 0.06
        if kind == "staff":
            # pivot in the fist, staff along its old (upright-keyed) direction; move the grip bone into the fist
            gb = "MAGE_Staff_Grip"
            fist_w = Mh @ hand.centre()
            side = old_axis.cross(Vector((0, 0, 1)))
            side = side.normalized() if side.length > 1e-3 else Vector((1, 0, 0))
            rot = frame_matrix((side, old_axis.cross(side), old_axis))
            place = Matrix.Translation(fist_w) @ rot.to_4x4() @ Matrix.Scale(s, 4) @ Matrix.Translation(-Vector((gx, gy, grip_z)))
            socket_w = Matrix.Translation(fist_w) @ rot.to_4x4()
            canon = Matrix.Scale(s, 4) @ Matrix.Translation(-Vector((gx, gy, grip_z)))
            zh = (Mh.to_3x3().normalized() @ Vector((0, 0, 1))).normalized()
            print("mage staff vs fist axis: %.0f deg" % math.degrees(math.acos(min(1, abs(zh.dot(old_axis))))))
            bpy.context.view_layer.objects.active = hero
            bpy.ops.object.mode_set(mode='EDIT')
            eb = hero.data.edit_bones[gb]
            d = hero.matrix_world.inverted() @ fist_w - eb.head
            eb.head += d; eb.tail += d
            bpy.ops.object.mode_set(mode='OBJECT')
            group = gb
    else:   # shield on the forearm
        fore = hand_bone.replace("Hand", "ForeArm")
        Mf = arm_world(hero, fore)
        elbow = Mf.translation; wrist = Mh.translation
        a = (wrist - elbow).normalized(); Lf = (wrist - elbow).length
        R3 = Mh.to_3x3().normalized()
        n = R3 @ Vector((-hand.sx, 0, 0)); n = (n - a * n.dot(a)).normalized()
        up = R3 @ Vector((0, 0, hand.sz)); up = (up - n * up.dot(n)).normalized()
        # outer surface of the forearm / back of the hand along n
        pts = [body.matrix_world @ body.data.vertices[i].co for i, _ in bone_verts(body, hero, fore)]
        pts += [body.matrix_world @ body.data.vertices[i].co for i, _ in bone_verts(body, hero, hand_bone)]
        band = [p for p in pts if 0.35 * Lf < (p - elbow).dot(a) < Lf + 0.06]
        d_out = max((p - elbow).dot(n) for p in band)
        hand.curl(body, hero, SHIELD_GRIP_R)
        W = max(v.y for v in nv) - min(v.y for v in nv)
        cy = (max(v.y for v in nv) + min(v.y for v in nv)) / 2; cz = (z0 + z1) / 2
        mid = [v for v in nv if abs(v.y - cy) < 0.12 * W and abs(v.z - cz) < 0.12 * L]
        xb = min(v.x for v in mid)
        Q = Vector((xb, cy, cz + 0.06 * L))
        P = elbow + a * (0.62 * Lf) + n * (d_out + 0.004)
        rot = frame_matrix((n, up.cross(n), up))
        place = Matrix.Translation(P) @ rot.to_4x4() @ Matrix.Scale(s, 4) @ Matrix.Translation(-Q)
        group = fore
        made.append(("SHIELD_Grip", shield_grip(hand, Mh, n, P), hand_bone))
        socket_w = Matrix.Translation(P) @ rot.to_4x4()           # origin on the shield back, +X out, +Z up
        canon = Matrix.Scale(s, 4) @ Matrix.Translation(-Q)
        print("%-7s %-10s shield: forearm outer surface %.1f cm off the bone, flush back, skinned to %s" %
              (hero_name, hand_bone, d_out * 100, fore))
    split_and_skin(nm, parts, z0, L, place, hero, group, made)
    slot = "weapon" if hand_bone.startswith("Right") else "offhand"
    SOCKETS.append((slot, group if kind != "staff" else hand_bone, socket_w))
    stem = os.path.splitext(model)[0]
    if stem not in [h[0] for h in HELD]:
        ho = nm.copy(); ho.data = nm.data.copy(); bpy.context.scene.collection.objects.link(ho)
        ho.data.transform(canon); ho.name = stem + "_held"; ho.data.name = stem + "_held"
        marks = {}
        if kind in ("long", "staff"):
            tipf = (sum(parts["WEAPON_Tip"]) / 2) if isinstance(parts, dict) and parts.get("WEAPON_Tip") else 1.0
            marks = {"TIP": Vector((0, 0, (z0 + tipf * L - grip_z) * s)),
                     "HILT": Vector((0, 0, (z0 + (hilt_f if kind == "long" else gf + 0.06) * L - grip_z) * s))}
        HELD.append((stem, ho, marks))
    bpy.data.objects.remove(nm, do_unlink=True)

for pname, o, group in made:
    o.name = pname; o.data.name = pname
    o.parent = hero
    o.matrix_parent_inverse = hero.matrix_world.inverted()
    o.vertex_groups.clear()
    g = o.vertex_groups.new(name=group)
    g.add(list(range(len(o.data.vertices))), 1.0, 'REPLACE')
    m = o.modifiers.new("Armature", 'ARMATURE'); m.object = hero
    print("fitted %-18s bone %-16s faces %d" % (pname, group, len(o.data.polygons)))


# ---- held Idle pose --------------------------------------------------------------------------------------------
def fcurves(act):
    return act.layers[0].strips[0].channelbags[0].fcurves


def repose_idle(pose):
    act = bpy.data.actions["Idle"]
    hero.animation_data.action = act
    try: hero.animation_data.action_slot = act.slots[0]
    except Exception: pass
    f0, f1 = [int(round(x)) for x in act.frame_range]
    sc_ = bpy.context.scene
    sc_.frame_set(f0)
    bones = []
    old0 = {}
    for side, dirs in pose.items():
        d_up, d_fore, d_thumb = dirs[:3]
        d_blade = dirs[3] if len(dirs) > 3 else None
        hb = side + "Hand"
        sz = HANDS[hb].sz
        names = (side + "Arm", side + "ForeArm", hb)
        for nme in names:
            old0[nme] = hero.pose.bones[nme].rotation_quaternion.copy()
        bones += names
        W = hero.matrix_world.to_3x3().normalized()
        Wi = W.inverted()
        # upper arm: swing its axis onto d_up
        pa = hero.pose.bones[side + "Arm"]
        y = (W @ pa.matrix.to_3x3() @ Vector((0, 1, 0))).normalized()
        q = y.rotation_difference(d_up)
        pa.matrix = Matrix.Translation(pa.matrix.translation) @ (Wi @ q.to_matrix() @ W @ pa.matrix.to_3x3()).to_4x4()
        bpy.context.view_layer.update()
        # forearm: swing onto d_fore, then twist so the hand's grip axis points at d_thumb (wrist straight)
        ph = hero.pose.bones[hb]; ph.rotation_quaternion = Quaternion()
        pf = hero.pose.bones[side + "ForeArm"]
        y = (W @ pf.matrix.to_3x3() @ Vector((0, 1, 0))).normalized()
        R = y.rotation_difference(d_fore).to_matrix() @ W @ pf.matrix.to_3x3()
        bpy.context.view_layer.update()
        hand_rel = pf.matrix.to_3x3().inverted() @ ph.matrix.to_3x3()     # straight wrist: rest relation
        t = (R @ hand_rel @ Vector((0, 0, sz)))
        t = (t - d_fore * t.dot(d_fore)).normalized()
        want = (d_thumb - d_fore * d_thumb.dot(d_fore)).normalized()
        tw = t.rotation_difference(want)
        pf.matrix = Matrix.Translation(pf.matrix.translation) @ (Wi @ tw.to_matrix() @ R).to_4x4()
        bpy.context.view_layer.update()
        if d_blade is not None:
            # tip the wrist (pinky side) so the grip axis -- the blade -- runs along d_blade
            g = (W @ ph.matrix.to_3x3() @ Vector((0, 0, sz))).normalized()
            qd = g.rotation_difference(d_blade)
            ph.matrix = Matrix.Translation(ph.matrix.translation) @ (Wi @ qd.to_matrix() @ W @ ph.matrix.to_3x3()).to_4x4()
            bpy.context.view_layer.update()
            print("%s wrist deviation %.0f deg" % (hb, math.degrees(qd.angle)))
    new0 = {nme: hero.pose.bones[nme].rotation_quaternion.copy() for nme in bones}
    # rewrite every Idle key: new(t) = new0 * (old0^-1 * old(t))^1.5  (keeps the breathing)
    fcs = fcurves(act)
    for nme in bones:
        fq = sorted([f for f in fcs if f.data_path == 'pose.bones["%s"].rotation_quaternion' % nme], key=lambda f: f.array_index)
        if len(fq) != 4:
            continue
        for k in range(len(fq[0].keyframe_points)):
            old = Quaternion([fq[i].keyframe_points[k].co[1] for i in range(4)])
            # breathing = old0^-1 * old(t); bent arms move the hands less for the same rotation, so give the held
            # arms a little more of it (x1.5) to keep the idle alive
            v = old0[nme].inverted() @ old
            ax, ang = v.to_axis_angle()
            nq = new0[nme] @ Quaternion(ax, ang * IDLE_ARM_BREATH)
            if nq.dot(old) < 0: nq.negate()
            for i in range(4):
                fq[i].keyframe_points[k].co[1] = nq[i]
                fq[i].keyframe_points[k].handle_left[1] = nq[i]; fq[i].keyframe_points[k].handle_right[1] = nq[i]
        for f in fq: f.update()
    print("re-posed Idle arms:", ", ".join(bones))


hero.data.pose_position = 'REST'
bpy.context.view_layer.update()
for slot, bone, mw in SOCKETS:
    e = bpy.data.objects.new("SOCKET_" + slot, None)
    bpy.context.scene.collection.objects.link(e)
    e.empty_display_size = 0.05
    e.parent = hero; e.parent_type = 'BONE'; e.parent_bone = bone
    bpy.context.view_layer.update()
    e.matrix_world = mw
    print("socket %-8s on %-12s" % (slot, bone))
hero.data.pose_position = 'POSE'
bpy.context.view_layer.update()

if hero_name in POSES:
    repose_idle(POSES[hero_name])

# lossless textures
import tempfile
_tmp = tempfile.mkdtemp(prefix="aotl_wpn_")
for img in bpy.data.images:
    if img.name.lower().startswith(("color_", "orm_", "normalgl_")):
        path = os.path.join(_tmp, bpy.path.clean_name(img.name) + ".png")
        img.filepath_raw = path; img.file_format = 'PNG'; img.save()
        if img.packed_file: img.unpack(method='REMOVE')
        img.filepath = path; img.source = 'FILE'; img.reload(); img.pack()
# held weapons for the swap system: one GLB each, grip at the origin, +Z (Godot +Y) toward the tip, +X the edge
HELD_DIR = os.path.join(MODELS, "held")
os.makedirs(HELD_DIR, exist_ok=True)
for stem, ho, marks in HELD:
    bpy.ops.object.select_all(action='DESELECT')
    ho.select_set(True)
    for mn, pt in marks.items():
        m = bpy.data.objects.new(mn, None); bpy.context.scene.collection.objects.link(m)
        m.parent = ho; m.location = pt; m.select_set(True)
    bpy.context.view_layer.objects.active = ho
    path = os.path.join(HELD_DIR, stem + "_held.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_animations=False)
    print("wrote", path)
for stem, ho, marks in HELD:          # exported; keep them out of the hero scene
    for c in list(ho.children): bpy.data.objects.remove(c, do_unlink=True)
    bpy.data.objects.remove(ho, do_unlink=True)
bpy.ops.object.select_all(action='DESELECT')
for o in bpy.context.view_layer.objects:
    if (o == hero or o.parent == hero) and not o.name.endswith("_held"):
        o.select_set(True)
bpy.ops.export_scene.gltf(filepath=out_glb, export_format='GLB', use_selection=True, export_apply=False,
                          export_animations=True, export_animation_mode='ACTIONS', export_force_sampling=True)
bpy.ops.wm.save_as_mainfile(filepath=out_blend, compress=True)
print("wrote", out_glb)
