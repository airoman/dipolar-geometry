#!/usr/bin/env python3
"""
Dipolar Symbolic Engine — Template-Based Lean 4 Certificate Emitter & Numerical Oracle.
Validates candidate symbolic & derivative identities via a 25-point zero-NaN oracle
and emits `generated/AutoDiscoveredTheorems.lean` (compiled via `lake build`).
"""
import os
from engine.ast_core import (
    Sym, Const, DipolarInv, SplitComplexSym, verify_identity_numerically
)
from engine.lean_exporter import emit_lean_file


def emit_certificates():
    x, y, eps = Sym("x"), Sym("y"), Sym("eps")
    a, b, c, d = Sym("a"), Sym("b"), Sym("c"), Sym("d")
    certs = []

    # 1. Second-order Tikhonov Binomial Energy Conservation
    inv_x = DipolarInv(x, eps)
    reg_x = (eps ** 2) / (x ** 2 + eps ** 2)
    lhs1 = (x * inv_x) ** 2 + Const(2) * (x * inv_x) * reg_x + (reg_x ** 2)
    rhs1 = Const(1)
    ok, err = verify_identity_numerically(lhs1, rhs1, ["x", "eps"])
    assert ok, f"Failed T1: {err}"
    certs.append({
        "name": "auto_tikhonov_second_order_conservation",
        "doc": "2nd-order Tikhonov binomial partition identity.",
        "binders": "{x eps : ℝ} (heps : 0 < eps)",
        "stmt": f"{lhs1.to_lean()} = {rhs1.to_lean()}",
        "proof": [
            "have hden : x ^ 2 + eps ^ 2 ≠ 0 := by positivity",
            "field_simp [hden]",
            "ring",
        ],
    })

    # 2a. Unreduced Quotient-Rule Symbolic Differentiation of x / (x^2 + eps^2)
    raw_quot = x / (x ** 2 + eps ** 2)
    d_raw_quot = raw_quot.diff("x")
    expected_d_inv = (eps ** 2 - x ** 2) / ((x ** 2 + eps ** 2) ** 2)
    ok, err = verify_identity_numerically(d_raw_quot, expected_d_inv, ["x", "eps"])
    assert ok, f"Failed T2a: {err}"
    certs.append({
        "name": "auto_dipolarInv_derivative_algebra",
        "doc": "Exact quotient-rule numerator reduction for d/dx [x / (x^2 + eps^2)].",
        "binders": "{x eps : ℝ} (heps : 0 < eps)",
        "stmt": f"{d_raw_quot.to_lean()} = {expected_d_inv.to_lean()}",
        "proof": [
            "have hden : x ^ 2 + eps ^ 2 ≠ 0 := by positivity",
            "field_simp [hden]",
            "ring",
        ],
    })

    # 2b. Genuine Analytic Calculus Derivative (`HasDerivAt`) in Mathlib4
    certs.append({
        "name": "auto_hasDerivAt_dipolarInv",
        "doc": "Exact analytic Fréchet/calculus derivative HasDerivAt of x / (x^2 + eps^2) on ℝ.",
        "binders": "{eps : ℝ} (heps : 0 < eps) (x : ℝ)",
        "stmt": "HasDerivAt (fun t : ℝ => t / (t ^ 2 + eps ^ 2)) ((eps ^ 2 - x ^ 2) / (x ^ 2 + eps ^ 2) ^ 2) x",
        "proof": [
            "have hden : x ^ 2 + eps ^ 2 ≠ 0 := by positivity",
            "have hnum : HasDerivAt (fun t : ℝ => t) 1 x := hasDerivAt_id x",
            "have hsq : HasDerivAt (fun t : ℝ => t ^ 2 + eps ^ 2) (2 * x) x := by",
            "  simpa using (hasDerivAt_pow 2 x).add_const (eps ^ 2)",
            "have hq := hnum.div hsq hden",
            "convert hq using 1",
            "ring",
        ],
    })

    # 3. Split-Complex Hyperbolic Brahmagupta Identity (j^2 = 1)
    z1 = SplitComplexSym(a, b)
    z2 = SplitComplexSym(c, d)
    lhs3 = (z1 * z2).hnorm()
    rhs3 = z1.hnorm() * z2.hnorm()
    ok, err = verify_identity_numerically(lhs3, rhs3, ["a", "b", "c", "d"])
    assert ok, f"Failed T3: {err}"
    certs.append({
        "name": "auto_split_complex_brahmagupta_identity",
        "doc": "Split-complex (j^2 = 1) Brahmagupta hyperbolic norm multiplicativity.",
        "binders": "(a b c d : ℝ)",
        "stmt": f"{lhs3.to_lean()} = {rhs3.to_lean()}",
        "proof": ["ring"],
    })

    # 4. Two-Mode Coupled Dipolar Energy Partition
    inv_y = DipolarInv(y, eps)
    lhs4 = (x * inv_x) * (y * inv_y) + (x * inv_x) * ((eps ** 2) / (y ** 2 + eps ** 2)) + ((eps ** 2) / (x ** 2 + eps ** 2))
    rhs4 = Const(1)
    ok, err = verify_identity_numerically(lhs4, rhs4, ["x", "y", "eps"])
    assert ok, f"Failed T4: {err}"
    certs.append({
        "name": "auto_two_mode_dipolar_energy_partition",
        "doc": "Two-mode coupled dipolar partition identity (= 1).",
        "binders": "{x y eps : ℝ} (heps : 0 < eps)",
        "stmt": f"{lhs4.to_lean()} = {rhs4.to_lean()}",
        "proof": [
            "have hx : x ^ 2 + eps ^ 2 ≠ 0 := by positivity",
            "have hy : y ^ 2 + eps ^ 2 ≠ 0 := by positivity",
            "field_simp [hx, hy]",
        ],
    })

    # 5. Algebraic Visibility-Distinguishability Core Identity
    lhs5 = Const(4) * a * b + (a - b) ** 2
    rhs5 = (a + b) ** 2
    ok, err = verify_identity_numerically(lhs5, rhs5, ["a", "b"])
    assert ok, f"Failed T5: {err}"
    certs.append({
        "name": "auto_double_slit_visibility_distinguishability_core",
        "doc": "Algebraic core identity 4ab + (a-b)^2 = (a+b)^2.",
        "binders": "(a b : ℝ)",
        "stmt": f"{lhs5.to_lean()} = {rhs5.to_lean()}",
        "proof": ["ring"],
    })

    # 6. Symbolic 2nd-Derivative (Curvature / Hessian) of Dipolar Inverse:
    #    d²/dx² [x / (x² + eps²)] = 2*x*(x² - 3*eps²) / (x² + eps²)³
    d2_raw_quot = d_raw_quot.diff("x")
    expected_d2_inv = (Const(2) * x * (x ** 2 - Const(3) * (eps ** 2))) / ((x ** 2 + eps ** 2) ** 3)
    ok, err = verify_identity_numerically(d2_raw_quot, expected_d2_inv, ["x", "eps"])
    assert ok, f"Failed T6: {err}"
    certs.append({
        "name": "auto_dipolarInv_second_derivative_curvature",
        "doc": "Symbolic 2nd derivative (curvature) d^2/dx^2 [x/(x^2+eps^2)] = 2x(x^2 - 3 eps^2)/(x^2+eps^2)^3.",
        "binders": "{x eps : ℝ} (heps : 0 < eps)",
        "stmt": f"{d2_raw_quot.to_lean()} = {expected_d2_inv.to_lean()}",
        "proof": [
            "have hden : x ^ 2 + eps ^ 2 ≠ 0 := by positivity",
            "field_simp [hden]",
            "ring",
        ],
    })

    # 7. Symbolic 3rd-Derivative (Jerk Bifurcation Quartic):
    #    d³/dx³ [x / (x² + eps²)] = -6*(x⁴ - 6*x²*eps² + eps⁴) / (x² + eps²)⁴
    d3_raw_quot = expected_d2_inv.diff("x")
    expected_d3_inv = (-(Const(6) * (x ** 4 - Const(6) * (x ** 2) * (eps ** 2) + (eps ** 4)))) / ((x ** 2 + eps ** 2) ** 4)
    ok, err = verify_identity_numerically(d3_raw_quot, expected_d3_inv, ["x", "eps"])
    assert ok, f"Failed T7: {err}"
    certs.append({
        "name": "auto_dipolarInv_third_derivative_jerk",
        "doc": "Symbolic 3rd derivative (jerk quartic) d^3/dx^3 [x/(x^2+eps^2)] = -6(x^4 - 6 x^2 eps^2 + eps^4)/(x^2+eps^2)^4.",
        "binders": "{x eps : ℝ} (heps : 0 < eps)",
        "stmt": f"{d3_raw_quot.to_lean()} = {expected_d3_inv.to_lean()}",
        "proof": [
            "have hden : x ^ 2 + eps ^ 2 ≠ 0 := by positivity",
            "field_simp [hden]",
            "ring",
        ],
    })

    # 8. Analytic HasDerivAt for the 2nd Derivative (Curvature) of x / (x^2 + eps^2)
    certs.append({
        "name": "auto_hasDerivAt_dipolarInv_curvature",
        "doc": "Analytic HasDerivAt of the dipolar slope (eps^2 - t^2)/(t^2 + eps^2)^2 yielding exact curvature.",
        "binders": "{eps : ℝ} (heps : 0 < eps) (x : ℝ)",
        "stmt": "HasDerivAt (fun t : ℝ => (eps ^ 2 - t ^ 2) / (t ^ 2 + eps ^ 2) ^ 2) ((2 * x * (x ^ 2 - 3 * eps ^ 2)) / (x ^ 2 + eps ^ 2) ^ 3) x",
        "proof": [
            "have hden : x ^ 2 + eps ^ 2 ≠ 0 := by positivity",
            "have hden2 : (x ^ 2 + eps ^ 2) ^ 2 ≠ 0 := pow_ne_zero 2 hden",
            "have hnum0 := (hasDerivAt_const x (eps ^ 2)).sub (hasDerivAt_pow 2 x)",
            "have hnum : HasDerivAt (fun t : ℝ => eps ^ 2 - t ^ 2) (-(2 * x)) x := by",
            "  convert hnum0 using 1; ring",
            "have hbase : HasDerivAt (fun t : ℝ => t ^ 2 + eps ^ 2) (2 * x) x := by",
            "  simpa using (hasDerivAt_pow 2 x).add_const (eps ^ 2)",
            "have hsq0 := hbase.mul hbase",
            "have hsq : HasDerivAt (fun t : ℝ => (t ^ 2 + eps ^ 2) ^ 2) ((2 * x) * (x ^ 2 + eps ^ 2) + (x ^ 2 + eps ^ 2) * (2 * x)) x := by",
            "  convert hsq0 using 1; ext t; simp [pow_two]",
            "have hq := hnum.div hsq hden2",
            "convert hq using 1",
            "field_simp [hden]",
            "ring",
        ],
    })

    # 8b. Analytic HasDerivAt for the 3rd Derivative (Jerk) of x / (x^2 + eps^2)
    certs.append({
        "name": "auto_hasDerivAt_dipolarInv_jerk",
        "doc": "Analytic HasDerivAt of dipolar curvature 2t(t^2 - 3 eps^2)/(t^2 + eps^2)^3 yielding exact 3rd-order jerk.",
        "binders": "{eps : ℝ} (heps : 0 < eps) (x : ℝ)",
        "stmt": "HasDerivAt (fun t : ℝ => (2 * t * (t ^ 2 - 3 * eps ^ 2)) / (t ^ 2 + eps ^ 2) ^ 3) (-(6 * (x ^ 4 - 6 * x ^ 2 * eps ^ 2 + eps ^ 4)) / (x ^ 2 + eps ^ 2) ^ 4) x",
        "proof": [
            "have hden : x ^ 2 + eps ^ 2 ≠ 0 := by positivity",
            "have hden3 : (x ^ 2 + eps ^ 2) ^ 3 ≠ 0 := pow_ne_zero 3 hden",
            "have hfn_eq : (fun t : ℝ => (2 * t * (t ^ 2 - 3 * eps ^ 2)) / (t ^ 2 + eps ^ 2) ^ 3) =",
            "    (fun t : ℝ => (2 * t ^ 3 - 6 * eps ^ 2 * t) / (t ^ 2 + eps ^ 2) ^ 3) := by",
            "  ext t; ring",
            "rw [hfn_eq]",
            "have hnum0 := ((hasDerivAt_pow 3 x).const_mul 2).sub ((hasDerivAt_id' x).const_mul (6 * eps ^ 2))",
            "have hnum : HasDerivAt (fun t : ℝ => 2 * t ^ 3 - 6 * eps ^ 2 * t) (6 * x ^ 2 - 6 * eps ^ 2) x := by",
            "  convert hnum0 using 1; ring",
            "have hbase : HasDerivAt (fun t : ℝ => t ^ 2 + eps ^ 2) (2 * x) x := by",
            "  simpa using (hasDerivAt_pow 2 x).add_const (eps ^ 2)",
            "have hcub0 := (hbase.mul hbase).mul hbase",
            "have hcub : HasDerivAt (fun t : ℝ => (t ^ 2 + eps ^ 2) ^ 3) (3 * (x ^ 2 + eps ^ 2) ^ 2 * (2 * x)) x := by",
            "  convert hcub0 using 1",
            "  · ext t; simp; ring",
            "  · simp; ring",
            "have hq := hnum.div hcub hden3",
            "convert hq using 1",
            "field_simp [hden]",
            "ring",
        ],
    })

    # 9. Exact Definite Lebesgue Interval Integrals (FTC-2):
    #    (a) ∫_{a..b} t / (t² + eps²) dt = (ln(b² + eps²) - ln(a² + eps²)) / 2
    #    (b) ∫_{-R..R} t / (t² + eps²) dt = 0 (Global Principal-Value Neutrality across x = 0!)
    #    (c) ∫_{a..b} eps / (t² + eps²) dt = arctan(b / eps) - arctan(a / eps) (Exact Wigner Phase Integral)
    certs.append({
        "name": "auto_intervalIntegral_dipolar_potential_and_wigner_phase",
        "doc": "Exact Lebesgue interval integrals of the Dipolar Inverse (log-potential + symmetric zero-cancellation) and Poisson Kernel (Wigner arctan phase).",
        "binders": "{eps : ℝ} (heps : 0 < eps) (a b R : ℝ)",
        "stmt": "(∫ t : ℝ in a..b, t / (t ^ 2 + eps ^ 2)) = (Real.log (b ^ 2 + eps ^ 2) - Real.log (a ^ 2 + eps ^ 2)) / 2 ∧ (∫ t : ℝ in (-R)..R, t / (t ^ 2 + eps ^ 2)) = 0 ∧ (∫ t : ℝ in a..b, eps / (t ^ 2 + eps ^ 2)) = Real.arctan (b / eps) - Real.arctan (a / eps)",
        "proof": [
            "have heps0 : eps ≠ 0 := ne_of_gt heps",
            "have h1 : (∫ t : ℝ in a..b, t / (t ^ 2 + eps ^ 2)) = (Real.log (b ^ 2 + eps ^ 2) - Real.log (a ^ 2 + eps ^ 2)) / 2 := by",
            "  have hcongr : ∀ t : ℝ, t / (t ^ 2 + eps ^ 2) = t / (eps ^ 2 + t ^ 2) := fun t => by ring",
            "  simp_rw [hcongr]",
            "  rw [integral_id_div_sq_add_sq heps0]",
            "  ring_nf",
            "refine ⟨h1, ?_, ?_⟩",
            "· have hsym : (∫ t : ℝ in (-R)..R, t / (t ^ 2 + eps ^ 2)) = (Real.log (R ^ 2 + eps ^ 2) - Real.log ((-R) ^ 2 + eps ^ 2)) / 2 := by",
            "    have hcongr : ∀ t : ℝ, t / (t ^ 2 + eps ^ 2) = t / (eps ^ 2 + t ^ 2) := fun t => by ring",
            "    simp_rw [hcongr]",
            "    rw [integral_id_div_sq_add_sq heps0]",
            "    ring_nf",
            "  rw [hsym]",
            "  have hsq : (-R) ^ 2 = R ^ 2 := by ring",
            "  rw [hsq, sub_self, zero_div]",
            "· have hcongr2 : ∀ t : ℝ, eps / (t ^ 2 + eps ^ 2) = eps / (eps ^ 2 + t ^ 2) := fun t => by ring",
            "  simp_rw [hcongr2]",
            "  exact integral_div_sq_add_sq",
        ],
    })

    return certs


def main():
    certs = emit_certificates()
    out_path = os.path.abspath(os.path.join(
        os.path.dirname(os.path.abspath(__file__)),
        "..", "..",
        "lean_project", "DipolarGeometryFoundations",
        "SymbolicEmittedCertificates.lean",
    ))
    emit_lean_file(
        certs,
        out_path,
        extra_imports=[
            "Mathlib.Analysis.SpecialFunctions.Log.Deriv",
            "Mathlib.Analysis.SpecialFunctions.Integrals.Basic",
        ],
    )
    print(f"=== Dipolar Symbolic Engine: Emitted {len(certs)} Lean 4 Certificates ===")
    for i, th in enumerate(certs, 1):
        print(f"  [{i}] {th['name']}  -- {th['doc']}")
    print(f"Exported Lean 4 file to: {out_path}")


if __name__ == "__main__":
    main()
