#!/usr/bin/env python3
"""
Pure-Python Vector PDF 1.4 + SVG Figure Generator for `dipolar-geometry`:
  - papers/figures/fig1_multipolar_cd_tower_2powk.{pdf,svg}
  - papers/figures/fig2_branchless_tradeoff_benchmarks.{pdf,svg}
"""
from __future__ import annotations
import math
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "papers", "figures")
os.makedirs(OUT_DIR, exist_ok=True)


def hex_rgb(h: str):
    h = h.lstrip("#")
    return int(h[0:2], 16) / 255.0, int(h[2:4], 16) / 255.0, int(h[4:6], 16) / 255.0


def pdf_escape(s: str) -> str:
    return s.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")


class VectorCanvas:
    def __init__(self, width: float, height: float):
        self.w = float(width)
        self.h = float(height)
        self.pdf_ops = []
        self.svg_ops = [
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w:.0f} {self.h:.0f}" width="{self.w:.0f}" height="{self.h:.0f}">',
            '<rect width="100%" height="100%" fill="#ffffff"/>',
        ]
        self.rect(0, 0, self.w, self.h, fill="#ffffff", stroke=None)

    def _py(self, y: float) -> float:
        return self.h - y

    def rect(self, x, y, w, h, fill=None, stroke=None, lw=1.0):
        self.pdf_ops.append("q")
        if fill:
            r, g, b = hex_rgb(fill)
            self.pdf_ops.append(f"{r:.3f} {g:.3f} {b:.3f} rg")
        if stroke:
            r, g, b = hex_rgb(stroke)
            self.pdf_ops.append(f"{r:.3f} {g:.3f} {b:.3f} RG {lw:.2f} w")
        py = self._py(y + h)
        op = "B" if (fill and stroke) else ("f" if fill else "S")
        self.pdf_ops.append(f"{x:.2f} {py:.2f} {w:.2f} {h:.2f} re {op}")
        self.pdf_ops.append("Q")
        f_attr = f'fill="{fill}"' if fill else 'fill="none"'
        s_attr = f'stroke="{stroke}" stroke-width="{lw:.2f}"' if stroke else ""
        self.svg_ops.append(f'<rect x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}" {f_attr} {s_attr}/>')

    def line(self, x1, y1, x2, y2, stroke="#000000", lw=1.0, dash=None):
        r, g, b = hex_rgb(stroke)
        self.pdf_ops.append("q")
        self.pdf_ops.append(f"{r:.3f} {g:.3f} {b:.3f} RG {lw:.2f} w")
        if dash:
            d_str = " ".join(f"{v:.1f}" for v in dash)
            self.pdf_ops.append(f"[{d_str}] 0 d")
        self.pdf_ops.append(f"{x1:.2f} {self._py(y1):.2f} m {x2:.2f} {self._py(y2):.2f} l S")
        self.pdf_ops.append("Q")
        d_svg = f' stroke-dasharray="{",".join(str(v) for v in dash)}"' if dash else ""
        self.svg_ops.append(
            f'<line x1="{x1:.2f}" y1="{y1:.2f}" x2="{x2:.2f}" y2="{y2:.2f}" stroke="{stroke}" stroke-width="{lw:.2f}"{d_svg}/>'
        )

    def text(self, x, y, s, size=9.0, color="#0f172a", bold=False, align="left"):
        r, g, b = hex_rgb(color)
        font = "/F2" if bold else "/F1"
        est_w = len(s) * size * (0.53 if bold else 0.49)
        tx = x - (est_w * 0.5 if align == "center" else (est_w if align == "right" else 0.0))
        self.pdf_ops.append("q")
        self.pdf_ops.append(f"BT {font} {size:.1f} Tf {r:.3f} {g:.3f} {b:.3f} rg {tx:.2f} {self._py(y):.2f} Td ({pdf_escape(s)}) Tj ET")
        self.pdf_ops.append("Q")
        anchor = {"left": "start", "center": "middle", "right": "end"}[align]
        fw = "bold" if bold else "normal"
        s_esc = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        self.svg_ops.append(
            f'<text x="{x:.2f}" y="{y:.2f}" font-family="Helvetica, Arial, sans-serif" font-size="{size:.1f}" '
            f'font-weight="{fw}" fill="{color}" text-anchor="{anchor}">{s_esc}</text>'
        )

    def save(self, base_path_no_ext: str):
        with open(base_path_no_ext + ".svg", "w", encoding="utf-8") as f:
            f.write("\n".join(self.svg_ops + ["</svg>\n"]))
        stream_bytes = ("\n".join(self.pdf_ops) + "\n").encode("latin-1", errors="replace")
        objs = [
            b"1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n",
            b"2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n",
            f"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 {self.w:.2f} {self.h:.2f}] "
            f"/Resources << /Font << /F1 4 0 R /F2 5 0 R >> >> /Contents 6 0 R >>\nendobj\n".encode("ascii"),
            b"4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>\nendobj\n",
            b"5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>\nendobj\n",
            f"6 0 obj\n<< /Length {len(stream_bytes)} >>\nstream\n".encode("ascii") + stream_bytes + b"endstream\nendobj\n",
        ]
        out = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
        offsets = [0]
        for o in objs:
            offsets.append(len(out))
            out.extend(o)
        xref_pos = len(out)
        out.extend(f"xref\n0 {len(offsets)}\n0000000000 65535 f \n".encode("ascii"))
        for off in offsets[1:]:
            out.extend(f"{off:010d} 00000 n \n".encode("ascii"))
        out.extend(f"trailer\n<< /Size {len(offsets)} /Root 1 0 R >>\nstartxref\n{xref_pos}\n%%EOF\n".encode("ascii"))
        with open(base_path_no_ext + ".pdf", "wb") as f:
            f.write(out)


def build_fig1():
    c = VectorCanvas(680, 260)
    c.rect(10, 10, 660, 240, fill="#f8fafc", stroke="#cbd5e1", lw=1.0)
    c.text(340, 28, "Multipolar Cayley-Dickson Tower CD(mu, k) of Dimension 2^k (k = 0, 1, 2, 3, 4, ...)", size=10.0, bold=True, align="center")

    cards = [
        ("k=0: 1D R", "Ordered Field", "Pole 1/x at 0", "#475569"),
        ("k=1: 2D C(mu0)", "Loses Order", "S^1 / Light Line", "#0284c7"),
        ("k=2: 4D H(mu0,1)", "Loses Comm.", "T^2 in S^3, IK", "#4f46e5"),
        ("k=3: 8D O(mu0..2)", "Loses Assoc.", "S^3xS^3, E8 (240)", "#0891b2"),
        ("k>=4: 2^k-ions", "Zero Divisors", "x*conj(x)=N(x)*1", "#be185d"),
    ]
    for idx, (t1, t2, t3, col) in enumerate(cards):
        x = 22 + idx * 128
        c.rect(x, 48, 120, 128, fill="#ffffff", stroke=col, lw=1.5)
        c.text(x + 60, 68, t1, size=8.5, bold=True, color=col, align="center")
        c.line(x + 10, 78, x + 110, 78, stroke="#e2e8f0", lw=0.8)
        c.text(x + 60, 98, t2, size=8.0, color="#334155", align="center")
        c.text(x + 60, 120, t3, size=7.8, bold=True, color="#0f172a", align="center")
        c.text(x + 60, 154, "0 NaN Dipolar", size=7.6, bold=True, color="#059669", align="center")

    c.rect(22, 192, 636, 46, fill="#ecfdf5", stroke="#059669", lw=1.2)
    c.text(340, 211, "Inductive Lean 4 Theorem (All k in N):  x * conj(x) = N(x)*1  &  x * inv_eps(x) + r_eps(x)*1 = 1", size=8.6, bold=True, color="#047857", align="center")
    c.text(340, 227, "Global Bound: |N / (N^2 + eps^2)| <= 1 / (2*eps) across ALL multipolar vertices mu in [-1, 1]^k", size=8.0, color="#0f172a", align="center")
    c.save(os.path.join(OUT_DIR, "fig1_multipolar_cd_tower_2powk"))


def build_fig2():
    c = VectorCanvas(680, 250)
    c.rect(10, 10, 660, 230, fill="#f8fafc", stroke="#cbd5e1", lw=1.0)
    c.text(340, 28, "20M-Element C++17 Trade-Off: Branchless Dipolar vs. Guarded `if` vs. Naive 1/N", size=9.8, bold=True, align="center")

    # Left: Clean workload
    c.rect(22, 46, 310, 180, fill="#ffffff", stroke="#cbd5e1", lw=0.9)
    c.text(177, 64, "(a) Clean Workload (0% Singular)", size=8.8, bold=True, align="center")
    bars_a = [("Naive 1/N", 0.0133, "#94a3b8"), ("Guarded if(|N|<eps)", 0.0120, "#f59e0b"), ("Branchless Dipolar", 0.0116, "#059669")]
    for i, (lbl, val, col) in enumerate(bars_a):
        y = 88 + i * 38
        w_bar = (val / 0.016) * 145
        c.text(32, y + 12, lbl, size=7.8, bold=(i == 2))
        c.rect(155, y, w_bar, 16, fill=col)
        c.text(155 + w_bar + 6, y + 12, f"{val:.4f}s", size=7.6, bold=True)
    c.text(177, 212, "SIMD auto-vectorization: -3.6% faster than `if`!", size=7.6, color="#047857", bold=True, align="center")

    # Right: Mixed workload
    c.rect(348, 46, 310, 180, fill="#ffffff", stroke="#cbd5e1", lw=0.9)
    c.text(503, 64, "(b) Mixed Workload (50% Near-Null)", size=8.8, bold=True, align="center")
    bars_b = [("Guarded if(|N|<eps)", 0.0713, "#dc2626"), ("Naive 1/N (Inf/NaN)", 0.0133, "#94a3b8"), ("Branchless Dipolar", 0.0115, "#059669")]
    for i, (lbl, val, col) in enumerate(bars_b):
        y = 88 + i * 38
        w_bar = (val / 0.080) * 145
        c.text(358, y + 12, lbl, size=7.8, bold=(i == 2))
        c.rect(482, y, w_bar, 16, fill=col)
        c.text(482 + w_bar + 6, y + 12, f"{val:.4f}s", size=7.6, bold=True)
    c.text(503, 212, "Zero branch misprediction: 6.19x faster & 0 NaN!", size=7.6, color="#047857", bold=True, align="center")

    c.save(os.path.join(OUT_DIR, "fig2_branchless_tradeoff_benchmarks"))


if __name__ == "__main__":
    build_fig1()
    build_fig2()
    print(f"Generated 2 vector PDF + SVG figures in {OUT_DIR}")
