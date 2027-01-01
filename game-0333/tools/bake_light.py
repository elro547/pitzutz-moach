"""Path-traces the bounced light of the level into two small 3D volumes (ambient cubes).
1. godot --headless --path . res://bake_export.tscn -- /tmp/bake
2. python tools/bake_light.py /tmp/bake [rays]
Every probe stores, for six directions, the light arriving from there: one channel for
each lamp group indoors (so switches still work), and colour for what is always on."""
import sys, json, os, time
import numpy as np
from PIL import Image
from embreex import rtcore_scene as rt
from embreex.mesh_construction import TriangleMesh
D = sys.argv[1]; RAYS = int(sys.argv[2]) if len(sys.argv) > 2 else 192
GROUPS = ['living', 'kitchen', 'hall', 'bedroom']
t0 = time.time()
V = np.fromfile(f'{D}/tris.f32', '<f4').reshape(-1, 3, 3); M = np.fromfile(f'{D}/mat.i32', '<i4'); S = json.load(open(f'{D}/scene.json'))
ok = np.linalg.norm(np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]), axis=1) > 1e-9; V, M = V[ok], M[ok]
lin = lambda c: np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
tex = {}
def avg(p):
    if p not in tex:
        f = p.replace('res://', ''); tex[p] = lin(np.asarray(Image.open(f).convert('RGB').resize((32, 32))).astype(float) / 255).mean((0, 1)) if os.path.exists(f) else np.array([.3, .3, .3])
    return tex[p]
ALB = np.array([lin(np.array(m['c'])) * (avg(m['t']) if m['t'] else 1) for m in S['mats']]).clip(0, .9).astype('f4')
N = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); N /= np.linalg.norm(N, axis=1, keepdims=True); N = -N.astype('f4')   # the engine winds triangles clockwise
scene = rt.EmbreeScene(); mesh = TriangleMesh(scene, V)
print('scene', len(V), round(time.time() - t0, 1), flush=True)
AX = np.array([[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]], 'f4')
def direct(P, n, lights):
    """Godot's own falloff, with shadows. Returns irradiance as Godot shades it (albedo * this)."""
    E = np.zeros((len(P), 3), 'f4')
    for l in lights:
        if l['k'] == 'sun': d = np.repeat(-np.array([l['d']], 'f4'), len(P), 0); dist = np.full(len(P), 60., 'f4'); att = np.ones(len(P), 'f4')
        else:
            d = np.array(l['p'], 'f4') - P; dist = np.linalg.norm(d, axis=1); d /= dist[:, None] + 1e-6; nd = (dist / l['r']) ** 4; att = np.maximum(1 - nd, 0) ** 2 * np.maximum(dist, .05) ** -l['a']
            if l['k'] == 'spot': c = -(d @ np.array(l['d'], 'f4')); cut = np.cos(np.radians(l['angle'])); att *= (1 - np.maximum((1 - c) / (1 - cut), 1e-4) ** 1).clip(0)
        w = att * np.einsum('ij,ij->i', n, d).clip(0) * l['e']; k = np.where(w > 1e-4)[0]
        if not len(k): continue
        o = P[k] + n[k] * .012; hit = scene.run(o.astype('f4'), d[k].astype('f4'), output=1); vis = (hit['primID'] < 0) | (hit['tfar'] > dist[k] - .09)
        E[k] += (w[k] * vis)[:, None] * np.array(l['c'], 'f4')
    return E
def fib(n, seed):
    i = np.arange(n) + .5; ph = np.pi * (1 + 5 ** .5) * i + seed; z = 1 - 2 * i / n; r = np.sqrt(1 - z * z); return np.stack([r * np.cos(ph), z, r * np.sin(ph)], 1).astype('f4')
def sample(vol, lo, step, P, n):
    """Trilinear lookup of an ambient cube volume: vol[6, z, y, x, c]."""
    q = ((P + n * step * .6 - lo) / step); sh = np.array(vol.shape[3:0:-1]); q = q.clip(0, sh - 1.001); i = q.astype(int); f = (q - i).astype('f4'); out = np.zeros((len(P), vol.shape[-1]), 'f4')
    for a in range(3):
        side = a * 2 + (n[:, a] < 0); w = n[:, a] ** 2
        for c in range(8):
            o = np.array([c & 1, c >> 1 & 1, c >> 2 & 1]); ww = np.prod(np.where(o, f, 1 - f), 1) * w; j = i + o; out += vol[side, j[:, 2], j[:, 1], j[:, 0]] * ww[:, None]
    return out
def bake(name, lo, hi, step, groups, rays, mask):
    lo, hi = np.array(lo, 'f4'), np.array(hi, 'f4'); nx, ny, nz = np.ceil((hi - lo) / step).astype(int) + 1
    zz, yy, xx = np.meshgrid(np.arange(nz), np.arange(ny), np.arange(nx), indexing='ij'); P = (lo + np.stack([xx, yy, zz], -1).reshape(-1, 3) * step).astype('f4')
    use = np.where(mask(P))[0]; dirs = fib(rays, 0); cw = np.maximum(dirs @ AX.T, 0); cw /= cw.sum(0)
    tri = np.empty((len(use), rays), 'i4'); far = np.empty((len(use), rays), 'f4')
    for a in range(0, len(use), 4096):
        u = use[a:a + 4096]; h = scene.run(np.repeat(P[u], rays, 0), np.tile(dirs, (len(u), 1)), output=1); tri[a:a + 4096] = h['primID'].reshape(-1, rays); far[a:a + 4096] = h['tfar'].reshape(-1, rays)
    hit = tri >= 0; n = N[tri]; back = np.einsum('ijk,jk->ij', n, dirs) > 0
    # a probe that mostly sees the backs of walls is inside something
    inside = ((back & hit).mean(1) > .3) | ((hit & (far < .03)).mean(1) > .3); n = np.where(back[..., None], -n, n); print(name, (nx, ny, nz), 'probes', len(use), 'inside', int(inside.sum()), round(time.time() - t0, 1), flush=True)
    HP = P[use][:, None] + dirs[None] * np.where(hit, far, 0)[..., None]; flat = hit.ravel(); hp, hn, ha = HP.reshape(-1, 3)[flat].astype('f4'), n.reshape(-1, 3)[flat], ALB[M[tri.ravel()[flat]]]
    out = []
    for g in groups:
        L = [l for l in S['lights'] if l['g'] == g]; E0 = direct(hp, hn, L); vol = np.zeros((6, nz, ny, nx, 3), 'f4')
        for b in range(5):
            E = E0 if b == 0 else E0 + sample(vol, lo, step, hp, hn); R = np.zeros((len(use) * rays, 3), 'f4'); R[flat] = E * ha
            if g == 'always': R[~flat] = np.array([.0035, .0042, .0065]) * np.clip(dirs[None, :, 1].repeat(len(use), 0).ravel()[~flat] + .3, 0, 1)[:, None]
            I = np.einsum('prc,rs->spc', R.reshape(len(use), rays, 3), cw); good = ~inside; flatv = np.zeros((6, nz * ny * nx, 3), 'f4'); known = np.zeros(nz * ny * nx, bool); known[use[good]] = True
            for s in range(6): flatv[s, use[good]] = I[s][good]
            # probes buried in a wall borrow from the side that this direction faces
            strides = [1, -1, nx, -nx, nx * ny, -nx * ny]
            for s in range(6):
                kn = known.copy()
                for r in range(3):
                    bad = np.where(~kn)[0]; src = bad + strides[s]; v = (src >= 0) & (src < len(kn)); v[v] &= kn[src[v]]; flatv[s, bad[v]] = flatv[s, src[v]]; kn[bad[v]] = True
                for r in range(2):
                    for st in strides:
                        bad = np.where(~kn)[0]; src = bad + st; v = (src >= 0) & (src < len(kn)); v[v] &= kn[src[v]]; flatv[s, bad[v]] = flatv[s, src[v]]; kn[bad[v]] = True
            vol = flatv.reshape(6, nz, ny, nx, 3)
        out.append(vol); print(' ', g, 'mean', vol.mean().round(5), 'max', vol.max().round(3), round(time.time() - t0, 1), flush=True)
    return out, (int(nx), int(ny), int(nz)), lo
os.makedirs('assets/light', exist_ok=True); meta = {}
def put(name, a, size, lo, step, extra={}):
    a.astype('<f2').tofile(f'assets/light/{name}.bin'); meta[name] = {'size': size, 'lo': [float(x) for x in lo], 'step': step, **extra}
inb = lambda P: (P[:, 0] > 2.7) | (P[:, 1] > 5.7)
v, sz, lo = bake('inside', (-6.2, -.15, -10.25), (6.2, 9.0, 0.05), .24, GROUPS + ['always'], RAYS, inb)
LUM = np.array([.2126, .7152, .0722]); tint = []
rgba = np.zeros(v[0].shape[:4] + (4,), 'f4')
for i in range(4): c = v[i].reshape(-1, 3).sum(0); c = c / max(1e-9, c @ LUM); tint.append([float(x) for x in c]); rgba[..., i] = v[i] @ LUM
put('inside_rooms', rgba, sz, lo, .24, {'tint': tint}); put('inside_always', np.concatenate([v[4], np.ones(v[4].shape[:4] + (1,))], -1), sz, lo, .24)
v, sz, lo = bake('outside', (-43, -.4, -13), (43, 13, 16), 1.0, ['always'], RAYS * 2, lambda P: P[:, 1] > -.5)
put('outside', np.concatenate([v[0], np.ones(v[0].shape[:4] + (1,))], -1), sz, lo, 1.0)
v, sz, lo = bake('shop', (-2.9, -.15, 13.0), (3.5, 3.45, 18.5), .24, ['always'], RAYS, lambda P: P[:, 1] > -1)
put('shop', np.concatenate([v[0], np.ones(v[0].shape[:4] + (1,))], -1), sz, lo, .24)
json.dump(meta, open('assets/light/light.json', 'w')); print('done', round(time.time() - t0), 's')
