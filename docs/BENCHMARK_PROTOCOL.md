# Reproducible Benchmark Protocol (`Dipolar Geometry` CPU SIMD & Vulkan GPU Suite)

This protocol documents the reference hardware, compiler toolchain, threading configuration, warmup/trial statistics, and exact reproduction commands for all **three C++17 CPU SIMD benchmarks** and the **hardware Vulkan 1.4 GPU Compute benchmark** across the `Dipolar Geometry` series.

---

## 1. Reference Hardware & Toolchain Disclosure

| Parameter | Reference Environment |
| :--- | :--- |
| **CPU Model (`__cpuid`)** | `AMD Ryzen 7 7700X 8-Core Processor` (`16` hardware threads, Zen 4, AVX2/AVX-512) |
| **Discrete GPU (`vulkaninfo`)** | `NVIDIA GeForce RTX 5060 Ti` (`Vulkan 1.4.341`, Driver `610.88`, `timestampPeriod = 1.00 ns`) |
| **Operating System** | Windows 10/11 x86_64 |
| **C++ & Shader Compilers** | `GCC 15.2.0` (`g++ -std=c++17 -O3 -march=native`) + `glslangValidator` (`Vulkan SDK 1.4.341.1`) |
| **Clock Sources** | CPU: `std::chrono::steady_clock` · GPU: Hardware `vkCmdWriteTimestamp` (`VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT`, excluding PCIe staging copies) |
| **Dead-Code Prevention** | Full device-to-host readback + `isfinite` `NaN` scan + checksum accumulation across outputs |
| **Reported Summary Metrics** | Sorted **multi-trial median** (primary), **mean ± sample SD**, and **0 `NaN` audit** |

> **Why speeds vary slightly across machines (`±15%–30%`):**
> Branch-misprediction penalties (`bench_branchless_tradeoffs.cpp`), L3/DRAM memory-bandwidth roofs (`bench_100k_skeletons.cpp`), and vector reciprocal throughput depend on CPU microarchitecture (Zen 4 vs. Intel Raptor Lake vs. Apple M-series), thread count (`OMP_NUM_THREADS`), and compiler (`GCC` vs. `Clang` vs. `MSVC`). Every benchmark prints its active CPU brand string, compiler version, and OpenMP thread count at startup.

---

## 2. Benchmark-by-Benchmark Protocol & Exact Reproduction Commands

### Benchmark A — `00_dipolar_geometry_foundations` (20M-Element Branch-Divergence Crossover)
- **Source:** `00_dipolar_geometry_foundations/benchmarks/bench_branchless_tradeoffs.cpp`
- **Scale & Threading:** `N = 20,000,000` `FP32` elements, single-core SIMD (`-O3 -march=native`), **3 warmup passes + 11 timed trials** per near-null fraction $p \in \{0\%, 1\%, 10\%, 25\%, 50\%\}$ (`std::mt19937(42)`).
- **Commands:**
  ```bash
  cd 00_dipolar_geometry_foundations
  g++ -std=c++17 -O3 -march=native benchmarks/bench_branchless_tradeoffs.cpp -o bench_tradeoffs
  ./bench_tradeoffs
  ```
- **Reference Medians (`Ryzen 7 7700X`):**
  - `0%` singular (clean `N ∈ [0.5, 4.0]`): Guarded `if` `12.49 ± 0.36 ms` vs. Dipolar `12.19 ± 0.21 ms` (**`1.02×` parity**, max far-field rel. error `9.908e-8`).
  - `1%` near-null: `13.91 ms` vs. `12.06 ms` (`1.15×`).
  - `10%` near-null: `23.69 ms` vs. `11.67 ms` (`2.03×`).
  - `25%` near-null: `45.57 ms` vs. `11.92 ms` (`3.82×`).
  - `50%` near-null: `75.21 ± 0.70 ms` vs. `11.94 ± 0.31 ms` (**`6.30×`**, `0 / 20M NaN`).

---

### Benchmark B — `08_coquaternion_phase_geometry` (100k Skeletons, Full-Chain 3D IK & 4-Bone Skinning)
- **Source:** `08_coquaternion_phase_geometry/benchmarks/bench_100k_skeletons.cpp`
- **Scale & Threading:** OpenMP multi-threaded (`-fopenmp`, `OMP_NUM_THREADS=16` on Ryzen 7 7700X), **3 warmup passes + 15 timed trials** per kernel:
  1. **6.4M Pose Blends (`100k × 64` joints):** Trig `SLERP` vs. Guarded `NLERP-sqrt` vs. Dipolar Chordal (`1x`/`2x` Newton–Schulz polish).
  2. **2.0M Full-Chain 3D IK Steps (`100k × 5-joint` chains × 4 sweeps, including per-step forward rotor evaluation):** Melax Half-Vector CCD (`sqrt` + antipodal guard) vs. Zero-Trig Dipolar Cayley-Rotor IK across reachable, exact `180°` antipodal, and `3×` out-of-reach targets.
  3. **4.0M 4-Bone Skinned Vertices:** Iso-functional comparison (`Guarded NLERP-sqrt` vs. `Dipolar Rational Skinning` — identical blended pose + 3D vertex transform, differing strictly in `rsqrt+branch` vs. rational Newton–Schulz normalization) + `180°` forearm twist volume audit (`100.00%` radius vs. `0.00%` LBS collapse).
- **Commands:**
  ```bash
  cd 08_coquaternion_phase_geometry
  g++ -std=c++17 -O3 -march=native -fopenmp benchmarks/bench_100k_skeletons.cpp -o bench_skeletons
  ./bench_skeletons
  ```
- **Reference Medians (`Ryzen 7 7700X`, `16` threads):**
  - `[1] Pose Blending`: `SLERP` `15.15 ms` (`422.4 M/s`), `NLERP-sqrt` `7.88 ms` (`811.9 M/s`), `Dipolar 2x-Newton` `7.94 ms` (`806.1 M/s` — **`1.91×` vs. SLERP**, **`0.99×` DRAM-bandwidth parity vs. NLERP**, `max|1-||q||²| = 1.95e-7`).
  - `[2] Full-Chain 3D IK`: Melax CCD `2.47 ms` (`809.2 M/s`, `0.012°` reachable residual) vs. Dipolar IK **`1.88 ms`** (`1,062.9 M/s`, **`1.31×`**, `0.062°` reachable residual, `0 / 100,000 NaN`).
  - `[3] 4-Bone Skinning`: Guarded `NLERP-sqrt` `6.75 ms` (`592.9 M/s`) vs. Dipolar Rational **`5.06 ms`** (`790.8 M/s`, **`1.33×` iso-functional speedup**, max vertex diff `4.00e-7`).

---

### Benchmark C — `09_octonionic_fano_and_64d_manifold_geometry` (`E₈` Quantization, Compact 6DoF & Split Null-Cone)
- **Source:** `09_octonionic_fano_and_64d_manifold_geometry/benchmarks/bench_octonion_e8_6dof.cpp`
- **Scale & Threading:** `N = 10,000,000` vectors/poses, single-core sequential (`-O3 -march=native`), **2 warmup passes + 9 timed trials** per kernel + explicit `FP32`/`FP64` round-trip translation conditioning table (`|t| ∈ [1 m, 10⁹ m]` at `L = 10⁶ m`).
- **Commands:**
  ```bash
  cd 09_octonionic_fano_and_64d_manifold_geometry
  g++ -std=c++17 -O3 -march=native benchmarks/bench_octonion_e8_6dof.cpp -o bench_octonion
  ./bench_octonion
  ```
- **Reference Medians (`Ryzen 7 7700X`, `1` core):**
  - `[1] 8D Quantization`: Fast Scalar `ℤ⁸` `0.0124 s` (`803.26 Mvec/s`, `MSE = 0.083320`), 241-Codebook `3.1127 s` (`3.21 Mvec/s`), Conway–Sloane `O(8)` `E₈` **`0.5939 s`** (`16.84 Mvec/s`, `MSE = 0.071668`, **`-13.98%` MSE vs. `ℤ⁸`**, **`5.24×` vs. codebook**).
  - `[2] Planetary 6DoF`: Proper unit-`q_r` Trig+Sqrt Dual Quat `0.1227 s` (`81.51 Mpose/s`) vs. Zero-Trig `S³×S³ ⊂ S⁷` **`0.0497 s`** (`201.40 Mpose/s`, **`2.47×`**, `< 8.7e-8` `FP32` rel. error throughout `‖t‖ ≤ 10L`).
  - `[3] Split Null-Cone Inverse`: **`0.0113 s`** (`884.64 Minv/s`, `0 / 10,000,000 NaN` vs. `2.5M` naive failures).

---

### Benchmark D — `06_dipolar_gpu_shaders` (Cross-Vendor Vulkan 1.4 Interleaved A/B Benchmark, Raw 25-Trial CSV & DVFS Disclosure)
- **Sources & Audited Raw Data:** `06_dipolar_gpu_shaders/benchmarks/dipolar_vulkan_bench.comp` (SPIR-V `dipolar_vulkan_bench.spv`), `06_dipolar_gpu_shaders/benchmarks/bench_vulkan_gpu_compute.cpp`, `06_dipolar_gpu_shaders/benchmarks/results/vulkan_25trials_multi_gpu.csv` (`500` raw trial rows across `2` GPUs), and `06_dipolar_gpu_shaders/scripts/verify_vulkan_csv_results.py`.
- **DVFS Bimodality & Interleaved Command-Buffer Design:**
  - On unlocked Windows WDDM discrete GPUs (without Administrator `nvidia-smi -lgc` clock locking), hardware DVFS boost governors dynamically step between **P0 boost (`~2.6 GHz`, e.g., `~1.60 ms` Dipolar inv)** and **P2 power-save (`~1.35 GHz`, `~2.71 ms` Dipolar inv)** if host-side `vkQueueWaitIdle` round-trips introduce idle gaps or thermal/power caps trigger mid-suite.
  - To prevent unpaired clock-state bias *without* requiring Administrator privileges, `bench_vulkan_gpu_compute.cpp` records `24` warmup dispatches + **`25` interleaved `Baseline ↔ Dipolar` pairs** inside a **single Vulkan command buffer** separated by `VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT` barriers, printing **Paired Median, explicit `[P25–P75]` quartiles, `IQR`, and `MinRatio` (`min_base / min_dip`)** for every workload!
  - Optional locked-clock reproduction (Administrator shell): pass `--lock-clocks` (`nvidia-smi -lgc 2550,2550` before running, followed by automatic `nvidia-smi -rgc` on exit).
- **Predicated Simple `if` vs. Multi-Regime SFU Guard Distinction:**
  - Modern SIMT shader compilers predicate a trivial 2-line guard `if (abs(N) < eps) acc = 0; else acc = q/N;` into conditional-select (`CSEL`) instructions without flushing the warp—yielding **`1.00×–1.13×`** on `RTX 5060 Ti` (`0.96×` on `AMD Radeon`, i.e., iso-clock SIMT parity) against Dipolar `N / fma(N, N, eps2)`, while Dipolar additionally preserves smooth $C^\infty$ derivatives and exact Tikhonov unity.
  - By contrast, multi-regime guards that invoke Special Function Unit (`atan`/`sin`/`sqrt`) damping near the null cone (`|N| < 1e-3`) serialize warp SFU pipelines and incur **`1.83×` (`0%` null) to `3.04×–3.32×` (`5%–25%` null, `MinRatio 3.05×–3.24×`)** slowdowns on `RTX 5060 Ti` and **`2.24×–2.59×`** slowdowns on `AMD Radeon`.
- **Commands:**
  ```bash
  cd 06_dipolar_gpu_shaders
  glslangValidator -V benchmarks/dipolar_vulkan_bench.comp -o benchmarks/dipolar_vulkan_bench.spv
  g++ -std=c++17 -O3 benchmarks/bench_vulkan_gpu_compute.cpp -lvulkan-1 -o bench_vulkan_gpu
  ./bench_vulkan_gpu benchmarks/dipolar_vulkan_bench.spv --lock-clocks --all-devices --export-csv benchmarks/results/vulkan_25trials_multi_gpu.csv --export-json benchmarks/results/vulkan_summary_multi_gpu.json
  python3 scripts/verify_vulkan_csv_results.py
  ```
- **Reference Interleaved Results — Discrete dGPU (`NVIDIA GeForce RTX 5060 Ti`, `Vulkan 1.4.341`, `16,777,216` threads = `256 MB` SSBO × `64` steps = `1.074G` ops, `25` Paired Trials):**
  - `[1A] Light-Cone Inv vs. Predicated Simple if (1.074G ops)`: `0%` null `1.814 ms` vs. **`1.609 ms`** (**`1.13×` `[P25–P75: 1.12–1.13×]`, `IQR 0.01`, `MinRatio 1.13×`**); `25%` null `1.816 ms` vs. **`1.617 ms`** (**`1.12×` `[1.11–1.13×]`, `IQR 0.02`, `MinRatio 1.13×`**); `50%` null `2.708 ms` vs. **`2.711 ms`** (**`1.00×` `[0.94–1.12×]`, `MinRatio 1.12×`** — full `0–50%` range **`1.00×–1.13×`**).
  - `[1B] Light-Cone Inv vs. Multi-Regime SFU Guard (1.074G ops)`:
    - `0%` clean: `2.948 ms` vs. **`1.617 ms`** → **`1.83×` `[1.82–1.92×]`, `IQR 0.10`, `MinRatio 1.83×`**.
    - `5%` near-null: `4.916 ms` vs. **`1.619 ms`** → **`3.04×` `[3.03–3.33×]`, `IQR 0.30`, `MinRatio 3.04×`**.
    - `25%` near-null: `5.243 ms` vs. **`1.627 ms`** → **`3.23×` `[3.22–3.49×]`, `IQR 0.27`, `MinRatio 3.23×`** (`660 Ginv/s`, `0 NaN`).
    - `50%` near-null: `5.140 ms` vs. **`1.631 ms`** → **`3.16×` `[3.15–3.45×]`, `IQR 0.29`, `MinRatio 3.16×`**.
  - `[2] 3D Skeletal Rotor Steps (1.074G blends)`: SFU `SLERP` `6.378 ms` vs. Dipolar Zero-Trig + `2×` Newton–Schulz **`3.512 ms`** (**`305.71 Gblend/s`**) → **`1.82×` `[1.73–1.86×]`, `IQR 0.13`, `MinRatio 1.82×`** (`0 DIV`, `0 SQRT`, `0 NaN`).
  - `[3] Planetary 6DoF Pose Encoding (1.074G poses)`: Trig+`sqrt` Dual Quat `5.405 ms` vs. Zero-Trig `S³×S³ ⊂ S⁷` Bi-Rotor **`3.620 ms`** (**`296.63 Gpose/s`**) → **`1.45×` `[1.39–1.57×]`, `IQR 0.18`, `MinRatio 1.45×`** (`0 NaN`).
  - `[4] 8D E₈ Lattice Quantization (16.78M 8D vectors, 1 pass/vec)`: 240-Root Shell Search `16.173 ms` vs. Table-Free `O(8)` Coset `E₈` **`1.348 ms`** (**`12.45 Gvec/s`**) → **`11.95×` `[11.83–12.04×]`, `IQR 0.21`, `MinRatio 11.71×`** (`0 NaN`).
- **Integrated iGPU Reproduction & Scale Disclosure (`AMD Radeon(TM) Graphics` RDNA2 iGPU, `Vulkan 1.4.315`, `4,194,304` threads = `64 MB` SSBO × `16` steps = `67.11M` ops, `E8` = `1,048,576` vectors, `25` Paired Trials — scaled to avoid Windows WDDM 2s TDR; speedup ratios are exact within-device A/B comparisons, while raw `Gops/s` and `Gvec/s` are not comparable across dGPU vs. iGPU):**
  - `[1A] Simple if (CSEL)`: **`0.96×` `[0.96–0.96×]`, `IQR 0.00`, `MinRatio 0.96×`** across `0% / 25% / 50%` null (`3.998 ms` vs. `4.168 ms`).
  - `[1B] Multi-Regime SFU Guard`: `0%` **`0.87×` `[0.87–0.87×]`** (slower at `0%` clean); `5%` **`2.24×` `[2.24–2.24×]`**; `25%` **`2.58×` `[2.58–2.58×]`, `IQR 0.01`, `MinRatio 2.59×`**; `50%` **`2.59×` `[2.58–2.59×]`, `MinRatio 2.59×`**.
  - `[2] 3D Skeletal Rotor Steps (67.11M blends)`: `17.099 ms` vs. **`8.654 ms`** (`7.75 Gblend/s` iGPU) → **`1.98×` `[1.98–1.98×]`, `IQR 0.00`, `MinRatio 1.98×`**.
  - `[3] Planetary 6DoF Bi-Rotor (67.11M poses)`: `13.071 ms` vs. **`9.243 ms`** (`7.26 Gpose/s` iGPU) → **`1.41×` `[1.41–1.41×]`, `IQR 0.00`, `MinRatio 1.41×`**.
  - `[4] 8D E₈ Lattice Quantization (1.05M 8D vecs, 1 pass/vec)`: `17.000 ms` vs. **`0.798 ms`** (`1.31 Gvec/s` iGPU) → **`21.30×` `[21.26–21.34×]`, `IQR 0.08`, `MinRatio 21.37×`**.
