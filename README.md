# Dipolar Geometry (`dipolar-geometry`)

[![Lean 4 CI](https://github.com/airoman/dipolar-geometry/actions/workflows/lean_ci.yml/badge.svg)](.github/workflows/lean_ci.yml)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24741432.svg)](https://doi.org/10.5281/zenodo.24741432)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Lean 4](https://img.shields.io/badge/Lean_4-v4.36.0_Mathlib4_(10_modules,_7,178_jobs,_0_sorry)-success)](#formal-verification-in-lean-4-10-modules-autoimplicit--false-0-sorry)

### *Foundational Monograph, Zero-Trig 3D/6DoF Kinematics & GPU/SIMD Kernels: Phase-Modulated 2ᵏ-Dimensional Cayley–Dickson Algebras, Universal Clifford Hinges, and Branchless Regularization of Analytic, Kinematic, and Non-Associative Singularities*

**Papers (Full Publication Manuscripts + Local PDFs + Markdown Previews + Clean TeXLive Source Bundles):**
1. **Paper 1 (Pure Mathematical & Formal Foundations — `math.RA` / `math.DG` / `cs.LO`):**  
   [`DIPOLAR_GEOMETRY_FOUNDATIONS.pdf`](papers/DIPOLAR_GEOMETRY_FOUNDATIONS.pdf) · [`DIPOLAR_GEOMETRY_FOUNDATIONS.md`](papers/DIPOLAR_GEOMETRY_FOUNDATIONS.md) · [`DIPOLAR_GEOMETRY_FOUNDATIONS.tex`](papers/DIPOLAR_GEOMETRY_FOUNDATIONS.tex) · [TeXLive Bundle (`.tar.gz`)](papers/dipolar_geometry_foundations_source.tar.gz)
2. **Paper 2 (Computational Kernels, Vulkan GPU, IK, 6DoF & E₈ AI — `cs.NA` / `cs.GR` / `cs.MS`):**  
   [`DIPOLAR_COMPUTATIONAL_KERNELS.pdf`](papers/DIPOLAR_COMPUTATIONAL_KERNELS.pdf) · [`DIPOLAR_COMPUTATIONAL_KERNELS.md`](papers/DIPOLAR_COMPUTATIONAL_KERNELS.md) · [`DIPOLAR_COMPUTATIONAL_KERNELS.tex`](papers/DIPOLAR_COMPUTATIONAL_KERNELS.tex) · [TeXLive Bundle (`.tar.gz`)](papers/dipolar_computational_kernels_source.tar.gz)
3. **Paper 3 (Focused 3D-to-6DoF Kinematics & `8D` Algebraic Ceiling — `cs.GR` / `cs.RO` / `math.MG`):**  
   [`ZERO_TRIG_3D_6DOF_DIPOLAR_KINEMATICS.pdf`](papers/ZERO_TRIG_3D_6DOF_DIPOLAR_KINEMATICS.pdf) · [`ZERO_TRIG_3D_6DOF_DIPOLAR_KINEMATICS.md`](papers/ZERO_TRIG_3D_6DOF_DIPOLAR_KINEMATICS.md) · [`ZERO_TRIG_3D_6DOF_DIPOLAR_KINEMATICS.tex`](papers/ZERO_TRIG_3D_6DOF_DIPOLAR_KINEMATICS.tex) · [TeXLive Bundle (`.tar.gz`)](papers/zero_trig_3d_6dof_dipolar_kinematics_source.tar.gz)

---

## Visual Overview: Inductive 2ᵏ-D Tower & Branchless SIMD Execution

### 1. Inductive 2ᵏ-Dimensional Cayley–Dickson Tower & Universal Clifford Hinge (`Paper 1`)
<img src="figures/animations/01_inductive_2powk_multipolar_tower.gif" width="100%" alt="Inductive 2^k-D Cayley-Dickson Tower and Universal Clifford Hinge">

**How to read this coupled telemetry ([HD MP4](figures/animations/01_inductive_2powk_multipolar_tower.mp4) · [Interactive HTML5 Lab](demo/01_2powk_tower_and_branchless_tradeoff_lab.html)):**
- **Panel 1 (Left — Climb the 2ᵏ-D Tower):** Steps actively through $`k = 0 \to 6`$ ( `1D` $`\to`$ `64D` ) and sends live probe signals (`───►`) into Panels 2 and 3.
- **Panel 2 (Top-Right — Classical vs. Dipolar at Active Level $`k`$ ):** Below Hurwitz's 8D Wall ($`k \le 3`$), classical norm multiplicativity $`N(xy)=N(x)N(y)`$ holds; the instant $`k \ge 4`$ (`16D` sedenions and higher), Moreno zero divisors $`U\cdot V = 0`$ **break** classical norm composition (crimson alert), yet Dipolar Tikhonov unity $`x \cdot \mathrm{inv}_\varepsilon(x) + r_\varepsilon(x) = 1.000000`$ (`0 NaN`) stays intact across all $`2^k`$ coordinates (`Module 4`).
- **Panel 3 (Bottom-Right — Coupled 2ᵏ⁺¹-D Clifford Hinge):** At each active level $`k`$, the balanced hinge $`S^{2^k-1}(1/\sqrt{2}) \times S^{2^k-1}(1/\sqrt{2}) \subset S^{2^{k+1}-1}`$ locks onto the universal curve $`N_{\cos\vartheta} = \cos^2(\vartheta/2)`$ (touching the split null cone $`N=0`$ at $`\vartheta = 180^\circ`$ ), whereas unbalanced states miss the null cone (`Module 5`).

### 2. Honest ALU Cost vs. Branch-Misprediction SIMD/GPU Benchmark (`Paper 2`)
<img src="figures/animations/02_simd_branchless_vs_if_misprediction.gif" width="100%" alt="8-Wide SIMD and GPU Warp Execution: Branchless Dipolar vs Conditional Guard">

**How to read this coupled telemetry ([HD MP4](figures/animations/02_simd_branchless_vs_if_misprediction.mp4) · [`benchmarks/bench_branchless_tradeoffs.cpp`](benchmarks/bench_branchless_tradeoffs.cpp)):**
- **Panel 1 (Left — 8-Wide SIMD / GPU Warp Lanes):** Sweeps the near-null lane count from `0/8` (`0%` clean) to `4/8` (`50%` mixed). Under `if (|N| < eps)`, stalling lanes serialize the warp (`STALL!` / `WAIT`), directly driving the runtime arrow (`Drives Time →`) into Panel 2; under branchless `N / (N² + ε²)`, all 8 lanes execute `1 FMA + 1 DIV` in lockstep (`0 / 20M NaN`).
- **Panel 2 (Right — Resulting CPU SIMD & Physical Vulkan GPU Execution Time):**
  - **CPU SIMD (`AMD Ryzen 7 7700X`, GCC 15.2 `-O3 -march=native`, `20M` elements):** **`1.02×`** (`12.19 ms` vs. `12.49 ms`) on clean workloads (`0%` null), **`2.03×`** at `10%`, **`3.82×`** at `25%`, and **`6.30×` faster** (`11.94 ms` flat vs. `75.21 ms`) at `50%` unpredictable near-nulls (`max rel. err = 9.91e-8`, `0 NaN`).
  - **Discrete NVIDIA + Integrated AMD GPU Compute (`RTX 5060 Ti` dGPU [`16.78M×64`] + `AMD Radeon` RDNA2 iGPU [`4.19M×16`], Vulkan `1.4` `25` interleaved trials, [raw CSV](https://github.com/airoman/dipolar-gpu-shaders/blob/main/benchmarks/results/vulkan_25trials_multi_gpu.csv)):** **Headline GPU result is SIMT parity (`1.00×–1.13×` on `RTX` dGPU, `0.96×` on `Radeon` iGPU)** against a compiler-predicated simple `if (|N| < eps)` guard (`CSEL`)—where Dipolar's primary benefit is $`C^\infty`$ smoothness and exact Tikhonov unity (`0.87×` at `0%` clean vs. `1B` on Radeon). GPU throughput wins arise specifically when eliminating **SFU (`atan`/`acos`/`sin`/`sqrt`) pipelines**: **`3.23×` (`RTX` `[3.22–3.49×]`, `MinRatio 3.23×`; `2.58×` `Radeon`)** vs. multi-regime SFU light-cone guards (`25%` null), **`1.82×` (`RTX`, `305.71 Gblend/s`) / `1.98×` (`Radeon`)** 3D rotor speedup vs. SFU `SLERP`, **`1.45×` (`RTX`, `296.63 Gpose/s`) / `1.41×` (`Radeon`)** planetary 6DoF bi-rotor speedup, and **`11.95×` (`RTX`, `[11.83–12.04×]`, `12.45 Gvec/s`) / `21.30×` (`Radeon`, `1.05M` vecs)** `O(8)` $`E_8`$ quantization speedup.

> [!NOTE]
> **Classical Foundations vs. Variational, Infinite-Tower & Systems Synthesis:**
> In 1D real analysis, the scalar kernel $`s_\varepsilon(x) = \frac{x}{x^2+\varepsilon^2} = \Re\bigl(\frac{1}{x+i\varepsilon}\bigr) = \frac{d}{dx}\bigl(\frac{1}{2}\ln(x^2+\varepsilon^2)\bigr)`$ is the classical **Cauchy resolvent real part / rank-1 Tikhonov pseudoinverse** ($\lambda = \varepsilon^2$, Tikhonov 1943), and composition-algebra norm laws rest on Brahmagupta, Cockle, Degen, Zorn, Hurwitz, and Cayley–Dickson. The contribution of `dipolar-geometry` is **structural classification, formal verification, and branchless GPU/kinematic systems engineering**:
> 1. **Variational Uniqueness & Infinite-Tower `k = 2 → 3 → (4 + m)` Obstruction Theorem (`Module 8`):** Proves inside a single inductive `CD k` tower (`0 sorry`) that $`s_\varepsilon(N)`$ is the **unique global minimizer** of $`\mathcal{J}_\varepsilon(N,s) = (Ns-1)^2 + \varepsilon^2 s^2`$ with minimum $`r_\varepsilon(N)`$, and establishes **8D Octonions (`k = 3`)** as the **unique dimension in the entire infinite $`2^k`$ tower** where non-associativity ($`[e_1,e_2,e_4]\neq 0`$) coexists with universal bilinear dipolar right-cancellation $`(xy)\mathrm{inv}_\varepsilon(y) + r_\varepsilon(N(y))x = x`$—proving an **Infinite-Tower Obstruction (`cd_ge4_infinite_tower_right_cancellation_obstruction`, `∀ m : ℕ` for all `k = 4 + m ≥ 4`, i.e., `16D, 32D, 64D, ...`)** where bilinear cancellation strictly fails for **every** $`\varepsilon > 0`$ with exact defect norm $`32 / (4 + \varepsilon^2)^2 > 0`$ even though univariate self-inversion survives for all $`k \in \mathbb{N}`$!
> 2. **Inductive $`2^k`$-D Hinges & IEEE-754 Error Laws (`Modules 1–7`):** Machine-checks $`x\bar{x}=N(x)1`$ and the universal $`2^{k+1}`$-D Clifford Hinge for all $`k \in \mathbb{N}`$, explicit IEEE-754 $\varepsilon$-selection rules, and composite $`m\cdot 2^k`$-D tensor bounds.
> 3. **Core Geometric, Kinematic & GPU Systems Synthesis (`06`, `08`, `09`):** Unifies zero-trig 3D inverse kinematics and volume-preserving skeletal skinning on $`\mathbb{H}(\mu)`$ (`08`), **exact $`\mathrm{SE}(3)`$ semidirect group composition** on compact planetary 6DoF bi-rotors $`S^3\times S^3 \subset S^7`$ and `O(8)` 240-root $`E_8`$ light-cone quantization (`24 + 192 + 24`, `09`), and hardware-benchmarked Vulkan/GLSL/HLSL/WGSL/CUDA kernels (`06`).

---

## Core Geometric, Kinematic & GPU Series (`0 sorry` in Lean 4)

For readers in **3D graphics, robotics, simulation, geometric AI, and GPU computing**, the core engineering & algebraic program is self-contained in the four primary repositories below:

| Core Repository | Dimension & Domain | Key Certified & Measured Contributions |
| :--- | :--- | :--- |
| **[`dipolar-geometry`](https://github.com/airoman/dipolar-geometry)** *(This Repo)* | **2ᵏ-D & m·2ᵏ-D Tower** | Inductive $`x\bar{x}=N(x)1`$, 2ᵏ⁺¹-D Hinge, **variational uniqueness & all-`k ≥ 4` infinite-tower obstruction** (`10` Lean 4 modules) + CPU/GPU crossover (`6.30×` CPU; **`0.96×–1.13×` GPU parity vs. `CSEL` simple `if`**, `2.58×–3.23×` vs. SFU guard) |
| **[`dipolar-coquaternion-geometry`](https://github.com/airoman/dipolar-coquaternion-geometry)** | **4D `ℍ(μ)` Kinematics** | $`\mathbb{T}^2 \subset S^3`$ Clifford Hinge, zero-trig 3D IK (`1.31×` CPU vs. Melax), 4-bone skinning (`1.33×` CPU, **`1.82×` `RTX` dGPU / `1.98×` `Radeon` iGPU** at `305.7 Gblend/s`, `16` Lean 4 modules, DOI [`10.5281/zenodo.24741396`](https://doi.org/10.5281/zenodo.24741396)) |
| **[`dipolar-octonion-geometry`](https://github.com/airoman/dipolar-octonion-geometry)** | **8D–16D `𝕆, 𝕊` 6DoF & E₈** | **Exact $`\mathrm{SE}(3)`$ group homomorphism** on $`S^3 \times S^3 \subset S^7`$ 6DoF (`2.47×` CPU, **`1.41×–1.45×` GPU** at `296.6 Gpose/s`), `192/240` $`E_8`$ light-cone (`-13.98%` MSE, `5.24×` CPU / **`11.95×` `RTX` dGPU & `21.30×` `Radeon` iGPU**), 16D Moreno shield (`16` Lean 4 modules, DOI [`10.5281/zenodo.24741412`](https://doi.org/10.5281/zenodo.24741412)) |
| **[`dipolar-gpu-shaders`](https://github.com/airoman/dipolar-gpu-shaders)** | **GPU Compute & Graphics** | Branchless GLSL / HLSL / WGSL / CUDA / Unity Compute headers, WebGL2 playground (`200,009` edge cases, `0 NaN`), & Vulkan `1.4` `vkCmdWriteTimestamp` benchmark |
| **[`dipolar-singularity-resolution`](https://github.com/airoman/dipolar-singularity-resolution)** | **1D–2D Analytic Core** | Classical poles $`1/0, 0/0, \infty - \infty`$, Cauchy–Riemann harmonicity, & UV cutoffs (`16` Lean 4 modules, DOI [`10.5281/zenodo.24639842`](https://doi.org/10.5281/zenodo.24639842)) |

<details>
<summary><b>Standalone Mathematical Formalization Appendices (Pure Analysis, Moment Algebras & Hilbert Spaces in Lean 4)</b></summary>

The following standalone Lean 4 + Mathlib4 formalization archives verify independent pure-mathematics and operator-algebra domains on the same Clifford Torus $`\mathbb{T}^2 \subset S^3`$ geometry, kept separate from the core kinematic/GPU track above:
- [`dipolar-past-future-algebra`](https://github.com/airoman/dipolar-past-future-algebra) (`12` Lean 4 modules, DOI [`10.5281/zenodo.24639811`](https://doi.org/10.5281/zenodo.24639811)) — Bidirectional hyperbolic flows, `2×2` masking vs. `3×3` amplification, & **arbitrary-`N` real-spectrum Hankel unmaskability (`∀ N : ℕ`, `G₀₀G₁₁ - G₀₁² = -4(Im z)²|P_N(z)|⁴ < 0`)**.
- [`riemann-dipolar-geometry`](https://github.com/airoman/riemann-dipolar-geometry) (`42` Lean 4 modules, DOI [`10.5281/zenodo.24556170`](https://doi.org/10.5281/zenodo.24556170)) — Critical-strip rational interval certificates, outer half-plane closure, and Lax–Phillips scattering equivalence.
- [`double-slit-phase-geometry`](https://github.com/airoman/double-slit-phase-geometry) (`9` Lean 4 modules, DOI [`10.5281/zenodo.24639898`](https://doi.org/10.5281/zenodo.24639898)) — Finite-dimensional complex Hilbert `ℂⁿ` Tsirelson bound (`≤ 2√2`), **`N`-slit Dürr complementarity with Schmidt-minor `iff` separability**, **sharp `(d-1)/d` deficit ceiling & `(N-d)/(d(N-1))` coherence floor**, & Clifford–Wehner `m`-observable hypersphere bounds.
</details>

---

## Formal Verification in Lean 4 (`10` Modules, `autoImplicit = false`, `0 sorry`)

```bash
cd lean_project
lake build
```

| # | Module (`DipolarGeometryFoundations/`) | Principal Certified Theorems |
| :-: | :--- | :--- |
| 1 | [`UniversalDipolarOperator.lean`](lean_project/DipolarGeometryFoundations/UniversalDipolarOperator.lean) | Global ceiling `|s_ε(N)| ≤ 1/(2ε)`, polar extrema `±1/(2ε)`, and exact Tikhonov unity `N*s_ε(N) + r_ε(N) = 1` |
| 2 | [`DipolarApproximationErrorBounds.lean`](lean_project/DipolarGeometryFoundations/DipolarApproximationErrorBounds.lean) | Exact forward error `ε² / (N*(N²+ε²))`, cubic decay `≤ ε²/|N|³`, and IEEE-754 precision rule `ε² ≤ u_mach * N²` |
| 3 | [`ClassicalIndeterminaciesBridge.lean`](lean_project/DipolarGeometryFoundations/ClassicalIndeterminaciesBridge.lean) | Regularized `0/0` quotient `A*B/(B²+ε²)`, directional ray recovery, and odd Cauchy symmetry `s_ε(R) + s_ε(-R) = 0` |
| 4 | [`CayleyDicksonArbitraryDim2PowK.lean`](lean_project/DipolarGeometryFoundations/CayleyDicksonArbitraryDim2PowK.lean) | Inductive `2ᵏ`-D multipolar tower `CD μ k`: `conj_mul`, `mul_conj_self`, and `0 NaN` Tikhonov unity for **all** `k : ℕ` |
| 5 | [`HigherCliffordHinge2PowK.lean`](lean_project/DipolarGeometryFoundations/HigherCliffordHinge2PowK.lean) | Universal `2ᵏ⁺¹`-D Clifford Hinge `N = cos²(ϑ/2) ↔ (N(a)=1/2 ∧ N(b)=1/2) ↔ S^(2^(k+1)-1) ∩ {N_-1 = 0}` |
| 6 | [`ArbitraryEvenDimTensorIsometry.lean`](lean_project/DipolarGeometryFoundations/ArbitraryEvenDimTensorIsometry.lean) | Composite `D = m · 2ᵏ` tensor bundles (`Fin m → CD k`) and sharp inverse energy bound `N*s_ε(N)² ≤ 1/(2ε)` |
| 7 | [`CayleyRotorAndNewtonPolishGeneral.lean`](lean_project/DipolarGeometryFoundations/CayleyRotorAndNewtonPolishGeneral.lean) | Zero-trig parametric Cayley unit projection and quadratic Newton–Schulz contraction `|1 - N'| ≤ (1 - N)²` |
| 8 | [`VariationalAndDimensionalPhaseTransition.lean`](lean_project/DipolarGeometryFoundations/VariationalAndDimensionalPhaseTransition.lean) | **Unique variational minimizer `J_ε(N,s) - r_ε(N) = (N²+ε²)(s - s_ε(N))²`, `k=2` associativity, `k=3` octonionic bilinear cancellation, & infinite-tower `∀ m : ℕ` (`k = 4 + m ≥ 4`) obstruction (`32/(4+ε²)² > 0`)** |
| 9 | [`SymbolicEmittedCertificates.lean`](lean_project/DipolarGeometryFoundations/SymbolicEmittedCertificates.lean) | **11 AST-emitted differential & Lebesgue integral certificates**: **analytic `HasDerivAt` 1st-order slope, 2nd-order curvature, AND 3rd-order jerk** (`auto_hasDerivAt_dipolarInv_jerk`), symbolic quotient reductions, & exact FTC-2 interval integrals (`dipolarLog`, symmetric `∫_{-R}^R = 0`, Wigner `arctan` phase) via [`tools/symbolic_certificate_emitter/`](tools/symbolic_certificate_emitter/) |
| 10 | [`FoundationalSynthesis.lean`](lean_project/DipolarGeometryFoundations/FoundationalSynthesis.lean) | Master synthesis theorem (`0 sorry`) + per-module `#guard_msgs` lock on `[propext, Classical.choice, Quot.sound]` |

---

## Reproducing Benchmarks & Preprint Verification

Full hardware, compiler, OpenMP threading, and multi-trial reproduction details are documented in [`docs/BENCHMARK_PROTOCOL.md`](docs/BENCHMARK_PROTOCOL.md).

```bash
# 1. Run 20,000,000-element C++17 SIMD trade-off benchmark
g++ -O3 -march=native -std=c++17 benchmarks/bench_branchless_tradeoffs.cpp -o bench_tradeoffs
./bench_tradeoffs

# 2. Verify LaTeX AST, repository hygiene, and deterministic TeXLive source bundles
python scripts/package_and_verify_preprints.py
```

## License

Released under the [Apache License 2.0](LICENSE) — Copyright © 2026 Mariano Martín Ramírez Tamayo ([ORCID: 0009-0005-6194-1845](https://orcid.org/0009-0005-6194-1845)).
