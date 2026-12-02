import DipolarGeometryFoundations.CayleyDicksonArbitraryDim2PowK

/-!
# Module 6: Arbitrary-Dimension (`D = m · 2^k`) Tensor Bundles & Global Inverse Norm Bounds

Extends the `2^k`-dimensional Cayley–Dickson tower to **arbitrary composite dimensions `D = m · 2^k`**
(`CDTensor m k := Fin m → CD k`, covering every integer dimension `m · 2^0 = m`, every even/complex
bundle `2m`, quaternionic `4m`, and octonionic `8m` such as `64D = 8 × 8D`):
1. **Quadratic Scaling Law:** `CD.normSq μ (CD.smul s x) = s² * CD.normSq μ x` for all `k : ℕ`.
2. **Collective Tensor Tikhonov Partition:** Across `m` channels, total energy contracts with
   `dipolarScale ε (tensorNormSq μ Ψ)` plus `dipolarResidual` to exact unity `1`.
3. **Sharp Quartic-Denominator Inverse Energy Bound:** Proves the algebraic inequality
   `(N² + ε²)² - 2 * ε * N³ = N² * (N - ε)² + ε² * N² + ε⁴ ≥ 0`, establishing that for ALL `N ≥ 0`,
   the quadratic norm of the regularized tensor inverse itself satisfies
   `tensorNormSq μ (dipolarTensorInv μ ε Ψ) ≤ 1 / (2 * ε)`!
-/

namespace DipolarGeometryFoundations

theorem cd_normSq_smul (μ : ℕ → ℝ) (s : ℝ) :
    {k : ℕ} → (x : CD k) → CD.normSq μ (CD.smul s x) = s ^ 2 * CD.normSq μ x
  | 0, CD.base x => by simp [CD.normSq, CD.smul]; ring
  | k + 1, CD.pair a b => by
      simp [CD.normSq, CD.smul, cd_normSq_smul μ s (k := k)]
      ring

def tensorNormSq (μ : ℕ → ℝ) {m k : ℕ} (Ψ : Fin m → CD k) : ℝ :=
  ∑ i : Fin m, CD.normSq μ (Ψ i)

noncomputable def dipolarTensorInv (μ : ℕ → ℝ) (ε : ℝ) {m k : ℕ}
    (Ψ : Fin m → CD k) (i : Fin m) : CD k :=
  CD.smul (dipolarScale ε (tensorNormSq μ Ψ)) (CD.conj (Ψ i))

theorem dipolarTensor_tikhonov_partition (μ : ℕ → ℝ) (ε : ℝ) (hε : ε > 0)
    {m k : ℕ} (Ψ : Fin m → CD k) :
    (∑ i : Fin m, CD.normSq μ (Ψ i) * dipolarScale ε (tensorNormSq μ Ψ)) +
      dipolarResidual ε (tensorNormSq μ Ψ) = 1 := by
  rw [← Finset.sum_mul]
  exact dipolar_tikhonov_partition ε (tensorNormSq μ Ψ) hε

theorem dipolarTensorInv_normSq_eq (μ : ℕ → ℝ) (ε : ℝ)
    {m k : ℕ} (Ψ : Fin m → CD k) :
    tensorNormSq μ (dipolarTensorInv μ ε Ψ) =
      dipolarScale ε (tensorNormSq μ Ψ) ^ 2 * tensorNormSq μ Ψ := by
  change (∑ i : Fin m, CD.normSq μ (CD.smul (dipolarScale ε (tensorNormSq μ Ψ)) (CD.conj (Ψ i)))) =
    dipolarScale ε (tensorNormSq μ Ψ) ^ 2 * (∑ i : Fin m, CD.normSq μ (Ψ i))
  simp only [cd_normSq_smul, CD.normSq_conj_cd, ← Finset.mul_sum]

theorem dipolar_inverse_energy_le (ε N : ℝ) (hε : ε > 0) (_hN : N ≥ 0) :
    dipolarScale ε N ^ 2 * N ≤ 1 / (2 * ε) := by
  unfold dipolarScale
  have h0 : N ^ 2 + ε ^ 2 ≠ 0 := by positivity
  have hden : (N ^ 2 + ε ^ 2) ^ 2 > 0 := by positivity
  have h2e : 2 * ε > 0 := by positivity
  have hrew : (N / (N ^ 2 + ε ^ 2)) ^ 2 * N = N ^ 3 / (N ^ 2 + ε ^ 2) ^ 2 := by
    field_simp [h0]
  rw [hrew, div_le_div_iff₀ hden h2e]
  have hsq1 : N ^ 2 * (N - ε) ^ 2 ≥ 0 := by positivity
  have hsq2 : ε ^ 2 * N ^ 2 ≥ 0 := by positivity
  have hsq3 : ε ^ 4 ≥ 0 := by positivity
  have hid : (N ^ 2 + ε ^ 2) ^ 2 - 2 * ε * N ^ 3 =
      N ^ 2 * (N - ε) ^ 2 + ε ^ 2 * N ^ 2 + ε ^ 4 := by ring
  linarith

theorem dipolarTensorInv_normSq_le (μ : ℕ → ℝ) (ε : ℝ) (hε : ε > 0)
    {m k : ℕ} (Ψ : Fin m → CD k) (hpos : tensorNormSq μ Ψ ≥ 0) :
    tensorNormSq μ (dipolarTensorInv μ ε Ψ) ≤ 1 / (2 * ε) := by
  rw [dipolarTensorInv_normSq_eq]
  exact dipolar_inverse_energy_le ε (tensorNormSq μ Ψ) hε hpos

end DipolarGeometryFoundations
