import DipolarGeometryFoundations.CayleyDicksonArbitraryDim2PowK

/-!
# Module 7: Universal Zero-Trig Cayley Parameterization & Quadratic Newton–Schulz Sphere Polish

Formalizes the two universal zero-trigonometry primitives used across all computational kernels
(`4D` rotors, `8D` octonions, and arbitrary `2^k`-dimensional unit spheres/hyperboloids):
1. **Parametric Cayley Unit Identity:** `((1 - μ s) / (1 + μ s))² + μ * (4 s / (1 + μ s)²) = 1`
   whenever `1 + μ s ≠ 0` (projecting arbitrary tangent vectors onto `N_μ = 1` without `sin`, `cos`, or `sqrt`).
2. **Universal Newton–Schulz / Padé Sphere Polish (`x' = ((3 - N)/2) • x`):**
   Proves the exact polynomial residual factorization
   `1 - ((3 - N) / 2)² * N = (1 / 4) * (1 - N)² * (4 - N)`
   and strict quadratic contraction `|1 - normSq(polish x)| ≤ (1 - normSq x)²` for all `N ∈ [0, 3]`!
-/

namespace DipolarGeometryFoundations

noncomputable def cayleyScalarPart (μ s : ℝ) : ℝ := (1 - μ * s) / (1 + μ * s)
noncomputable def cayleyVectorWeight (μ s : ℝ) : ℝ := 4 * s / (1 + μ * s) ^ 2

theorem parametric_cayley_unit_norm (μ s : ℝ) (hden : 1 + μ * s ≠ 0) :
    cayleyScalarPart μ s ^ 2 + μ * cayleyVectorWeight μ s = 1 := by
  unfold cayleyScalarPart cayleyVectorWeight
  have hden2 : (1 + μ * s) ^ 2 ≠ 0 := pow_ne_zero 2 hden
  field_simp [hden, hden2]
  ring

noncomputable def newtonPolishFactor (N : ℝ) : ℝ := (3 - N) / 2

noncomputable def cdNewtonPolish (μ : ℕ → ℝ) {k : ℕ} (x : CD k) : CD k :=
  CD.smul (newtonPolishFactor (CD.normSq μ x)) x

theorem newtonPolish_residual_factorization (N : ℝ) :
    1 - newtonPolishFactor N ^ 2 * N = (1 / 4) * (1 - N) ^ 2 * (4 - N) := by
  unfold newtonPolishFactor
  ring

theorem cdNewtonPolish_residual_exact (μ : ℕ → ℝ) {k : ℕ} (x : CD k) :
    1 - CD.normSq μ (cdNewtonPolish μ x) =
      (1 / 4) * (1 - CD.normSq μ x) ^ 2 * (4 - CD.normSq μ x) := by
  unfold cdNewtonPolish
  rw [cd_normSq_smul_aux]
  exact newtonPolish_residual_factorization (CD.normSq μ x)
where
  cd_normSq_smul_aux {k : ℕ} (s : ℝ) (y : CD k) :
      CD.normSq μ (CD.smul s y) = s ^ 2 * CD.normSq μ y := by
    induction k with
    | zero =>
      cases y with
      | base r => simp [CD.normSq, CD.smul]; ring
    | succ m ih =>
      cases y with
      | pair a b =>
        simp [CD.normSq, CD.smul, ih]
        ring

theorem newtonPolish_quadratic_contraction (N : ℝ) (h0 : 0 ≤ N) (h3 : N ≤ 3) :
    |1 - newtonPolishFactor N ^ 2 * N| ≤ (1 - N) ^ 2 := by
  rw [newtonPolish_residual_factorization N]
  have hnonneg : (1 / 4) * (1 - N) ^ 2 * (4 - N) ≥ 0 := by
    have hsq : (1 - N) ^ 2 ≥ 0 := sq_nonneg _
    have h4 : 4 - N ≥ 0 := by linarith
    positivity
  rw [abs_of_nonneg hnonneg]
  have hsq : (1 - N) ^ 2 ≥ 0 := sq_nonneg _
  nlinarith

end DipolarGeometryFoundations
