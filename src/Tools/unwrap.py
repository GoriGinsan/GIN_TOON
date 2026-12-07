"""Manko layer, unwrap mode: a low-distortion unwrap of the crotch of each body and the table that tells the shader
where each vertex of the body lies in that unwrap.

usage: unwrap.py <folder with bodies.pkl> <out folder> [body id ...]      (needs numpy, scipy, Pillow)

bodies.pkl: a pickled dict, body id -> dict with P (n,3 vertex positions of the body mesh in metres, in the order of
the mesh), uv0 (n,2), tri (m,3 vertex numbers), gw (n: the vertex's summed skin weight on the genital bones) and name.

Per body:
  <id>_unwrap_guide.png   2048x2048, shaded relief + wire + labels: paint on this layout
  <id>_unwrap_wire.png    wire only, transparent
  <id>_unwrap_map.png     the vertex table for the shader (MankoWarp). Never edit or resize it.
  unwrap.json             numbers of all bodies (distortion, islands, check of the table)

Vertex table: 256 texels wide, four blocks of Hb rows above each other (Hb a power of two, 256 x Hb > vertices).
Vertex i of the body mesh sits at x = i % 256, y = i / 256 of each block, y counted from the bottom of the picture
(Unity's texel rows). All alpha 255.
  block 0  coordinate A in the picture, 12 bits per axis: R = x high 8, G = y high 8, B = x low 4 | y low 4 (y up)
  block 1  coordinate B, same packing
  block 2  R = distance from the outer border of the patch (255 = FADE or more), G = selector (1 = main island,
           128 = on the rim of a pocket, 255 = inside a pocket), B = 255 for a vertex of the patch
  block 3  the vertex's own place in the fixed rectangle of the body UV (centre .1565/.552, size .09 x .18), same
           packing as A: the shader compares it with the UV it gets, so a table of another body shows nothing
The last texel of the picture (top right corner in Unity's count: x 255, y 4 Hb - 1) is the marker (128,128,128),
from which the shader sees whether the picture was loaded as sRGB.
A triangle takes B where the interpolated selector is above 0 (the triangles of a pocket, which all have a vertex
inside it), otherwise A. A vertex on a rim has both: A in the main island, B in the pocket. So the cut between
the islands is exact, as with a real second UV channel.
"""
import sys, pickle, json, re, numpy as np
from pathlib import Path
import unwrap_lib as ul
from scipy.sparse.csgraph import dijkstra
from scipy.spatial import cKDTree
from PIL import Image, ImageDraw, ImageFont
sys.stdout.reconfigure(encoding='utf-8')

RECT_LO = np.array([.1565 - .045, .552 - .09]); RECT_SIZE = np.array([.09, .18])
MARGIN = .03          # how far around the genital vertices the patch reaches (mesh units, about metres)
FADE = .015           # distance from the outer border over which the stored cover rises to 1
TAU = .5              # a part whose conformal scale falls below TAU x median is a pocket (a tube) and gets its own island
POCKET_MIN_AREA = 1.5e-4
GUIDE = 2048; SS = 2
PX_PER_CM = 100       # scale of the layout in a 2048 picture (smaller only if a body does not fit)
ANCHOR = (.36, .5)    # where the middle of the genital vertices lies in the picture (x, y up)
FONT = 'C:/Windows/Fonts/meiryo.ttc'


def slug(g): return re.sub(r'[^A-Za-z0-9]+', '_', g).strip('_')


def select_region(X, T, at, gw, tri):
    inrect = ((at[tri] > .01) & (at[tri] < .99)).all(2).all(1)
    core = np.unique(T[(gw[tri] >= .35).any(1)])
    G = ul.edge_graph(X, T[inrect]); dist = dijkstra(G, directed=False, indices=core, min_only=True)
    sel = inrect & (dist[T] <= MARGIN).all(1)
    comp = ul.face_components(T[sel]); keep = np.zeros(len(T), bool); keep[np.where(sel)[0][comp == np.bincount(comp).argmax()]] = True
    rest = np.where(inrect & ~keep)[0]
    if len(rest):
        rc = ul.face_components(T[rest]); outer = set(ul.boundary_loops(T[inrect])[0])
        for c in range(rc.max() + 1):
            f = rest[rc == c]
            if not (set(T[f].ravel()) & outer): keep[f] = True         # a hole (the far end of a tube): keep it
    return keep


def flatten(X, Tl, pins):
    """Conformal start (LSCM); if that has flipped triangles, the guaranteed Tutte start. Then SLIM."""
    U = ul.lscm(X, Tl, pins); start = 'lscm'
    _, _, det, _ = ul.distortion(X, Tl, U)
    if (det < 0).mean() > .5: U[:, 0] *= -1; det = -det
    if (det <= 0).any():
        U = ul.tutte(X, Tl); start = 'tutte'; _, _, det, _ = ul.distortion(X, Tl, U)
        if (det < 0).mean() > .5: U[:, 0] *= -1; det = -det
        if (det <= 0).any(): raise RuntimeError('no flip-free start (%d flipped)' % int((det <= 0).sum()))
    log = []; U = ul.slim(X, Tl, U, 60 if start == 'lscm' else 150, log)
    return U, [start] + log


def island_stats(X, Tl, U):
    s1, s2, det, area = ul.distortion(X, Tl, U); sc = np.sqrt(np.abs(det))
    q = ul.weighted_quantile(sc, area, [.02, .5, .98]); r = ul.weighted_quantile(s1 / np.maximum(s2, 1e-12), area, [.5, .9, .98])
    return dict(triangles=int(len(Tl)), area_cm2=round(float(area.sum()) * 1e4, 2), flips=int(min((det <= 0).sum(), (det >= 0).sum())),
                length_scale_2_50_98=[round(v, 3) for v in q], stretch_ratio_50_90_98=[round(v, 3) for v in r])


def build(guid, d, out):
    P, uv, tri, gw = d['P'], d['uv0'], d['tri'], d['gw']
    w, rep = ul.weld(P); X = P[rep]; T = w[tri]; at = (uv - RECT_LO) / RECT_SIZE
    keep = select_region(X, T, at, gw, tri); faces = np.where(keep)[0]; Tr = T[faces]
    assert ul.euler(Tr) == 1, 'patch is not a disk'
    loop = np.array(ul.boundary_loops(Tr)[0]); mid = loop[np.abs(X[loop, 0]) < .004]
    front, back = int(mid[np.argmax(X[mid, 2])]), int(mid[np.argmin(X[mid, 2])])
    U0 = ul.lscm(X, Tr, ((back, (0, 0)), (front, (0, 1))))
    _, _, det, area = ul.distortion(X, Tr, U0); sc = np.sqrt(np.abs(det)); sc /= ul.weighted_quantile(sc, area, [.5])[0]
    # pockets
    low = sc < TAU; pocket_of = -np.ones(len(Tr), int); pockets = []
    if low.any():
        c = ul.face_components(Tr[low]); li = np.where(low)[0]
        for k in range(c.max() + 1):
            f = li[c == k]
            if area[f].sum() < POCKET_MIN_AREA or ul.euler(Tr[f]) != 1: continue
            # a pocket triangle with all three vertices on the rim could not tell the shader which island it is: it stays in the main island
            while True:
                rim = np.unique(np.array(ul.boundary_edges(Tr[f])[0]).ravel()); allrim = np.isin(Tr[f], rim).all(1)
                if not allrim.any(): break
                f = f[~allrim]
                if not len(f): break
            if not len(f): continue
            cc = ul.face_components(Tr[f]); f = f[cc == np.bincount(cc).argmax()]
            if area[f].sum() >= POCKET_MIN_AREA and ul.euler(Tr[f]) == 1: pocket_of[f] = len(pockets); pockets.append(f)
    # geodesic distance from the outer border, for the baked cover
    G = ul.edge_graph(X, Tr); dborder = dijkstra(G, directed=False, indices=loop, min_only=True)
    islands = []                                                  # (name, faces (index into Tr), triangles (local), X local, U)
    # main island
    fm = np.where(pocket_of < 0)[0]
    cm = ul.face_components(Tr[fm]); fm = fm[cm == np.bincount(cm).argmax()]
    lost = np.setdiff1d(np.where(pocket_of < 0)[0], fm)
    Um, log = flatten(X, Tr[fm], ((back, (0, 0)), (front, (0, 1))))
    # orientation: front (z+) up, viewed from outside (from below): the character's left (x-) on the right
    v = Um[front] - Um[back]; ang = np.arctan2(v[0], v[1]); R = np.array([[np.cos(ang), -np.sin(ang)], [np.sin(ang), np.cos(ang)]]); Um = Um @ R.T
    used = np.unique(Tr[fm])
    if np.corrcoef(Um[used, 0], X[used, 0])[0, 1] > 0: Um[:, 0] *= -1
    islands.append(dict(name='main', faces=fm, T=Tr[fm], X=X, U=Um, origin=None, log=log))
    smain = np.sign(np.median(ul.distortion(X, Tr[fm], Um)[2]))
    for k, f in enumerate(pockets):
        Tp = Tr[f]; vs = np.unique(Tp); loc = -np.ones(len(X), int); loc[vs] = np.arange(len(vs)); Tl = loc[Tp]; Xl = X[vs]
        bl = np.array(ul.boundary_loops(Tl)[0]); far = int(bl[np.argmax(np.linalg.norm(Xl[bl] - Xl[bl[0]], axis=1))])
        Up, log = flatten(Xl, Tl, ((int(bl[0]), (0, 0)), (far, (0, 1))))
        if np.sign(np.median(ul.distortion(Xl, Tl, Up)[2])) != smain: Up[:, 0] *= -1       # same handedness as the main island
        # the belly side of the rim to the top
        top = int(bl[np.argmax(Xl[bl, 2])]); vdir = Up[top] - Up[bl].mean(0)
        ang = np.arctan2(vdir[0], vdir[1]); R = np.array([[np.cos(ang), -np.sin(ang)], [np.sin(ang), np.cos(ang)]]); Up = Up @ R.T
        islands.append(dict(name='pocket', faces=f, T=Tl, X=Xl, U=Up, origin=vs, log=log, z=float(Xl[:, 2].mean())))
    # names of the pockets by their place: the one behind the perineum is the anus
    pk = sorted([i for i in islands if i['name'] == 'pocket'], key=lambda i: -i['z'])
    for i in pk: i['name'] = 'anus' if i['z'] < -.043 else 'vagina'
    if [i['name'] for i in pk].count('vagina') > 1:
        for i in pk[:-1]:
            if i['name'] == 'vagina' and i is not max(pk, key=lambda j: len(j['T'])): i['name'] = 'pocket'
    # layout, the same for every body, so a picture painted for one body lands close on another: 100 px per cm in a
    # 2048 picture, the middle of the genital vertices of the main island at ANCHOR, pockets in a column on the right
    scale = PX_PER_CM * 100 / 2048
    um = np.unique(islands[0]['T']); core_v = um[gw[rep][um] >= .35]
    va = np.zeros(len(X)); _, _, _, a3m = ul.distortion(X, islands[0]['T'], islands[0]['U']); np.add.at(va, islands[0]['T'].ravel(), np.repeat(a3m / 3, 3))
    centre = (islands[0]['U'][core_v] * va[core_v, None]).sum(0) / va[core_v].sum()
    lo, hi = islands[0]['U'][um].min(0) - centre, islands[0]['U'][um].max(0) - centre
    for i in islands[1:]: i['U'] = i['U'] - (i['U'].min(0) + i['U'].max(0)) / 2; i['size'] = i['U'].max(0) - i['U'].min(0)
    pw = max([i['size'][0] for i in islands[1:]] + [0]); gap = .012 / scale
    room_x = (.98 - (pw * scale + .024 if pw else 0)) - .02
    fit = min(1, room_x / ((hi[0] - lo[0]) * scale), .96 / ((hi[1] - lo[1]) * scale), *[.96 / (i['size'][1] * scale) for i in islands[1:]])
    scale *= fit
    at0 = np.array(ANCHOR); right = .02 + room_x
    at0[0] = min(max(at0[0], .02 - lo[0] * scale), right - hi[0] * scale); at0[1] = min(max(at0[1], .02 - lo[1] * scale), .98 - hi[1] * scale)
    islands[0]['uv'] = (islands[0]['U'] - centre) * scale + at0
    y = .98
    for i in islands[1:]:
        i['uv'] = i['U'] * scale + np.array([.98 - pw * scale / 2, y - i['size'][1] * scale / 2]); y -= i['size'][1] * scale + gap * scale
    # per region triangle: three picture coordinates
    tri_uv = np.zeros((len(Tr), 3, 2)); done = np.zeros(len(Tr), bool)
    for i in islands: tri_uv[i['faces']] = i['uv'][i['T']]; done[i['faces']] = True
    # --- vertex table ---
    nv = len(P); Hb = 1
    while 256 * Hb <= nv: Hb *= 2
    A = np.zeros((len(X), 2)); B = np.zeros((len(X), 2)); sel = np.zeros(len(X), int); inpatch = np.zeros(len(X), bool)
    um = np.unique(islands[0]['T']); A[um] = islands[0]['uv'][um]; B[um] = A[um]; sel[um] = 1; inpatch[um] = True
    for i in islands[1:]:
        g = i['origin']; onmain = inpatch[g]                       # rim vertices: also in the main island
        B[g] = i['uv']; A[g[~onmain]] = i['uv'][~onmain]
        rim_local = np.unique(np.array(ul.boundary_edges(i['T'])[0]).ravel()); isrim = np.zeros(len(g), bool); isrim[rim_local] = True
        sel[g] = np.where(isrim, 128, 255); inpatch[g] = True
    cover = np.clip(dborder / FADE, 0, 1); cover[~np.isfinite(cover)] = 0
    # triangles in no island (a small closed piece inside the patch, such as a bead of 48 triangles in GIN Kupaa3): each of
    # their vertices takes the place of the nearest vertex of the main island, so the piece gets the colour around it
    lv = np.setdiff1d(np.unique(Tr[lost]), np.where(inpatch)[0]) if len(lost) else np.array([], int)
    if len(lv):
        near = um[cKDTree(X[um]).query(X[lv])[1]]; A[lv] = A[near]; B[lv] = A[near]; sel[lv] = 1; inpatch[lv] = True; cover[lv] = cover[near]
    def pack(c):
        q = np.clip(np.round(c * 4095), 0, 4095).astype(int)
        return np.stack([q[:, 0] >> 4, q[:, 1] >> 4, ((q[:, 0] & 15) << 4) | (q[:, 1] & 15)], 1).astype(np.uint8)
    ok = inpatch[w] & (at > .004).all(1) & (at < .996).all(1)
    tab = np.zeros((4 * Hb, 256, 4), np.uint8); tab[:, :, 3] = 255; vi = np.arange(nv); x = vi % 256; y = vi // 256
    tab[y, x, :3] = pack(A[w]); tab[y + Hb, x, :3] = pack(B[w])
    tab[y + 2 * Hb, x, 0] = np.round(cover[w] * 255); tab[y + 2 * Hb, x, 1] = sel[w]; tab[y + 2 * Hb, x, 2] = np.where(ok, 255, 0)
    tab[y + 3 * Hb, x, :3] = pack(np.clip(at, 0, 1))
    tab[4 * Hb - 1, 255, :3] = 128
    name = slug(guid)
    Image.fromarray(tab[::-1].copy(), 'RGBA').save(out / f'{name}_unwrap_map.png', optimize=True)   # PNG rows run from the top
    # --- check: what the shader gets at the corners of every triangle of the patch against the unwrap ---
    def unpack(t): t = t.astype(float); return np.stack([t[:, 0] * 16 + np.floor(t[:, 2] / 16), t[:, 1] * 16 + np.mod(t[:, 2], 16)], 1) / 4095
    ft = tri[faces[done]]; flat = ft.ravel(); fx = flat % 256; fy = flat // 256
    a_ = unpack(tab[fy, fx]).reshape(-1, 3, 2); b_ = unpack(tab[fy + Hb, fx]).reshape(-1, 3, 2)
    s_ = ((tab[fy + 2 * Hb, fx, 1].astype(float) - 128) / 127).reshape(-1, 3); v_ = (tab[fy + 2 * Hb, fx, 2] > 127).reshape(-1, 3)
    got = np.where((s_.mean(1) > 0)[:, None, None], b_, a_); err = np.linalg.norm(got - tri_uv[done], axis=2) * 2048
    edges_on_rim = (np.abs(s_) < .01).all(1)
    check = dict(vertices=int(nv), table=[256, 4 * Hb], patch_vertices=int(ok.sum()), triangles=int(done.sum()),
                 corner_error_px_of_2048_max=round(float(err[v_].max()), 3), triangles_with_a_vertex_outside_the_rectangle=int((~v_.all(1)).sum()),
                 pocket_triangles_without_inner_vertex=int((edges_on_rim & (isl_of_tri(islands, len(Tr))[done] > 0)).sum()))
    # --- overlap check: how much of the unwrap is covered twice ---
    N = 1024
    count = raster_count(np.concatenate([i['uv'][i['T']] for i in islands]), N)
    overlap = float((count > 1).sum() / max((count > 0).sum(), 1))
    # --- guides ---
    draw_guides(guid, d['name'], islands, X, Tr, gw, rep, out, name)
    info = dict(id=guid, name=d['name'], file=name, patch_triangles=int(len(Tr)), not_in_any_island=int(len(lost)),
                islands=[dict(name=i['name'], **island_stats(i['X'], i['T'], i['U']), start=i['log'][0], slim_iterations=len(i['log']) - 1) for i in islands],
                picture_px_per_cm_at_2048=round(float(scale * 2048 / 100), 1), overlap_share=round(overlap, 4), table=check)
    return info


def isl_of_tri(islands, n):
    r = np.zeros(n, int)
    for k, i in enumerate(islands): r[i['faces']] = k
    return r


def raster_count(tris, N):
    count = np.zeros((N, N), np.int32)
    for a, b, c in tris * N:
        x0, x1 = int(max(np.floor(min(a[0], b[0], c[0])), 0)), int(min(np.ceil(max(a[0], b[0], c[0])), N - 1))
        y0, y1 = int(max(np.floor(min(a[1], b[1], c[1])), 0)), int(min(np.ceil(max(a[1], b[1], c[1])), N - 1))
        if x1 < x0 or y1 < y0: continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
        den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(den) < 1e-12: continue
        l0 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / den; l1 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / den
        count[y0:y1 + 1, x0:x1 + 1] += ((l0 > 1e-6) & (l1 > 1e-6) & (1 - l0 - l1 > 1e-6))
    return count


LABEL = {'main': ('', ''), 'vagina': ('膣の中', 'inside the vagina'), 'anus': ('肛門の中', 'inside the anus'), 'pocket': ('くぼみの中', 'inside a pocket')}


def draw_guides(guid, title, islands, X, Tr, gw, rep, out, name):
    S_ = GUIDE * SS; font = ImageFont.truetype(FONT, 30 * SS); small = ImageFont.truetype(FONT, 22 * SS)
    g = Image.new('RGB', (S_, S_), (255, 255, 255)); dg = ImageDraw.Draw(g)
    wimg = Image.new('RGBA', (S_, S_), (0, 0, 0, 0)); dw = ImageDraw.Draw(wimg)
    gwv = gw[rep]
    for i in islands:
        Xi, Ti, uvp = i['X'], i['T'], i['uv']
        e1, e2 = Xi[Ti[:, 1]] - Xi[Ti[:, 0]], Xi[Ti[:, 2]] - Xi[Ti[:, 0]]; n = np.cross(e1, e2); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-20)
        mean = n.mean(0); mean /= max(np.linalg.norm(mean), 1e-9)
        shade = np.clip(.5 + .5 * (n @ mean), 0, 1) ** 1.2 if i['name'] == 'main' else np.full(len(Ti), .8)
        orig = i['origin']; gi = gwv[Ti] if orig is None else gwv[orig[Ti]]
        P2 = np.stack([uvp[:, 0] * S_, (1 - uvp[:, 1]) * S_], 1)
        for k, t in enumerate(Ti):
            kk = gi[k].mean(); base = np.array([255, 236, 228]) * (1 - kk) + np.array([255, 196, 190]) * kk
            dg.polygon([tuple(P2[v]) for v in t], fill=tuple(int(c) for c in base * (.45 + .55 * shade[k])))
        for t in Ti:
            pts = [tuple(P2[v]) for v in t] + [tuple(P2[t[0]])]
            dg.line(pts, fill=(70, 60, 90), width=SS); dw.line(pts, fill=(20, 20, 30, 255), width=SS + 1)
        # island outline in red
        for a, b in ul.boundary_edges(Ti)[0]:
            for dr_, col in ((dg, (230, 0, 0)), (dw, (230, 0, 0, 255))): dr_.line([tuple(P2[a]), tuple(P2[b])], fill=col, width=2 * SS)
        if i['name'] != 'main':
            u = np.unique(Ti); x0, y0 = P2[u, 0].min(), P2[u, 1].max()
            lines = ['%s / %s' % LABEL[i['name']], '外側 = 入口、中心 = 奥', 'outer ring = entrance, centre = deepest']
            x0 = min(x0, S_ - 12 * SS - max(dg.textlength(t, font=small) for t in lines))
            for n_, t in enumerate(lines): dg.text((x0, y0 + (6 + 28 * n_) * SS), t, fill=(0, 0, 0), font=small)
    dg.text((16 * SS, 10 * SS), title + '  —  展開図 / unwrap', fill=(0, 0, 0), font=font)
    dg.text((16 * SS, 52 * SS), '↑ おなか側 / belly      左右は下から見た向き / left-right as seen from below', fill=(0, 0, 0), font=small)
    dg.text((16 * SS, (GUIDE - 44) * SS), '↓ おしり側 / back      赤い線の外は体に映りません / outside the red outline = not on the body', fill=(0, 0, 0), font=small)
    g.resize((GUIDE, GUIDE), Image.LANCZOS).save(out / f'{name}_unwrap_guide.png', optimize=True)
    wimg.resize((GUIDE, GUIDE), Image.LANCZOS).save(out / f'{name}_unwrap_wire.png', optimize=True)


if __name__ == '__main__':
    src, out = Path(sys.argv[1]), Path(sys.argv[2]); out.mkdir(parents=True, exist_ok=True)
    bodies = pickle.load(open(src / 'bodies.pkl', 'rb')); want = sys.argv[3:] or list(bodies)
    table = []
    for guid in want:
        try:
            info = build(guid, bodies[guid], out)
            table.append(info)
            print(guid, json.dumps({k: info[k] for k in ('islands', 'picture_px_per_cm_at_2048', 'overlap_share', 'table', 'not_in_any_island')}, ensure_ascii=False))
        except Exception as e:
            table.append(dict(id=guid, error=repr(e))); print(guid, 'FAILED', repr(e))
    json.dump(dict(rect=dict(x=.1565, y=.552, w=.09, h=.18), guide_size=GUIDE, bodies=table),
              open(out / 'unwrap.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
