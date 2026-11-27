# -*- coding: utf-8 -*-
"""Two-member truss of Yang and Shieh (1990), load case 1 (Pu = 0.05 Pv).

Reference : closed-form equilibrium path of Pecknold et al. (1985) (St. Venant-Kirchhoff material, Green strain
            and second Piola-Kirchhoff stress), in the normalized form quoted by Leon et al. (2014), Eqs. (26)-(27).
FE        : one Updated Lagrangian truss element per member; predictor = [ke] + [kg] (Leu and Yang 1990) with the
            UL modulus EA1 = EA (L1/L0)^3 that makes the incremental law consistent with the SVK material
            (cf. Yang and Leu 1991);
            corrector (force recovery) = one of
              'eq25' : force recovery of Leu and Yang (1990), Eq. (25)  (rigid-body-qualified)
              'eq28' : simplified recovery, Eq. (28) of the same paper (rigid-body-qualified, small-strain step)
              'eq27' : force recovery of Leu and Yang (1990), Eq. (27)  (violates the rigid body rule)
            Element forces are recovered from the last converged configuration C1 with the accumulated
            displacement of the step (three-configuration UL scheme).
Path      : generalized displacement control (GDC) of Yang and Shieh (1990), Eqs. (30), (33), (34);
            load control; vertical-displacement control.
"""
import logging
import math
import numpy as np

log = logging.getLogger("truss")

EA = 1884.694
H = 25.847
B = 12.943
L0 = math.hypot(B, H)
ALPHA = math.atan2(H, B)
PN = EA * math.sin(ALPHA) ** 3          # load normalizer AE sin^3(alpha)
EPS = 0.05
PREF = np.array([EPS, -1.0])            # (horizontal, vertical) reference load, Pv downward
SUPPORTS = [np.array([0.0, 0.0]), np.array([2 * B, 0.0])]
APEX0 = np.array([B, H])


# ---------------------------------------------------------------- element
def recover(a1, a2, N1, L1, rule):
    """Axial force at C2 from C1 (vector a1, force N1, length L1) and C2 vector a2.
    Suffix 'c' (e.g. 'eq25c') = constant modulus EA instead of the SVK-consistent UL modulus."""
    if rule.endswith("c"):
        EA1 = EA
        rule = rule[:-1]
    else:
        EA1 = EA * (L1 / L0) ** 3
    d = a2 - a1
    du = d @ a1 / L1                       # axial increment in C1 axes
    dv = (a1[0] * d[1] - a1[1] * d[0]) / L1  # transverse increment in C1 axes
    L2 = math.hypot(*a2)
    fxl = EA1 * du / L1
    fxn = EA1 * (du * du + dv * dv) / (2 * L1 * L1)
    if rule == "eq25":
        N2 = (N1 + fxl + fxn) * L2 / L1
    elif rule == "eq28":
        N2 = N1 + fxl + fxn
    elif rule == "eq27":
        N2 = (N1 + fxl) * L2 / L1
    elif rule == "total":                   # closed-form SVK (check)
        N2 = EA * (L2 * L2 - L0 * L0) * L2 / (2 * L0 ** 3)
    else:
        raise ValueError(rule)
    return N2


def tangent(a, N, const=False):
    L = math.hypot(*a)
    e = a / L
    EAc = EA if const else EA * (L / L0) ** 3
    # ke + kg (Leu & Yang kg = N/L * I for the free node block)
    return EAc / L * np.outer(e, e) + N / L * np.eye(2)


class Truss:
    def __init__(self, rule):
        self.rule = rule
        self.x = APEX0.copy()                  # converged apex position (C1)
        self.N = [0.0, 0.0]                    # converged axial forces
        self.lam = 0.0

    def avec(self, x):
        return [x - s for s in SUPPORTS]

    def state(self, x):
        """Recovered forces, internal force vector and tangent at trial apex position x."""
        a1s = self.avec(self.x)
        a2s = self.avec(x)
        Ns, F, K = [], np.zeros(2), np.zeros((2, 2))
        for a1, a2, N1 in zip(a1s, a2s, self.N):
            N2 = recover(a1, a2, N1, math.hypot(*a1), self.rule)
            Ns.append(N2)
            F += N2 * a2 / math.hypot(*a2)
            K += tangent(a2, N2, self.rule.endswith("c"))
        return Ns, F, K

    def accept(self, x, Ns, lam):
        self.x, self.N, self.lam = x.copy(), list(Ns), lam

    def UV(self, x=None):
        x = self.x if x is None else x
        return (H - x[1]) / H, (x[0] - B) / H


# ---------------------------------------------------------------- reference
def analytic_residual(U, V, lam):
    R2 = (1 - U) ** 2 + V ** 2
    K2 = 1 - 2 / math.tan(ALPHA) ** 2
    return np.array([(1 - U) * (1 - R2) - lam, V * (R2 - K2) - EPS * lam])


def analytic_path(ds=2e-4, Uend=2.1, nmax=1000000):
    """Closed-form curve g(U,V)=0, lambda=f1; traced by tiny pseudo-arclength steps with Newton
    to 1e-13 (parametrization only; every stored point satisfies Eqs. (26)-(27) to 1e-13)."""
    K2 = 1 - 2 / math.tan(ALPHA) ** 2

    def g(z):
        U, V = z
        R2 = (1 - U) ** 2 + V ** 2
        return EPS * (1 - U) * (1 - R2) - V * (R2 - K2)

    def grad(z):
        U, V = z
        R2 = (1 - U) ** 2 + V ** 2
        dR2 = np.array([-2 * (1 - U), 2 * V])
        dg = EPS * (-(1 - R2) * np.array([1.0, 0.0]) - (1 - U) * dR2) \
            - (np.array([0.0, 1.0]) * (R2 - K2) + V * dR2)
        return dg

    z = np.array([0.0, 0.0])
    t = np.array([1.0, 0.0])
    pts = [z.copy()]
    for _ in range(nmax):
        gr = grad(z)
        tn = np.array([-gr[1], gr[0]])
        tn /= np.linalg.norm(tn)
        if tn @ t < 0:
            tn = -tn
        t = tn
        zp = z + ds * t
        for _ in range(30):                # Newton on g along the gradient direction
            gg = grad(zp)
            dz = -g(zp) * gg / (gg @ gg)
            zp = zp + dz
            if abs(g(zp)) < 1e-14:
                break
        z = zp
        pts.append(z.copy())
        if z[0] > Uend:
            break
    P = np.array(pts)
    U, V = P[:, 0], P[:, 1]
    R2 = (1 - U) ** 2 + V ** 2
    lam = (1 - U) * (1 - R2)
    s = np.concatenate([[0], np.cumsum(np.hypot(np.diff(U), np.diff(V)))])
    return U, V, lam, s


# ---------------------------------------------------------------- solvers
def newton_fixed_load(tr, lam, x0, tol, maxit):
    x = x0.copy()
    for it in range(1, maxit + 1):
        Ns, F, K = tr.state(x)
        R = lam * PREF - F
        if np.linalg.norm(R) <= tol:
            return x, Ns, it, True
        x = x + np.linalg.solve(K, R)
    return x, Ns, maxit, False


def run_load_control(rule, dP, Pmax=600.0, tol=1e-8, maxit=50):
    tr = Truss(rule)
    out = [(0.0, 0.0, 0.0, 0)]
    lam = 0.0
    while lam + dP <= Pmax + 1e-9:
        lam += dP
        x, Ns, it, ok = newton_fixed_load(tr, lam, tr.x, tol, maxit)
        if not ok:
            log.info("load control %s dP=%g: no convergence at P=%.2f", rule, dP, lam)
            return out, "N/C", lam
        tr.accept(x, Ns, lam)
        U, V = tr.UV()
        out.append((U, V, lam / PN, it))
    return out, "end", lam


def run_disp_control(rule, dv, vmax=2.05 * H, tol=1e-8, maxit=50):
    """Prescribed vertical apex displacement; horizontal dof and load factor unknown."""
    tr = Truss(rule)
    out = [(0.0, 0.0, 0.0, 0)]
    vt = 0.0
    while vt + dv <= vmax + 1e-9:
        vt += dv
        x = tr.x.copy()
        x[1] = H - vt
        lam = tr.lam
        ok = False
        for it in range(1, maxit + 1):
            Ns, F, K = tr.state(x)
            R = lam * PREF - F
            if np.linalg.norm(R) <= tol:
                ok = True
                break
            # unknowns: x[0], lam ; equations R = 0 (2 eq.)
            J = np.array([[-K[0, 0], PREF[0]], [-K[1, 0], PREF[1]]])
            d = np.linalg.solve(J, -R)
            x[0] += d[0]
            lam += d[1]
        if not ok:
            log.info("disp control %s dv=%g: no convergence at v=%.3f", rule, dv, vt)
            return out, "N/C", vt
        tr.accept(x, Ns, lam)
        U, V = tr.UV()
        out.append((U, V, lam / PN, it))
    return out, "end", vt


def run_gdc(rule, lam11, Uend=2.0, tol=1e-8, maxit=50, nmax=8000):
    """Generalized displacement control, Yang & Shieh (1990) Eqs. (30), (33), (34).
    lam11 = initial load increment (lb) of the first iteration of the first step."""
    tr = Truss(rule)
    out = [(0.0, 0.0, 0.0, 0)]
    uh11 = None          # uhat_1^1
    uh_prev = None       # uhat_1^{i-1}
    lam1_prev = None     # lambda_1^{i-1}
    status = "end"
    for i in range(1, nmax + 1):
        x = tr.x.copy()
        lam = tr.lam
        R = np.zeros(2)
        Ns = tr.N
        conv = False
        for j in range(1, maxit + 1):
            _, F, K = tr.state(x) if j > 1 else (None, None, tangent_sum(tr, x))
            uh = np.linalg.solve(K, PREF)
            ub = np.linalg.solve(K, R)
            if j == 1:
                if i == 1:
                    uh11 = uh.copy()
                    dl = lam11
                else:
                    gsp = (uh11 @ uh11) / (uh_prev @ uh)
                    dl = math.copysign(1.0, lam1_prev) * math.copysign(1.0, gsp) * lam11 * math.sqrt(abs(gsp))
                uh_ref = uh_prev if i > 1 else uh11
                uh_first = uh.copy()
                lam1 = dl
            else:
                dl = -(uh_ref @ ub) / (uh_ref @ uh)
            x = x + ub + dl * uh
            lam += dl
            Ns, F, _ = tr.state(x)
            R = lam * PREF - F
            if np.linalg.norm(R) <= tol * max(1.0, abs(lam)):
                conv = True
                break
        if not conv:
            status = "N/C"
            log.info("GDC %s lam11=%g: no convergence at step %d", rule, lam11, i)
            break
        tr.accept(x, Ns, lam)
        uh_prev = uh_first
        lam1_prev = lam1
        U, V = tr.UV()
        out.append((U, V, lam / PN, j))
        if U >= Uend:
            break
        if abs(lam) > 5 * PN:
            status = "diverged"
            break
    else:
        status = "nmax"
    return out, status


def tangent_sum(tr, x):
    K = np.zeros((2, 2))
    for a, N in zip(tr.avec(x), tr.N):
        K += tangent(a, N, tr.rule.endswith("c"))
    return K
