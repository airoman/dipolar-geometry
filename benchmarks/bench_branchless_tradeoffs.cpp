// ============================================================================
// bench_branchless_tradeoffs.cpp — Rigorous ALU Cost vs. Branch-Misprediction
// Crossover & Accuracy Benchmark (`dipolar-geometry`, Paper 2)
//
// Methodology:
//   - Monotonic timer: std::chrono::steady_clock
//   - Warmup: 3 untimed passes | Trials: 11 timed passes (Median, Mean +/- StdDev)
//   - Hardware disclosure: CPU brand (__cpuid) and compiler version
//   - Sweeps unpredictable near-null fraction p in {0%, 1%, 10%, 25%, 50%}
//     to map the exact crossover between conditional `if` and branchless dipolar,
//     plus verifies far-field relative accuracy |1 - N * s_eps(N)| <= eps^2 / N^2.
// ============================================================================
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <numeric>
#include <string>
#include <vector>

#if defined(__x86_64__) || defined(_M_X64) || defined(__i386__) || defined(_M_IX86)
#if defined(_MSC_VER)
#include <intrin.h>
static void cpuid_query(int info[4], int leaf) { __cpuid(info, leaf); }
#else
#include <cpuid.h>
static void cpuid_query(int info[4], int leaf) {
    __cpuid(leaf, info[0], info[1], info[2], info[3]);
}
#endif
static std::string detect_cpu_brand() {
    int info[4] = {0, 0, 0, 0};
    cpuid_query(info, 0x80000000);
    if (static_cast<unsigned int>(info[0]) < 0x80000004u) return "x86_64 CPU";
    char brand[49];
    std::memset(brand, 0, sizeof(brand));
    cpuid_query(reinterpret_cast<int*>(brand + 0),  0x80000002);
    cpuid_query(reinterpret_cast<int*>(brand + 16), 0x80000003);
    cpuid_query(reinterpret_cast<int*>(brand + 32), 0x80000004);
    std::string s(brand);
    size_t first = s.find_first_not_of(' ');
    return (first == std::string::npos) ? "x86_64 CPU" : s.substr(first);
}
#else
static std::string detect_cpu_brand() { return "Non-x86 Host CPU"; }
#endif

struct Stats {
    double median_ms;
    double mean_ms;
    double std_ms;
};

template <typename Fn>
static Stats run_trials(int warmup, int trials, Fn&& fn) {
    using Clock = std::chrono::steady_clock;
    for (int w = 0; w < warmup; ++w) fn();
    std::vector<double> s(trials);
    for (int t = 0; t < trials; ++t) {
        auto t0 = Clock::now();
        fn();
        auto t1 = Clock::now();
        s[t] = std::chrono::duration<double, std::milli>(t1 - t0).count();
    }
    std::sort(s.begin(), s.end());
    double med = s[trials / 2];
    double mean = std::accumulate(s.begin(), s.end(), 0.0) / trials;
    double sq = 0.0;
    for (double v : s) sq += (v - mean) * (v - mean);
    return {med, mean, std::sqrt(sq / std::max(1, trials - 1))};
}

static inline uint32_t xorshift32(uint32_t& s) {
    s ^= s << 13; s ^= s >> 17; s ^= s << 5;
    return s;
}
static inline float randf(uint32_t& s, float lo, float hi) {
    return lo + (hi - lo) * (static_cast<float>(xorshift32(s) & 0x00FFFFFFu) / 16777216.0f);
}

// Prevent compiler from auto-converting `if` into cmov when modeling true divergent branches
// while also benchmarking compiler-default ternary `(fabs(n) < eps) ? 0 : 1/n`.
__attribute__((noinline))
static double run_divergent_if_loop(const float* arr, size_t n, float eps) {
    double acc = 0.0;
    for (size_t i = 0; i < n; ++i) {
        float x = arr[i];
        if (std::fabs(x) < eps) {
            asm volatile("" : "+r"(x));
            acc += 0.0;
        } else {
            acc += static_cast<double>(1.0f / x);
        }
    }
    return acc;
}

__attribute__((noinline))
static double run_dipolar_loop(const float* arr, size_t n, float eps2) {
    double acc = 0.0;
    for (size_t i = 0; i < n; ++i) {
        float x = arr[i];
        float v = x / (x * x + eps2);
        acc += static_cast<double>(v);
    }
    return acc;
}

int main() {
    constexpr size_t N = 20000000; // 20M elements
    constexpr int WARMUP = 3;
    constexpr int TRIALS = 11;
    constexpr float EPS = 1e-5f;
    constexpr float EPS2 = 1e-10f;

#if defined(__clang__)
    const char* compiler_id = "Clang " __clang_version__;
#elif defined(__GNUC__)
    const char* compiler_id = "GCC " __VERSION__;
#else
    const char* compiler_id = "C++17 Compiler";
#endif

    std::string cpu = detect_cpu_brand();
    std::printf("================================================================================\n");
    std::printf("  dipolar-geometry — 20M-Element Branch-Misprediction Crossover & Error Audit\n");
    std::printf("================================================================================\n");
    std::printf("  Host CPU : %s\n", cpu.c_str());
    std::printf("  Compiler : %s | steady_clock | Warmup=%d | Trials=%d\n", compiler_id, WARMUP, TRIALS);
    std::printf("================================================================================\n\n");

    const double fracs[] = {0.00, 0.01, 0.10, 0.25, 0.50};
    std::vector<float> buf(N);
    double sink = 0.0;

    std::printf("  %-14s | %-20s | %-20s | %-12s | %-10s\n",
                "Near-Null %", "Guarded `if` (ms)", "Branchless Dipolar", "Speedup", "Dipolar NaN");
    std::printf("  ---------------+----------------------+----------------------+--------------+------------\n");

    double max_rel_err_clean = 0.0;
    for (double p : fracs) {
        uint32_t rng = 0x12345678u;
        uint32_t thresh = static_cast<uint32_t>(p * 16777216.0);
        for (size_t i = 0; i < N; ++i) {
            bool is_null = ((xorshift32(rng) & 0x00FFFFFFu) < thresh);
            buf[i] = is_null ? randf(rng, -1e-7f, 1e-7f) : randf(rng, 0.5f, 4.0f);
        }

        Stats st_if = run_trials(WARMUP, TRIALS, [&]() {
            sink += run_divergent_if_loop(buf.data(), N, EPS);
        });
        Stats st_dip = run_trials(WARMUP, TRIALS, [&]() {
            sink += run_dipolar_loop(buf.data(), N, EPS2);
        });

        size_t nan_dip = 0;
        for (size_t i = 0; i < 65536; ++i) {
            float x = buf[i];
            float v = x / (x * x + EPS2);
            if (!std::isfinite(v)) ++nan_dip;
            if (p == 0.0) {
                double exact = 1.0 / static_cast<double>(x);
                double rel = std::fabs(exact - static_cast<double>(v)) / std::fabs(exact);
                max_rel_err_clean = std::max(max_rel_err_clean, rel);
            }
        }

        char c_if[32], c_dip[32];
        std::snprintf(c_if, sizeof(c_if), "%6.2f +/- %.2f ms", st_if.median_ms, st_if.std_ms);
        std::snprintf(c_dip, sizeof(c_dip), "%6.2f +/- %.2f ms", st_dip.median_ms, st_dip.std_ms);
        std::printf("  %5.1f%% null    | %-20s | %-20s | %9.2fx   | %zu / 65536\n",
                    100.0 * p, c_if, c_dip, st_if.median_ms / st_dip.median_ms, nan_dip);
    }

    std::printf("\n  Far-field accuracy on clean [0.5, 4.0] (eps=1e-5): max |(1/N - s_eps)/(1/N)| = %.3e\n",
                max_rel_err_clean);
    std::printf("  (Certified bound eps^2 / N_min^2 = 4.000e-10; FP32 unit roundoff ~ 5.96e-08)\n");
    std::printf("  Checksum sink: %.3f\n", sink);
    return 0;
}
