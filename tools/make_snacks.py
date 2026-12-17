#!/usr/bin/env python3
"""Generează modelele 3D realiste ale snack-urilor pentru Roblox.

    python tools/make_snacks.py            -> assets/DivaSnacks.glb
    python tools/make_snacks.py --preview  -> și o poză de control (assets/snacks_preview.png)

Fiecare snack e o suprafață închisă, descrisă matematic (formă + relief + culoare).
Din ea ies: o plasă de triunghiuri (MeshPart), o textură de culoare și o hartă de
relief (normal map) pentru detaliile fine: firimituri, zahăr, modelul de vafă.

În Roblox Studio: Import 3D -> assets/DivaSnacks.glb, apoi mută modelul importat în
ServerStorage și redenumește-l „DivaSnacks”. Constructorul îl folosește singur.
"""

import io
import json
import math
import pathlib
import struct
import sys

import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "DivaSnacks.glb"
PREVIEW = ROOT / "assets" / "snacks_preview.png"


# ---------------------------------------------------------------------------
# unelte mici
# ---------------------------------------------------------------------------
def col(r, g, b):
    return np.array([r, g, b], dtype=float) / 255.0


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def mix(c1, c2, t):
    t = np.asarray(t, dtype=float)[..., None]
    return np.asarray(c1) * (1.0 - t) + np.asarray(c2) * t


def sgnpow(x, e):
    return np.sign(x) * np.abs(x) ** e


def _smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def arclen_inverse(curve, t0, t1, n=20000):
    """Întoarce f(q) -> t astfel încât q în [0,1] să meargă uniform pe lungimea curbei."""
    lo, hi = min(t0, t1), max(t0, t1)
    pts = [np.linspace(lo, hi, n)]
    # sgnpow are derivată infinită la multipli de pi/2: acolo eșantionăm foarte des
    for k in range(math.ceil(lo / (np.pi / 2)), math.floor(hi / (np.pi / 2)) + 1):
        m = k * np.pi / 2
        off = np.logspace(-14, -0.5, 600)
        pts += [m + off, m - off]
    t = np.unique(np.clip(np.concatenate(pts), lo, hi))
    if t0 > t1:
        t = t[::-1]
    xy = curve(t)
    d = np.sqrt((np.diff(xy, axis=0) ** 2).sum(1))
    s = np.concatenate([[0.0], np.cumsum(d)])
    s /= s[-1]
    return lambda q: np.interp(q, s, t)


# ---------------------------------------------------------------------------
# zgomot (pentru firimituri, zahăr, aluat)
# ---------------------------------------------------------------------------
def _hash(ix, iy, iz, seed):
    h = (ix * 73856093) ^ (iy * 19349663) ^ (iz * 83492791) ^ (seed * 2654435761)
    h = h & 0xFFFFFFFF
    h = ((h ^ (h >> 15)) * 0x2C1B3C6D) & 0xFFFFFFFF
    h = ((h ^ (h >> 12)) * 0x297A2D39) & 0xFFFFFFFF
    h = h ^ (h >> 15)
    return (h & 0xFFFFFF) / float(0xFFFFFF)


def vnoise(p, freq, seed=0):
    q = p * freq
    i = np.floor(q).astype(np.int64)
    f = q - i
    w = f * f * (3.0 - 2.0 * f)
    out = np.zeros(p.shape[:-1])
    for dx in (0, 1):
        wx = w[..., 0] if dx else 1.0 - w[..., 0]
        for dy in (0, 1):
            wy = w[..., 1] if dy else 1.0 - w[..., 1]
            for dz in (0, 1):
                wz = w[..., 2] if dz else 1.0 - w[..., 2]
                out += _hash(i[..., 0] + dx, i[..., 1] + dy, i[..., 2] + dz, seed) * wx * wy * wz
    return out


def fbm(p, freq, octaves=4, seed=0):
    total = np.zeros(p.shape[:-1])
    amp, norm = 1.0, 0.0
    for o in range(octaves):
        total += amp * vnoise(p, freq * 2.0**o, seed + 17 * o)
        norm += amp
        amp *= 0.5
    return total / norm


def worley(p, freq, seed=0):
    """Distanța până la cel mai apropiat „grăunte” + un număr aleator al grăuntelui."""
    q = p * freq
    i = np.floor(q).astype(np.int64)
    best = np.full(p.shape[:-1], 9.0)
    ident = np.zeros(p.shape[:-1])
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                cx, cy, cz = i[..., 0] + dx, i[..., 1] + dy, i[..., 2] + dz
                fx = cx + _hash(cx, cy, cz, seed)
                fy = cy + _hash(cx, cy, cz, seed + 1)
                fz = cz + _hash(cx, cy, cz, seed + 2)
                d2 = (q[..., 0] - fx) ** 2 + (q[..., 1] - fy) ** 2 + (q[..., 2] - fz) ** 2
                closer = d2 < best
                best = np.where(closer, d2, best)
                ident = np.where(closer, _hash(cx, cy, cz, seed + 3), ident)
    return np.sqrt(best), ident


# ---------------------------------------------------------------------------
# baza: o suprafață închisă u (în jur) x v (de sus în jos)
# ---------------------------------------------------------------------------
class Snack:
    name = "Snack"
    nu, nv = 96, 48
    tex = (1024, 512)
    nrm_tex = (512, 256)
    roughness = 0.6

    def shape(self, u, v):  # -> (..., 3)
        raise NotImplementedError

    def detail(self, P, N):  # relief fin, în studs (pozitiv = în afară)
        return np.zeros(P.shape[:-1])

    def color(self, P, N, h):  # -> (..., 3) în [0, 1]
        raise NotImplementedError

    # poziție + derivate + normală
    def frame(self, u, v):
        P = self.shape(u, v)
        e = 1e-4
        vc = np.clip(v, 2e-3, 1 - 2e-3)  # la poli derivatele dispar
        Pu = (self.shape(u + e, vc) - self.shape(u - e, vc)) / (2 * e)
        Pv = (self.shape(u, vc + e) - self.shape(u, vc - e)) / (2 * e)
        N = np.cross(Pu, Pv)
        N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-12)
        return P, Pu, Pv, N

    def mesh(self):
        u = np.linspace(0, 1, self.nu + 1)
        v = np.linspace(0, 1, self.nv + 1)
        U, V = np.meshgrid(u, v)
        P, _, _, N = self.frame(U, V)
        cols = self.nu + 1
        quads = []
        for j in range(self.nv):
            for i in range(self.nu):
                a = j * cols + i
                quads.append((a, a + 1, a + cols + 1))
                quads.append((a, a + cols + 1, a + cols))
        tri = np.array(quads, dtype=np.int64)
        flatP = P.reshape(-1, 3)
        e1 = flatP[tri[:, 1]] - flatP[tri[:, 0]]
        e2 = flatP[tri[:, 2]] - flatP[tri[:, 0]]
        area = np.linalg.norm(np.cross(e1, e2), axis=1)
        tri = tri[area > 1e-7]  # fără triunghiuri turtite la poli
        # normale netede din triunghiuri (merg bine și la poli)
        fn = np.cross(flatP[tri[:, 1]] - flatP[tri[:, 0]], flatP[tri[:, 2]] - flatP[tri[:, 0]])
        vn = np.zeros_like(flatP)
        for k in range(3):
            np.add.at(vn, tri[:, k], fn)
        bad = np.linalg.norm(vn, axis=1) < 1e-12
        vn[bad] = N.reshape(-1, 3)[bad]
        vn /= np.linalg.norm(vn, axis=1, keepdims=True)
        uv = np.stack([U.ravel(), V.ravel()], 1)
        return flatP, vn, uv, tri

    def surface(self, w, h):
        """Evaluează forma, relieful și culoarea la rezoluția unei texturi."""
        u = (np.arange(w) + 0.5) / w
        v = (np.arange(h) + 0.5) / h
        U, V = np.meshgrid(u, v)
        P, Pu, Pv, N = self.frame(U, V)
        # la poli harta de relief n-are direcții sigure: acolo relieful se stinge
        fade = smoothstep(0.0, 0.035, V) * smoothstep(1.0, 0.965, V)
        hgt = self.detail(P, N) * fade
        return P, Pu, Pv, N, hgt, fade

    def bumped(self, P, N, fade, eps=0.01):
        """Normala cu relief: gradientul reliefului în spațiu, proiectat pe suprafață."""
        g = np.zeros_like(P)
        for k in range(3):
            d = np.zeros(3)
            d[k] = eps
            g[..., k] = (self.detail(P + d, N) - self.detail(P - d, N)) / (2 * eps)
        g -= (g * N).sum(-1, keepdims=True) * N
        Np = N - fade[..., None] * g
        return Np / np.maximum(np.linalg.norm(Np, axis=-1, keepdims=True), 1e-12)

    def bake(self):
        W, H = self.tex
        P, _, _, N, hgt, _ = self.surface(W, H)
        C = np.clip(self.color(P, N, hgt), 0, 1)
        color_img = Image.fromarray((C * 255 + 0.5).astype(np.uint8), "RGB")

        W2, H2 = self.nrm_tex
        P2, Pu2, Pv2, N2, h2, fade2 = self.surface(W2, H2)
        Np = self.bumped(P2, N2, fade2)
        T = Pu2 - (Pu2 * N2).sum(-1, keepdims=True) * N2
        T /= np.maximum(np.linalg.norm(T, axis=-1, keepdims=True), 1e-12)
        B = np.cross(N2, T)  # = direcția lui v (în jos în imagine)
        # spațiul tangent OpenGL: verde = în sus în imagine = spre v mai mic
        ts = np.stack([(Np * T).sum(-1), -(Np * B).sum(-1), (Np * N2).sum(-1)], -1)
        ts[..., 2] = np.maximum(ts[..., 2], 0.05)
        ts /= np.linalg.norm(ts, axis=-1, keepdims=True)
        nrm_img = Image.fromarray(((ts * 0.5 + 0.5) * 255 + 0.5).astype(np.uint8), "RGB")
        C2 = np.clip(self.color(P2, N2, h2), 0, 1)
        return color_img, nrm_img, (P2, Np, C2)


# ---------------------------------------------------------------------------
# 🍫 Kinder Bueno White
# ---------------------------------------------------------------------------
class Bueno(Snack):
    """Baton cu 4 cocoașe rotunjite, adâncituri ca de lingură între ele, o bază
    plată puțin mai lată și o linie fină de ciocolată peste. Varianta White:
    ciocolată albă, cu linia și golurile în maro deschis spre crem."""

    name = "Bueno"
    nu, nv = 112, 80
    nrm_tex = (1024, 512)
    roughness = 0.32
    A, C = 2.3, 5.5  # jumătăți: lățime, lungime
    BASE, HUMP = 0.62, 1.58  # înălțimea bazei, cât urcă cocoașele peste ea
    DENTS = (-2.75, 0.0, 2.75)

    def __init__(self):
        A, C = self.A, self.C
        self.outline = arclen_inverse(
            lambda t: np.stack([A * sgnpow(np.cos(t), 0.25), C * sgnpow(np.sin(t), 0.25)], 1), 0, 2 * np.pi
        )

    def parts(self, x, z):
        """-> (suprafața de sus, cocoașa fără adâncituri)"""
        sx = x / self.A
        arch = np.sqrt(np.clip(1 - (sx / 0.86) ** 2, 0, 1))
        az = np.abs(z)
        endf = np.where(az > 4.5, np.sqrt(np.clip(1 - ((az - 4.5) / 0.85) ** 2, 0, 1)), 1.0)
        hump = self.BASE + self.HUMP * arch * endf
        top = hump
        Rd, yc = 0.95, 1.92  # adânciturile: elipsoide „scobite” din cocoașe
        for zb in self.DENTS:
            q = (x / 2.5) ** 2 + (z - zb) ** 2
            bowl = np.where(q < Rd * Rd, yc - Rd * np.sqrt(np.clip(1 - q / (Rd * Rd), 0, 1)), 99.0)
            top = _smin(top, bowl, 0.14)
        top = np.maximum(top, self.BASE)
        return top, hump

    def shape(self, u, v):
        t = self.outline(np.mod(u, 1.0))
        rho = np.sin(np.pi * np.clip(v, 0, 1))
        x = rho * self.A * sgnpow(np.cos(t), 0.25)
        z = rho * self.C * sgnpow(np.sin(t), 0.25)
        top, _ = self.parts(x, z)
        edge = np.clip(1 - rho**24, 0, 1) ** 0.25
        y = np.where(v < 0.5, top * edge, 0.0)
        return np.stack([x, y, z], -1)

    def drizzle(self, P):
        """0..1: cât de aproape e punctul de linia de ciocolată (în plan, de sus)."""
        x, z = P[..., 0], P[..., 2]
        best = np.full(x.shape, 9.0)
        for amp, period, phase in ((1.95, 3.4, 0.4), (1.75, 2.6, 2.2)):
            k = 2 * np.pi / period
            xd = amp * np.sin(k * z + phase)
            slope = amp * k * np.cos(k * z + phase)
            best = np.minimum(best, np.abs(x - xd) / np.sqrt(1 + slope**2))
        onTop = smoothstep(self.BASE - 0.1, self.BASE + 0.15, P[..., 1])
        return np.clip(1 - (best / 0.065) ** 2, 0, 1) * onTop

    def dent(self, P):
        top, hump = self.parts(P[..., 0], P[..., 2])
        return smoothstep(0.03, 0.25, hump - top) * smoothstep(self.BASE, self.BASE + 0.2, P[..., 1])

    def detail(self, P, N):
        line = self.drizzle(P)
        return 0.05 * np.sqrt(line) + 0.003 * fbm(P, 3, 3, seed=13)

    def color(self, P, N, h):
        white = col(250, 247, 240) * (0.965 + 0.035 * fbm(P, 2.0, 3, seed=15))[..., None]
        # golurile: un pic mai calde, ca ciocolata albă în umbră
        white = mix(white, col(238, 220, 192), 0.7 * self.dent(P))
        # baza și dedesubtul: ușor mai mate și mai crem
        base = smoothstep(self.BASE + 0.05, self.BASE - 0.1, P[..., 1]) * smoothstep(0.2, -0.3, N[..., 1] - 0.6)
        white = mix(white, col(242, 234, 220), 0.5 * base)
        line = self.drizzle(P)
        caramel = mix(col(206, 162, 116), col(186, 138, 94), fbm(P, 6, 2, seed=16))
        return mix(white, caramel, smoothstep(0.0, 0.35, line))


# ---------------------------------------------------------------------------
# 🥥 Pernițele Viva (cocos / vanilie)
# ---------------------------------------------------------------------------
class Pillow(Snack):
    nu, nv = 120, 72
    roughness = 0.85
    Rx, Rz = 4.0, 3.9

    def __init__(self, name, base, dark, flakes):
        self.name, self.base, self.dark, self.flakes = name, base, dark, flakes

    def coords(self, u, v):
        th = 2 * np.pi * u
        rho = np.sin(np.pi * np.clip(v, 0, 1))
        r = (np.abs(np.cos(th)) ** 6 + np.abs(np.sin(th)) ** 6) ** (-1 / 6)
        return rho * r * np.cos(th), rho * r * np.sin(th), rho, v < 0.5

    def shape(self, u, v):
        sx, sz, rho, top = self.coords(u, v)
        tube = np.sqrt(np.clip(1 - sz**2, 0, 1))
        pinch = smoothstep(1.0, 0.7, np.abs(sx))
        edge = np.clip(1 - rho**10, 0, 1) ** 0.35
        y_top = edge * (0.1 + 1.25 * pinch * tube)
        y_bot = -edge * (0.1 + 0.85 * pinch * tube)
        y = np.where(top, y_top, y_bot)
        x = sx * self.Rx
        z = sz * self.Rz * (1 - 0.07 * sx**2)
        P = np.stack([x, y, z], -1)
        P[..., 1] += 0.12 * (fbm(P * np.array([1, 0, 1]), 0.45, 2, seed=21) - 0.5) * pinch
        return P

    def flange(self, P):
        return smoothstep(0.74, 0.86, np.abs(P[..., 0]) / self.Rx)

    def detail(self, P, N):
        fl = self.flange(P)
        crimp = 0.045 * (0.5 + 0.5 * np.sin(2 * np.pi * P[..., 2] / 0.42)) * fl
        d, _ = worley(P, 7.0, seed=22)
        pores = -0.035 * (1 - smoothstep(0.0, 0.35, d))
        d2, _ = worley(P, 3.2, seed=26)
        lumps = 0.035 * (1 - smoothstep(0.1, 0.6, d2))  # bobițe de cereale
        return 0.045 * fbm(P, 8, 4, seed=23) + pores + lumps + crimp

    def color(self, P, N, h):
        puff = smoothstep(0.3, 1.1, np.abs(P[..., 1]))
        n1 = fbm(P, 3, 4, seed=24)
        base = mix(self.base, self.dark, np.clip(0.55 * puff + 0.5 * (n1 - 0.5), 0, 1))
        base = base * (0.86 + 2.5 * np.clip(h, -0.05, 0.08))[..., None]
        fl = self.flange(P)
        base = mix(base, self.base * 1.08, 0.3 * fl)
        d, ident = worley(P, 4.5, seed=25)
        if self.flakes:
            spot = (ident < 0.16) & (d < 0.32)
            base = np.where(spot[..., None], col(246, 240, 228) * (0.9 + 0.1 * ident / 0.16)[..., None], base)
        else:
            spot = (ident < 0.1) & (d < 0.2)
            base = np.where(spot[..., None], mix(base, col(250, 228, 180), 0.6), base)
        return base


# ---------------------------------------------------------------------------
# 🥥 Jumătăți de perniță: se rup la mijloc când sari pe ele
# Jumătatea stângă ocupă x în [-4, 0]; la x = 0 e ruptura zimțată, în care se
# vede aluatul de dinăuntru și crema. Cea dreaptă e oglindirea ei.
# ---------------------------------------------------------------------------
def _tri(t):
    return 4 * np.abs(t - np.floor(t + 0.5)) - 1  # val triunghiular în [-1, 1]


class PillowHalf(Pillow):
    nu, nv = 112, 64
    cx, ax = -2.0, 2.0

    def __init__(self, name, base, dark, flakes, cream, side):
        super().__init__(name, base, dark, flakes)
        self.cream, self.side = cream, side
        ax, az = self.ax, self.Rz
        self.outline = arclen_inverse(
            lambda t: np.stack([ax * sgnpow(np.cos(t), 0.25), az * sgnpow(np.sin(t), 0.25)], 1), 0, 2 * np.pi
        )

    def jag(self, y, z):
        """cât intră ruptura spre interior (≤ 0): zimți pe înălțime, valuri pe lățime"""
        t = y * 2.6 + 0.45 * np.sin(z * 1.9) + 0.3 * np.sin(z * 4.3 + 1.0)
        return -0.3 * (0.5 + 0.5 * _tri(t))

    def local_shape(self, u, v):
        th = self.outline(np.mod(u, 1.0))
        rho = np.sin(np.pi * np.clip(v, 0, 1))
        x = self.cx + rho * self.ax * sgnpow(np.cos(th), 0.25)
        z = rho * self.Rz * sgnpow(np.sin(th), 0.25)
        sx, sz = x / self.Rx, z / self.Rz
        cut = smoothstep(0.2, 0.6, np.cos(th))  # partea dinspre ruptură
        tube = np.sqrt(np.clip(1 - sz**2, 0, 1))
        pinch = smoothstep(1.0, 0.7, np.abs(sx))
        p = 10 + 24 * cut
        q = 0.35 - 0.17 * cut
        edge = np.clip(1 - rho**p, 0, 1) ** q
        y = np.where(v < 0.5, edge * (0.1 + 1.25 * pinch * tube), -edge * (0.1 + 0.85 * pinch * tube))
        wall = smoothstep(0.86, 0.97, rho) * cut
        x = x + wall * self.jag(y, z)
        z = z * (1 - 0.07 * sx**2)
        return np.stack([x, y, z], -1)

    def shape(self, u, v):
        if self.side < 0:
            return self.local_shape(u, v)
        P = self.local_shape(1 - np.asarray(u), v)  # oglindă + sens invers = fețe tot în afară
        P[..., 0] = -P[..., 0]
        return P

    def to_local(self, P, N):
        if self.side < 0:
            return P, N
        m = np.array([-1.0, 1.0, 1.0])
        return P * m, N * m

    def face(self, P, N):
        """1 pe fața ruptă (dinspre mijloc)"""
        Pl, Nl = self.to_local(P, N)
        return smoothstep(-0.55, -0.3, Pl[..., 0]) * smoothstep(0.35, 0.7, Nl[..., 0])

    def filling(self, P, N):
        """1 unde, pe fața ruptă, se vede crema (nu coaja de aluat)"""
        Pl, _ = self.to_local(P, N)
        sz = Pl[..., 2] / self.Rz
        tube = np.sqrt(np.clip(1 - sz**2, 0, 1))
        top, bot = 0.1 + 1.25 * tube, 0.1 + 0.85 * tube
        wob = 0.06 * (fbm(Pl, 3, 2, seed=71) - 0.5)
        shell = 0.3
        inside = smoothstep(0.0, 0.08, top - shell - Pl[..., 1] + wob) * smoothstep(0.0, 0.08, Pl[..., 1] + bot - shell + wob)
        return inside * smoothstep(0.0, 0.1, tube - 0.25) * self.face(P, N)

    def detail(self, P, N):
        Pl, Nl = self.to_local(P, N)
        outer = super().detail(Pl, Nl)
        f, fill = self.face(P, N), self.filling(P, N)
        d, _ = worley(Pl, 9.0, seed=72)
        porous = -0.05 * (1 - smoothstep(0.0, 0.45, d)) + 0.02 * fbm(Pl, 12, 3, seed=73)
        creamy = 0.01 * fbm(Pl, 4, 2, seed=74)
        inner = porous * (1 - fill) + creamy * fill
        return outer * (1 - f) + inner * f

    def color(self, P, N, h):
        Pl, Nl = self.to_local(P, N)
        outer = super().color(Pl, Nl, h)
        f, fill = self.face(P, N), self.filling(P, N)
        dough = mix(col(232, 204, 158), col(206, 168, 116), fbm(Pl, 7, 3, seed=75))
        dough = dough * (0.85 + 3.0 * np.clip(h, -0.05, 0.02))[..., None]
        cream = self.cream * (0.95 + 0.05 * fbm(Pl, 3, 2, seed=76))[..., None]
        inner = mix(dough, cream, fill)
        return mix(outer, inner, f)


# ---------------------------------------------------------------------------
# 🍦 Crema care iese între cele două jumătăți (albă la cocos, gălbuie la vanilie)
# ---------------------------------------------------------------------------
class CreamBlob(Snack):
    nu, nv = 96, 56
    roughness = 0.3
    a, c, top, bot = 0.8, 2.9, 1.75, 1.0

    def __init__(self, name, color):
        self.name, self.cream = name, color

    def shape(self, u, v):
        th = 2 * np.pi * u
        ph = np.pi / 2 - np.pi * np.clip(v, 0, 1)
        c1, s1 = sgnpow(np.cos(ph), 0.75), sgnpow(np.sin(ph), 0.75)
        c2, s2 = sgnpow(np.cos(th), 0.8), sgnpow(np.sin(th), 0.8)
        z = self.c * c1 * s2
        bulge = 1 - 0.35 * (z / self.c) ** 2  # mai umflată la mijloc
        y = np.where(s1 > 0, self.top * s1 * bulge, self.bot * s1)
        x = self.a * c1 * c2 * (1 + 0.12 * np.sin(z * 3.3 + y * 1.5))
        P = np.stack([x, y, z], -1)
        P += 0.1 * (fbm(P, 0.9, 2, seed=77) - 0.5)[..., None] * np.array([1.0, 0.6, 0.3])
        return P

    def detail(self, P, N):
        return 0.008 * fbm(P, 4, 3, seed=78)

    def color(self, P, N, h):
        return self.cream * (0.94 + 0.06 * fbm(P, 2.5, 3, seed=79))[..., None]


# ---------------------------------------------------------------------------
# 🍗 Viva Chips „pulpiță”
# ---------------------------------------------------------------------------
class Chip(Snack):
    name = "Chips"
    nu, nv = 144, 64
    roughness = 0.8
    cx = 0.4

    def __init__(self):
        th = np.linspace(0, 2 * np.pi, 4097)
        t = np.linspace(0, 6.5, 3000)
        X = self.cx + np.outer(np.cos(th), t)
        Z = np.outer(np.sin(th), t)
        inside = self.sdf(X, Z) < 0
        last = np.where(inside.any(1), t[np.argmax(np.where(inside, t[None, :], -1), axis=1)], 0.5)
        # netezim conturul (fără vârfuri ascuțite la capătul osului)
        k = np.hanning(15)
        k /= k.sum()
        ext = np.concatenate([last[-8:-1], last, last[1:8]])
        self.th_tab, self.r_tab = th, np.convolve(ext, k, mode="valid")

    @staticmethod
    def sdf(x, z):
        body = (np.sqrt(((x + 1.3) / 2.5) ** 2 + (z / 2.35) ** 2) - 1) * 2.35
        px = np.clip(x, 0.3, 2.9)
        stick = np.sqrt((x - px) ** 2 + z**2) - (0.72 + 0.1 * smoothstep(1.8, 2.9, x))
        k1 = np.sqrt((x - 3.15) ** 2 + (z - 0.5) ** 2) - 0.62
        k2 = np.sqrt((x - 3.15) ** 2 + (z + 0.5) ** 2) - 0.62
        return _smin(_smin(body, stick, 1.1), _smin(k1, k2, 0.6), 0.4)

    def shape(self, u, v):
        th = 2 * np.pi * np.mod(u, 1.0)
        rho = np.sin(np.pi * np.clip(v, 0, 1))
        R = np.interp(th, self.th_tab, self.r_tab)
        x = self.cx + rho * R * np.cos(th)
        z = rho * R * np.sin(th)
        thick = 0.62 - 0.24 * smoothstep(0.0, 1.2, x) + 0.08 * smoothstep(2.5, 3.2, x)
        edge = np.clip(1 - rho**6, 0, 1) ** 0.5
        y = np.where(v < 0.5, thick * edge, -0.7 * thick * edge)
        y = y + 0.22 * (z / 2.4) ** 2 + 0.1 * (x / 4) ** 2
        return np.stack([x, y, z], -1)

    def waffle(self, P, N):
        ang = math.radians(28)
        qx = (P[..., 0] * math.cos(ang) - P[..., 2] * math.sin(ang)) / 0.66
        qz = (P[..., 0] * math.sin(ang) + P[..., 2] * math.cos(ang)) / 0.66
        fx = np.abs(qx - np.floor(qx) - 0.5) / 0.34
        fz = np.abs(qz - np.floor(qz) - 0.5) / 0.24
        cell = smoothstep(1.15, 0.8, np.maximum(fx, fz))
        onTop = smoothstep(0.2, 0.6, N[..., 1])
        away = 1 - smoothstep(-0.2, 0.0, self.sdf(P[..., 0], P[..., 2]) + 0.35)
        return cell * onTop * away

    def detail(self, P, N):
        w = self.waffle(P, N)
        d, _ = worley(P, 9, seed=41)
        bubbles = 0.012 * (1 - smoothstep(0.0, 0.5, d))
        return -0.06 * w + 0.015 * fbm(P, 10, 3, seed=42) + bubbles

    def color(self, P, N, h):
        n1 = fbm(P, 4, 4, seed=43)
        base = mix(col(240, 216, 152), col(222, 182, 108), np.clip(n1 * 1.2 - 0.2, 0, 1))
        rim = smoothstep(-0.45, -0.05, self.sdf(P[..., 0], P[..., 2]))
        base = mix(base, col(214, 160, 84), 0.45 * rim)
        w = self.waffle(P, N)
        season = mix(col(226, 138, 58), col(196, 92, 34), fbm(P, 8, 2, seed=44))
        base = mix(base, season, 0.85 * w)
        d, ident = worley(P, 7, seed=45)
        paprika = (ident < 0.08) & (d < 0.22) & (N[..., 1] > 0)
        base = np.where(paprika[..., None], col(176, 64, 28), base)
        return base * (0.92 + 1.5 * np.clip(h, -0.06, 0.03))[..., None]


# ---------------------------------------------------------------------------
# ❤️ Nutella Biscuits
# ---------------------------------------------------------------------------
class Biscuit(Snack):
    name = "Biscuit"
    nu, nv = 128, 72
    roughness = 0.75
    R, H, re = 4.0, 2.2, 0.42

    def __init__(self):
        R, H, re = self.R, self.H, self.re
        pts = []
        for r in np.linspace(0, R - re, 400):
            pts.append((r, H))
        for a in np.linspace(np.pi / 2, 0, 80):
            pts.append((R - re + re * np.cos(a), H - re + re * np.sin(a)))
        for y in np.linspace(H - re, re, 120):
            pts.append((R, y))
        for a in np.linspace(0, -np.pi / 2, 80):
            pts.append((R - re + re * np.cos(a), re + re * np.sin(a)))
        for r in np.linspace(R - re, 0, 400):
            pts.append((r, 0.0))
        pts = np.array(pts)
        d = np.sqrt((np.diff(pts, axis=0) ** 2).sum(1))
        s = np.concatenate([[0], np.cumsum(d)])
        self.s = s / s[-1]
        self.prof = pts

    @staticmethod
    def heart(x, z):
        """Distanța (cu semn) până la marginea inimii: romb + două cercuri; vârful spre -X."""
        X, Y, d = z, x - 0.05, 1.3
        diamond = (np.abs(X) + np.abs(Y) - d) / math.sqrt(2)
        r = d / math.sqrt(2)
        c1 = np.sqrt((X - d / 2) ** 2 + (Y - d / 2) ** 2) - r
        c2 = np.sqrt((X + d / 2) ** 2 + (Y - d / 2) ** 2) - r
        return np.minimum(diamond, np.minimum(c1, c2))

    def shape(self, u, v):
        th = 2 * np.pi * u
        vv = np.clip(v, 0, 1)
        r = np.interp(vv, self.s, self.prof[:, 0])
        y = np.interp(vv, self.s, self.prof[:, 1])
        x, z = r * np.cos(th), r * np.sin(th)
        topm = smoothstep(self.H - 0.05, self.H, y)
        raised = 0.13 * smoothstep(0.08, -0.1, self.heart(x, z)) + 0.07 * smoothstep(3.25, 3.45, r)
        y = y + topm * raised
        band = smoothstep(1.25, 1.35, y) * smoothstep(1.7, 1.6, y)
        r2 = r - 0.06 * band * smoothstep(3.9, 4.0, r)
        return np.stack([r2 * np.cos(th), y, r2 * np.sin(th)], -1)

    def polar(self, P):
        r = np.hypot(P[..., 0], P[..., 2])
        th = np.arctan2(P[..., 2], P[..., 0])
        return r, th

    def dashes(self, P, N):
        r, th = self.polar(P)
        a = th * 38 / (2 * np.pi)
        fa = np.abs(a - np.floor(a) - 0.5)
        return smoothstep(0.2, 0.1, fa) * smoothstep(0.3, 0.15, np.abs(r - 2.95)) * smoothstep(0.6, 0.9, N[..., 1])

    def detail(self, P, N):
        hv = self.heart(P[..., 0], P[..., 2])
        outline = smoothstep(0.08, 0.0, np.abs(hv)) * smoothstep(0.6, 0.9, N[..., 1])
        d, _ = worley(P, 8, seed=51)
        pores = -0.012 * (1 - smoothstep(0.0, 0.3, d))
        return -0.07 * self.dashes(P, N) - 0.03 * outline + 0.014 * fbm(P, 10, 3, seed=52) + pores

    def color(self, P, N, h):
        r, _ = self.polar(P)
        y = P[..., 1]
        n1 = fbm(P, 3, 4, seed=53)
        dough = mix(col(226, 172, 102), col(206, 146, 78), np.clip(n1 * 1.3 - 0.3, 0, 1))
        heart = smoothstep(0.08, -0.1, self.heart(P[..., 0], P[..., 2])) * smoothstep(0.6, 0.9, N[..., 1])
        dough = mix(dough, col(236, 190, 122), 0.6 * heart)
        toast = smoothstep(3.4, 4.0, r) * smoothstep(0.2, 0.9, N[..., 1]) + smoothstep(0.5, 0.0, np.abs(N[..., 1]) - 0.3)
        dough = mix(dough, col(184, 118, 56), 0.45 * np.clip(toast, 0, 1))
        dough = mix(dough, col(160, 100, 48), 0.8 * self.dashes(P, N))
        wob = 0.05 * (fbm(P, 2.5, 2, seed=54) - 0.5)
        band = smoothstep(1.28, 1.34, y + wob) * smoothstep(1.66, 1.6, y + wob) * smoothstep(0.5, 0.2, np.abs(N[..., 1]))
        nutella = mix(col(66, 34, 20), col(96, 54, 32), fbm(P, 6, 2, seed=55))
        out = mix(dough, nutella, band)
        return out * (0.93 + 1.6 * np.clip(h, -0.07, 0.03))[..., None]


# ---------------------------------------------------------------------------
# 🍩 Gogoșelele cu zahăr (roz, portocalii, crem)
# ---------------------------------------------------------------------------
class Donut(Snack):
    nu, nv = 112, 64
    roughness = 0.7
    R, Ht, Hb, e = 3.5, 1.75, 1.25, 0.72

    def __init__(self, name, base, dark, band, crystal, powder):
        self.name, self.base, self.dark, self.band, self.crystal, self.powder = name, base, dark, band, crystal, powder

    def shape(self, u, v):
        th = 2 * np.pi * u
        ph = np.pi / 2 - np.pi * np.clip(v, 0, 1)
        c1, s1 = sgnpow(np.cos(ph), self.e), sgnpow(np.sin(ph), self.e)
        y = np.where(s1 > 0, self.Ht * s1, self.Hb * s1)
        r = self.R * c1
        dirs = np.stack([np.cos(th), y / self.Ht, np.sin(th)], -1)
        r = r * (1 + 0.05 * (fbm(dirs, 1.2, 2, seed=61) - 0.5))
        return np.stack([r * np.cos(th), y, r * np.sin(th)], -1)

    def detail(self, P, N):
        d, _ = worley(P, 16, seed=62)
        sugar = 0.018 * (1 - smoothstep(0.0, 0.45, d))
        return sugar + 0.02 * fbm(P, 4, 3, seed=63)

    def color(self, P, N, h):
        n1 = fbm(P, 2.2, 4, seed=64)
        base = mix(self.base, self.dark, np.clip(n1 * 1.4 - 0.35, 0, 1))
        eq = np.exp(-(((P[..., 1] + 0.05) / 0.22) ** 2))
        base = mix(base, self.band, 0.7 * eq)
        if self.powder:
            p = fbm(P, 1.4, 4, seed=65)
            base = mix(base, col(252, 250, 246), smoothstep(0.42, 0.62, p) * smoothstep(-0.3, 0.4, N[..., 1]))
            patch = fbm(P, 2.0, 3, seed=66)
            base = mix(base, col(210, 160, 104), 0.6 * smoothstep(0.6, 0.72, patch))
        d, ident = worley(P, 16, seed=62)
        crystal = (1 - smoothstep(0.0, 0.4, d)) * (ident < 0.55)
        base = mix(base, self.crystal, 0.75 * crystal)
        return base * (0.94 + 1.2 * np.clip(h, -0.03, 0.04))[..., None]


# ---------------------------------------------------------------------------
# 🐆 Covor cu blană de leopard (dreptunghi plat cu tiv de piele întoarsă)
# Nu e o suprafață închisă ca snack-urile: e o grilă plată, cu textura întinsă
# drept pe deasupra, și o bordură care coboară până la podea.
# ---------------------------------------------------------------------------
class LeopardRug(Snack):
    name = "CovorLeopard"
    roughness = 0.9
    tex = (2048, 1024)
    nrm_tex = (1024, 512)
    SX, SZ, T = 22.0, 12.0, 0.2
    BORDER = 0.5
    nx, nz = 120, 66

    def edge(self, x, z):
        return np.minimum(self.SX / 2 - np.abs(x), self.SZ / 2 - np.abs(z))

    def height(self, x, z):
        e = np.clip(self.edge(x, z), 0, None)
        roll = np.sqrt(smoothstep(0.0, 0.3, e))  # marginea rotunjită
        rim = 0.035 * smoothstep(0.05, 0.15, e) * smoothstep(self.BORDER + 0.04, self.BORDER - 0.04, e)
        return 0.05 + (self.T - 0.05) * roll + rim

    @staticmethod
    def _grid(n, size):
        t = np.linspace(-1, 1, n + 1)
        return size / 2 * np.sin(np.pi / 2 * t)  # mai des la margini

    def mesh(self):
        xs, zs = self._grid(self.nx, self.SX), self._grid(self.nz, self.SZ)
        X, Z = np.meshgrid(xs, zs)  # rânduri = z
        top = np.stack([X, self.height(X, Z), Z], -1).reshape(-1, 3)
        uv_top = np.stack([X / self.SX + 0.5, Z / self.SZ + 0.5], -1).reshape(-1, 2)
        cols = self.nx + 1
        tris = []
        for j in range(self.nz):
            for i in range(self.nx):
                a = j * cols + i
                tris.append((a, a + cols, a + 1))
                tris.append((a + 1, a + cols, a + cols + 1))
        # bordura: inelul de margine, de sus până la podea
        ring = (
            [(0, i) for i in range(self.nx)]
            + [(j, self.nx) for j in range(self.nz)]
            + [(self.nz, i) for i in range(self.nx, 0, -1)]
            + [(j, 0) for j in range(self.nz, 0, -1)]
        )
        ring_idx = [j * cols + i for j, i in ring]
        n0 = len(top)
        rtop = top[ring_idx]
        rbot = rtop.copy()
        rbot[:, 1] = 0
        P = np.concatenate([top, rtop, rbot])
        uv = np.concatenate([uv_top, uv_top[ring_idx], uv_top[ring_idx]])
        m = len(ring_idx)
        for k in range(m):
            a, b = n0 + k, n0 + (k + 1) % m
            c, d = a + m, b + m
            for t in ((a, c, b), (b, c, d)):
                n = np.cross(P[t[1]] - P[t[0]], P[t[2]] - P[t[0]])
                mid = P[list(t)].mean(0)
                out = np.array([mid[0], 0, mid[2]])
                tris.append(t if n @ out > 0 else (t[0], t[2], t[1]))
        tri = np.array(tris, dtype=np.int64)
        fn = np.cross(P[tri[:, 1]] - P[tri[:, 0]], P[tri[:, 2]] - P[tri[:, 0]])
        vn = np.zeros_like(P)
        for k in range(3):
            np.add.at(vn, tri[:, k], fn)
        vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-12)
        return P, vn, uv, tri

    def pixels(self, w, h):
        x = ((np.arange(w) + 0.5) / w - 0.5) * self.SX
        z = ((np.arange(h) + 0.5) / h - 0.5) * self.SZ
        X, Z = np.meshgrid(x, z)
        return X, Z

    def fur(self, X, Z):
        """relieful blănii: fire scurte culcate pe lungime, plus tighelul tivului"""
        P = np.stack([X * 0.25, np.zeros_like(X), Z * 1.0], -1)
        strands = 0.012 * fbm(P, 14, 3, seed=91) + 0.006 * fbm(np.stack([X, X * 0, Z], -1), 30, 2, seed=92)
        e = self.edge(X, Z)
        band = smoothstep(self.BORDER + 0.03, self.BORDER - 0.03, e)
        stitch_line = 1 - smoothstep(0.02, 0.05, np.abs(e - (self.BORDER - 0.13)))
        along = np.where(np.abs(np.abs(X) - self.SX / 2) < np.abs(np.abs(Z) - self.SZ / 2), Z, X)
        dashes = smoothstep(0.1, 0.3, np.sin(along * 2 * np.pi / 0.32))
        return strands * (1 - band) + band * (0.004 * fbm(np.stack([X, X * 0, Z], -1), 8, 2, seed=93) - 0.012 * stitch_line * dashes)

    @staticmethod
    def cells(X, Z, freq, seed):
        """Worley 2D: distanța și direcția spre cel mai apropiat centru, plus F2 și un id"""
        qx, qz = X * freq, Z * freq
        ix, iz = np.floor(qx).astype(np.int64), np.floor(qz).astype(np.int64)
        f1 = np.full(X.shape, 9.0)
        f2 = np.full(X.shape, 9.0)
        vx, vz, ident = np.zeros(X.shape), np.zeros(X.shape), np.zeros(X.shape)
        zero = np.zeros_like(ix)
        for dx in (-1, 0, 1):
            for dz in (-1, 0, 1):
                cx, cz = ix + dx, iz + dz
                ox = cx + 0.15 + 0.7 * _hash(cx, zero, cz, seed)
                oz = cz + 0.15 + 0.7 * _hash(cx, zero, cz, seed + 1)
                ddx, ddz = qx - ox, qz - oz
                d = np.sqrt(ddx**2 + ddz**2)
                closer = d < f1
                f2 = np.where(closer, f1, np.minimum(f2, d))
                f1 = np.where(closer, d, f1)
                vx, vz = np.where(closer, ddx, vx), np.where(closer, ddz, vz)
                ident = np.where(closer, _hash(cx, zero, cz, seed + 2), ident)
        return f1, f2, np.arctan2(vz, vx), ident

    def leopard(self, X, Z):
        """1 = pată neagră; și cât de închis e centrul rozetei"""
        Y0 = np.zeros_like(X)
        P = np.stack([X, Y0, Z], -1)
        wx = X + 0.5 * (fbm(P, 0.5, 3, seed=81) - 0.5)
        wz = Z + 0.5 * (fbm(P, 0.5, 3, seed=82) - 0.5)
        f1, f2, ang, ident = self.cells(wx * 0.85, wz, 0.82, seed=83)
        Q = np.stack([wx, Y0, wz], -1)
        edge_n = 0.12 * (fbm(Q, 3.2, 3, seed=84) - 0.5)
        size = 0.85 + 0.3 * ident  # rozete mai mari și mai mici
        # cât loc e până la vecin: rozetele umplu celula, cu o dungă de fond între ele
        room = np.clip(0.5 * (f1 + f2) * 0.9, 0.25, 0.6)
        r_in = (0.17 + 0.05 * ident) * size
        r_out = np.minimum(r_in + 0.2 * size, room)
        wob = 0.05 * (fbm(np.stack([np.cos(ang) + ident * 5, ident, np.sin(ang)], -1), 1.6, 2, seed=90) - 0.5)
        d = f1 + edge_n + wob
        ring = smoothstep(r_in - 0.02, r_in + 0.03, d) * smoothstep(r_out + 0.02, r_out - 0.03, d)
        # inelul rupt în câteva pete neregulate: zgomot pe cercul din jurul centrului
        circ = np.stack([np.cos(ang) * 1.1 + ident * 37.0, ident * 11.0, np.sin(ang) * 1.1], -1)
        gap = fbm(circ, 1.0, 3, seed=85) + 0.08 * (fbm(Q, 1.5, 2, seed=89) - 0.5)
        ring *= smoothstep(0.34, 0.46, gap)
        center = smoothstep(r_in + 0.01, r_in - 0.06, d)
        solid = ident < 0.12  # unele sunt doar pete pline
        spot = smoothstep(0.2, 0.14, d)
        dark = np.where(solid, spot, ring)
        warm = np.where(solid, 0.0, center)
        # pistrui mici în dungile de fond
        d2, _, _, id2 = self.cells(wx, wz, 3.1, seed=87)
        free = smoothstep(r_out + 0.03, r_out + 0.1, d)
        speck = smoothstep(0.16, 0.1, d2 + 0.06 * (fbm(Q, 7, 2, seed=88) - 0.5)) * (id2 < 0.22) * free
        return np.clip(np.maximum(dark, speck), 0, 1), warm

    def paint(self, X, Z, hgt):
        Y0 = np.zeros_like(X)
        P = np.stack([X, Y0, Z], -1)
        big = fbm(P, 0.18, 3, seed=94)
        base = mix(col(214, 150, 70), col(236, 190, 116), smoothstep(0.25, 0.75, big))
        dark, warm = self.leopard(X, Z)
        base = mix(base, col(186, 114, 46), 0.7 * warm)
        ink = mix(col(36, 24, 16), col(58, 38, 24), fbm(P, 4, 2, seed=95))
        c = mix(base, ink, dark)
        # fire de blană: dungi fine pe lungime
        streak = fbm(np.stack([X * 0.2, Y0, Z * 1.2], -1), 18, 3, seed=96)
        c = c * (0.88 + 0.2 * streak)[..., None] * (0.96 + 2.0 * np.clip(hgt, -0.02, 0.02))[..., None]
        # tivul de piele întoarsă, cu tighel deschis la culoare
        e = self.edge(X, Z)
        band = smoothstep(self.BORDER + 0.03, self.BORDER - 0.03, e)
        suede = mix(col(70, 44, 30), col(92, 60, 40), fbm(P, 5, 3, seed=97))
        stitch_line = 1 - smoothstep(0.02, 0.05, np.abs(e - (self.BORDER - 0.13)))
        along = np.where(np.abs(np.abs(X) - self.SX / 2) < np.abs(np.abs(Z) - self.SZ / 2), Z, X)
        dashes = smoothstep(0.1, 0.3, np.sin(along * 2 * np.pi / 0.32))
        suede = mix(suede, col(196, 160, 112), stitch_line * dashes)
        return mix(c, suede, band)

    def bake(self):
        W, H = self.tex
        X, Z = self.pixels(W, H)
        C = np.clip(self.paint(X, Z, self.fur(X, Z)), 0, 1)
        color_img = Image.fromarray((C * 255 + 0.5).astype(np.uint8), "RGB")

        W2, H2 = self.nrm_tex
        X2, Z2 = self.pixels(W2, H2)
        eps = 0.01
        dhdx = (self.fur(X2 + eps, Z2) - self.fur(X2 - eps, Z2)) / (2 * eps)
        dhdz = (self.fur(X2, Z2 + eps) - self.fur(X2, Z2 - eps)) / (2 * eps)
        n = np.stack([-dhdx, np.ones_like(dhdx), -dhdz], -1)
        n /= np.linalg.norm(n, axis=-1, keepdims=True)
        # spațiul tangent: roșu = +x (u), verde = spre v mai mic = -z, albastru = sus
        ts = np.stack([n[..., 0], -n[..., 2], n[..., 1]], -1)
        nrm_img = Image.fromarray(((ts * 0.5 + 0.5) * 255 + 0.5).astype(np.uint8), "RGB")

        P2 = np.stack([X2, self.height(X2, Z2), Z2], -1)
        C2 = np.clip(self.paint(X2, Z2, self.fur(X2, Z2)), 0, 1)
        return color_img, nrm_img, (P2, n, C2)


SNACKS = [
    Bueno(),
    Pillow("PernitaCocos", col(156, 96, 54), col(112, 64, 34), flakes=True),
    Pillow("PernitaVanilie", col(206, 150, 86), col(168, 110, 56), flakes=False),
    PillowHalf("PernitaCocosStanga", col(156, 96, 54), col(112, 64, 34), True, col(252, 251, 246), -1),
    PillowHalf("PernitaCocosDreapta", col(156, 96, 54), col(112, 64, 34), True, col(252, 251, 246), 1),
    PillowHalf("PernitaVanilieStanga", col(206, 150, 86), col(168, 110, 56), False, col(250, 222, 132), -1),
    PillowHalf("PernitaVanilieDreapta", col(206, 150, 86), col(168, 110, 56), False, col(250, 222, 132), 1),
    CreamBlob("CremaCocos", col(252, 251, 246)),
    CreamBlob("CremaVanilie", col(250, 222, 132)),
    Chip(),
    Biscuit(),
    Donut("GogoasaRoz", col(220, 116, 138), col(196, 88, 112), col(238, 176, 186), col(252, 232, 238), False),
    Donut("GogoasaPortocalie", col(206, 120, 52), col(170, 86, 32), col(232, 178, 112), col(244, 206, 158), False),
    Donut("GogoasaCrem", col(236, 212, 178), col(214, 176, 130), col(246, 230, 206), col(255, 252, 248), True),
    LeopardRug(),
]


# ---------------------------------------------------------------------------
# GLB (glTF binar) scris de mână, fără biblioteci în plus
# ---------------------------------------------------------------------------
def png_bytes(img):
    b = io.BytesIO()
    img.save(b, "PNG", optimize=True)
    return b.getvalue()


def write_glb(path, items):
    buf = bytearray()
    gl = {
        "asset": {"version": "2.0", "generator": "DIVA make_snacks.py"},
        "scene": 0,
        "scenes": [{"name": "DivaSnacks", "nodes": []}],
        "nodes": [],
        "meshes": [],
        "materials": [],
        "textures": [],
        "images": [],
        "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 33071}],
        "accessors": [],
        "bufferViews": [],
        "buffers": [],
    }

    def view(data, target=None):
        while len(buf) % 4:
            buf.append(0)
        bv = {"buffer": 0, "byteOffset": len(buf), "byteLength": len(data)}
        if target:
            bv["target"] = target
        buf.extend(data)
        gl["bufferViews"].append(bv)
        return len(gl["bufferViews"]) - 1

    def accessor(arr, kind, ctype, target, minmax=False):
        acc = {"bufferView": view(arr.tobytes(), target), "componentType": ctype, "count": len(arr), "type": kind}
        if minmax:
            acc["min"] = arr.min(0).tolist()
            acc["max"] = arr.max(0).tolist()
        gl["accessors"].append(acc)
        return len(gl["accessors"]) - 1

    def texture(img):
        gl["images"].append({"bufferView": view(png_bytes(img)), "mimeType": "image/png"})
        gl["textures"].append({"sampler": 0, "source": len(gl["images"]) - 1})
        return len(gl["textures"]) - 1

    x = 0.0
    for snack, (P, Nv, UV, tri), color_img, nrm_img in items:
        pos = accessor(P.astype("<f4"), "VEC3", 5126, 34962, True)
        nrm = accessor(Nv.astype("<f4"), "VEC3", 5126, 34962)
        uv = accessor(UV.astype("<f4"), "VEC2", 5126, 34962)
        idx = accessor(tri.astype("<u4").ravel(), "SCALAR", 5125, 34963)
        gl["materials"].append(
            {
                "name": snack.name,
                "pbrMetallicRoughness": {
                    "baseColorTexture": {"index": texture(color_img)},
                    "metallicFactor": 0.0,
                    "roughnessFactor": snack.roughness,
                },
                "normalTexture": {"index": texture(nrm_img)},
            }
        )
        gl["meshes"].append(
            {
                "name": snack.name,
                "primitives": [
                    {
                        "attributes": {"POSITION": pos, "NORMAL": nrm, "TEXCOORD_0": uv},
                        "indices": idx,
                        "material": len(gl["materials"]) - 1,
                    }
                ],
            }
        )
        width = float(P[:, 0].max() - P[:, 0].min())
        gl["nodes"].append({"name": snack.name, "mesh": len(gl["meshes"]) - 1, "translation": [x + width / 2, 0, 0]})
        gl["scenes"][0]["nodes"].append(len(gl["nodes"]) - 1)
        x += width + 2

    while len(buf) % 4:
        buf.append(0)
    gl["buffers"].append({"byteLength": len(buf)})
    js = json.dumps(gl, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    total = 12 + 8 + len(js) + 8 + len(buf)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total))
        f.write(struct.pack("<II", len(js), 0x4E4F534A) + js)
        f.write(struct.pack("<II", len(buf), 0x004E4942) + bytes(buf))


# ---------------------------------------------------------------------------
# poză de control (randare simplă prin puncte, fără placă video)
# ---------------------------------------------------------------------------
def render(snack, data, size=360):
    P, Np, C = (x.reshape(-1, 3) for x in data)
    yaw, pitch = math.radians(-35), math.radians(32)
    Ry = np.array([[math.cos(yaw), 0, math.sin(yaw)], [0, 1, 0], [-math.sin(yaw), 0, math.cos(yaw)]])
    Rx = np.array([[1, 0, 0], [0, math.cos(pitch), -math.sin(pitch)], [0, math.sin(pitch), math.cos(pitch)]])
    M = Rx @ Ry
    Q = P @ M.T
    Nq = Np @ M.T
    L = np.array([-0.45, 0.75, 0.5])
    L /= np.linalg.norm(L)
    diff = np.clip(Nq @ L, 0, 1)
    Hh = L + np.array([0, 0, 1.0])
    Hh /= np.linalg.norm(Hh)
    spec = np.clip(Nq @ Hh, 0, 1) ** 40 * (1 - snack.roughness) * 0.9
    shade = C * (0.38 + 0.75 * diff)[:, None] + spec[:, None]
    lo, hi = Q[:, :2].min(0), Q[:, :2].max(0)
    scale = (size - 30) / max(hi - lo)
    px = ((Q[:, 0] - lo[0]) * scale + 15).astype(int)
    py = (size - 1 - ((Q[:, 1] - lo[1]) * scale + 15)).astype(int)
    front = Nq[:, 2] > -0.05  # doar fețele întoarse spre cameră
    Q, shade = Q[front], shade[front]
    px, py = px[front], py[front]
    order = np.argsort(Q[:, 2])
    img = np.full((size + 1, size + 1, 3), 0.93)
    for oy in (0, 1):
        for ox in (0, 1):
            img[py[order] + oy, px[order] + ox] = np.clip(shade[order], 0, 1)
    img = img[:size, :size]
    return Image.fromarray((img * 255).astype(np.uint8))


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    preview = "--preview" in sys.argv
    only = [a for a in sys.argv[1:] if not a.startswith("--")]
    items, tiles = [], []
    for snack in SNACKS:
        if only and snack.name not in only:
            continue
        mesh = snack.mesh()
        color_img, nrm_img, data = snack.bake()
        print(f"{snack.name:18s} {len(mesh[3]):6d} triunghiuri, mărime {np.ptp(mesh[0], axis=0).round(2)}")
        items.append((snack, mesh, color_img, nrm_img))
        if preview:
            tiles.append(render(snack, data))
    if not only:
        OUT.parent.mkdir(exist_ok=True)
        write_glb(OUT, items)
        print(f"scris {OUT.relative_to(ROOT)} ({OUT.stat().st_size // 1024} KB)")
    elif "--glb" in sys.argv:
        # doar snack-urile alese, ca să reimporți numai ce s-a schimbat
        part = ROOT / "build" / "snacks" / ("_".join(only) + ".glb")
        part.parent.mkdir(parents=True, exist_ok=True)
        write_glb(part, items)
        print(f"scris {part.relative_to(ROOT)} ({part.stat().st_size // 1024} KB)")
    if tiles:
        cols = 3
        rows = (len(tiles) + cols - 1) // cols
        sheet = Image.new("RGB", (cols * 360, rows * 360), (240, 240, 240))
        for k, t in enumerate(tiles):
            sheet.paste(t, ((k % cols) * 360, (k // cols) * 360))
        PREVIEW.parent.mkdir(exist_ok=True)
        sheet.save(PREVIEW)
        print(f"scris {PREVIEW.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
