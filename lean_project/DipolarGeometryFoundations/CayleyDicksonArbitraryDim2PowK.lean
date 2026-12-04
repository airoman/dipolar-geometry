import DipolarGeometryFoundations.UniversalDipolarOperator

/-!
# Module 4: Arbitrary-Scale `2^k`-Dimensional Multipolar Cayley–Dickson Tower `CD μ k`

Constructs the inductive Cayley–Dickson algebra `CD k` of dimension `2^k` for **ALL `k : ℕ`**
(`k=0`: `ℝ`, `k=1`: `ℂ(μ₀)`, `k=2`: `ℍ(μ₀,μ₁)`, `k=3`: `𝕆(μ₀,μ₁,μ₂)`, `k=4`: `𝕊(μ₀,μ₁,μ₂,μ₃)`,
..., arbitrary `2^k`-ions!) governed by an arbitrary multipolar phase schedule `μ : ℕ → ℝ`.

Proves by structural induction on `k : ℕ`:
1. `conj_conj`: `(x.conj).conj = x`
2. `conj_mul`: `(x * y).conj = y.conj * x.conj`
3. `mul_conj_self`: `x * x.conj = scalar (normSq x)` for **ALL `k : ℕ`** (`N = 2^k`) and **ALL `μ`**!
4. `dipolarCD_tikhonov_unity`: `x * dipolarInv(x) + dipolarResidual(x) • 1 = 1` for **ALL `k : ℕ`**,
   proving that the Dipolar Regularizer scales to arbitrarily high `2^k` dimensions with `0 NaN`!
-/

namespace DipolarGeometryFoundations

/-- Inductive `2^k`-dimensional Cayley–Dickson algebra: `CD 0 = ℝ`, `CD (k+1) = CD k × CD k`. -/
inductive CD : ℕ → Type
  | base : ℝ → CD 0
  | pair {k : ℕ} : CD k → CD k → CD (k + 1)

namespace CD

def zero : {k : ℕ} → CD k
  | 0 => base 0
  | _ + 1 => pair zero zero

def one : {k : ℕ} → CD k
  | 0 => base 1
  | _ + 1 => pair one zero

def scalar (s : ℝ) : {k : ℕ} → CD k
  | 0 => base s
  | _ + 1 => pair (scalar s) zero

def neg : {k : ℕ} → CD k → CD k
  | 0, base x => base (-x)
  | _ + 1, pair a b => pair (neg a) (neg b)

def add : {k : ℕ} → CD k → CD k → CD k
  | 0, base x, base y => base (x + y)
  | _ + 1, pair a b, pair c d => pair (add a c) (add b d)

def sub : {k : ℕ} → CD k → CD k → CD k
  | 0, base x, base y => base (x - y)
  | _ + 1, pair a b, pair c d => pair (sub a c) (sub b d)

def smul (s : ℝ) : {k : ℕ} → CD k → CD k
  | 0, base x => base (s * x)
  | _ + 1, pair a b => pair (smul s a) (smul s b)

def conj : {k : ℕ} → CD k → CD k
  | 0, base x => base x
  | _ + 1, pair a b => pair (conj a) (neg b)

def normSq (μ : ℕ → ℝ) : {k : ℕ} → CD k → ℝ
  | 0, base x => x * x
  | k + 1, pair a b => normSq μ a + μ k * normSq μ b

def mul (μ : ℕ → ℝ) : {k : ℕ} → CD k → CD k → CD k
  | 0, base x, base y => base (x * y)
  | k + 1, pair a b, pair c d =>
      pair (sub (mul μ a c) (smul (μ k) (mul μ (conj d) b)))
           (add (mul μ d a) (mul μ b (conj c)))

theorem scalar_one_eq_one : {k : ℕ} → (scalar 1 : CD k) = one
  | 0 => rfl
  | k + 1 => by simp [scalar, one, scalar_one_eq_one (k := k)]

theorem add_comm_cd : {k : ℕ} → (x y : CD k) → add x y = add y x
  | 0, base x, base y => by simp [add, _root_.add_comm]
  | k + 1, pair a b, pair c d => by
      simp [add, add_comm_cd (k := k) a c, add_comm_cd (k := k) b d]

theorem zero_add_cd : {k : ℕ} → (x : CD k) → add zero x = x
  | 0, base x => by simp [zero, add]
  | k + 1, pair a b => by simp [zero, add, zero_add_cd (k := k)]

theorem add_zero_cd : {k : ℕ} → (x : CD k) → add x zero = x
  | 0, base x => by simp [zero, add]
  | k + 1, pair a b => by simp [zero, add, add_zero_cd (k := k)]

theorem add_neg_self_cd : {k : ℕ} → (x : CD k) → add x (neg x) = zero
  | 0, base x => by simp [zero, add, neg]
  | k + 1, pair a b => by simp [zero, add, neg, add_neg_self_cd (k := k)]

theorem sub_eq_add_neg : {k : ℕ} → (x y : CD k) → sub x y = add x (neg y)
  | 0, base x, base y => by simp [sub, add, neg, _root_.sub_eq_add_neg]
  | k + 1, pair a b, pair c d => by
      simp [sub, add, neg, sub_eq_add_neg (k := k)]

theorem neg_add_cd : {k : ℕ} → (x y : CD k) → neg (add x y) = add (neg x) (neg y)
  | 0, base x, base y => by simp [neg, add]; ring
  | k + 1, pair a b, pair c d => by simp [neg, add, neg_add_cd (k := k)]

theorem neg_sub_cd : {k : ℕ} → (x y : CD k) → neg (sub x y) = sub y x
  | 0, base x, base y => by simp [neg, sub]
  | k + 1, pair a b, pair c d => by simp [neg, sub, neg_sub_cd (k := k)]

theorem neg_neg_cd : {k : ℕ} → (x : CD k) → neg (neg x) = x
  | 0, base x => by simp [neg]
  | k + 1, pair a b => by simp [neg, neg_neg_cd (k := k)]

theorem neg_smul_cd (s : ℝ) : {k : ℕ} → (x : CD k) → neg (smul s x) = smul s (neg x)
  | 0, base x => by simp [neg, smul]
  | k + 1, pair a b => by simp [neg, smul, neg_smul_cd (k := k)]

theorem neg_eq_smul_neg_one : {k : ℕ} → (x : CD k) → neg x = smul (-1) x
  | 0, base x => by simp [neg, smul]
  | k + 1, pair a b => by simp [neg, smul, neg_eq_smul_neg_one (k := k)]

theorem smul_add_cd (s : ℝ) : {k : ℕ} → (x y : CD k) → smul s (add x y) = add (smul s x) (smul s y)
  | 0, base x, base y => by simp [smul, add]; ring
  | k + 1, pair a b, pair c d => by simp [smul, add, smul_add_cd (k := k)]

theorem smul_smul_cd (s t : ℝ) : {k : ℕ} → (x : CD k) → smul s (smul t x) = smul (s * t) x
  | 0, base x => by simp [smul]; ring
  | k + 1, pair a b => by simp [smul, smul_smul_cd (k := k)]

theorem smul_scalar_cd (s t : ℝ) : {k : ℕ} → smul s (scalar t : CD k) = scalar (s * t)
  | 0 => by simp [smul, scalar]
  | k + 1 => by
      have hz : smul s (zero : CD k) = zero := by
        induction k with
        | zero => simp [smul, zero]
        | succ m ih => simp [smul, zero, ih]
      simp [smul, scalar, smul_scalar_cd (k := k), hz]

theorem scalar_add_cd (s t : ℝ) : {k : ℕ} → add (scalar s : CD k) (scalar t) = scalar (s + t)
  | 0 => by simp [add, scalar]
  | k + 1 => by simp [add, scalar, scalar_add_cd (k := k), zero_add_cd (k := k)]

theorem conj_add_cd : {k : ℕ} → (x y : CD k) → conj (add x y) = add (conj x) (conj y)
  | 0, base x, base y => by simp [conj, add]
  | k + 1, pair a b, pair c d => by simp [conj, add, conj_add_cd (k := k), neg_add_cd (k := k)]

theorem conj_smul_cd (s : ℝ) : {k : ℕ} → (x : CD k) → conj (smul s x) = smul s (conj x)
  | 0, base x => by simp [conj, smul]
  | k + 1, pair a b => by simp [conj, smul, conj_smul_cd (k := k), neg_smul_cd]

theorem conj_neg_cd : {k : ℕ} → (x : CD k) → conj (neg x) = neg (conj x)
  | 0, base x => by simp [conj, neg]
  | k + 1, pair a b => by simp [conj, neg, conj_neg_cd (k := k)]

theorem normSq_neg_cd (μ : ℕ → ℝ) : {k : ℕ} → (x : CD k) → normSq μ (neg x) = normSq μ x
  | 0, base x => by simp [neg, normSq]
  | k + 1, pair a b => by simp [neg, normSq, normSq_neg_cd (k := k)]

theorem normSq_conj_cd (μ : ℕ → ℝ) : {k : ℕ} → (x : CD k) → normSq μ (conj x) = normSq μ x
  | 0, base x => by simp [conj, normSq]
  | k + 1, pair a b => by simp [conj, normSq, normSq_conj_cd (k := k), normSq_neg_cd]

theorem mul_smul_both (μ : ℕ → ℝ) (s : ℝ) :
    {k : ℕ} → (x y : CD k) →
      mul μ (smul s x) y = smul s (mul μ x y) ∧
      mul μ x (smul s y) = smul s (mul μ x y)
  | 0, base x, base y => by constructor <;> (simp [mul, smul]; ring)
  | k + 1, pair a b, pair c d => by
      have ih_ac := mul_smul_both μ s (k := k) a c
      have ih_db := mul_smul_both μ s (k := k) (conj d) b
      have ih_da := mul_smul_both μ s (k := k) d a
      have ih_bc := mul_smul_both μ s (k := k) b (conj c)
      constructor
      · simp [mul, smul, ih_ac.1, ih_db.2, ih_da.2, ih_bc.1, smul_add_cd,
          sub_eq_add_neg, neg_smul_cd, smul_smul_cd]
        rw [mul_comm (μ k) s]
      · simp [mul, smul, conj_smul_cd, ih_ac.2, ih_db.1, ih_da.1, ih_bc.2, smul_add_cd,
          sub_eq_add_neg, neg_smul_cd, smul_smul_cd]
        rw [mul_comm (μ k) s]

theorem mul_smul_left (μ : ℕ → ℝ) (s : ℝ) {k : ℕ} (x y : CD k) :
    mul μ (smul s x) y = smul s (mul μ x y) :=
  (mul_smul_both μ s x y).1

theorem mul_smul_right (μ : ℕ → ℝ) (s : ℝ) {k : ℕ} (x y : CD k) :
    mul μ x (smul s y) = smul s (mul μ x y) :=
  (mul_smul_both μ s x y).2

theorem mul_neg_left (μ : ℕ → ℝ) {k : ℕ} (x y : CD k) :
    mul μ (neg x) y = neg (mul μ x y) := by
  rw [neg_eq_smul_neg_one, mul_smul_left, ← neg_eq_smul_neg_one]

theorem mul_neg_right (μ : ℕ → ℝ) {k : ℕ} (x y : CD k) :
    mul μ x (neg y) = neg (mul μ x y) := by
  rw [neg_eq_smul_neg_one, mul_smul_right, ← neg_eq_smul_neg_one]

theorem conj_conj : {k : ℕ} → (x : CD k) → conj (conj x) = x
  | 0, base x => by simp [conj]
  | k + 1, pair a b => by simp [conj, conj_conj (k := k), neg_neg_cd]

theorem conj_mul (μ : ℕ → ℝ) :
    {k : ℕ} → (x y : CD k) → conj (mul μ x y) = mul μ (conj y) (conj x)
  | 0, base x, base y => by simp [conj, mul]; ring
  | k + 1, pair a b, pair c d => by
      simp [conj, mul, conj_add_cd, conj_smul_cd, conj_neg_cd, conj_mul (k := k), conj_conj,
        neg_add_cd, mul_neg_left, mul_neg_right, sub_eq_add_neg, neg_smul_cd, neg_neg_cd, add_comm_cd]

/-- **Universal `2^k`-Dimensional Quadratic Norm Identity:**
    For ALL `k : ℕ` (`1D, 2D, 4D, 8D, 16D, 32D, 64D, ...`) and ALL multipolar moduli `μ : ℕ → ℝ`,
    `x * conj(x) = normSq(x) • 1` holds identically! -/
theorem mul_conj_self (μ : ℕ → ℝ) :
    {k : ℕ} → (x : CD k) → mul μ x (conj x) = scalar (normSq μ x)
  | 0, base x => by simp [mul, conj, scalar, normSq]
  | k + 1, pair a b => by
      have hconj_mul_self : ∀ (u : CD k), mul μ (conj u) u = scalar (normSq μ u) := by
        intro u
        have h := mul_conj_self μ (k := k) (conj u)
        rw [conj_conj, normSq_conj_cd] at h
        exact h
      simp [mul, conj, scalar, normSq, mul_conj_self (k := k), conj_neg_cd, mul_neg_left,
        hconj_mul_self, sub_eq_add_neg, neg_smul_cd, neg_neg_cd,
        smul_scalar_cd, scalar_add_cd, conj_conj]
      rw [add_comm_cd]
      exact add_neg_self_cd (mul μ b a)

/-- Arbitrary-dimensional (`2^k`) Dipolar Regularized Inverse. -/
noncomputable def dipolarInv (μ : ℕ → ℝ) (ε : ℝ) {k : ℕ} (x : CD k) : CD k :=
  smul (dipolarScale ε (normSq μ x)) (conj x)

/-- **Arbitrary-Scale `2^k`-D Tikhonov Partition of Unity:**
    Holds for ALL `k : ℕ` (`1D, 2D, 4D, 8D, 16D, 32D, 64D, ...`) with `0 NaN`! -/
theorem dipolarCD_tikhonov_unity (μ : ℕ → ℝ) (ε : ℝ) (hε : ε > 0) {k : ℕ} (x : CD k) :
    add (mul μ x (dipolarInv μ ε x))
        (scalar (dipolarResidual ε (normSq μ x))) = one := by
  unfold dipolarInv
  rw [mul_smul_right, mul_conj_self, smul_scalar_cd, scalar_add_cd]
  have hp := dipolar_tikhonov_partition ε (normSq μ x) hε
  rw [mul_comm, hp, scalar_one_eq_one]

end CD
end DipolarGeometryFoundations
