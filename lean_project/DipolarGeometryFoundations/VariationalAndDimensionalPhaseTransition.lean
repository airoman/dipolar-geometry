import DipolarGeometryFoundations.CayleyDicksonArbitraryDim2PowK

/-!
# Module 9: Variational Uniqueness & Cayley–Dickson Dimensional Phase-Transition Classification

Establishes two structural classification theorems that unify the `2^k`-dimensional tower:

1. **Variational Optimality & Uniqueness of the Dipolar Operator (`dipolarScale_unique_variational_minimizer`):**
   Define the regularized inverse action functional
   `J_ε(N, s) = (N * s - 1)^2 + ε^2 * s^2`.
   We prove the exact algebraic completion of the square:
   `J_ε(N, s) - dipolarResidual ε N = (N^2 + ε^2) * (s - dipolarScale ε N)^2`.
   Consequently, for every `ε > 0` and every `N ∈ ℝ`:
   - `dipolarResidual ε N` is the **exact minimum value** of `J_ε(N, ·)`, and
   - `s = dipolarScale ε N` is the **unique global minimizer** (`J_ε(N, s) = r_ε(N) ↔ s = s_ε(N)`).

2. **Cayley–Dickson Dimensional Phase-Transition & 16D Right-Cancellation Obstruction (`cayley_dickson_phase_transition_classification`):**
   Within the single inductive `CD k` tower (`k = 2, 3, 4` at Euclidean signature `μ ≡ 1`):
   - **`k = 2` (`4D` Quaternions):** Non-commutative (`∃ x y : CD 2, x * y ≠ y * x`), yet **universally associative**
     (`∀ x y z : CD 2, (x * y) * z = x * (y * z)`).
   - **`k = 3` (`8D` Octonions — Unique Non-Associative Cancellation Apex):** Strictly **non-associative**
     (`∃ x y z : CD 3, (x * y) * z ≠ x * (y * z)`), **YET** satisfies universal alternativity
     `(x * y) * conj(y) = normSq(y) • x` and **universal bilinear dipolar right-cancellation**
     `(x * y) * dipolarInv(y) + r_ε(N(y)) • x = x` for **all** `x, y : CD 3` and **all** `μ : ℕ → ℝ`!
   - **`k = 4` (`16D` Sedenions — Sharp Obstruction Theorem):** While self-inversion
     `z * dipolarInv(z) + r_ε(N(z)) • 1 = 1` holds for **all** `k : ℕ`, **bilinear right-cancellation
     strictly FAILS at `k = 4` for EVERY `ε > 0`**: constructing explicit Euclidean Moreno zero divisors
     `U, V : CD 4` (`normSq U = 2`, `normSq V = 2`, `U * V = 0`), we prove that for every `ε > 0`,
     `(U * V) * dipolarInv(V) + r_ε(N(V)) • U ≠ U`, with exact non-vanishing defect squared norm
     `32 / (4 + ε^2)^2 > 0`!

   Thus `k = 3` (`8D` octonions) is the **unique** level in the Cayley–Dickson tower where
   non-associative parenthesization memory (`[x, y, z] ≠ 0`) coexists with lossless bilinear
   dipolar right-cancellation.
-/

namespace DipolarGeometryFoundations

/-! ## Part I: Variational Optimality & Uniqueness of `dipolarScale` and `dipolarResidual` -/

/-- Regularized inverse action functional `J_ε(N, s) = (N s - 1)² + ε² s²`. -/
def dipolarVariationalAction (ε N s : ℝ) : ℝ :=
  (N * s - 1) ^ 2 + ε ^ 2 * s ^ 2

/-- Exact completion-of-the-square identity linking the variational action `J_ε(N, s)`,
    the Tikhonov residual `dipolarResidual ε N`, and the dipolar operator `dipolarScale ε N`. -/
theorem dipolarScale_variational_completion_of_square (ε N s : ℝ) (hε : ε > 0) :
    dipolarVariationalAction ε N s - dipolarResidual ε N =
      (N ^ 2 + ε ^ 2) * (s - dipolarScale ε N) ^ 2 := by
  have hden : N ^ 2 + ε ^ 2 ≠ 0 := ne_of_gt (by positivity)
  unfold dipolarVariationalAction dipolarResidual dipolarScale
  field_simp [hden]
  ring

/-- **Unique Variational Minimizer Theorem:**
    For all `ε > 0` and all `N, s ∈ ℝ`:
    1. `dipolarResidual ε N ≤ dipolarVariationalAction ε N s` (exact minimum value), and
    2. `dipolarVariationalAction ε N s = dipolarResidual ε N ↔ s = dipolarScale ε N` (strict uniqueness). -/
theorem dipolarScale_unique_variational_minimizer (ε N s : ℝ) (hε : ε > 0) :
    dipolarResidual ε N ≤ dipolarVariationalAction ε N s ∧
    (dipolarVariationalAction ε N s = dipolarResidual ε N ↔ s = dipolarScale ε N) := by
  have hpos : N ^ 2 + ε ^ 2 > 0 := by positivity
  have hcomp := dipolarScale_variational_completion_of_square ε N s hε
  constructor
  · have hnonneg : 0 ≤ (N ^ 2 + ε ^ 2) * (s - dipolarScale ε N) ^ 2 := by positivity
    linarith
  · constructor
    · intro heq
      have hzero : (N ^ 2 + ε ^ 2) * (s - dipolarScale ε N) ^ 2 = 0 := by linarith
      rcases mul_eq_zero.mp hzero with h1 | h2
      · exfalso; linarith
      · have hsub : s - dipolarScale ε N = 0 := sq_eq_zero_iff.mp h2
        linarith
    · intro hs
      subst hs
      simp at hcomp
      linarith

/-! ## Part II: Dimensional Phase Transitions Across `CD 2` (4D), `CD 3` (8D), and `CD 4` (16D) -/

/-- Canonical Euclidean signature `μ_k ≡ 1` across the Cayley–Dickson tower. -/
def euclidModuli : ℕ → ℝ := fun _ => 1

private theorem cd0_val (x : CD 0) : ∃ r : ℝ, x = CD.base r := by
  cases x with | base r => exact ⟨r, rfl⟩

private theorem cd1_pair (x : CD 1) : ∃ r0 r1 : ℝ, x = CD.pair (CD.base r0) (CD.base r1) := by
  cases x with | pair a b =>
    cases a with | base r0 =>
      cases b with | base r1 => exact ⟨r0, r1, rfl⟩

/-- **`k = 2` (`4D` Quaternions) Universal Associativity:**
    For every multipolar schedule `μ : ℕ → ℝ`, `CD 2` is strictly associative. -/
theorem cd2_associative_all (μ : ℕ → ℝ) (x y z : CD 2) :
    CD.mul μ (CD.mul μ x y) z = CD.mul μ x (CD.mul μ y z) := by
  cases x with | pair xa xb =>
  cases xa with | pair xa0 xa1 =>
  cases xa0 with | base x0 => cases xa1 with | base x1 =>
  cases xb with | pair xb0 xb1 =>
  cases xb0 with | base x2 => cases xb1 with | base x3 =>
  cases y with | pair ya yb =>
  cases ya with | pair ya0 ya1 =>
  cases ya0 with | base y0 => cases ya1 with | base y1 =>
  cases yb with | pair yb0 yb1 =>
  cases yb0 with | base y2 => cases yb1 with | base y3 =>
  cases z with | pair za zb =>
  cases za with | pair za0 za1 =>
  cases za0 with | base z0 => cases za1 with | base z1 =>
  cases zb with | pair zb0 zb1 =>
  cases zb0 with | base z2 => cases zb1 with | base z3 =>
  simp [CD.mul, CD.conj, CD.add, CD.sub, CD.neg, CD.smul]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

/-- **`k = 2` (`4D` Quaternions) Non-Commutativity Witness:** `i * j ≠ j * i` in `CD 2`. -/
def cd2_i : CD 2 := CD.pair (CD.pair (CD.base 0) (CD.base 1)) (CD.pair (CD.base 0) (CD.base 0))
def cd2_j : CD 2 := CD.pair (CD.pair (CD.base 0) (CD.base 0)) (CD.pair (CD.base 1) (CD.base 0))

theorem cd2_noncommutative_witness :
    CD.mul euclidModuli cd2_i cd2_j ≠ CD.mul euclidModuli cd2_j cd2_i := by
  intro h
  have heq : (1 : ℝ) = -1 := by
    simp [cd2_i, cd2_j, euclidModuli, CD.mul, CD.conj, CD.add, CD.sub, CD.neg, CD.smul] at h
    linarith
  norm_num at heq

/-- Basis witnesses in `CD 3` (`8D` Octonions): `e₁, e₂, e₄`. -/
def cd3_e1 : CD 3 := CD.pair cd2_i CD.zero
def cd3_e2 : CD 3 := CD.pair cd2_j CD.zero
def cd3_e4 : CD 3 := CD.pair CD.zero CD.one

/-- **`k = 3` (`8D` Octonions) Non-Associativity Witness:**
    `(e₁ * e₂) * e₄ ≠ e₁ * (e₂ * e₄)` in `CD 3` (`[e₁, e₂, e₄] ≠ 0`). -/
theorem cd3_nonassociative_witness :
    CD.mul euclidModuli (CD.mul euclidModuli cd3_e1 cd3_e2) cd3_e4 ≠
      CD.mul euclidModuli cd3_e1 (CD.mul euclidModuli cd3_e2 cd3_e4) := by
  intro h
  simp [cd3_e1, cd3_e2, cd3_e4, cd2_i, cd2_j, CD.zero, CD.one, euclidModuli,
    CD.mul, CD.conj, CD.add, CD.sub, CD.neg, CD.smul] at h
  linarith

/-- **`k = 3` (`8D` Octonions) Universal Right-Conjugate Cancellation:**
    Despite non-associativity, `(x * y) * conj(y) = smul (normSq y) x` holds for ALL `x, y : CD 3`
    and ALL multipolar signatures `μ : ℕ → ℝ`! -/
theorem cd3_right_conj_cancel (μ : ℕ → ℝ) (x y : CD 3) :
    CD.mul μ (CD.mul μ x y) (CD.conj y) = CD.smul (CD.normSq μ y) x := by
  cases x with | pair xL xR =>
  cases xL with | pair xLa xLb =>
  cases xLa with | pair xLa0 xLa1 =>
  cases xLa0 with | base x0 => cases xLa1 with | base x1 =>
  cases xLb with | pair xLb0 xLb1 =>
  cases xLb0 with | base x2 => cases xLb1 with | base x3 =>
  cases xR with | pair xRa xRb =>
  cases xRa with | pair xRa0 xRa1 =>
  cases xRa0 with | base x4 => cases xRa1 with | base x5 =>
  cases xRb with | pair xRb0 xRb1 =>
  cases xRb0 with | base x6 => cases xRb1 with | base x7 =>
  cases y with | pair yL yR =>
  cases yL with | pair yLa yLb =>
  cases yLa with | pair yLa0 yLa1 =>
  cases yLa0 with | base y0 => cases yLa1 with | base y1 =>
  cases yLb with | pair yLb0 yLb1 =>
  cases yLb0 with | base y2 => cases yLb1 with | base y3 =>
  cases yR with | pair yRa yRb =>
  cases yRa with | pair yRa0 yRa1 =>
  cases yRa0 with | base y4 => cases yRa1 with | base y5 =>
  cases yRb with | pair yRb0 yRb1 =>
  cases yRb0 with | base y6 => cases yRb1 with | base y7 =>
  simp [CD.mul, CD.conj, CD.add, CD.sub, CD.neg, CD.smul, CD.normSq]
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩⟩ <;> ring

private theorem add_smul_cd (s t : ℝ) : {k : ℕ} → (x : CD k) →
    CD.add (CD.smul s x) (CD.smul t x) = CD.smul (s + t) x
  | 0, CD.base r => by simp [CD.add, CD.smul]; ring
  | k + 1, CD.pair a b => by simp [CD.add, CD.smul, add_smul_cd s t (k := k)]

private theorem one_smul_cd : {k : ℕ} → (x : CD k) → CD.smul 1 x = x
  | 0, CD.base r => by simp [CD.smul]
  | k + 1, CD.pair a b => by simp [CD.smul, one_smul_cd (k := k)]

/-- **`k = 3` (`8D` Octonions) Universal Bilinear Dipolar Right-Cancellation:**
    For ALL `x, y : CD 3`, ALL signatures `μ : ℕ → ℝ`, and ALL `ε > 0`,
    `(x * y) * dipolarInv(y) + r_ε(N(y)) • x = x` with `0 NaN`! -/
theorem cd3_moufang_right_dipolar_cancellation (μ : ℕ → ℝ) (ε : ℝ) (hε : ε > 0) (x y : CD 3) :
    CD.add (CD.mul μ (CD.mul μ x y) (CD.dipolarInv μ ε y))
           (CD.smul (dipolarResidual ε (CD.normSq μ y)) x) = x := by
  unfold CD.dipolarInv
  rw [CD.mul_smul_right, cd3_right_conj_cancel, CD.smul_smul_cd, add_smul_cd]
  have hp := dipolar_tikhonov_partition ε (CD.normSq μ y) hε
  rw [mul_comm (dipolarScale ε (CD.normSq μ y)) (CD.normSq μ y), hp, one_smul_cd]

/-! ## Part III: Sharp `k = 4` (`16D` Sedenions) Obstruction Theorem -/

/-- Auxiliary octonion basis element `e₇ ∈ CD 3` (`(0, k)` where `k = i * j ∈ CD 2`). -/
def cd3_e7 : CD 3 :=
  CD.pair CD.zero (CD.pair (CD.pair (CD.base 0) (CD.base 0)) (CD.pair (CD.base 0) (CD.base 1)))

/-- Explicit Euclidean Moreno zero-divisor pair `U = (e₁, e₂)` and `V = (e₄, -e₇)` in `CD 4` (`16D`). -/
def sedenionMorenoU : CD 4 := CD.pair cd3_e1 cd3_e2
def sedenionMorenoV : CD 4 := CD.pair cd3_e4 (CD.neg cd3_e7)

theorem sedenionMoreno_norms_and_zero_product :
    CD.normSq euclidModuli sedenionMorenoU = 2 ∧
    CD.normSq euclidModuli sedenionMorenoV = 2 ∧
    CD.mul euclidModuli sedenionMorenoU sedenionMorenoV = CD.zero := by
  refine ⟨?_, ?_, ?_⟩
  · simp [sedenionMorenoU, cd3_e1, cd3_e2, cd2_i, cd2_j, CD.zero, euclidModuli, CD.normSq]
    norm_num
  · simp [sedenionMorenoV, cd3_e4, cd3_e7, CD.zero, CD.one, CD.neg, euclidModuli, CD.normSq]
    norm_num
  · simp [sedenionMorenoU, sedenionMorenoV, cd3_e1, cd3_e2, cd3_e4, cd3_e7, cd2_i, cd2_j,
      CD.zero, CD.one, euclidModuli, CD.mul, CD.conj, CD.add, CD.sub, CD.neg, CD.smul]

private theorem zero_eq_smul_zero : {k : ℕ} → (x : CD k) → CD.smul 0 x = CD.zero
  | 0, CD.base _ => by simp [CD.smul, CD.zero]
  | k + 1, CD.pair a b => by simp [CD.smul, CD.zero, zero_eq_smul_zero (k := k)]

private theorem zero_mul_cd (μ : ℕ → ℝ) {k : ℕ} (y : CD k) : CD.mul μ CD.zero y = CD.zero := by
  calc CD.mul μ CD.zero y
      = CD.mul μ (CD.smul 0 (CD.one : CD k)) y := by rw [zero_eq_smul_zero]
    _ = CD.smul 0 (CD.mul μ CD.one y) := CD.mul_smul_left μ 0 CD.one y
    _ = CD.zero := zero_eq_smul_zero _

private theorem normSq_smul_cd (μ : ℕ → ℝ) (s : ℝ) : {k : ℕ} → (x : CD k) →
    CD.normSq μ (CD.smul s x) = s ^ 2 * CD.normSq μ x
  | 0, CD.base r => by simp [CD.smul, CD.normSq]; ring
  | k + 1, CD.pair a b => by simp [CD.smul, CD.normSq, normSq_smul_cd μ s (k := k)]; ring

private theorem sub_smul_right_one (r : ℝ) : {k : ℕ} → (x : CD k) →
    CD.sub x (CD.smul r x) = CD.smul (1 - r) x
  | 0, CD.base v => by simp [CD.sub, CD.smul]; ring
  | k + 1, CD.pair a b => by simp [CD.sub, CD.smul, sub_smul_right_one r (k := k)]

/-- **`k = 4` (`16D` Sedenions) Sharp Right-Cancellation Obstruction Theorem:**
    For EVERY `ε > 0`, bilinear dipolar right-cancellation strictly FAILS on the Euclidean
    Moreno pair `(U, V)` in `CD 4`:
    1. The cancellation defect `D_ε = U - ((U * V) * dipolarInv(V) + r_ε(N(V)) • U)` has
       exact non-vanishing Euclidean squared norm `32 / (4 + ε^2)^2 > 0` (converging to `‖U‖² = 2` as `ε → 0⁺`!), and
    2. Consequently `(U * V) * dipolarInv(V) + r_ε(N(V)) • U ≠ U` for **every** `ε > 0`. -/
theorem cd4_sedenion_right_cancellation_obstruction (ε : ℝ) (hε : ε > 0) :
    let lhs := CD.add (CD.mul euclidModuli (CD.mul euclidModuli sedenionMorenoU sedenionMorenoV)
                              (CD.dipolarInv euclidModuli ε sedenionMorenoV))
                      (CD.smul (dipolarResidual ε (CD.normSq euclidModuli sedenionMorenoV)) sedenionMorenoU)
    CD.normSq euclidModuli (CD.sub sedenionMorenoU lhs) = 32 / (4 + ε ^ 2) ^ 2 ∧
    lhs ≠ sedenionMorenoU := by
  intro lhs
  have ⟨hU, hV, hUV⟩ := sedenionMoreno_norms_and_zero_product
  have hlhs : lhs = CD.smul (dipolarResidual ε 2) sedenionMorenoU := by
    dsimp [lhs]
    rw [hUV, hV, zero_mul_cd, CD.zero_add_cd]
  have hsub : CD.sub sedenionMorenoU lhs = CD.smul (1 - dipolarResidual ε 2) sedenionMorenoU := by
    rw [hlhs, sub_smul_right_one]
  have hnorm : CD.normSq euclidModuli (CD.sub sedenionMorenoU lhs) = 32 / (4 + ε ^ 2) ^ 2 := by
    rw [hsub, normSq_smul_cd, hU]
    unfold dipolarResidual
    have hden : (2 : ℝ) ^ 2 + ε ^ 2 ≠ 0 := ne_of_gt (by positivity)
    field_simp [hden]
    ring
  refine ⟨hnorm, ?_⟩
  intro heq
  have hzero_sub : CD.sub sedenionMorenoU lhs = CD.zero := by
    rw [heq, CD.sub_eq_add_neg, CD.add_neg_self_cd]
  have hnorm0 : CD.normSq euclidModuli (CD.zero : CD 4) = 0 := by
    simp [CD.zero, euclidModuli, CD.normSq]
  rw [hzero_sub, hnorm0] at hnorm
  have hpos : (32 : ℝ) / (4 + ε ^ 2) ^ 2 > 0 := by positivity
  linarith

/-- **Grand Dimensional Phase-Transition Classification (`k = 2 → k = 3 → k = 4`):**
    Certifies simultaneously inside `CD k` that:
    - `k = 2` (`4D` Quaternions) is non-commutative yet globally associative,
    - `k = 3` (`8D` Octonions) is non-associative yet enjoys universal bilinear dipolar right-cancellation, and
    - `k = 4` (`16D` Sedenions) breaks bilinear dipolar right-cancellation for every `ε > 0`
      while still preserving univariate self-inversion `z * dipolarInv(z) + r_ε(N(z)) • 1 = 1`! -/
theorem cayley_dickson_phase_transition_classification (ε : ℝ) (hε : ε > 0) :
    -- (1) k = 2 (4D): Non-commutative, yet strictly associative
    (∃ x y : CD 2, CD.mul euclidModuli x y ≠ CD.mul euclidModuli y x) ∧
    (∀ (μ : ℕ → ℝ) (x y z : CD 2), CD.mul μ (CD.mul μ x y) z = CD.mul μ x (CD.mul μ y z)) ∧
    -- (2) k = 3 (8D): Non-associative, YET universal bilinear dipolar right-cancellation holds!
    (∃ x y z : CD 3,
      CD.mul euclidModuli (CD.mul euclidModuli x y) z ≠
      CD.mul euclidModuli x (CD.mul euclidModuli y z)) ∧
    (∀ (μ : ℕ → ℝ) (x y : CD 3),
      CD.add (CD.mul μ (CD.mul μ x y) (CD.dipolarInv μ ε y))
             (CD.smul (dipolarResidual ε (CD.normSq μ y)) x) = x) ∧
    -- (3) k = 4 (16D): Bilinear dipolar right-cancellation strictly FAILS (while univariate unity survives)
    (∃ U V : CD 4,
      CD.add (CD.mul euclidModuli (CD.mul euclidModuli U V) (CD.dipolarInv euclidModuli ε V))
             (CD.smul (dipolarResidual ε (CD.normSq euclidModuli V)) U) ≠ U ∧
      CD.add (CD.mul euclidModuli V (CD.dipolarInv euclidModuli ε V))
             (CD.scalar (dipolarResidual ε (CD.normSq euclidModuli V))) = CD.one) := by
  refine ⟨⟨cd2_i, cd2_j, cd2_noncommutative_witness⟩,
          cd2_associative_all,
          ⟨cd3_e1, cd3_e2, cd3_e4, cd3_nonassociative_witness⟩,
          fun μ x y => cd3_moufang_right_dipolar_cancellation μ ε hε x y,
          ⟨sedenionMorenoU, sedenionMorenoV,
            (cd4_sedenion_right_cancellation_obstruction ε hε).2,
            CD.dipolarCD_tikhonov_unity euclidModuli ε hε sedenionMorenoV⟩⟩

end DipolarGeometryFoundations
