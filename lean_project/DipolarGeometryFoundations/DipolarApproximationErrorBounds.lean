import DipolarGeometryFoundations.UniversalDipolarOperator

/-!
# Module 2: Exact Forward/Relative Error Identities & IEEE-754 Machine-Precision Rules

Establishes the quantitative numerical analysis of the Dipolar Operator `s_ε(N) = N / (N² + ε²)`
away from the null locus `N = 0`:
1. **Exact Algebraic Forward Error:** `1 / N - s_ε(N) = ε² / (N * (N² + ε²))` for all `N ≠ 0`.
2. **Cubic Far-Field Decay:** `|1 / N - s_ε(N)| ≤ ε² / |N|³` for all `N ≠ 0`.
3. **Quadratic Relative Residual Bound:** `|1 - N * s_ε(N)| ≤ ε² / N²` for all `N ≠ 0`.
4. **Machine-Precision Selection Rule:** Choosing `ε² ≤ u_mach * N_min²` guarantees
   `|1 - N * s_ε(N)| ≤ u_mach` everywhere outside `|N| < |N_min|` (`FP16`, `FP32`, `FP64`).
-/

namespace DipolarGeometryFoundations

theorem dipolarScale_odd (ε N : ℝ) : dipolarScale ε (-N) = -dipolarScale ε N := by
  unfold dipolarScale
  ring

theorem dipolarResidual_even (ε N : ℝ) : dipolarResidual ε (-N) = dipolarResidual ε N := by
  unfold dipolarResidual
  ring

theorem dipolar_forward_error_identity (ε N : ℝ) (hε : ε > 0) (hN : N ≠ 0) :
    1 / N - dipolarScale ε N = ε ^ 2 / (N * (N ^ 2 + ε ^ 2)) := by
  unfold dipolarScale
  have hden : N ^ 2 + ε ^ 2 ≠ 0 := by positivity
  field_simp [hN, hden]
  ring

theorem dipolar_forward_error_abs_le_cubic (ε N : ℝ) (hε : ε > 0) (hN : N ≠ 0) :
    |1 / N - dipolarScale ε N| ≤ ε ^ 2 / |N| ^ 3 := by
  rw [dipolar_forward_error_identity ε N hε hN]
  have hden_pos : N ^ 2 + ε ^ 2 > 0 := by positivity
  have habsN_pos : |N| > 0 := abs_pos.mpr hN
  have habs3_pos : |N| ^ 3 > 0 := pow_pos habsN_pos 3
  rw [abs_div, abs_of_nonneg (sq_nonneg ε), abs_mul, abs_of_pos hden_pos]
  rw [div_le_div_iff₀ (mul_pos habsN_pos hden_pos) habs3_pos]
  have hc : |N| ^ 3 = |N| * N ^ 2 := by
    calc |N| ^ 3 = |N| * |N| ^ 2 := by ring
    _ = |N| * N ^ 2 := by rw [sq_abs]
  have hprod : ε ^ 2 * |N| * ε ^ 2 ≥ 0 := by positivity
  nlinarith [hc, hprod]

theorem dipolar_relative_error_eq_residual (ε N : ℝ) (hε : ε > 0) :
    1 - N * dipolarScale ε N = dipolarResidual ε N := by
  have hp := dipolar_tikhonov_partition ε N hε
  linarith

theorem dipolar_relative_error_le_sq (ε N : ℝ) (hε : ε > 0) (hN : N ≠ 0) :
    |1 - N * dipolarScale ε N| ≤ ε ^ 2 / N ^ 2 := by
  rw [dipolar_relative_error_eq_residual ε N hε]
  unfold dipolarResidual
  have hden_pos : N ^ 2 + ε ^ 2 > 0 := by positivity
  have hN2_pos : N ^ 2 > 0 := sq_pos_of_ne_zero hN
  have hres_nonneg : ε ^ 2 / (N ^ 2 + ε ^ 2) ≥ 0 := by positivity
  rw [abs_of_nonneg hres_nonneg, div_le_div_iff₀ hden_pos hN2_pos]
  have hprod : ε ^ 2 * ε ^ 2 ≥ 0 := by positivity
  nlinarith [hprod]

theorem dipolar_machine_precision_eps_rule (ε N u : ℝ)
    (hε : ε > 0) (hN : N ≠ 0) (hchoose : ε ^ 2 ≤ u * N ^ 2) :
    |1 - N * dipolarScale ε N| ≤ u := by
  have hrel := dipolar_relative_error_le_sq ε N hε hN
  have hN2_pos : N ^ 2 > 0 := sq_pos_of_ne_zero hN
  have hstep : ε ^ 2 / N ^ 2 ≤ u := (div_le_iff₀ hN2_pos).mpr hchoose
  linarith

end DipolarGeometryFoundations
