# Paint gamepass logo. Run on a COPY of PupPickup.blend:
#   blender --background pup.blend --python build.py -- <out.png> <size> <samples> <body colour hex>
import bpy, bmesh, math, os, random, sys
import numpy as np
from mathutils import Vector, Matrix

args = sys.argv[sys.argv.index('--') + 1:]
OUT, RES, SPP, BODY = args[0], int(args[1]), int(args[2]), args[3]
random.seed(7)
S = bpy.context.scene
for n in ('PreviewGround', 'PreviewSun'):
    o = bpy.data.objects.get(n)
    if o:
        bpy.data.objects.remove(o)
for im in bpy.data.images:
    if 'Trees' in im.filepath:
        im.filepath = r'C:\Users\eknoo\OneDrive\Documents\GitHub\Roblox-Lumber-Game\Assets\Trees\palette.png'
        im.reload()


def lin(h):
    h = h.lstrip('#')
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4) for x in c] + [1]


def mat(name, h, rough=.25, coat=1.0, metal=0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = [n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'][0]
    b.inputs['Base Color'].default_value = lin(h)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Coat Weight'].default_value = coat
    b.inputs['Coat Roughness'].default_value = .05
    b.inputs['Metallic'].default_value = metal
    return m


# --- truck: only the parts the game recolours get the new paint
body = mat('BodyNew', BODY, .35)
for k in ('Body_Paint', 'Hood', 'Tailgate', 'Door_L', 'Door_R'):
    o = bpy.data.objects['PupPickup_' + k]
    o.data.materials.clear()
    o.data.materials.append(body)
for k in ('Wheel_FL', 'Wheel_FR'):
    o = bpy.data.objects['PupPickup_' + k]
    o.rotation_mode = 'XYZ'
    o.rotation_euler.z += math.radians(14)

C = {'red': '#E0202B', 'orange': '#F57A12', 'yellow': '#FFC40D', 'green': '#4DB52B',
     'blue': '#1478E0', 'purple': '#6A2BC2', 'pink': '#EC2F86', 'cyan': '#12B4D6'}
M = {k: mat('P_' + k, v, .18) for k, v in C.items()}

# --- camera
cam = S.camera
cam.data.type = 'PERSP'
cam.data.lens = 73
cam.data.sensor_width = 36
cam.data.sensor_fit = 'HORIZONTAL'
cam.data.shift_x = cam.data.shift_y = 0
tgt = Vector((0.2, 0.7, 4.55))
az, el, D = math.radians(40), math.radians(13), 37
cam.location = tgt + D * Vector((math.sin(az) * math.cos(el), math.cos(az) * math.cos(el), math.sin(el)))
cam.rotation_mode = 'QUATERNION'
cam.rotation_quaternion = (tgt - cam.location).to_track_quat('-Z', 'Y')
R = cam.rotation_quaternion.to_matrix()
rx, uy, bz = R.col[0].copy(), R.col[1].copy(), R.col[2].copy()
half = D * 18 / 73


def P(u, v, d=0):
    """Picture position (-1..1) at depth d toward the camera."""
    k = (D - d) / D
    return tgt + rx * u * half * k + uy * v * half * k + bz * d


def meta(name, color, els, res=.09, flat=None):
    mb = bpy.data.metaballs.new(name)
    mb.resolution = mb.render_resolution = res
    mb.threshold = .3
    o = bpy.data.objects.new(name, mb)
    S.collection.objects.link(o)
    for p, r in els:
        e = mb.elements.new()
        e.co = p
        e.radius = r * 1.55
        e.stiffness = 2
    if flat:
        o.scale = (1, 1, flat)
    mb.materials.append(M[color])
    return o


# --- rainbow stream from the nozzle over the truck
NZ = (.50, .50)


def bez(a, b, c, d, t):
    return a * (1 - t) ** 3 + 3 * b * t * (1 - t) ** 2 + 3 * c * t * t * (1 - t) + d * t ** 3


for i, c in enumerate(['red', 'orange', 'yellow', 'green', 'blue', 'purple']):
    f = i / 5
    a, b = Vector(NZ), Vector((.22, .86 - .24 * f))
    cc = Vector((-.40 + .16 * f, 1.12 - .44 * f))
    end = Vector((-.80 + .42 * f, .30 + .10 * f + (.07 if i % 2 else 0)))
    if i == 5:
        end = Vector((-.30, .50))
    els, n = [], 70
    for j in range(n):
        t = j / (n - 1)
        q = bez(a, b, cc, end, t)
        r = .10 + .40 * min(1, t * 2.2) ** .8 * (1 - .55 * max(0, t - .55) / .45)
        r *= 1 + (.06 + .16 * t) * math.sin(t * 19 + i * 1.9)
        els.append((P(q.x, q.y, -5.5 - .1 * i), r))
    els.append((P(end.x - .006, end.y - .02, -5.5), .37))
    meta('Band' + c + 'A', c, els, .10)
    for j in range(3 if i < 2 else 0):
        t = random.uniform(.35, 1)
        q = bez(a, b, cc, end, t)
        out = random.uniform(.10, .15) + (.06 if i else 0)
        r = random.uniform(.10, .24)
        u, v = q.x + random.uniform(-.05, .05), q.y + out
        meta('Drop%s%s' % (c, 'ABCDE'[j]), c, [(P(u, v, -4.5), r), (P(u + .016, v + .004, -4.5), r * .62),
                                              (P(u + .03, v + .007, -4.5), r * .35)], .06)
for j in range(0):
    c = random.choice(list(C))
    t, ang = random.uniform(.06, .34), math.radians(random.uniform(186, 214))
    u, v = NZ[0] + math.cos(ang) * t, NZ[1] + math.sin(ang) * t * .8
    r = .05 + .42 * t * random.uniform(.5, 1.2)
    dx, dy = math.cos(ang) * .02, math.sin(ang) * .016
    meta('Mist%s%s' % ('ABCDEFG'[j // 8], 'HIJKLMNO'[j % 8]), c,
         [(P(u, v, -4), r), (P(u - dx, v - dy, -4), r * .6), (P(u - 2 * dx, v - 2 * dy, -4), r * .35)], .05)

# --- puddle: wedges of colour with rounded fingers
front = math.degrees(math.atan2(math.cos(az), math.sin(az)))
for i, c in enumerate(['pink', 'purple', 'blue', 'green', 'yellow', 'orange', 'red', 'cyan']):
    base = front + (3.5 - i) * 36
    els = []
    for k in range(5):
        an, L = math.radians(base + random.uniform(-20, 20)), random.uniform(.80, 1.08)
        ex = Vector((5.6 * math.cos(an), 9.0 * math.sin(an))) * L
        for j in range(16):
            t = j / 15
            q = ex * (.35 + .65 * t)
            els.append((Vector((q.x, q.y, 0)), 1.15 * (1 - .62 * t) + .12))
        els.append((Vector((ex.x, ex.y, 0)), .80))
    for k in range(2):
        an = math.radians(base + random.uniform(-18, 18))
        q = Vector((6.4 * math.cos(an), 10.1 * math.sin(an))) * random.uniform(1.0, 1.1)
        r = random.uniform(.25, .5)
        if c != 'blue':  # these would touch the picture edge
            els.append((Vector((q.x, q.y, 0)), r))
    meta('Pud' + c, c, els, .14, flat=.20).location.z = .012 * i


# --- drops flung outward, fat end first
def drop(name, c, u, v, r, bend=.5, d=-5):
    an = math.atan2(v - .05, u)
    p, a, els = Vector((u, v)), an + math.pi, []
    for j in range(12):
        t = j / 11
        els.append((P(p.x, p.y, d), r * (1 - .86 * t ** .7)))
        p = p + Vector((math.cos(a), math.sin(a))) * r / half * .24
        a += bend / 11
    meta(name, c, els, .07)


for name, c, u, v, r, bend in (
        ('DrA', 'cyan', -.84, .16, .60, 1.4), ('DrB', 'yellow', -.88, -.10, .42, -1.2), ('DrC', 'pink', -.80, .40, .34, 1.0),
        ('DrD', 'purple', -.91, .30, .20, .8), ('DrE', 'red', -.90, -.30, .30, 1.2), ('DrF', 'green', -.74, .02, .20, -.8),
        ('DrG', 'cyan', .87, -.12, .42, -1.2), ('DrH', 'pink', .82, .10, .28, 1.0), ('DrI', 'orange', .84, -.40, .30, 1.0),
        ('DrJ', 'green', .76, -.02, .18, -.8), ('DrK', 'red', -.50, .82, .20, .8), ('DrL', 'orange', -.10, .88, .22, .7)):
    drop(name, c, u, v, r, bend)
for o in S.objects:
    if o.type == 'META' and not o.name.startswith('Pud'):
        o.visible_shadow = False
# --- spray gun (local x = toward the nozzle, z = up)
am, bk, st = mat('GunAmber', '#F2A21B', .3, .6), mat('GunBlack', '#25272B', .45, .3), mat('GunSteel', '#9AA1A8', .3, .2, .9)
gun = bpy.data.objects.new('Gun', None)
S.collection.objects.link(gun)


def fin(o, m, bev):
    o.data.materials.clear()
    o.data.materials.append(m)
    b = o.modifiers.new('b', 'BEVEL')
    b.width, b.segments, b.limit_method = bev, 2, 'ANGLE'
    o.parent = gun


def cyl(m, a, b, r1, r2=None, v=20, bev=.05):
    a, b = Vector(a), Vector(b)
    bpy.ops.mesh.primitive_cone_add(vertices=v, radius1=r1, radius2=r1 if r2 is None else r2,
                                    depth=(b - a).length, location=(a + b) / 2)
    o = bpy.context.object
    o.rotation_mode = 'QUATERNION'
    o.rotation_quaternion = (b - a).to_track_quat('Z', 'Y')
    fin(o, m, bev)


def prism(m, pts, w, bev=.08):
    me, n = bpy.data.meshes.new('pr'), len(pts)
    me.from_pydata([(x, -w / 2, z) for x, z in pts] + [(x, w / 2, z) for x, z in pts], [],
                   [list(range(n)), list(range(2 * n - 1, n - 1, -1))]
                   + [[i, i + n, (i + 1) % n + n, (i + 1) % n] for i in range(n)])
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new('pr', me)
    S.collection.objects.link(o)
    fin(o, m, bev)


cyl(bk, (-.1, 0, 0), (.45, 0, 0), .34)
cyl(st, (.45, 0, 0), (.62, 0, 0), .24, .14)
cyl(bk, (.30, 0, 0), (.42, 0, 0), .42)
cyl(am, (-1.75, 0, 0), (-.1, 0, 0), .27)
cyl(bk, (-2.1, 0, 0), (-1.75, 0, 0), .20)
cyl(st, (-.72, 0, .2), (-.72, 0, .62), .15)
cyl(am, (-.72, 0, .55), (-.72, 0, .95), .28, .62, 24)
cyl(am, (-.72, 0, .95), (-.72, 0, 2.0), .62, .66, 24)
cyl(bk, (-.72, 0, 2.0), (-.72, 0, 2.28), .72, None, 24)
prism(am, [(-1.15, -.1), (-1.75, -.1), (-2.25, -2.1), (-1.65, -2.2)], .42)
prism(st, [(-.95, -.15), (-.78, -.15), (-.92, -.7), (-1.08, -1.3), (-1.2, -1.25), (-1.08, -.7)], .2, .03)
prism(am, [(-.42, -.2), (-.56, -.2), (-.72, -1.35), (-1.72, -1.78), (-1.68, -1.62), (-.88, -1.25)], .14, .03)
cyl(st, (-1.95, 0, -2.1), (-2.0, 0, -2.4), .15)
cu = bpy.data.curves.new('hose', 'CURVE')
cu.dimensions, cu.bevel_depth = '3D', .13
sp = cu.splines.new('BEZIER')
sp.bezier_points.add(2)
for bp, co in zip(sp.bezier_points, [(-2.0, 0, -2.35), (-2.6, 0, -3.3), (-4.6, 0, -3.6)]):
    bp.co = co
    bp.handle_left_type = bp.handle_right_type = 'AUTO'
h = bpy.data.objects.new('hose', cu)
S.collection.objects.link(h)
cu.materials.append(bk)
h.parent = gun
X = (-rx * math.cos(math.radians(12)) + uy * math.sin(math.radians(12)) + bz * .28).normalized()
Z = (uy - X * uy.dot(X)).normalized()
Y = Z.cross(X)
gun.matrix_world = (Matrix.Translation(P(NZ[0] + .055, NZ[1] - .01, -4.6))
                    @ Matrix((X, Y, Z)).transposed().to_4x4() @ Matrix.Scale(1.05, 4))

# --- ground that only catches shadow, lights
bpy.ops.mesh.primitive_plane_add(size=300, location=(0, 0, -.01))
bpy.context.object.is_shadow_catcher = True


def area(loc, e, size, col=(1, 1, 1)):
    l = bpy.data.lights.new('a', 'AREA')
    l.energy, l.size, l.color = e, size, col
    o = bpy.data.objects.new('a', l)
    S.collection.objects.link(o)
    o.location = loc
    o.rotation_mode = 'QUATERNION'
    o.rotation_quaternion = (Vector((0, 0, 2.5)) - Vector(loc)).to_track_quat('-Z', 'Y')


area(P(-.9, 1.5, 22), 6500, 7, (1, .96, .9))
area(P(1.5, .7, 10), 1800, 10, (.9, .95, 1))
area(P(-.6, 1.6, -16), 5000, 8)
w = S.world or bpy.data.worlds.new('w')
S.world = w
w.use_nodes = True
bg = [n for n in w.node_tree.nodes if n.type == 'BACKGROUND'][0]
for l in list(bg.inputs['Color'].links):
    w.node_tree.links.remove(l)
bg.inputs['Color'].default_value = (1, .97, .92, 1)
bg.inputs['Strength'].default_value = .5

# --- render, then lay it over the cream background
S.render.engine = 'CYCLES'
pr = bpy.context.preferences.addons['cycles'].preferences
pr.compute_device_type = 'HIP'
pr.get_devices()
for d in pr.devices:
    d.use = d.type == 'HIP'
S.cycles.device = 'GPU'
S.cycles.samples = SPP
S.cycles.use_denoising = True
S.render.film_transparent = True
S.view_settings.view_transform = 'Standard'
S.view_settings.look = 'None'
S.render.resolution_x = S.render.resolution_y = RES
S.render.resolution_percentage = 100
S.render.image_settings.file_format = 'OPEN_EXR'
S.render.image_settings.color_mode = 'RGBA'
raw = OUT[:-4] + '_raw.exr'
S.render.filepath = raw
bpy.ops.render.render(write_still=True)

im = bpy.data.images.load(raw)
px = np.empty(RES * RES * 4, np.float32)
im.pixels.foreach_get(px)
px = px.reshape(RES, RES, 4)
yy, xx = np.mgrid[0:RES, 0:RES] / (RES - 1) * 2 - 1
t = np.clip(np.hypot(xx, yy - .1) / 1.4, 0, 1)[..., None] ** 1.6
back = (np.array([255, 243, 214]) / 255 * (1 - t) + np.array([243, 214, 160]) / 255 * t) ** 2.2
al = px[..., 3:4]
v = np.clip(px[..., :3] + back * (1 - al), 0, 1)  # EXR is linear and already multiplied by alpha
px[..., :3] = np.where(v <= .0031308, v * 12.92, 1.055 * v ** (1 / 2.4) - .055)
px[..., 3] = 1
out = bpy.data.images.new('out', RES, RES)
out.pixels.foreach_set(px.astype(np.float32).ravel())
out.filepath_raw = OUT
out.file_format = 'PNG'
out.save()
print('@@done')
