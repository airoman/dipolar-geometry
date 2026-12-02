import DipolarGeometryFoundations.CayleyDicksonArbitraryDim2PowK

/-!
# Module 5: Universal `2^(k+1)`-Dimensional Clifford Hinge Theorem Across the Cayley–Dickson Tower

Generalizes both the 4D Clifford Torus Hinge (`𝕋² = S¹(1/√2) × S¹(1/√2) ⊂ S³`, `k = 1`) and the
8D Octonionic Clifford Hinge (`S³(1/√2) × S³(1/√2) ⊂ S⁷`, `k = 2`) to **ALL `k : ℕ`** simultaneously!

For any `k : ℕ`, base multipolar schedule `μ : ℕ → ℝ`, and doubled element `x = CD.pair a b : CD (k + 1)`
on the unit sphere `CD.normSq μ a + CD.normSq μ b = 1`:
1. Varying the top Cayley–Dickson modulus `μ_k = cos ϑ` yields `normSq = cos²(ϑ / 2)` **if and only if**
   `(CD.normSq μ a = 1 / 2 ∧ CD.normSq μ b = 1 / 2)` whenever `sin(ϑ / 2) ≠ 0`.
2. This balanced `S^(2^k - 1)(1/√2) × S^(2^k - 1)(1/√2)` submanifold is **precisely** the intersection
   of the Euclidean unit sphere (`μ_k = +1`, `normSq = 1`) with the split null light-cone (`μ_k = -1`, `normSq = 0`).
-/

namespace DipolarGeometryFoundations

/-- Overrides only the top Cayley–Dickson phase modulus at level `k` with `m : ℝ`. -/
def updateTopModulus (μ : ℕ → ℝ) (k : ℕ) (m : ℝ) (i : ℕ) : ℝ :=
  if i = k then m else μ i

theorem cd_normSq_congr_lt {μ₁ μ₂ : ℕ → ℝ} :
    {k : ℕ} → (x : CD k) → (∀ i < k, μ₁ i = μ₂ i) → CD.normSq μ₁ x = CD.normSq μ₂ x
  | 0, CD.base _, _ => rfl
  | k + 1, CD.pair a b, h => by
      have ha := cd_normSq_congr_lt a (fun i hi => h i (Nat.lt_succ_of_lt hi))
      have hb := cd_normSq_congr_lt b (fun i hi => h i (Nat.lt_succ_of_lt hi))
      have hk := h k (Nat.lt_succ_self k)
      simp [CD.normSq, ha, hb, hk]

theorem cd_normSq_updateTopModulus (μ : ℕ → ℝ) (k : ℕ) (m : ℝ) (a b : CD k) :
    CD.normSq (updateTopModulus μ k m) (CD.pair a b) =
      CD.normSq μ a + m * CD.normSq μ b := by
  have ha : CD.normSq (updateTopModulus μ k m) a = CD.normSq μ a :=
    cd_normSq_congr_lt a (fun i hi => by simp [updateTopModulus, ne_of_lt hi])
  have hb : CD.normSq (updateTopModulus μ k m) b = CD.normSq μ b :=
    cd_normSq_congr_lt b (fun i hi => by simp [updateTopModulus, ne_of_lt hi])
  simp [CD.normSq, updateTopModulus, ha, hb]

theorem universal_2powk_clifford_hinge_iff
    (μ : ℕ → ℝ) (k : ℕ) (a b : CD k) (ϑ : ℝ)
    (hunit : CD.normSq μ a + CD.normSq μ b = 1)
    (hsin : Real.sin (ϑ / 2) ≠ 0) :
    CD.normSq (updateTopModulus μ k (Real.cos ϑ)) (CD.pair a b) = Real.cos (ϑ / 2) ^ 2 ↔
      (CD.normSq μ a = 1 / 2 ∧ CD.normSq μ b = 1 / 2) := by
  rw [cd_normSq_updateTopModulus]
  have hcos : Real.cos ϑ = 2 * Real.cos (ϑ / 2) ^ 2 - 1 := by
    have h2 : ϑ = 2 * (ϑ / 2) := by ring
    conv_lhs => rw [h2, Real.cos_two_mul]
  have hsin_sq : 1 - Real.cos (ϑ / 2) ^ 2 = Real.sin (ϑ / 2) ^ 2 := by
    linarith [Real.sin_sq_add_cos_sq (ϑ / 2)]
  have hcos_sin : Real.cos ϑ = 1 - 2 * Real.sin (ϑ / 2) ^ 2 := by linarith
  have hc2 : Real.cos (ϑ / 2) ^ 2 = 1 - Real.sin (ϑ / 2) ^ 2 := by linarith
  have hsin2_ne : Real.sin (ϑ / 2) ^ 2 ≠ 0 := pow_ne_zero 2 hsin
  constructor
  · intro h
    rw [hcos_sin, hc2] at h
    have hdiff : (1 - 2 * CD.normSq μ b) * Real.sin (ϑ / 2) ^ 2 = 0 := by
      linear_combination h - hunit
    have hb0 : 1 - 2 * CD.normSq μ b = 0 :=
      (mul_eq_zero.mp hdiff).resolve_right hsin2_ne
    constructor <;> linarith
  · rintro ⟨ha, hb⟩
    nlinarith [ha, hb, hcos]

theorem universal_2powk_hinge_iff_unitSphere_and_splitLightCone
    (μ : ℕ → ℝ) (k : ℕ) (a b : CD k) :
    (CD.normSq μ a = 1 / 2 ∧ CD.normSq μ b = 1 / 2) ↔
      (CD.normSq (updateTopModulus μ k 1) (CD.pair a b) = 1 ∧
       CD.normSq (updateTopModulus μ k (-1)) (CD.pair a b) = 0) := by
  rw [cd_normSq_updateTopModulus, cd_normSq_updateTopModulus]
  constructor
  · rintro ⟨ha, hb⟩
    constructor <;> linarith
  · rintro ⟨h1, hm1⟩
    constructor <;> linarith

end DipolarGeometryFoundations
