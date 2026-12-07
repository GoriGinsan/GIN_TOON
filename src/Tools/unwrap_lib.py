"""Low-distortion flattening of a mesh patch: LSCM (conformal) start, ARAP (as rigid as possible) refinement.
Needs numpy and scipy."""
import numpy as np
import scipy.sparse as sp
import scipy.sparse.linalg as spl
from scipy.sparse.csgraph import dijkstra, connected_components


def weld(P, digits=6):
    key = {}; w = np.zeros(len(P), int)
    for i, p in enumerate(np.round(P, digits)): w[i] = key.setdefault(tuple(p), len(key))
    rep = np.zeros(len(key), int); rep[w] = np.arange(len(P))
    return w, rep


def local_frames(X, T):
    """Each triangle laid flat without distortion: (F,3,2)."""
    e1, e2 = X[T[:, 1]] - X[T[:, 0]], X[T[:, 2]] - X[T[:, 0]]
    l1 = np.linalg.norm(e1, axis=1); x = e1 / np.maximum(l1, 1e-20)[:, None]
    n = np.cross(e1, e2); a2 = np.linalg.norm(n, axis=1); y = np.cross(n / np.maximum(a2, 1e-30)[:, None], x)
    L = np.zeros((len(T), 3, 2)); L[:, 1, 0] = l1; L[:, 2, 0] = (e2 * x).sum(1); L[:, 2, 1] = (e2 * y).sum(1)
    return L, a2 / 2


def edge_graph(X, T):
    i = np.concatenate([T[:, 0], T[:, 1], T[:, 2]]); j = np.concatenate([T[:, 1], T[:, 2], T[:, 0]])
    w = np.linalg.norm(X[i] - X[j], axis=1); n = len(X)
    return sp.coo_matrix((np.concatenate([w, w]), (np.concatenate([i, j]), np.concatenate([j, i]))), shape=(n, n)).tocsr()


def boundary_edges(T):
    e = {}
    for a, b, c in T:
        for u, v in ((a, b), (b, c), (c, a)): e[(min(u, v), max(u, v))] = e.get((min(u, v), max(u, v)), 0) + 1
    return [k for k, n in e.items() if n == 1], e


def boundary_loops(T):
    b, _ = boundary_edges(T); nxt = {}
    for u, v in b: nxt.setdefault(u, []).append(v); nxt.setdefault(v, []).append(u)
    seen = set(); loops = []
    for s in nxt:
        if s in seen: continue
        loop = []; stack = [s]
        while stack:
            v = stack.pop()
            if v in seen: continue
            seen.add(v); loop.append(v); stack += nxt[v]
        loops.append(loop)
    return sorted(loops, key=len, reverse=True)


def euler(T):
    _, e = boundary_edges(T); return len(set(T.ravel())) - len(e) + len(T)


def face_components(T):
    """Components of triangles joined over shared edges."""
    e = {}
    for f, (a, b, c) in enumerate(T):
        for u, v in ((a, b), (b, c), (c, a)): e.setdefault((min(u, v), max(u, v)), []).append(f)
    r, c = [], []
    for fs in e.values():
        for k in range(1, len(fs)): r.append(fs[0]); c.append(fs[k])
    g = sp.coo_matrix((np.ones(len(r)), (r, c)), shape=(len(T), len(T)))
    return connected_components(g, directed=False)[1]


def lscm(X, T, pin):
    """Conformal map of a disk-like patch. pin = ((vertex, (u, v)), (vertex, (u, v)))."""
    used = np.unique(T); idx = -np.ones(len(X), int); idx[used] = np.arange(len(used)); n = len(used)
    L, area = local_frames(X, T); F = len(T)
    W = np.zeros((F, 3), complex)                          # opposite edge as a complex number
    z = L[:, :, 0] + 1j * L[:, :, 1]
    W[:, 0] = z[:, 2] - z[:, 1]; W[:, 1] = z[:, 0] - z[:, 2]; W[:, 2] = z[:, 1] - z[:, 0]
    W /= np.sqrt(np.maximum(2 * area, 1e-30))[:, None]
    rows = np.repeat(np.arange(F), 3); cols = idx[T].ravel()
    A = sp.coo_matrix((W.ravel(), (rows, cols)), shape=(F, n)).tocsc()
    pv = [idx[p[0]] for p in pin]; pz = np.array([complex(*p[1]) for p in pin])
    free = np.setdiff1d(np.arange(n), pv)
    Af, Ap = A[:, free], A[:, pv]; b = -(Ap @ pz)
    # real least squares of the complex system
    M = sp.bmat([[Af.real, -Af.imag], [Af.imag, Af.real]]).tocsc(); rhs = np.concatenate([b.real, b.imag])
    sol = spl.spsolve((M.T @ M).tocsc(), M.T @ rhs)
    u = np.zeros(n, complex); u[free] = sol[:len(free)] + 1j * sol[len(free):]; u[pv] = pz
    U = np.zeros((len(X), 2)); U[used] = np.stack([u.real, u.imag], 1)
    return U


def arap(X, T, U, iterations=60, keep=None):
    """Local / global ARAP on the flat map U (N,2). keep: vertex held in place."""
    used = np.unique(T); idx = -np.ones(len(X), int); idx[used] = np.arange(len(used)); n = len(used)
    L, area = local_frames(X, T); F = len(T); t = idx[T]
    # cotangent weight of the edge opposite to each corner
    cot = np.zeros((F, 3))
    for k in range(3):
        a, b = L[:, (k + 1) % 3] - L[:, k], L[:, (k + 2) % 3] - L[:, k]
        cot[:, k] = (a * b).sum(1) / np.maximum(np.abs(a[:, 0] * b[:, 1] - a[:, 1] * b[:, 0]), 1e-30)
    cot = np.clip(cot, 1e-3, 1e3)                         # keep the system positive on bad triangles
    I, J, Wt = [], [], []
    for k in range(3):                                     # edge (k+1, k+2) is opposite to corner k
        i, j = t[:, (k + 1) % 3], t[:, (k + 2) % 3]; w = cot[:, k]
        I += [i, j, i, j]; J += [j, i, i, j]; Wt += [-w, -w, w, w]
    Lap = sp.coo_matrix((np.concatenate(Wt), (np.concatenate(I), np.concatenate(J))), shape=(n, n)).tocsc()
    keep = idx[keep] if keep is not None else 0
    free = np.setdiff1d(np.arange(n), [keep]); solve = spl.factorized(Lap[free][:, free].tocsc())
    u = U[used].copy()
    for _ in range(iterations):
        # local: best rotation of each triangle
        du1, du2 = u[t[:, 1]] - u[t[:, 0]], u[t[:, 2]] - u[t[:, 0]]
        dx1, dx2 = L[:, 1] - L[:, 0], L[:, 2] - L[:, 0]
        Xm = np.stack([dx1, dx2], 2); Um = np.stack([du1, du2], 2)             # columns are edges
        J_ = Um @ np.linalg.inv(Xm + np.eye(2)[None] * 1e-30)
        A_, _, Bt = np.linalg.svd(J_); R = A_ @ Bt
        flip = np.linalg.det(R) < 0
        if flip.any():
            A2 = A_[flip].copy(); A2[:, :, 1] *= -1; R[flip] = A2 @ Bt[flip]
        # global
        b = np.zeros((n, 2))
        for k in range(3):
            i, j = t[:, (k + 1) % 3], t[:, (k + 2) % 3]; w = cot[:, k][:, None]
            d = np.einsum('fab,fb->fa', R, L[:, (k + 1) % 3] - L[:, (k + 2) % 3]) * w
            np.add.at(b, i, d); np.add.at(b, j, -d)
        rhs = b[free] - Lap[free][:, [keep]].toarray() * u[keep][None]
        u[free] = np.stack([solve(rhs[:, 0]), solve(rhs[:, 1])], 1)
    out = U.copy(); out[used] = u
    return out


def distortion(X, T, U):
    """Per triangle: singular values of the map surface -> flat (large, small), signed area ratio, 3D area."""
    L, area = local_frames(X, T)
    Xm = np.stack([L[:, 1] - L[:, 0], L[:, 2] - L[:, 0]], 2); Um = np.stack([U[T[:, 1]] - U[T[:, 0]], U[T[:, 2]] - U[T[:, 0]]], 2)
    J = Um @ np.linalg.inv(Xm + np.eye(2)[None] * 1e-30)
    sv = np.linalg.svd(J, compute_uv=False); det = np.linalg.det(J)
    return sv[:, 0], sv[:, 1], det, area


def weighted_quantile(v, w, q):
    o = np.argsort(v); c = np.cumsum(w[o]) / w.sum(); return [float(v[o][min(np.searchsorted(c, x), len(v) - 1)]) for x in q]


def _grad_ops(X, T, idx):
    """Per triangle: J = sum_k u_k (outer) g_k, with g_k (F,3,2) the gradients of the corner hat functions."""
    L, area = local_frames(X, T)
    Xm = np.stack([L[:, 1] - L[:, 0], L[:, 2] - L[:, 0]], 2)            # columns are edges
    inv = np.linalg.inv(Xm + np.eye(2)[None] * 1e-30)                   # rows: gradient of corner 1 and 2
    g = np.zeros((len(T), 3, 2)); g[:, 1] = inv[:, 0]; g[:, 2] = inv[:, 1]; g[:, 0] = -inv[:, 0] - inv[:, 1]
    return g, area


def _jac(u, t, g):
    return np.einsum('fka,fkb->fab', u[t], g)                           # (F,2,2): a = flat axis, b = surface axis


def _sym_dirichlet(J, area):
    s = np.linalg.svd(J, compute_uv=False); s = np.maximum(s, 1e-12)
    return float((area * (s ** 2 + s ** -2).sum(1)).sum() / area.sum())


def slim(X, T, U, iterations=40, log=None):
    """Flip-free minimisation of the symmetric Dirichlet energy (SLIM, Rabinovich et al. 2017), free boundary.
    U must have no flipped triangle. Returns the new flat map."""
    used = np.unique(T); idx = -np.ones(len(X), int); idx[used] = np.arange(len(used)); n = len(used); t = idx[T]; F = len(T)
    g, area = _grad_ops(X, T, idx); u = U[used].copy()
    assert (np.linalg.det(_jac(u, t, g)) > 0).all(), 'start has flipped triangles'
    # scale the start so that the mean area ratio is 1 (the energy has its minimum at an isometry)
    u *= 1 / np.sqrt((np.linalg.det(_jac(u, t, g)) * area).sum() / area.sum())
    E = _sym_dirichlet(_jac(u, t, g), area)
    rows = np.repeat(np.arange(F), 3); cols = t.ravel()
    for it in range(iterations):
        J = _jac(u, t, g); A_, s, Bt = np.linalg.svd(J); s = np.maximum(s, 1e-9)
        R = A_ @ Bt
        sw = np.sqrt(np.maximum((s - s ** -3) / np.where(np.abs(s - 1) < 1e-6, 1, s - 1), 1e-9)); sw[np.abs(s - 1) < 1e-6] = 2.0
        W = np.einsum('fab,fb,fcb->fac', A_, sw, A_)                    # (F,2,2) symmetric weights
        wa = np.sqrt(area)
        # unknowns: x coordinates then y coordinates. Residual (F,2,2): W (J - R).
        blocks = []; rhs = []
        for a in range(2):                                              # row of the residual
            for b in range(2):                                          # column of the residual
                # sum_c W[a,c] J[c,b] = sum_c W[a,c] sum_k u_k[c] g_k[b]
                mats = []
                for c in range(2):
                    val = (W[:, a, c] * wa)[:, None] * g[:, :, b]
                    mats.append(sp.coo_matrix((val.ravel(), (rows, cols)), shape=(F, n)))
                blocks.append(sp.hstack(mats)); rhs.append(wa * np.einsum('fc,fc->f', W[:, a, :], R[:, :, b]))
        M = sp.vstack(blocks).tocsc(); r = np.concatenate(rhs)
        N = (M.T @ M + 1e-9 * sp.identity(2 * n)).tocsc()
        sol = spl.spsolve(N, M.T @ r); target = np.stack([sol[:n], sol[n:]], 1)
        d = target - u
        # largest step without a flip: signed area of each triangle is quadratic in the step
        p0, p1, p2 = u[t[:, 0]], u[t[:, 1]], u[t[:, 2]]; d0, d1, d2 = d[t[:, 0]], d[t[:, 1]], d[t[:, 2]]
        e1, e2, f1, f2 = p1 - p0, p2 - p0, d1 - d0, d2 - d0
        qa = f1[:, 0] * f2[:, 1] - f1[:, 1] * f2[:, 0]; qb = e1[:, 0] * f2[:, 1] + f1[:, 0] * e2[:, 1] - e1[:, 1] * f2[:, 0] - f1[:, 1] * e2[:, 0]
        qc = e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0]
        tmax = np.full(F, np.inf); disc = qb ** 2 - 4 * qa * qc
        lin = np.abs(qa) < 1e-30; ok = lin & (qb < 0); tmax[ok] = -qc[ok] / qb[ok]
        quad = ~lin & (disc >= 0); sq = np.sqrt(np.maximum(disc, 0))
        r1 = np.where(quad, (-qb - sq) / np.where(lin, 1, 2 * qa), np.inf); r2 = np.where(quad, (-qb + sq) / np.where(lin, 1, 2 * qa), np.inf)
        for rr in (r1, r2): tmax = np.where((rr > 1e-12) & (rr < tmax), rr, tmax)
        step = min(1.0, .8 * float(tmax.min()))
        while step > 1e-8:
            cand = u + step * d; Jc = _jac(cand, t, g)
            if (np.linalg.det(Jc) > 0).all():
                Ec = _sym_dirichlet(Jc, area)
                if Ec < E: u, E = cand, Ec; break
            step *= .5
        if log is not None: log.append((it, E, step))
        if step <= 1e-8: break
    out = U.copy(); out[used] = u
    return out


def ordered_loop(T, loop):
    """The border vertices of one loop in walking order."""
    b, _ = boundary_edges(T); s = set(loop); nxt = {}
    for u, v in b:
        if u in s: nxt.setdefault(u, []).append(v); nxt.setdefault(v, []).append(u)
    order = [loop[0]]; prev = None
    while True:
        cand = [v for v in nxt[order[-1]] if v != prev]
        if not cand or (len(order) > 1 and cand[0] == order[0]): break
        prev = order[-1]; order.append(cand[0])
        if len(order) > len(loop) + 2: break
    return order


def tutte(X, T):
    """Guaranteed flip-free start: holes closed with fans, the outer border on a circle, uniform weights.
    Returns (U, det sign) for the vertices of T."""
    loops = boundary_loops(T); n0 = len(X); Xa = X; Ta = [T]
    for hole in loops[1:]:                                      # close each inner hole with a fan around a new vertex
        o = ordered_loop(T, hole); c = len(Xa); Xa = np.vstack([Xa, Xa[o].mean(0)[None]])
        Ta.append(np.array([[o[k], o[(k + 1) % len(o)], c] for k in range(len(o))]))
    Tall = np.vstack(Ta)
    used = np.unique(Tall); idx = -np.ones(len(Xa), int); idx[used] = np.arange(len(used)); n = len(used)
    o = ordered_loop(T, loops[0]); seg = np.linalg.norm(Xa[o] - Xa[np.roll(o, -1)], axis=1); ang = 2 * np.pi * np.concatenate([[0], np.cumsum(seg)[:-1]]) / seg.sum()
    r = seg.sum() / (2 * np.pi); ub = np.stack([r * np.cos(ang), r * np.sin(ang)], 1)
    i = np.concatenate([Tall[:, 0], Tall[:, 1], Tall[:, 2]]); j = np.concatenate([Tall[:, 1], Tall[:, 2], Tall[:, 0]])
    A = sp.coo_matrix((np.ones(2 * len(i)), (idx[np.concatenate([i, j])], idx[np.concatenate([j, i])])), shape=(n, n)).tocsr(); A.data[:] = 1
    Lp = sp.diags(np.asarray(A.sum(1)).ravel()) - A
    bi = idx[o]; free = np.setdiff1d(np.arange(n), bi)
    rhs = -(Lp[free][:, bi] @ ub); solve = spl.factorized(Lp[free][:, free].tocsc())
    u = np.zeros((n, 2)); u[bi] = ub; u[free] = np.stack([solve(rhs[:, 0]), solve(rhs[:, 1])], 1)
    U = np.zeros((n0, 2)); keep = used[used < n0]; U[keep] = u[idx[keep]]
    return U
