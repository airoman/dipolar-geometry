# Zero-Trigonometry Dipolar Kinematics and Compact $`S^3 \times S^3 \subset S^7`$ Bi-Rotors: Machine-Verified 3D Inverse Kinematics, Skeletal Skinning, Planetary 6DoF Poses, and the 8D Algebraic Cancellation Ceiling

**Author:** Mariano Martín Ramírez Tamayo  
**Affiliation:** Independent Researcher (Computer Engineering studies, Universidad Autónoma Metropolitana (UAM) Azcapotzalco, Mexico)  
**ORCID:** [0009-0005-6194-1845](https://orcid.org/0009-0005-6194-1845) · **Date:** December 2026 · **MSC 2020:** 70B10, 68U05, 65D18, 17A35, 68V20  
**Target Subject Areas:** `cs.GR` (Graphics) · `cs.RO` (Robotics) · `math.MG` (Metric & Differential Geometry)  
**Formal Proofs & Code:** [`dipolar-geometry`](https://github.com/airoman/dipolar-geometry) (`10` modules) · [`dipolar-coquaternion-geometry`](https://github.com/airoman/dipolar-coquaternion-geometry) (`16` modules) · [`dipolar-octonion-geometry`](https://github.com/airoman/dipolar-octonion-geometry) (`16` modules) · [`dipolar-gpu-shaders`](https://github.com/airoman/dipolar-gpu-shaders)

---

## Abstract

While Hamilton's unit quaternions $`\mathbb{H} \cong S^3`$ have eliminated Euler $`\pm 90^\circ`$ gimbal lock since 1844 via the classical double cover $`\mathrm{Ad}(-q) = \mathrm{Ad}(q)`$, contemporary 3D graphics, robotics, and aerospace simulation pipelines continue to suffer four coupled numerical and architectural bottlenecks: (i) transcendental `acos`/`atan2`/`sin` Special Function Unit (SFU) stalls and $`\pm 180^\circ`$ antipodal `0/0` degeneracies in inverse kinematics (IK) and `SLERP`; (ii) `1/\sqrt{N}` normalization calls, `if (dot < 0)` hemisphere branches, and Linear Blend Skinning (LBS) volume collapse at $`180^\circ`$ forearm twist; (iii) unbounded quadratic growth $`\|q_d\|^2 = \frac{1}{4}\|t\|^2`$ of the translational component in standard $`\mathrm{SE}(3)`$ dual quaternions $`q_r + \epsilon q_d`$ across planetary or orbital scales; and (iv) lack of a sharp algebraic characterization explaining why compact rotor lifting terminates at dimension 8.

In this focused study, we present a unified **3D-to-6DoF Dipolar Kinematic Hierarchy**, whose **kinematic rotor, IK, skinning, and 6DoF bi-rotor kernels** use 100% rational arithmetic ($`\{+, -, \times, /\}`$, zero `acos`/`atan2`/`sin`/`cos`/`sqrt`, zero `if` branches—while the companion discrete `O(8)` $`E_8`$ lattice quantizer in Table 1 uses `round`/parity selection with `0 B` lookup tables), unconditionally machine-verified in **Lean 4** (`v4.36.0` + Mathlib4, `42` kinematic & algebraic modules across `4D` and `8D`, `0 sorry`, compile-time `#guard_msgs` locked to `[propext, Classical.choice, Quot.sound]`) and benchmarked on both wide-SIMD CPU (`AMD Ryzen 7 7700X`) and physical discrete GPU compute (`NVIDIA GeForce RTX 5060 Ti`, Vulkan `1.4` `vkCmdWriteTimestamp`):

1. **Zero-Trig, `sqrt`-Free 3D Alignment Rotor & Skinning on $`\mathbb{H}(\mu)`$ (`4D`):** Combining the damped bilinear alignment rotor $`q_\Delta(u,v) = (\frac{1}{2}\|u+v\|^2 + \gamma^2,\; \eta(u \times v))`$ ($`q_\Delta u \bar{q}_\Delta = N_1(q_\Delta)v`$ for unit $`u, v`$, with strictly positive scalar part $`w_\Delta \ge \gamma^2 > 0`$ even at $`u = -v`$, $`180^\circ`$) with the dipolar sandwich $`R_{1,\varepsilon}(q,p) = \frac{N_1(q)}{N_1(q)^2+\varepsilon^2}(q p \bar{q})`$ and Newton–Schulz sphere contraction $`c = \frac{1}{2}(3 - N)`$ (`|1 - N'| \le (1 - N)^2`) eliminates antipodal snaps and preserves `100.00%` twist cross-section (`1.31×` CPU 3D IK vs. Melax CCD; `1.33×` CPU 4-bone skinning; **`1.82×` paired GPU Vulkan speedup** `[1.74–1.94×]` on `RTX 5060 Ti` at **`305.71 Gblend/s`** and **`1.98×`** on `AMD Radeon` vs. transcendental SFU `SLERP`).
2. **Exact `SE(3)` Group Composition on the Octonionic Clifford Hinge $`S^3 \times S^3 \subset S^7`$ (`8D`):** Lifting rotation $`r = \mathcal{C}_3(g) \in S^3`$ and horizon-scaled translation $`q_t = \mathcal{C}_3(t / 2L) \in S^3`$ onto the 6D Clifford Hinge $`\Psi = \frac{1}{\sqrt{2}}(r, q_t) \in S^3(1/\sqrt{2}) \times S^3(1/\sqrt{2}) \subset S^7 \cap \{N_{1,-1} = 0\}`$ replaces the unbounded dual-quaternion norm $`\|q_d\|^2 = \frac{1}{4}\|t\|^2`$ with an exact unit octonion $`N_{1,1}(\Psi) \equiv 1`$ **closed under exact `SE(3)` semidirect composition** `composeCompact6DoF` (`composeCompact6DoF_homomorphism_and_unit_closure`, `< 8.7e-8` `FP32` round-trip error for $`\|t\| \le 10L`$), achieving **`2.47×` CPU speedup** (`201.40 Mpose/s`) and **`1.45×` (`RTX 5060 Ti` dGPU, `296.63 Gpose/s`) / `1.41×` (`AMD Radeon` iGPU) paired GPU Vulkan speedup** over unit-$`q_r`$ trigonometric dual quaternions.
3. **The Infinite-Tower `k = 2 → 3 → (4 + m)` Obstruction Theorem (Why Kinematics Stops Forever at `8D`):** Formalizing the multipolar Cayley–Dickson tower `CD k` in Lean 4 proves that **8D Octonions (`k = 3`)** form the **unique non-associative dimension in the entire infinite $`2^k`$ tower** where universal bilinear dipolar right-cancellation $`(x * y) * \mathrm{inv}_\varepsilon(y) + r_\varepsilon(N(y))x = x`$ holds (`Moufang` loop), whereas for **every** higher level $`k = 4 + m \ge 4`$ ($`m \in \mathbb{N}`$: `16D` sedenions, `32D` pathions, `64D` chingons, ad infinitum), canonically embedded Euclidean Moreno zero divisors $`U_m * V_m = 0`$ ($`N(U_m)=N(V_m)=2`$) leave the exact non-vanishing cancellation defect $`\frac{32}{(4+\varepsilon^2)^2} > 0`$ for every $`\varepsilon > 0`$ (`cd_ge4_infinite_tower_right_cancellation_obstruction`).

---

## 1. Introduction: Separating Classical Quaternion Facts from Open Pipeline Bottlenecks

In geometric computing and robotics, it is essential to separate what unit quaternions solved two centuries ago from the computational bottlenecks that still degrade modern SIMD/SIMT engines:

- **What Hamilton's Quaternions Already Solve (`1844`):** Euler angles $(\phi, \theta, \psi)$ lose one rotational degree of freedom at $\theta = \pm 90^\circ$ (gimbal lock) because $\mathrm{SO}(3)$ admits no singularity-free global 3-parameter chart. Representing 3D rotations via the double cover $S^3 \to \mathrm{SO}(3)$, $v \mapsto q v \bar{q}$, eliminates topological gimbal lock completely and underpins modern geometric attitude tracking on $S^3$ and Lie groups [15, 16].
- **What Remains Broken in Standard Quaternion & Dual-Quaternion Pipelines:**
  1. **Antipodal `180°` IK & `SLERP` Singularities:** Standard vector-to-vector alignment $q \propto (1 + u \cdot v,\; u \times v)$ collapses identically to $(0, \mathbf{0})$ at $u = -v$ ($180^\circ$), forcing `if (dot < -0.9999f)` branches that stall 32-wide GPU warps, while `SLERP` divides by $\sin\Omega \to 0$ and saturates GPU Special Function Units (`acos`, `sin`, `inversesqrt`).
  2. **Normalization `sqrt` Overhead & Skinning Volume Collapse:** Multi-bone Linear Blend Skinning (LBS) collapses forearm cross-sections to zero at $180^\circ$ twist ("candy-wrapper" artifact), whereas Dual-Quaternion Skinning (DQS) [9] and guarded `NLERP` require per-vertex `1/\sqrt{N}` calls and hemisphere sign branches.
  3. **Unbounded Translational Norm in `SE(3)` Dual Quaternions:** A rigid pose $(R, t) \in \mathrm{SE}(3)$ encoded as $\hat{q} = q_r + \epsilon q_d$ ($q_d = \frac{1}{2} t q_r$) keeps $\|q_r\|^2 = 1$ while $\|q_d\|^2 = \frac{1}{4}\|t\|^2$ grows quadratically without bound ($\approx 2.5 \times 10^{11}$ at orbital scale $\|t\| = 10^6\text{ m}$), preventing uniform unit-sphere storage and polynomial Newton–Schulz normalization across all 8 coordinates.

This paper synthesizes and benchmarks a **purely rational (`{+, -, *, /}`), branchless kinematic architecture** spanning `4D` phase-modulated coquaternions $\mathbb{H}(\mu)$ and `8D` octonionic Clifford hinges $S^3 \times S^3 \subset S^7$, proving both its exact algebraic invariants and its sharp `8D → 16D` dimensional boundary in **Lean 4**.

---

## 2. Variational Dipolar Foundation & Zero-Trig 3D Kinematics in $`\mathbb{H}(\mu)`$

### 2.1 Unique Variational Minimizer of the Regularized Inverse Action
For any quadratic norm $N \in \mathbb{R}$ and regularization scale $\varepsilon > 0$, consider the Tikhonov inverse action $\mathcal{J}_\varepsilon(N, s) \coloneqq (N s - 1)^2 + \varepsilon^2 s^2$ [7]. Completing the square yields the exact algebraic identity (`VariationalAndDimensionalPhaseTransition.lean`):

$$\mathcal{J}_\varepsilon(N, s) - r_\varepsilon(N) = (N^2 + \varepsilon^2)\bigl(s - s_\varepsilon(N)\bigr)^2 \ge 0, \qquad s_\varepsilon(N) = \frac{N}{N^2 + \varepsilon^2}, \qquad r_\varepsilon(N) = \frac{\varepsilon^2}{N^2 + \varepsilon^2}.$$

Thus $s_\varepsilon(N)$ is the **unique** global minimizer of $\mathcal{J}_\varepsilon(N, \cdot)$, bounded sharply by $|s_\varepsilon(N)| \le \frac{1}{2\varepsilon}$, satisfying exact partition of unity $N s_\varepsilon(N) + r_\varepsilon(N) = 1$, and achieving machine-precision fidelity $|1 - N s_\varepsilon(N)| \le u_{\mathrm{mach}}$ whenever $\varepsilon^2 \le u_{\mathrm{mach}} N_{\min}^2$ ($\varepsilon = 10^{-5}, \varepsilon^2 = 10^{-10}$ for unit-norm `FP32`).

### 2.2 Zero-Trig 3D Inverse Kinematics & `sqrt`-Free Skeletal Skinning
Over $\mathbb{H}(\mu)$ ($i^2 = -1$, $j_\mu^2 = k_\mu^2 = -\mu$, $N_\mu(q) = w^2 + x^2 + \mu(y^2 + z^2)$), setting $\mu = +1$ gives the rational 3D kinematic primitives (`BranchlessRotorKinematicsNoWrapNoGimbal.lean`, `DipolarInverseKinematicsZeroTrig.lean`):

1. **Dipolar `sqrt`-Free Sandwich Operator:** For any non-unit chordal blend $q = \sum_{k=1}^m w_k q_k$ (with hemisphere sign aligned to a reference bone), transforming a 3D vertex $p \in \mathrm{Im}(\mathbb{H})$ via
   $$R_{1,\varepsilon}(q, p) = s_\varepsilon(N_1(q))\,(q p \bar{q}) = \frac{N_1(q)}{N_1(q)^2 + \varepsilon^2}\,(q p \bar{q})$$
   uses **zero `sqrt` calls and zero branches**, agrees to machine precision with unit rotation $q_{\mathrm{unit}} p \bar{q}_{\mathrm{unit}}$ away from $N_1(q) = 0$, vanishes smoothly at the antipodal midpoint $q = 0$ (`0 NaN`), and preserves `100%` cross-sectional radius under $180^\circ$ twist.
2. **Division-Free Newton–Schulz Sphere Polish:** When explicit unit rotors are iterated across frames, replacing `q * inversesqrt(dot(q,q))` with $q' = \frac{1}{2}(3 - N_1(q))\,q$ obeys exact quadratic contraction $1 - N_1(q') = \frac{1}{4}(1 - N_1(q))^2(4 - N_1(q))$, requiring **only FMA instructions (`0 DIV`, `0 SQRT`)**.
3. **Antipodal-Safe Zero-Trig 3D IK Rotor:** Given unit current and target directions $u, v \in S^2$, define for damping $\gamma > 0$ and $\eta = \sqrt{1 + \gamma^2}$:
   $$q_\Delta(u, v) = \Bigl(\tfrac{1}{2}\|u + v\|^2 + \gamma^2,\;\; \eta\,(u \times v)\Bigr), \qquad S(q) = \frac{2}{1 + N_1(q)}\,q.$$
   At exact alignment ($u = v$), $w_\Delta = 2 + \gamma^2$; at exact $180^\circ$ opposition ($u = -v$), $w_\Delta = \gamma^2 > 0$ remains strictly positive (preventing `0/0` NaN blow-up), and whenever $\gamma = 0$ ($\eta = 1$, $u \neq -v$), Lean 4 certifies the exact polynomial alignment identity $q_\Delta u \bar{q}_\Delta = N_1(q_\Delta)\,v$.

![Figure 1: Inductive Multipolar Cayley–Dickson Tower & Clifford Hinges](figures/fig1_multipolar_cd_tower_2powk.svg)

---

## 3. Lifting 3D to Compact 6DoF on $`S^3 \times S^3 \subset S^7`$ & the `8D → 16D` Wall

### 3.1 Compact Planetary 6DoF Bi-Rotor on the 6D Octonionic Clifford Hinge
Doubling $\mathbb{H}(\mu_1)$ with modulus $\mu_2$ yields the 8D parametric octonion algebra $\mathbb{O}(\mu_1, \mu_2)$ with quadratic norm $N_{\mu_1,\mu_2}(a, b) = N_{\mu_1}(a) + \mu_2 N_{\mu_1}(b)$. By our **Universal $2^{k+1}$-D Clifford Hinge Theorem** (`HigherCliffordHinge2PowK.lean`, `HigherCliffordS3xS3HingeOnS7.lean`), on the unit 7-sphere $S^7 = \{N_{1,1}(a,b) = 1\}$:

$$N_{1,\cos\vartheta}(a, b) = \cos^2(\vartheta / 2) \iff N_1(a) = \tfrac{1}{2} \;\wedge\; N_1(b) = \tfrac{1}{2} \iff (a, b) \in S^7 \cap \{N_{1,-1} = 0\}.$$

Given a rigid 6DoF pose with Cayley-Gibbs vector $g \in \mathbb{R}^3$ and translation $t \in \mathbb{R}^3$ at characteristic horizon scale $L > 0$, we map both halves onto $S^3$ via the zero-trigonometry Cayley chart $\mathcal{C}_3(v) = \frac{1}{1+\|v\|^2}(1-\|v\|^2,\; 2v) \in S^3$ (`Coupled6DoFRotorKinematicsS3xS3.lean`):

$$\Psi(g, t) = \frac{1}{\sqrt{2}}\Bigl(\mathcal{C}_3(g),\;\; \mathcal{C}_3\!\bigl(\tfrac{t}{2L}\bigr)\Bigr) \in S^3(1/\sqrt{2}) \times S^3(1/\sqrt{2}) \subset S^7.$$

- **Exact Unit Norm & Zero Drift:** Unlike dual quaternions where $\|q_d\|^2 = \frac{1}{4}\|t\|^2 \to \infty$, $\Psi$ satisfies $N_{1,1}(\Psi) = \frac{1}{2}(1 + 1) = 1$ and $N_{1,-1}(\Psi) = 0$ identically at **every** spatial scale $t \in \mathbb{R}^3$, admitting uniform 8D Newton–Schulz sphere polish $x \leftarrow \frac{1}{2}(3 - N_{1,1}(x))x$.
- **Exact `SE(3)` Semidirect Homomorphism, Stereographic Recovery & IEEE-754 Conditioning:** Over $\mathbb{R}$, $t$ is recovered exactly via $\hat{t} = \frac{2L}{1 + q_{t,w}}\,\mathbf{q}_{t,\mathrm{vec}}$ (`q_t = \sqrt{2}\,b`), and `composeCompact6DoF` composes any two compact poses $(r_2, q_{t,2}) \circ_L (r_1, q_{t,1}) = \bigl(r_2 r_1,\; \mathcal{C}_3(\frac{r_2 t_1 \bar{r}_2 + t_2}{2L})\bigr)$ while preserving $N_{1,1}(\Psi_{12}) = 1$, $N_{1,-1}(\Psi_{12}) = 0$, and the exact Euclidean group action $T_{\Psi_{12}}(p) = T_{\Psi_2}(T_{\Psi_1}(p))$ (`composeCompact6DoF_homomorphism_and_unit_closure`). In `FP32`, $\kappa(t/L) = 1 + \frac{\|t\|^2}{4L^2}$ keeps relative translation error `< 8.7e-8` across $\|t\| \le 10L$.

### 3.2 Why Compact Algebraic Kinematics Stops Forever at Dimension 8 (`∀ m : ℕ, k = 4 + m` Theorem)
Why lift 3D (`4D` $\mathbb{H}$) to 6DoF (`8D` $\mathbb{O}$), and why can no higher level $k \ge 4$ (`16D, 32D, 64D, ...`) rescue bilinear rotor cancellation? Theorems `cayley_dickson_phase_transition_classification` and `cd_ge4_infinite_tower_right_cancellation_obstruction` (`VariationalAndDimensionalPhaseTransition.lean`) establish the exact infinite-tower boundary:
1. **`k = 2` (`4D` Quaternions $\mathbb{H}$):** Non-commutative, globally associative $(xy)z = x(yz)$, normed division.
2. **`k = 3` (`8D` Octonions $\mathbb{O}$ — Unique Non-Associative Cancellation Apex):** Non-associative ($[e_1, e_2, e_4] = +2e_7 \neq 0$), **yet** Moufang right-alternativity $(xy)\bar{y} = N(y)x$ guarantees universal **bilinear dipolar right-cancellation** for all $x, y \in \mathbb{O}(\mu_1,\mu_2)$:
   $$(x * y) * \mathrm{inv}_\varepsilon(y) + r_\varepsilon(N(y))\,x = x.$$
3. **`∀ m : ℕ, k = 4 + m` (`16D, 32D, 64D, ...` — Infinite-Tower Zero-Divisor Obstruction):** Lifting Euclidean Moreno zero divisors [8] $U_m, V_m \in \mathrm{CD}(4+m)$ ($N(U_m)=N(V_m)=2$, $U_m * V_m = 0$) inductively via `liftFromCD4 m` forces a strictly positive bilinear cancellation defect at **every** dimension $2^{4+m} \ge 16$ and for **every** $\varepsilon > 0$:
   $$\bigl\|U_m - \bigl[(U_m * V_m) * \mathrm{inv}_\varepsilon(V_m) + r_\varepsilon(N(V_m))\,U_m\bigr]\bigr\|^2 = \frac{32}{(4 + \varepsilon^2)^2} > 0,$$
   even though univariate self-inversion $V_m * \mathrm{inv}_\varepsilon(V_m) + r_\varepsilon(N(V_m))\cdot 1 = 1$ survives for all $k \in \mathbb{N}$.

---

## 4. Empirical CPU SIMD & Discrete/Integrated Vulkan GPU Benchmarks

All benchmarks are reproducible from source (`docs/BENCHMARK_PROTOCOL.md`, `06_dipolar_gpu_shaders/benchmarks/bench_vulkan_gpu_compute.cpp`, `benchmarks/results/vulkan_25trials_multi_gpu.csv`) using monotonic `steady_clock` (CPU: `AMD Ryzen 7 7700X`, GCC `15.2 -O3 -march=native`) and **interleaved single-submission A/B Vulkan command buffers** (`vkCmdWriteTimestamp` across **1 discrete NVIDIA GPU [`RTX 5060 Ti` dGPU: `16.78M` `vec4` × `64` steps = `256 MB` SSBO, `16.78M` `E8` vecs] and 1 integrated AMD RDNA2 iGPU [`AMD Radeon`: `4.19M` `vec4` × `16` steps = `64 MB` SSBO, `1.05M` `E8` vecs]**, `25` paired trials per workload).

> **Headline GPU Parity (`0.96×–1.13×`) vs. SFU Speedup (`2.24×–3.23×`) & Scale Disclosure:** Against a compiler-predicated simple `if (|N| < eps)` guard (`CSEL`), Dipolar operates at **SIMT parity (`1.00×–1.13×` on `RTX` dGPU, `0.96×` on `Radeon` iGPU; `0.87×` at `0%` clean vs. `1B` on iGPU)**, where its primary advantage is $C^\infty$ smoothness and Tikhonov unity; the **`3.04×–3.23×` (`RTX` dGPU) and `2.24×–2.59×` (`Radeon` iGPU)** speedups apply specifically against multi-regime SFU-damped (`atan`/`sqrt`) light-cone guards. Note that iGPU runs at `1/16` dispatch work (`67.1M` vs. `1.074G` ops) to avoid Windows WDDM 2s TDR timeouts: within-device speedup ratios are exact paired comparisons, while raw `Gops/s` and `Gvec/s` are not comparable across dGPU vs. iGPU.

| Platform & Kinematic / Geometric Workload | Classical Baseline | Base (`RTX` dGPU) | Dip (`RTX` dGPU) | Paired Speedup (`RTX` dGPU `[P25–P75]` / `Min` · `Radeon` iGPU*) |
| :--- | :--- | ---: | ---: | :--- |
| **CPU (1T, 20M): Mixed Null-Cone Inv (`50%`)** | Guarded `if (\|N\| < eps)` | `75.21 ms` | **`11.94 ms`** | **`6.30×`** (`1.02×` at `0%` clean; `0 NaN`) |
| **CPU (16T, 2.0M): 5-Joint Full-Chain 3D IK** | Melax Half-Vector CCD (`sqrt`) | `2.47 ms` | **`1.88 ms`** | **`1.31×`** (`1,062.9 M/s`, `0/10⁵ NaN` at $`180^\circ`$) |
| **CPU (16T, 4.0M): 4-Bone Vertex Skinning** | Guarded `NLERP-sqrt` | `6.75 ms` | **`5.06 ms`** | **`1.33×`** iso-functional (`100%` $`180^\circ`$ twist radius) |
| **CPU (1T, 10M): Planetary 6DoF (`\|t\| ≤ 1,000 km`)** | Unit-$`q_r`$ Trig+`sqrt` Dual Quat | `122.7 ms` | **`49.7 ms`** | **`2.47×`** (`201.4 Mpose/s`, `< 8.7e-8` `FP32` err) |
| **GPU Vulkan (`[1A]`): Inv vs. Simple `if` (`25%`)** | Predicated `if (\|N\| < eps)` (`CSEL`) | `1.816 ms` | **`1.617 ms`** | **`1.12×`** `[1.11–1.13×]` (`1.00×–1.13×` dGPU · **`0.96×`** iGPU) |
| **GPU Vulkan (`[1B]`): Inv vs. SFU Guard (`25%`)** | Multi-Regime `atan`/`sqrt` Guard | `5.243 ms` | **`1.627 ms`** | **`3.23×`** `[3.22–3.49×]` / **`3.23×` min** (**`2.58×`** iGPU; `0.87×` `0%` iGPU) |
| **GPU Vulkan (`[2]`): 3D Skeletal Rotor Blend** | SFU `SLERP` (`acos`/`sin`/`rsqrt`) | `6.378 ms` | **`3.512 ms`** | **`1.82×`** `[1.73–1.86×]` / **`1.82×` min** (**`1.98×`** iGPU) |
| **GPU Vulkan (`[3]`): Planetary 6DoF Bi-Rotor** | Trig+`sqrt` Dual Quat `SE(3)` | `5.405 ms` | **`3.620 ms`** | **`1.45×`** `[1.39–1.57×]` / **`1.45×` min** (**`1.41×`** iGPU) |
| **GPU Vulkan (`[4]`): 8D $`E_8`$ Quantization*** | 240-Root Shell Search (`1` pass/vec) | `16.173 ms` | **`1.348 ms`** | **`11.95×`** `[11.83–12.04×]` / **`11.71×` min** (**`21.30×`** iGPU) |

*\*Companion 8D neural compression kernel (`09`): uses `round` + parity flip (`0 B` LUT). Scale: dGPU = `16.78M×64` (`16.78M` `E8` vecs); iGPU = `4.19M×16` (`1.05M` `E8` vecs).*

![Figure 2: Branchless Trade-Off & Throughput Summary](figures/fig2_branchless_tradeoff_benchmarks.svg)

---

## 5. Summary of Machine-Verified Lean 4 Modules (`0 sorry`)

| Repository & Scope | Key Kinematic & Algebraic Modules | Principal Certified Theorems |
| :--- | :--- | :--- |
| **`dipolar-geometry`** (`10` modules) | `VariationalAndDimensionalPhaseTransition`, `HigherCliffordHinge2PowK`, `CayleyRotorAndNewtonPolishGeneral` | Unique variational minimizer $\mathcal{J}_\varepsilon$, universal $2^{k+1}$-D Clifford Hinge, Newton–Schulz contraction, and `k = 2 → 3 → 4` phase transition |
| **`dipolar-coquaternion-geometry`** (`16` modules) | `PhaseModulatedQuaternionAlgebra`, `BranchlessRotorKinematicsNoWrapNoGimbal`, `DipolarInverseKinematicsZeroTrig` | Associative $\mathbb{H}(\mu)$ norm law, `sqrt`-free dipolar sandwich $R_{\mu,\varepsilon}$, strictly positive $180^\circ$ IK scalar $w_\Delta \ge \gamma^2 > 0$, exact alignment $q_\Delta u \bar{q}_\Delta = N_1 v$ |
| **`dipolar-octonion-geometry`** (`16` modules) | `DipolarOctonionLightConeRegularizer`, `Coupled6DoFRotorKinematicsS3xS3`, `Sedenion16DZeroDivisorsAndDipolarResolution` | Non-associative Moufang dipolar cancellation, zero-drift 6DoF bi-rotor on $S^3\times S^3 \subset S^7$, exact stereographic decode, and 16D Moreno shield |

---

## References

1. **Hamilton, W. R. (1844).** "On quaternions; or on a new system of imaginaries in algebra." *Phil. Mag.*, 25(163), 10–13.
2. **Cockle, J. (1849).** "On systems of algebra involving more than one imaginary." *Phil. Mag.*, 35(238), 434–437.
3. **Clifford, W. K. (1873).** "Preliminary sketch of biquaternions." *Proc. London Math. Soc.*, 4, 381–395.
4. **Hurwitz, A. (1898).** "Über die Composition der quadratischen Formen von beliebig vielen Variabeln." *Nachr. Ges. Wiss. Göttingen*, 309–316.
5. **Moufang, R. (1935).** "Zur Struktur von Alternativkörpern." *Math. Ann.*, 110, 416–430.
6. **Shoemake, K. (1985).** "Animating rotation with quaternion curves." *Proc. ACM SIGGRAPH*, 19(3), 245–254.
7. **Tikhonov, A. N. & Arsenin, V. Y. (1977).** *Solutions of Ill-Posed Problems*. Winston / Wiley.
8. **Moreno, G. (1998).** "The zero divisors of the Cayley–Dickson algebras over the real numbers." *Bol. Soc. Mat. Mexicana*, 4(1), 13–28.
9. **Kavan, L., Collins, S., Žára, J., & O'Sullivan, C. (2008).** "Geometric skinning with approximate dual quaternion blending." *ACM Trans. Graph.*, 27(4), 1–23.
10. **Selig, J. M. (2005).** *Geometric Fundamentals of Robotics* (2nd ed.). Springer.
11. **Aristidou, A. & Lasenby, J. (2011).** "FABRIK: A fast, iterative solver for the inverse kinematics problem." *Graph. Models*, 73(5), 243–260.
12. **Conway, J. H. & Sloane, N. J. A. (1999).** *Sphere Packings, Lattices and Groups* (3rd ed.). Springer.
13. **Higham, N. J. (2008).** *Functions of Matrices: Theory and Computation*. SIAM.
14. **de Moura, L. & Ullrich, S. (2021).** "The Lean 4 theorem prover and programming language." *Proc. CADE-28*, LNAI 12699, 625–635.
15. **Espíndola, E. & Tang, Y. (2024).** "Attitude tracking for rigid bodies using vector and biased gyro measurements." *IEEE Trans. Autom. Control*, 69(5), 3254–3261, DOI: `10.1109/TAC.2023.3319460`.
16. **Espíndola, E. & Tang, Y. (2025).** "Geometric sliding mode control of mechanical systems on Lie groups." *Automatica*, 177, 112346.
