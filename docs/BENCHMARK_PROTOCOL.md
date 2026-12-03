# Reproducible Benchmark Protocol (`Dipolar Geometry` C++17 Kernel Suite)

This protocol documents the reference hardware, compiler toolchain, threading configuration, warmup/trial statistics, and exact reproduction commands for all three C++17 benchmarks across the `Dipolar Geometry` series.

---

## 1. Reference Hardware & Toolchain Disclosure

| Parameter | Reference Environment |
| :--- | :--- |
| **CPU Model (`__cpuid`)** | `AMD Ryzen 7 7700X 8-Core Processor` (`16` hardware threads, Zen 4, AVX2/AVX-512) |
| **Operating System** | Windows 10/11 x86_64 |
| **C++ Compiler** | `GCC 15.2.0` (`g++ -std=c++17 -O3 -march=native`) |
| **Clock Source** | Monotonic `std::chrono::steady_clock` (never `std::clock()` CPU-time sum across OpenMP threads) |
| **Dead-Code Prevention** | Volatile / checksum accumulation across every output element printed in benchmark output |
| **Reported Summary Metrics** | Sorted **multi-trial median** (primary), **mean ± sample SD**, and **min** wall-clock latency |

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
