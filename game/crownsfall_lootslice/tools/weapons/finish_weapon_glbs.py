"""Finish the Tripo weapon GLBs in models/weapons (free): lossless PNG textures, and the A1 longsword blade flats
recoloured from gold to white steel to match the approved concept (gold edges and the engraved centre strip kept).

python finish_weapon_glbs.py -- <models/weapons dir>
"""
import bpy, sys, os, tempfile
import numpy as np

argv = sys.argv[sys.argv.index("--") + 1:]
D = argv[0]
tmp = tempfile.mkdtemp(prefix="aotl_wpn_")


def to_png(img):
    path = os.path.join(tmp, bpy.path.clean_name(img.name) + ".png")
    img.filepath_raw = path; img.file_format = 'PNG'; img.save()
    if img.packed_file:
        img.unpack(method='REMOVE')
    img.filepath = path; img.source = 'FILE'; img.reload(); img.pack()


def fill_tri(mask, a, b, c):
    H, W = mask.shape
    x0 = max(int(min(a[0], b[0], c[0])) - 1, 0); x1 = min(int(max(a[0], b[0], c[0])) + 2, W)
    y0 = max(int(min(a[1], b[1], c[1])) - 1, 0); y1 = min(int(max(a[1], b[1], c[1])) + 2, H)
    if x1 <= x0 or y1 <= y0:
        return
    ys, xs = np.mgrid[y0:y1, x0:x1] + 0.5
    d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(d) < 1e-9:
        return
    l1 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / d
    l2 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / d
    l3 = 1 - l1 - l2
    e = -0.02
    mask[y0:y1, x0:x1] |= (l1 >= e) & (l2 >= e) & (l3 >= e)


def whiten_blade(o):
    """Faces on the blade (30-96% of the length), between the centre strip and the edge, get their texels
    desaturated + lifted to pale steel."""
    me = o.data
    img = next(n.image for n in o.data.materials[0].node_tree.nodes if n.type == 'TEX_IMAGE' and n.image.name.lower().startswith("color_"))
    W, H = img.size
    px = np.array(img.pixels[:], dtype=np.float32).reshape(H, W, 4)
    zs = [v.co.z for v in me.vertices]; z0, z1 = min(zs), max(zs); L = z1 - z0
    # blade half-width per height band
    bands = 60
    hw = np.zeros(bands)
    for v in me.vertices:
        b = min(bands - 1, int((v.co.z - z0) / L * bands))
        hw[b] = max(hw[b], abs(v.co.y))
    mask = np.zeros((H, W), dtype=bool)
    uv = me.uv_layers.active.data
    n = 0
    for p in me.polygons:
        cz = (p.center.z - z0) / L
        if not (0.30 < cz < 0.96):
            continue
        b = min(bands - 1, int(cz * bands))
        r = abs(p.center.y) / max(hw[b], 1e-6)
        if not (0.28 < r < 0.80) or abs(p.normal.x) < 0.5:      # flat faces of the blade only
            continue
        pts = [(uv[li].uv[0] * W, uv[li].uv[1] * H) for li in p.loop_indices]   # Blender rows start at the bottom
        for k in range(1, len(pts) - 1):
            fill_tri(mask, pts[0], pts[k], pts[k + 1])
        n += 1
    rgb = px[..., :3]
    lum = rgb.max(axis=2, keepdims=True)
    sat = lum - rgb.min(axis=2, keepdims=True)
    gold = (rgb[..., 0:1] > rgb[..., 2:3] * 1.25) & (sat > 0.12)
    steel = np.clip(0.55 + 0.5 * lum, 0, 1) * np.array([0.93, 0.94, 0.97], dtype=np.float32)
    sel = mask[..., None] & gold
    rgb[:] = np.where(sel, steel, rgb)
    img.pixels[:] = px.ravel()
    print("whitened blade texels", int(sel.sum()), "from", n, "faces")


for f in sorted(os.listdir(D)):
    if not f.endswith(".glb"):
        continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(D, f))
    o = [x for x in bpy.context.scene.objects if x.type == 'MESH'][0]
    if f.startswith("a1_"):
        whiten_blade(o)
    for img in bpy.data.images:
        to_png(img)
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(D, f), export_format='GLB', use_selection=True)
    print("png textures:", f)
