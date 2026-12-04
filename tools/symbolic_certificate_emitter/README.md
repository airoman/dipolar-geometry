# Template-Based Symbolic & `HasDerivAt` Lean 4 Certificate Emitter

Public utility absorbed into `dipolar-geometry` (`tools/symbolic_certificate_emitter/`):
- `engine/ast_core.py`: Pure-Python symbolic AST (`Add`, `Sub`, `Mul`, `Div`, `Pow`, `DipolarInv`, `DipolarLog`, `SplitComplexSym`), quotient-rule differentiator, and 25-point zero-`NaN` numerical checker.
- `engine/lean_exporter.py`: Template-based Lean 4 + Mathlib4 emitter (`0 sorry`, per-theorem `#guard_msgs in #print axioms` lock).
- `emit_dipolar_certificates.py`: Emits `lean_project/DipolarGeometryFoundations/SymbolicEmittedCertificates.lean` (compiled automatically as part of `lake build` in `lean_project/`).

*(Engineering Scope: This tool is a template-based certificate emitter and symbolic differentiator, not an automated conjecture discovery engine.)*
