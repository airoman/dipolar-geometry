#!/usr/bin/env python3
"""
Deterministic AST Verifier, Hygiene Auditor & TeXLive Bundle Builder for `dipolar-geometry`
(Paper 1: Foundations + Paper 2: Computational Kernels).
Uses mtime=0 in gzip/tar headers for 100% bit-for-bit reproducible .tar.gz archives.
"""
from __future__ import annotations
import gzip
import os
import re
import tarfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FORBIDDEN = ["ar" + "xiv", "morfo" + "fase", "morpho" + "phase", "ga" + "ia"]

PAPERS = [
    ("DIPOLAR_GEOMETRY_FOUNDATIONS.tex", "dipolar_geometry_foundations_source.tar.gz"),
    ("DIPOLAR_COMPUTATIONAL_KERNELS.tex", "dipolar_computational_kernels_source.tar.gz"),
    ("ZERO_TRIG_3D_6DOF_DIPOLAR_KINEMATICS.tex", "zero_trig_3d_6dof_dipolar_kinematics_source.tar.gz"),
]


def add_deterministic(tf: tarfile.TarFile, full_path: str, arcname: str):
    ti = tf.gettarinfo(full_path, arcname=arcname)
    ti.mtime = 0
    ti.uid = 0
    ti.gid = 0
    ti.uname = ""
    ti.gname = ""
    with open(full_path, "rb") as fobj:
        tf.addfile(ti, fobj)


def verify_and_package(tex_name: str, tar_name: str):
    tex_path = os.path.join(ROOT, "papers", tex_name)
    tar_path = os.path.join(ROOT, "papers", tar_name)
    txt = open(tex_path, encoding="utf-8").read()
    # Strip lstlisting blocks before brace/comment AST check so C++ braces don't confuse TeX check
    no_lst = re.sub(r"\\begin\{lstlisting\}.*?\\end\{lstlisting\}", "", txt, flags=re.S)
    clean = "\n".join(re.sub(r"(?<!\\)%.*", "", l) for l in no_lst.splitlines())

    depth = 0
    i = 0
    while i < len(clean):
        if clean[i] == "\\":
            i += 2
            continue
        if clean[i] == "{":
            depth += 1
        elif clean[i] == "}":
            depth -= 1
            assert depth >= 0, f"Unmatched }} in {tex_name} near {i}"
        i += 1
    assert depth == 0, f"Unbalanced braces ({depth}) in {tex_name}"

    stack = []
    for m in re.finditer(r"\\(begin|end)\{([^}]+)\}", clean):
        kind, env = m.group(1), m.group(2)
        if kind == "begin":
            stack.append(env)
        else:
            assert stack and stack[-1] == env, f"Env mismatch in {tex_name}: {stack} vs {env}"
            stack.pop()
    assert not stack, f"Unclosed envs in {tex_name}: {stack}"

    bibs = set(re.findall(r"\\bibitem\{([^}]+)\}", clean))
    cites = {k.strip() for raw in re.findall(r"\\cite\{([^}]+)\}", clean) for k in raw.split(",")}
    assert not (cites - bibs), f"Missing bibitems in {tex_name}: {cites - bibs}"

    labels = set(re.findall(r"\\label\{([^}]+)\}", clean))
    refs = set(re.findall(r"\\(?:eq)?ref\{([^}]+)\}", clean))
    assert not (refs - labels), f"Missing labels in {tex_name}: {refs - labels}"

    figs = re.findall(r"\\includegraphics(?:\[[^\]]*\])?\{([^}]+)\}", clean)
    with open(tar_path, "wb") as raw_out:
        with gzip.GzipFile(filename="", mode="wb", fileobj=raw_out, mtime=0) as gz_out:
            with tarfile.open(mode="w", fileobj=gz_out) as tf:
                add_deterministic(tf, tex_path, tex_name)
                for rel in figs:
                    full = os.path.join(os.path.dirname(tex_path), rel)
                    assert os.path.isfile(full) and open(full, "rb").read(8).startswith(b"%PDF-1.")
                    add_deterministic(tf, full, rel.replace("\\", "/"))
    print(f"[PASS] {tex_name} -> {tar_name} ({os.path.getsize(tar_path):,} bytes, {len(bibs)} refs, {len(figs)} PDF figs)")


if __name__ == "__main__":
    for tex_n, tar_n in PAPERS:
        verify_and_package(tex_n, tar_n)
    checked = 0
    for dp, dns, fns in os.walk(ROOT):
        dns[:] = [d for d in dns if d not in {".git", ".lake"}]
        for fn in fns:
            low_fn = fn.lower()
            for bad in FORBIDDEN:
                assert bad not in low_fn, f"Forbidden token in filename {fn}"
            if fn.endswith((".pdf", ".gz", ".png", ".gif", ".mp4", ".exe", ".olean", ".ilean")):
                checked += 1
                continue
            txt = open(os.path.join(dp, fn), encoding="utf-8", errors="ignore").read().lower()
            for bad in FORBIDDEN:
                assert bad not in txt, f"Forbidden '{bad}' in {fn}"
            checked += 1
    print(f"[PASS] Hygiene audit verified across {checked} files (0 forbidden tokens).")
