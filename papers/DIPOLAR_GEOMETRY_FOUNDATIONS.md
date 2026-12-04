# Dipolar Geometry: Phase-Modulated 2ᵏ-Dimensional Cayley–Dickson Algebras, Universal Clifford Hinges, and Machine-Verified Regularization of Analytic, Kinematic, and Non-Associative Singularities

**Author:** Mariano Martín Ramírez Tamayo  
**Affiliation:** Independent Researcher · **ORCID:** [0009-0005-6194-1845](https://orcid.org/0009-0005-6194-1845)  
**Date:** December 2026 · **MSC 2020:** 17A20, 15A66, 65G50, 53C22, 68V20  
**Formal Archive (Lean 4):** [`https://github.com/airoman/dipolar-geometry`](https://github.com/airoman/dipolar-geometry) (`v4.36.0` + Mathlib4, `10` modules, `autoImplicit = false`, `0 sorry`, `#guard_msgs` axiom lock)

---

## Abstract

Classical division singularities—ranging from scalar poles $`1/0`$ and indeterminate quotients $`0/0`$ in $`\mathbb{R}`$, to hyperbolic light-cone blow-ups $`N_{-1}(q) = 0`$ in split-coquaternions $`\widetilde{\mathbb{H}}`$, $`180^\circ`$ antipodal degeneracies in 3D inverse kinematics, 7-dimensional null cones in split-octonions $`\widetilde{\mathbb{O}}`$, and Euclidean zero divisors in 16-dimensional sedenions $`\mathbb{S}`$ —arise whenever a real quadratic form $`N(x)`$ vanishes while algebraic inversion demands $`\bar{x}/N(x)`$.

In this foundational monograph, we construct and formally verify **Dipolar Geometry** in **Lean 4** (Mathlib4 `v4.36.0`, 10 foundational modules, `autoImplicit = false`, zero `sorry`, compile-time locked to standard axioms `[propext, Classical.choice, Quot.sound]`) across arbitrary $`2^k`$ - dimensional multipolar Cayley–Dickson algebras $`\mathrm{CD}(\boldsymbol{\mu}, k)`$ and composite $`m \cdot 2^k`$ - dimensional tensor bundles. We establish five principal results:

1. **Exact Error Analysis & IEEE-754 Rule (`Modules 1–2`):** For the universal **Dipolar Regularization Operator** $`s_\varepsilon(N) = \frac{N}{N^2+\varepsilon^2}`$, we prove sharp global boundedness $`|s_\varepsilon(N)| \le \frac{1}{2\varepsilon}`$, cubic far-field error decay $`|\frac{1}{N} - s_\varepsilon(N)| \le \frac{\varepsilon^2}{|N|^3}`$, and the exact machine-precision selection law $`\varepsilon^2 \le u_{\mathrm{mach}} N_{\min}^2 \implies |1 - N s_\varepsilon(N)| \le u_{\mathrm{mach}}`$.
2. **Unified Resolution of Scalar Indeterminacies (`Module 3`):** Branchless resolution of $`1/0`$, $`0/0`$ via $`\mathrm{quot}_\varepsilon(A,B) = \frac{AB}{B^2+\varepsilon^2}`$, and symmetric $`\infty - \infty`$ dipoles via exact odd Cauchy symmetry $`s_\varepsilon(R) + s_\varepsilon(-R) = 0`$.
3. **Inductive $`2^k`$ - D Dipolar Unity Beyond Hurwitz's Wall (`Module 4`):** Structural induction over all $`k \in \mathbb{N}`$ proving that *even for $`k \ge 4`$ ($`2^k \ge 16`$)* where norm multiplicativity fails due to zero divisors, every multipolar algebra $`\mathrm{CD}(\boldsymbol{\mu}, k)`$ satisfies $`x *_{\boldsymbol{\mu}} \bar{x} = N_{\boldsymbol{\mu}}(x)\cdot 1`$ and exact Tikhonov–Dipolar unity $`x *_{\boldsymbol{\mu}} \mathrm{inv}_\varepsilon(x) + r_\varepsilon(N_{\boldsymbol{\mu}}(x))\cdot 1 = 1`$.
4. **Universal $`2^{k+1}`$ - Dimensional Clifford Hinge Theorem (`Module 5`):** Across the entire Cayley–Dickson tower, $`S^{2^k-1}(1/\sqrt{2}) \times S^{2^k-1}(1/\sqrt{2}) \subset S^{2^{k+1}-1}`$ is the unique locus satisfying $`N_{\boldsymbol{\mu}[k\mapsto\cos\vartheta]}(x) = \cos^2(\vartheta/2)`$ (for $`\sin(\vartheta/2)\neq 0`$ ) and coincides identically with the split null cone $`S^{2^{k+1}-1} \cap \{N_{\boldsymbol{\mu}[k\mapsto -1]} = 0\}`$.
5. **Composite $`m \cdot 2^k`$ - D Tensor Bounds & Zero-Trig Primitives (`Modules 6–7`):** A sharp quartic-denominator bound $`N s_\varepsilon(N)^2 \le \frac{1}{2\varepsilon}`$ governing regularized tensor inverses across arbitrary dimensions $`D = m \cdot 2^k`$, paired with zero-trigonometry parametric Cayley maps and quadratic Newton–Schulz sphere contraction.

---

## 1. Introduction: Background, GPU Branch Bottlenecks, and Unified Algebra

### 1.1 Background: Why GPU & Gaming Pipelines Demand Branchless Dipolar Math
This research program grew directly out of a practical bottleneck in modern **GPU programming, real-time 3D graphics, game engines, and SIMD scientific computing**. Contemporary GPUs execute 32-thread SIMT warps (or 64-thread wavefronts in Vulkan, DirectX 12, WebGPU, and CUDA) that achieve peak throughput only when all threads execute identical arithmetic instructions in lockstep. Whenever a shader, physics solver, or skeletal animation rig divides by a quadratic norm $`N(x)`$—at grazing PBR angles, $`180^\circ`$ antipodal inverse-kinematics poses, hyperbolic light-cones, or zero-variance neural layers—classical formulas $`\bar{x}/N(x)`$ risk `NaN`/`Inf` blow-ups that corrupt entire framebuffers or training batches.

The conventional software defense—wrapping divisions in `if (abs(N) < eps)` branches, clamping `max(N, eps)`, or calling `acos`/`atan2`/`sqrt` on scarce Special Function Units (SFUs)—turns out to be a major hardware bottleneck: even one near-singular thread forces **warp divergence** (stalling all sibling threads), flushes CPU branch predictors on mixed data streams, and breaks smooth derivatives or sign symmetry. Replacing singular division with the branchless **Dipolar Operator** $`s_\varepsilon(N) = \frac{N}{N^2+\varepsilon^2}`$ alongside its exact Tikhonov residual $`r_\varepsilon(N) = \frac{\varepsilon^2}{N^2+\varepsilon^2}`$ ($`N s_\varepsilon(N) + r_\varepsilon(N) = 1`$) provides a 100% algebraically exact, zero-branch, zero-`NaN` escape hatch. Formalizing this machinery in **Lean 4** transforms high-performance GPU/gaming math into universal, machine-checked theorems ready for physics, robotics, AI quantization, and pure mathematics.

### 1.2 Singularities Across the Cayley–Dickson Dimensional Ladder

Across pure mathematics, mathematical physics, and scientific computing, division singularities have historically been treated as isolated, dimension-dependent pathologies requiring ad-hoc case splits:

- **Dimension 1 ($`\mathbb{R}`$):** The reciprocal $`1/x`$ diverges at $`x = 0`$, while indeterminate quotients $`0/0`$ and dipole cancellations $`\infty - \infty`$ require analytic limits or discontinuous `if`-branches.
- **Dimension 2 ($`\mathbb{C}(\mu)`$):** Split-complex numbers ( $`\mu = -1`$, $`j^2 = +1`$ ) introduce null diagonals $`u^2 - v^2 = 0`$ on which $`(u + vj)^{-1} = \frac{u - vj}{u^2 - v^2}`$ blows up.
- **Dimension 4 ($`\mathbb{H}(\mu)`$):** Phase-modulated coquaternions unify Hamilton's division quaternions $`\mathbb{H}`$ ( $`\mu=+1`$, $`\mathrm{SU}(2) \to \mathrm{SO}(3)`$ ) [1], degenerate semi-quaternions $`\mathbb{H}_0`$ ( $`\mu=0`$, Inönü–Wigner contraction $`\mathfrak{se}(2)`$ ) [10], and Cockle's split-quaternions $`\widetilde{\mathbb{H}} \cong \mathrm{Mat}_2(\mathbb{R})`$ ( $`\mu=-1`$, $`\mathrm{AdS}_3 \cong \mathrm{SL}(2,\mathbb{R})`$ ) [2]. At $`\mu=-1`$, inversion diverges along the 3D light-cone $`w^2+x^2 = y^2+z^2`$; at $`\mu=+1`$, classical `SLERP` and `acos`/`atan2` inverse kinematics suffer $`\sin\Omega = 0`$ poles and $`2\pi`$ discontinuities at $`\pm 180^\circ`$ [20].
- **Dimension 8 ($`\mathbb{O}(\mu_1,\mu_2)`$):** By Hurwitz's 1898 composition theorem [4, 5, 18] and Adams' Hopf-invariant-one theorem [8, 11], the octonions form the maximal normed division algebra over $`\mathbb{R}`$, trading associativity for the three Moufang loop identities [6, 7, 12] and governing 7D vector cross products [13, 15]. In split-octonions $`\mathbb{O}(1,-1)`$, the 7D null cone $`N_{1,-1}(x) = 0`$ contains **80% ( `192 / 240` ) of the minimal roots of the $`E_8`$ sphere-packing lattice** [9, 17, 21].
- **Dimension $`\ge 16`$ ( $`\mathbb{S}`$ and Higher $`2^k`$ - ions ):** Crossing Hurwitz's boundary into 16D sedenions $`\mathbb{S}`$ destroys norm multiplicativity $`N(xy)=N(x)N(y)`$ even in strictly Euclidean signature: Moreno [16] classified the Stiefel-manifold locus of Euclidean zero divisors $`U \cdot V = 0`$ ($`\|U\|=\|V\|\neq 0`$).

In this monograph, we prove in Lean 4 [22, 23] that the quadratic conjugation law $`x *_{\boldsymbol{\mu}} \bar{x} = N_{\boldsymbol{\mu}}(x)\cdot 1`$ is an unconditional inductive invariant of the entire $`2^k`$ - dimensional multipolar tower, enabling exact Tikhonov–Dipolar regularization [14] at arbitrary dimension with zero `NaN`/`Inf` states.

---

## 2. The Universal Dipolar Operator and Error Analysis

**Definition 2.1 (Dipolar Scale and Residual).** For any real scalar or quadratic form $`N \in \mathbb{R}`$ and regularization scale $`\varepsilon > 0`$, define:

$$s_\varepsilon(N) = \frac{N}{N^2 + \varepsilon^2}, \qquad r_\varepsilon(N) = \frac{\varepsilon^2}{N^2 + \varepsilon^2}.$$

**Theorem 2.2 (Global Boundedness, Parity, and Exact Approximation Bounds — `Modules 1–2`).** *For all $`N \in \mathbb{R}`$ and $`\varepsilon > 0`$:*
1. **Null-Cone Vanishing & Parity:** $`s_\varepsilon(0) = 0`$, $`r_\varepsilon(0) = 1`$, $`s_\varepsilon(-N) = -s_\varepsilon(N)`$, and $`r_\varepsilon(-N) = r_\varepsilon(N)`$.
2. **Sharp Global Ceiling:** $`|s_\varepsilon(N)| \le \frac{1}{2\varepsilon}`$ for all $`N \in \mathbb{R}`$, attained uniquely at $`s_\varepsilon(\pm\varepsilon) = \pm\frac{1}{2\varepsilon}`$.
3. **Exact Tikhonov Partition of Unity:** $`N\,s_\varepsilon(N) + r_\varepsilon(N) = 1`$ identically on $`\mathbb{R}`$.
4. **Exact Forward Error & Cubic Far-Field Decay:** Whenever $`N \neq 0`$,

$$\frac{1}{N} - s_\varepsilon(N) = \frac{\varepsilon^2}{N(N^2 + \varepsilon^2)}, \qquad \left|\frac{1}{N} - s_\varepsilon(N)\right| \le \frac{\varepsilon^2}{|N|^3}, \qquad \left|1 - N\,s_\varepsilon(N)\right| \le \frac{\varepsilon^2}{N^2}.$$

5. **IEEE-754 Machine-Precision Rule:** Given target relative tolerance $`u_{\mathrm{mach}} > 0`$ and $`|N| \ge N_{\min} > 0`$, choosing $`\varepsilon^2 \le u_{\mathrm{mach}}\,N_{\min}^2`$ guarantees $`|1 - N\,s_\varepsilon(N)| \le u_{\mathrm{mach}}`$.

| Floating-Point Format | Unit Roundoff $`u_{\mathrm{mach}}`$ | Recommended $`\varepsilon`$ | Stored $`\varepsilon^2`$ | Peak Ceiling $`\frac{1}{2\varepsilon}`$ |
| :--- | :--- | :--- | :--- | ---: |
| IEEE-754 `FP16` | $`2^{-11} \approx 4.88 \times 10^{-4}`$ | $`1.0 \times 10^{-2}`$ | $`1.0 \times 10^{-4}`$ | $`5.0 \times 10^{1}`$ |
| `BFloat16` (`BF16`) | $`2^{-8} \approx 3.91 \times 10^{-3}`$ | $`3.0 \times 10^{-2}`$ | $`9.0 \times 10^{-4}`$ | $`1.67 \times 10^{1}`$ |
| IEEE-754 `FP32` | $`2^{-24} \approx 5.96 \times 10^{-8}`$ | $`1.0 \times 10^{-5}`$ | $`1.0 \times 10^{-10}`$ | $`5.0 \times 10^{4}`$ |
| IEEE-754 `FP64` | $`2^{-53} \approx 1.11 \times 10^{-16}`$ | $`1.0 \times 10^{-9}`$ | $`1.0 \times 10^{-18}`$ | $`5.0 \times 10^{8}`$ |

---

## 3. Unified Bridge Across Classical Scalar Indeterminacies (`Module 3`)

For $`\mathrm{quot}_\varepsilon(A, B) = A\,s_\varepsilon(B) = \frac{AB}{B^2+\varepsilon^2}`$ ( certified in `ClassicalIndeterminaciesBridge.lean` ):
- **Pole Elimination & Boundedness:** $`\mathrm{quot}_\varepsilon(A, 0) = 0`$ for all $`A \in \mathbb{R}`$, with $`|\mathrm{quot}_\varepsilon(A, B)| \le \frac{|A|}{2\varepsilon}`$.
- **Exact Balance Identity:** $`B\,\mathrm{quot}_\varepsilon(A, B) + r_\varepsilon(B)\,A = A`$.
- **Directional Ray Recovery ( `0/0` ):** Along $`A = \lambda B`$, $`\mathrm{quot}_\varepsilon(\lambda B, B) = \lambda\,\frac{B^2}{B^2+\varepsilon^2} \to \lambda`$ for $`|B| \gg \varepsilon`$, while vanishing smoothly at $`(0,0)`$.
- **Cauchy Principal Symmetry ($`\infty - \infty`$):** $`s_\varepsilon(R) + s_\varepsilon(-R) = 0`$ identically for all $`R \in \mathbb{R}`$.

---

## 4. The Inductive 2ᵏ-Dimensional Multipolar Cayley–Dickson Tower (`Module 4`)

Let $`\boldsymbol{\mu} : \mathbb{N} \to \mathbb{R}`$ be an arbitrary multipolar phase schedule. Set $`\mathrm{CD}(0) = \mathbb{R}`$, and inductively $`\mathrm{CD}(k+1) = \mathrm{CD}(k) \times \mathrm{CD}(k)`$ with:

$$\overline{(a, b)} = (\bar{a}, -b), \qquad N_{\boldsymbol{\mu}}(a, b) = N_{\boldsymbol{\mu}}(a) + \mu_k N_{\boldsymbol{\mu}}(b),$$

$$(a, b) *_{\boldsymbol{\mu}} (c, d) = \bigl(a *_{\boldsymbol{\mu}} c - \mu_k (\bar{d} *_{\boldsymbol{\mu}} b),\;\; d *_{\boldsymbol{\mu}} a + b *_{\boldsymbol{\mu}} \bar{c}\bigr).$$

**Theorem 4.1 (Universal 2ᵏ-D Quadratic Norm Identity & Dipolar Unity).** *For every $`k \in \mathbb{N}`$ (dimensions $`1, 2, 4, 8, 16, 32, 64, \dots`$ ), every multipolar schedule $`\boldsymbol{\mu} : \mathbb{N} \to \mathbb{R}`$, every $`\varepsilon > 0`$, and every $`x \in \mathrm{CD}(k)`$ (`CayleyDicksonArbitraryDim2PowK.lean`):*

$$x *_{\boldsymbol{\mu}} \bar{x} = \iota(N_{\boldsymbol{\mu}}(x)), \qquad x *_{\boldsymbol{\mu}} \mathrm{inv}_\varepsilon(x) + \iota\bigl(r_\varepsilon(N_{\boldsymbol{\mu}}(x))\bigr) = 1_k,$$

where $`\mathrm{inv}_\varepsilon(x) = s_\varepsilon(N_{\boldsymbol{\mu}}(x))\,\bar{x}`$. Even for $`k \ge 4`$ (16D sedenions and higher), where zero divisors break $`N(xy)=N(x)N(y)`$, conjugation anti-homomorphism $`\overline{xy} = \bar{y}\bar{x}`$ and $`\mathbb{R}`$ - bilinearity persist for all $`k \in \mathbb{N}`$, ensuring $`\mathrm{inv}_\varepsilon(x)`$ never produces `NaN` and obeys exact Tikhonov unity at every $`2^k`$ scale.

![Figure 1: Inductive Multipolar Cayley–Dickson Tower](figures/fig1_multipolar_cd_tower_2powk.svg)

---

## 5. The Universal 2ᵏ⁺¹-Dimensional Clifford Hinge Theorem (`Module 5`)

**Theorem 5.1 (Universal 2ᵏ⁺¹-D Clifford Hinge — `HigherCliffordHinge2PowK.lean`).** *For any $`k \in \mathbb{N}`$, base schedule $`\boldsymbol{\mu} : \mathbb{N} \to \mathbb{R}`$, unit element $`x = (a, b) \in \mathrm{CD}(k+1)`$ with $`N_{\boldsymbol{\mu}}(a) + N_{\boldsymbol{\mu}}(b) = 1`$, and angle $`\vartheta \in \mathbb{R}`$ with $`\sin(\vartheta/2) \neq 0`$:*

$$
\begin{aligned}
N_{\boldsymbol{\mu}[k \mapsto \cos\vartheta]}(a, b) = \cos^2(\vartheta / 2)
&\iff \Bigl(N_{\boldsymbol{\mu}}(a) = \tfrac{1}{2} \;\wedge\; N_{\boldsymbol{\mu}}(b) = \tfrac{1}{2}\Bigr) \\
&\iff \Bigl(N_{\boldsymbol{\mu}[k \mapsto +1]}(a, b) = 1 \;\wedge\; N_{\boldsymbol{\mu}[k \mapsto -1]}(a, b) = 0\Bigr).
\end{aligned}
$$

- **$`k = 0`$ (2D):** Four light-cone diagonals $`\{(\pm 1/\sqrt{2}, \pm 1/\sqrt{2})\} \subset S^1`$.
- **$`k = 1`$ (4D):** Flat Clifford Torus $`\mathbb{T}^2 = S^1(1/\sqrt{2})\times S^1(1/\sqrt{2}) \subset S^3`$.
- **$`k = 2`$ (8D):** Higher Clifford Hinge $`S^3(1/\sqrt{2})\times S^3(1/\sqrt{2}) \subset S^7`$, containing `192 / 240` (80%) of the minimal roots of $`E_8`$.
- **$`k = 3`$ (16D):** Sedenionic Hinge $`S^7(1/\sqrt{2})\times S^7(1/\sqrt{2}) \subset S^{15}`$.

---

## 6. Composite Tensor Bundles & Zero-Trig Primitives (`Modules 6–7`)

For arbitrary composite dimensions $`D = m \cdot 2^k`$ (`CDTensor m k := Fin m → CD k`) with total energy $`\mathcal{E}_{\boldsymbol{\mu}}(\Psi) = \sum_{i=0}^{m-1} N_{\boldsymbol{\mu}}(\Psi_i) \ge 0`$ and $`(\mathcal{I}_\varepsilon\Psi)_i = s_\varepsilon(\mathcal{E}_{\boldsymbol{\mu}}(\Psi))\,\overline{\Psi_i}`$:

$$(N^2 + \varepsilon^2)^2 - 2\varepsilon N^3 = N^2(N - \varepsilon)^2 + \varepsilon^2 N^2 + \varepsilon^4 \ge 0 \implies \mathcal{E}_{\boldsymbol{\mu}}(\mathcal{I}_\varepsilon\Psi) = \frac{\mathcal{E}_{\boldsymbol{\mu}}(\Psi)^3}{(\mathcal{E}_{\boldsymbol{\mu}}(\Psi)^2 + \varepsilon^2)^2} \le \frac{1}{2\varepsilon}.$$

Furthermore, `CayleyRotorAndNewtonPolishGeneral.lean` certifies the zero-trigonometry parametric Cayley identity $`\bigl(\frac{1-\mu s}{1+\mu s}\bigr)^2 + \mu\frac{4s}{(1+\mu s)^2} = 1`$ and the Newton–Schulz quadratic contraction $`1 - \bigl(\frac{3-N}{2}\bigr)^2 N = \frac{1}{4}(1-N)^2(4-N) \implies |1 - N'| \le (1 - N)^2`$ on $`N \in [0, 3]`$.

### 6.2 Variational Uniqueness & `k = 2 → 3 → 4` Phase-Transition Classification (`Module 8`)

In `VariationalAndDimensionalPhaseTransition.lean`, we prove two unifying structural theorems:
1. **Unique Variational Minimizer:** Defining $`\mathcal{J}_\varepsilon(N, s) \coloneqq (N s - 1)^2 + \varepsilon^2 s^2`$, exact completion of the square gives $`\mathcal{J}_\varepsilon(N, s) - r_\varepsilon(N) = (N^2 + \varepsilon^2)(s - s_\varepsilon(N))^2 \ge 0`$; thus $`r_\varepsilon(N)`$ is the exact minimum action and $`s = s_\varepsilon(N)`$ is its **unique** global minimizer.
2. **Unique 8D Non-Associative Cancellation Apex vs. Infinite-Tower `k ≥ 4` Obstruction:** Within `CD k`, $`k = 2`$ (4D quaternions) is non-commutative yet globally associative; $`k = 3`$ (8D octonions) is strictly non-associative ($`[e_1,e_2,e_4]\neq 0`$), **yet** satisfies universal bilinear dipolar right-cancellation $`(x *_{\boldsymbol{\mu}} y)*_{\boldsymbol{\mu}}\mathrm{inv}_\varepsilon(y) + r_\varepsilon(N_{\boldsymbol{\mu}}(y))x = x`$ for all $`x, y \in \mathrm{CD}(3)`$ and all $`\boldsymbol{\mu}`$; whereas for **every** higher level $`k = 4 + m \ge 4`$ ($`m \in \mathbb{N}`$, i.e., 16D sedenions, 32D pathions, 64D chingons, ad infinitum), canonically embedded Euclidean Moreno zero divisors $`U_m, V_m \in \mathrm{CD}(4+m)`$ ($`N(U_m)=N(V_m)=2, U_m * V_m = 0`$) strictly break bilinear right-cancellation for **every** $`\varepsilon > 0`$ with exact defect squared norm $`\frac{32}{(4+\varepsilon^2)^2} > 0`$ (`cd_ge4_infinite_tower_right_cancellation_obstruction`, even though univariate self-inversion survives for all $`k \in \mathbb{N}`$).

---

## 7. Lean 4 Formal Verification (`0 sorry`) & Companion Appendices

**What Lean 4 Formalizes vs. What Remains Empirical:** As a formal deductive rule system over Mathlib4's real numbers $`\mathbb{R}`$ (`autoImplicit = false`, `0 sorry`, locked via per-theorem `#guard_msgs` to standard axioms `[propext, Classical.choice, Quot.sound]`), Lean 4 certifies with 100% deductive certainty every algebraic identity, variational uniqueness proof, $`k=2\to 3\to 4`$ phase-transition classification, inductive $`2^k`$-D norm law $`x *_{\boldsymbol{\mu}} \bar{x} = N_{\boldsymbol{\mu}}(x)\cdot 1`$, Tikhonov–Dipolar partition of unity, global bound $`|s_\varepsilon(N)| \le \frac{1}{2\varepsilon}`$, exact truncation inequality $`|1 - N s_\varepsilon(N)| \le \varepsilon^2 / N^2`$, universal $`2^{k+1}`$-D Clifford Hinge equivalence, and Newton–Schulz contraction theorem in this paper. Conversely, Lean 4 does **not** model physical silicon hardware—such as GPU warp schedulers, CPU branch predictors, cache hierarchies, wall-clock millisecond speedups, or transistor-level IEEE-754 subnormal circuits; instead, Lean 4 proves the exact analytical error laws governing IEEE-754 $`\varepsilon`$-selection, while hardware speedups (`6.30×` mixed branchless inversion, `1.31×` 3D IK, `1.33×` 4-bone skinning, `2.47×` 6DoF, `5.24×` $`E_8`$ vs. codebook) are measured empirically in C++17 and GPU benchmarks.

| # | Module (`DipolarGeometryFoundations/`) | Principal Certified Theorems |
| :-: | :--- | :--- |
| 1 | `UniversalDipolarOperator.lean` | `dipolarScale_abs_le`, `dipolar_tikhonov_partition`, `dipolarScale_at_poles` |
| 2 | `DipolarApproximationErrorBounds.lean` | `dipolar_forward_error_abs_le_cubic`, `dipolar_machine_precision_eps_rule` |
| 3 | `ClassicalIndeterminaciesBridge.lean` | `dipolarQuotient_tikhonov_balance`, `dipolar_cauchy_principal_symmetry` |
| 4 | `CayleyDicksonArbitraryDim2PowK.lean` | `CD.conj_mul`, `CD.mul_conj_self`, `CD.dipolarCD_tikhonov_unity` (all $`k \in \mathbb{N}`$ ) |
| 5 | `HigherCliffordHinge2PowK.lean` | `universal_2powk_clifford_hinge_iff`, split light-cone equivalence (all $`k \in \mathbb{N}`$ ) |
| 6 | `ArbitraryEvenDimTensorIsometry.lean` | `dipolarTensor_tikhonov_partition`, `dipolarTensorInv_normSq_le` ($`D = m \cdot 2^k`$) |
| 7 | `CayleyRotorAndNewtonPolishGeneral.lean` | `parametric_cayley_unit_norm`, `newtonPolish_quadratic_contraction` |
| 8 | `VariationalAndDimensionalPhaseTransition.lean` | Unique variational minimizer $`\mathcal{J}_\varepsilon`$, $`k=3`$ bilinear cancellation & all-$`k\ge 4`$ infinite-tower obstruction |
| 9 | `SymbolicEmittedCertificates.lean` | **11 AST-emitted differential & Lebesgue integral certificates**: analytic `HasDerivAt` slope, curvature & 3rd-order jerk (`auto_hasDerivAt_dipolarInv_jerk`), & exact FTC-2 interval integrals |
| 10 | `FoundationalSynthesis.lean` | `dipolar_geometry_foundational_synthesis` + per-theorem `#guard_msgs` axiom lock |

| Core Geometric, Kinematic & GPU Repository | Dimension & Scope | Key Certified & Measured Contributions |
| :--- | :--- | :--- |
| [`dipolar-geometry`](https://github.com/airoman/dipolar-geometry) *(This Repo)* | 2ᵏ-D & m·2ᵏ-D | Inductive $`x\bar{x}=N(x)1`$, 2ᵏ⁺¹-D Hinge, all-$`k\ge 4`$ obstruction (10 modules; `6.30×` CPU; `0.96×–1.13×` `CSEL` parity / `3.23×` vs. SFU GPU) |
| [`dipolar-coquaternion-geometry`](https://github.com/airoman/dipolar-coquaternion-geometry) | 4D $`\mathbb{H}(\mu)`$ | $`\mathbb{T}^2 \subset S^3`$ hinge, zero-trig 3D IK (`1.31×` CPU) & skinning (`1.33×` CPU, `1.82×–1.98×` Vulkan GPU, 16 modules) |
| [`dipolar-octonion-geometry`](https://github.com/airoman/dipolar-octonion-geometry) | 8D to 16D $`\mathbb{O}, \mathbb{S}`$ | $`\mathrm{SE}(3)`$ group homomorphism on $`S^3\times S^3 \subset S^7`$ 6DoF (`2.47×` CPU, `1.41×–1.45×` GPU), `192/240` $`E_8`$ (`5.24×` CPU, `11.95×–21.30×` GPU, 16 modules) |
| [`dipolar-gpu-shaders`](https://github.com/airoman/dipolar-gpu-shaders) | GPU Compute | Branchless GLSL / HLSL / WGSL / CUDA / Unity headers (`0 NaN`) & `RTX 5060 Ti` Vulkan `1.4` compute benchmark |
| [`dipolar-singularity-resolution`](https://github.com/airoman/dipolar-singularity-resolution) | 1D to 2D ($`\mathbb{R}, \mathbb{C}`$) | Classical poles $`1/0, 0/0, \infty-\infty`$, Cauchy–Riemann harmonicity & UV cutoffs (16 modules) |

*(Standalone pure-mathematics formalization appendices on $`\mathbb{T}^2 \subset S^3`$, independent of the kinematic/GPU track: [`dipolar-past-future-algebra`](https://github.com/airoman/dipolar-past-future-algebra) [12 modules], [`riemann-dipolar-geometry`](https://github.com/airoman/riemann-dipolar-geometry) [42 modules], and [`double-slit-phase-geometry`](https://github.com/airoman/double-slit-phase-geometry) [9 Hilbert-space modules].)*

---

## References

1. **Hamilton, W. R. (1844).** "On quaternions; or on a new system of imaginaries in algebra." *Phil. Mag.*, 25(163), 10–13.
2. **Cockle, J. (1849).** "On systems of algebra involving more than one imaginary." *Phil. Mag.*, 35(238), 434–437.
3. **Clifford, W. K. (1873).** "Preliminary sketch of biquaternions." *Proc. London Math. Soc.*, 4, 381–395.
4. **Hurwitz, A. (1898).** "Über die Composition der quadratischen Formen von beliebig vielen Variabeln." *Nachr. Ges. Wiss. Göttingen*, 309–316.
5. **Dickson, L. E. (1919).** "On quaternions and their generalization and the history of the eight square theorem." *Ann. of Math.*, 20(3), 155–171.
6. **Zorn, M. (1931).** "Theorie der alternativen Ringe." *Abh. Math. Sem. Univ. Hamburg*, 8, 123–147.
7. **Moufang, R. (1935).** "Zur Struktur von Alternativkörpern." *Math. Ann.*, 110, 416–430.
8. **Hopf, H. (1935).** "Über die Abbildungen von Sphären auf Sphären niedrigerer Dimension." *Fund. Math.*, 25, 427–440.
9. **Coxeter, H. S. M. (1946).** "Integral Cayley numbers." *Duke Math. J.*, 13(4), 561–578.
10. **Inönü, E. & Wigner, E. P. (1953).** "On the contraction of groups and their representations." *PNAS*, 39(6), 510–524.
11. **Adams, J. F. (1960).** "On the non-existence of elements of Hopf invariant one." *Ann. of Math.*, 72(1), 20–104.
12. **Schafer, R. D. (1966).** *An Introduction to Nonassociative Algebras*. Academic Press.
13. **Brown, R. B. & Gray, A. (1967).** "Vector cross products." *Comment. Math. Helv.*, 42, 222–236.
14. **Tikhonov, A. N. & Arsenin, V. Y. (1977).** *Solutions of Ill-Posed Problems*. Winston / Wiley.
15. **Harvey, R. & Lawson, H. B. (1982).** "Calibrated geometries." *Acta Math.*, 148, 47–157.
16. **Moreno, G. (1998).** "The zero divisors of the Cayley–Dickson algebras over the real numbers." *Bol. Soc. Mat. Mexicana*, 4(1), 13–28.
17. **Conway, J. H. & Sloane, N. J. A. (1999).** *Sphere Packings, Lattices and Groups* (3rd ed.). Springer.
18. **Baez, J. C. (2002).** "The octonions." *Bull. Amer. Math. Soc.*, 39(2), 145–205.
19. **Higham, N. J. (2008).** *Functions of Matrices: Theory and Computation*. SIAM.
20. **Kavan, L., Collins, S., Žára, J., & O'Sullivan, C. (2008).** "Geometric skinning with approximate dual quaternion blending." *ACM Trans. Graph.*, 27(4), 1–23.
21. **Viazovska, M. S. (2017).** "The sphere packing problem in dimension 8." *Ann. of Math.*, 185(3), 991–1015.
22. **The mathlib Community (2020).** "The Lean mathematical library." *Proc. ACM SIGPLAN CPP*, 367–381.
23. **de Moura, L. & Ullrich, S. (2021).** "The Lean 4 theorem prover and programming language." *Proc. CADE-28*, LNAI 12699, 625–635.
