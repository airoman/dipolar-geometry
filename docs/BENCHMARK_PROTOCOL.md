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

### Benchmark D — `06_dipolar_gpu_shaders` (Physical Discrete GPU Vulkan 1.4 Compute Benchmark)
- **Sources:** `06_dipolar_gpu_shaders/benchmarks/dipolar_vulkan_bench.comp` (SPIR-V `dipolar_vulkan_bench.spv`) + `06_dipolar_gpu_shaders/benchmarks/bench_vulkan_gpu_compute.cpp`
- **Scale & Timing:** `16,777,216` `vec4` threads (`256.00 MB` device-local VRAM per SSBO, `local_size_x = 256`) × `64` in-register steps (`1.074 × 10⁹` operations per dispatch) for Kernels `[1]–[3]` and `4,194,304` 8D vectors for Kernel `[4]`. Boost-clock pre-warm (`20` dispatches) followed by **`12` warmup + `25` hardware-timestamped trials** (`vkCmdWriteTimestamp`) per kernel, plus full SSBO readback verifying `0 NaN`.
- **Commands:**
  ```bash
  cd 06_dipolar_gpu_shaders
  glslangValidator -V benchmarks/dipolar_vulkan_bench.comp -o benchmarks/dipolar_vulkan_bench.spv
  g++ -std=c++17 -O3 benchmarks/bench_vulkan_gpu_compute.cpp -lvulkan-1 -o bench_vulkan_gpu
  ./bench_vulkan_gpu benchmarks/dipolar_vulkan_bench.spv
  ```
- **Reference Medians (`NVIDIA GeForce RTX 5060 Ti`, `Vulkan 1.4.341`):**
  - `[1] Coquaternion Light-Cone Inversion (1.074G ops)`:
    - `0%` clean: Multi-Regime Guarded `2.824 ± 0.153 ms` vs. Dipolar Branchless **`1.614 ± 0.036 ms`** (**`1.75×`**, `665.3 Ginv/s`, `0 NaN`).
    - `5%` near-null: `4.907 ± 0.212 ms` vs. **`1.616 ± 0.049 ms`** (**`3.04×`**).
    - `25%` near-null: `5.249 ± 0.210 ms` vs. **`1.621 ± 0.051 ms`** (**`3.24×`**, `662.4 Ginv/s`, `0 NaN`).
    - `50%` near-null: `4.977 ± 0.111 ms` vs. **`1.628 ± 0.053 ms`** (**`3.06×`** — Dipolar stays flat within `0.9%` across `0% → 50%`!).
  - `[2] 3D Skeletal Rotor Steps (1.074G blends)`: Transcendental SFU `SLERP` (`acos`/`sin`/`inversesqrt`) `6.516 ms` (`164.80 Gblend/s`) vs. Dipolar Zero-Trig + `2×` Newton–Schulz Polish **`3.628 ± 0.118 ms`** (**`295.93 Gblend/s`**, **`1.80×` speedup**, `0 DIV`, `0 SQRT`, `0 NaN`).
  - `[3] Planetary 6DoF Pose Encoding (1.074G poses)`: Proper Trig+`sqrt` Dual Quat `SE(3)` `5.235 ± 0.154 ms` (`205.11 Gpose/s`) vs. Zero-Trig `S³×S³ ⊂ S⁷` Bi-Rotor **`3.607 ± 0.081 ms`** (**`297.71 Gpose/s`**, **`1.45×` speedup**, `0 NaN`).
  - `[4] 8D E₈ Lattice Quantization (4.194M 8D vectors)`: 240-Root Shell Search `3.993 ms` (`1.05 Gvec/s`) vs. Table-Free Dipolar `O(8)` Coset `E₈` **`0.339 ± 0.004 ms`** (**`12.37 Gvec/s`**, **`11.78×` speedup**, `0 NaN`).
