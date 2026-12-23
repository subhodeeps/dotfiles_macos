"""Figures of photon_sphere.tex in the amore style (https://github.com/subhodeeps/amore.mplstyle), with M = 1.

    uv run --with git+https://github.com/subhodeeps/amore.mplstyle demo/photon_sphere.py

Writes figures/potential.pdf, orbits.pdf and shadow.pdf. In all of them blue is the computed quantity, red the
critical photon with b = b_c, and slate the photons that fall in.
"""
from pathlib import Path

import amore
import matplotlib.pyplot as plt
import numpy as np

OUT = Path(__file__).parent / "figures"
B_C = 3 * np.sqrt(3)
BLUE, RED, SLATE = (amore.palette(name) for name in ("blue", "red", "slate"))
WIDTH = 4.0  # inches; the column is 3.4 wide, so the text of the style prints at about 9 pt


def potential():
    """V / L^2 against r, with the levels 1/b^2 of a captured, a critical and a scattered photon."""
    r = np.linspace(2, 12, 600)
    fig, ax = plt.subplots(figsize=(WIDTH, 2.5), layout="constrained")
    ax.plot(r, (1 - 2 / r) / r**2, color=BLUE["ink"], lw=1.6)
    levels = (4.6, SLATE["main"], "-.", r"$b=4.6\,M$"), (B_C, RED["main"], "-", r"$b=b_c$"), (6.5, BLUE["main"], "--", r"$b=6.5\,M$")
    for b, color, style, label in levels:
        start = 2
        if b > B_C:  # the photon comes from infinity and turns at the largest root of r^3 = b^2 (r - 2)
            start = max(np.roots([1, 0, -b**2, 2 * b**2]).real)
            ax.plot(start, 1 / b**2, "o", ms=4, color=color, mec=BLUE["ink"], mew=0.6, zorder=3)
        ax.plot([start, 12], [1 / b**2] * 2, color=color, ls=style)
        ax.text(11.6, 1 / b**2 + 0.0008, label, ha="right", va="bottom", fontsize=9)
    ax.plot(3, 1 / 27, "o", ms=4.5, color=RED["ink"], zorder=4)
    ax.set(xlim=(2, 12), ylim=(0, 0.055), xlabel=r"$r/M$", ylabel=r"$M^2V/L^2$")
    amore.save(fig, OUT / "potential", formats=("pdf",))


def path(b, start=14.0, step=2e-3, turns=2.2):
    """The path of a photon from x = start with impact parameter b: u'' = 3u^2 - u for u(phi) = 1/r."""
    phi, u = np.arctan2(b, start), 1 / np.hypot(b, start)
    v = np.sqrt(1 / b**2 - u**2 + 2 * u**3)
    points = [(phi, u)]
    slope = lambda u, v: np.array([v, 3 * u * u - u])
    while 1 / 40 < u < 0.5 and phi < turns * 2 * np.pi:
        y = np.array([u, v])
        k1 = slope(*y); k2 = slope(*(y + step / 2 * k1)); k3 = slope(*(y + step / 2 * k2)); k4 = slope(*(y + step * k3))
        u, v = y + step / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        phi += step
        points.append((phi, u))
    phi, u = np.array(points).T
    return np.cos(phi) / u, np.sin(phi) / u


def orbits():
    """Photon paths in the equatorial plane."""
    fig, ax = plt.subplots(figsize=(WIDTH, 3.15), layout="constrained")
    for b in np.arange(1, 10.1, 0.75):
        captured = b < B_C
        ax.plot(*path(b), color=(SLATE if captured else BLUE)["main"], lw=0.9, ls="-." if captured else "-")
    ax.plot(*path(B_C * (1 + 1e-7)), color=RED["main"], lw=1.5, zorder=3)
    angle = np.linspace(0, 2 * np.pi, 400)
    ax.plot(3 * np.cos(angle), 3 * np.sin(angle), color=RED["ink"], lw=0.9, ls="--", zorder=4)
    ax.fill(2 * np.cos(angle), 2 * np.sin(angle), color="black", zorder=5)
    ax.set(xlim=(-10, 12), ylim=(-6, 10.5), xlabel=r"$x/M$", ylabel=r"$y/M$", aspect="equal")
    amore.save(fig, OUT / "orbits", formats=("pdf",))


def shadow():
    """Angular radius of the shadow for a static observer at r_o."""
    r = np.concatenate([2 + np.linspace(0, 1, 300) ** 2, np.linspace(3, 16, 500)])
    psi = np.degrees(np.arcsin(np.minimum(1, B_C * np.sqrt(1 - 2 / r) / r)))
    psi = np.where(r < 3, 180 - psi, psi)
    fig, ax = plt.subplots(figsize=(WIDTH, 2.6), layout="constrained")
    ax.fill_between(r, psi, color=BLUE["light"], alpha=0.45, lw=0)
    ax.plot(r, psi, color=BLUE["ink"], lw=1.6)
    for x, y, label in (3, 90, r"$r_o=3M$"), (6, 45, r"$r_o=6M$"):
        ax.plot(x, y, "o", ms=4.5, color=RED["ink"], zorder=3)
        ax.annotate(label, (x, y), (6, 5), textcoords="offset points", fontsize=9)
    ax.set(xlim=(2, 16), ylim=(0, 180), yticks=range(0, 181, 45), xlabel=r"$r_o/M$", ylabel=r"$\psi_s$")
    ax.set_yticklabels([rf"${y}^\circ$" for y in range(0, 181, 45)])
    ax.minorticks_on()
    amore.save(fig, OUT / "shadow", formats=("pdf",))


if __name__ == "__main__":
    amore.use()
    OUT.mkdir(exist_ok=True)
    potential()
    orbits()
    shadow()
