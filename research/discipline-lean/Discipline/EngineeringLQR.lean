import Mathlib

/-! # The linear quadratic regulator (50) -/

namespace Discipline.LQR

open Matrix Finset

variable {n m : Type*} [Fintype n] [Fintype m] [DecidableEq m]

/-- The data of the problem: dynamics `x ↦ A x + B u`, running cost `x·Qx + u·Ru` and final cost `x·Qf x`,
with `Q, Qf` positive semidefinite and `R` positive definite. -/
structure Problem (n m : Type*) [Fintype n] [Fintype m] where
  A : Matrix n n ℝ
  B : Matrix n m ℝ
  Q : Matrix n n ℝ
  Qf : Matrix n n ℝ
  R : Matrix m m ℝ
  Q_psd : Q.PosSemidef
  Qf_psd : Qf.PosSemidef
  R_pd : R.PosDef

variable (p : Problem n m)

/-- The states under the controls `u`, starting from `x₀`. -/
def Problem.state (x₀ : n → ℝ) (u : ℕ → m → ℝ) : ℕ → n → ℝ
  | 0 => x₀
  | k + 1 => p.A *ᵥ Problem.state x₀ u k + p.B *ᵥ u k

/-- The cost of the controls `u 0, …, u (N-1)` over the horizon `N`. -/
def Problem.cost (N : ℕ) (x₀ : n → ℝ) (u : ℕ → m → ℝ) : ℝ :=
  ∑ k ∈ range N, (p.state x₀ u k ⬝ᵥ p.Q *ᵥ p.state x₀ u k + u k ⬝ᵥ p.R *ᵥ u k) +
    p.state x₀ u N ⬝ᵥ p.Qf *ᵥ p.state x₀ u N

/-- `S = R + Bᵀ P B`. -/
def Problem.S (P : Matrix n n ℝ) : Matrix m m ℝ := p.R + p.Bᵀ * P * p.B

/-- The feedback gain `K = (R + Bᵀ P B)⁻¹ Bᵀ P A`. -/
noncomputable def Problem.K (P : Matrix n n ℝ) : Matrix m n ℝ := (p.S P)⁻¹ * (p.Bᵀ * P * p.A)

/-- The Riccati recursion, `riccati j` being the matrix with `j` steps to go: `P₀ = Qf` and
`P_{j+1} = Q + Aᵀ P A - Aᵀ P B (R + Bᵀ P B)⁻¹ Bᵀ P A` with `P = P_j`. -/
noncomputable def Problem.riccati : ℕ → Matrix n n ℝ
  | 0 => p.Qf
  | j + 1 => p.Q + p.Aᵀ * Problem.riccati j * p.A -
      p.Aᵀ * Problem.riccati j * p.B * (p.S (Problem.riccati j))⁻¹ *
        (p.Bᵀ * Problem.riccati j * p.A)

variable {p}

omit [DecidableEq m] in
theorem S_posDef {P : Matrix n n ℝ} (hP : P.PosSemidef) : (p.S P).PosDef :=
  p.R_pd.add_posSemidef (by simpa using hP.conjTranspose_mul_mul_same p.B)

theorem quad_symm {k : Type*} [Fintype k] {M : Matrix k k ℝ} (hM : M.IsHermitian) (x y : k → ℝ) :
    x ⬝ᵥ M *ᵥ y = y ⬝ᵥ M *ᵥ x := by
  have h : Mᵀ = M := by simpa using hM.eq
  rw [dotProduct_mulVec, ← mulVec_transpose, h, dotProduct_comm]

/-- Completing the square in one step. -/
theorem one_step {P : Matrix n n ℝ} (hP : P.PosSemidef) (x : n → ℝ) (u : m → ℝ) :
    x ⬝ᵥ p.Q *ᵥ x + u ⬝ᵥ p.R *ᵥ u + (p.A *ᵥ x + p.B *ᵥ u) ⬝ᵥ P *ᵥ (p.A *ᵥ x + p.B *ᵥ u) =
      x ⬝ᵥ (p.Q + p.Aᵀ * P * p.A - p.Aᵀ * P * p.B * (p.S P)⁻¹ * (p.Bᵀ * P * p.A)) *ᵥ x +
      (u + p.K P *ᵥ x) ⬝ᵥ p.S P *ᵥ (u + p.K P *ᵥ x) := by
  have hS := S_posDef (p := p) hP
  have hSK : p.S P * p.K P = p.Bᵀ * P * p.A := by
    unfold Problem.K
    rw [← Matrix.mul_assoc, Matrix.mul_nonsing_inv _ ((isUnit_iff_isUnit_det _).1 hS.isUnit),
      Matrix.one_mul]
  have tr : ∀ {k : Type _} [Fintype k] (M : Matrix n k ℝ) (y : k → ℝ) (z : n → ℝ),
      (M *ᵥ y) ⬝ᵥ z = y ⬝ᵥ Mᵀ *ᵥ z := fun M y z => by
    rw [dotProduct_mulVec, vecMul_transpose]
  have trm : ∀ (M : Matrix n m ℝ) (y : m → ℝ) (z : n → ℝ),
      (M *ᵥ y) ⬝ᵥ z = y ⬝ᵥ Mᵀ *ᵥ z := fun M y z => by
    rw [dotProduct_mulVec, vecMul_transpose]
  set g : m → ℝ := (p.Bᵀ * P * p.A) *ᵥ x with hg
  have h1 : p.S P *ᵥ (p.K P *ᵥ x) = g := by rw [mulVec_mulVec, hSK]
  have h2 : (p.K P *ᵥ x) ⬝ᵥ p.S P *ᵥ u = u ⬝ᵥ g := by rw [quad_symm hS.isHermitian, h1]
  have h3 : (p.B *ᵥ u) ⬝ᵥ P *ᵥ (p.A *ᵥ x) = u ⬝ᵥ g := by
    rw [trm, mulVec_mulVec, mulVec_mulVec]
  have h4 : (p.A *ᵥ x) ⬝ᵥ P *ᵥ (p.B *ᵥ u) = u ⬝ᵥ g := by rw [quad_symm hP.isHermitian, h3]
  have h5 : (p.B *ᵥ u) ⬝ᵥ P *ᵥ (p.B *ᵥ u) = u ⬝ᵥ (p.Bᵀ * P * p.B) *ᵥ u := by
    rw [trm, mulVec_mulVec, mulVec_mulVec]
  have h6 : (p.A *ᵥ x) ⬝ᵥ P *ᵥ (p.A *ᵥ x) = x ⬝ᵥ (p.Aᵀ * P * p.A) *ᵥ x := by
    rw [tr, mulVec_mulVec, mulVec_mulVec]
  have hPt : Pᵀ = P := by simpa using hP.isHermitian.eq
  have h7 : x ⬝ᵥ (p.Aᵀ * P * p.B * (p.S P)⁻¹ * (p.Bᵀ * P * p.A)) *ᵥ x = (p.K P *ᵥ x) ⬝ᵥ g := by
    have e : p.Aᵀ * P * p.B = (p.Bᵀ * P * p.A)ᵀ := by
      simp [transpose_mul, hPt, Matrix.mul_assoc]
    rw [Matrix.mul_assoc, ← mulVec_mulVec, dotProduct_mulVec, e, vecMul_transpose, dotProduct_comm]
    rfl
  have h8 : u ⬝ᵥ p.S P *ᵥ u = u ⬝ᵥ p.R *ᵥ u + u ⬝ᵥ (p.Bᵀ * P * p.B) *ᵥ u := by
    rw [Problem.S, add_mulVec, dotProduct_add]
  simp only [mulVec_add, add_dotProduct, dotProduct_add, sub_mulVec, add_mulVec, dotProduct_sub, h1,
    h2, h3, h4, h5, h6, h7, h8]
  ring

theorem riccati_symm_step {P : Matrix n n ℝ} (hP : P.PosSemidef) :
    (p.Q + p.Aᵀ * P * p.A - p.Aᵀ * P * p.B * (p.S P)⁻¹ * (p.Bᵀ * P * p.A)).PosSemidef := by
  have hPt : Pᵀ = P := by simpa using hP.isHermitian.eq
  have hQt : p.Qᵀ = p.Q := by simpa using p.Q_psd.isHermitian.eq
  have hSt : (p.S P)ᵀ = p.S P := by simpa using (S_posDef (p := p) hP).isHermitian.eq
  refine PosSemidef.of_dotProduct_mulVec_nonneg ?_ fun x => ?_
  · rw [IsHermitian, conjTranspose_eq_transpose_of_trivial]
    simp only [transpose_sub, transpose_add, transpose_mul, transpose_transpose, hPt, hQt,
      transpose_nonsing_inv, hSt, Matrix.mul_assoc]
  · have h := one_step (p := p) hP x (-(p.K P *ᵥ x))
    rw [neg_add_cancel, zero_dotProduct, add_zero] at h
    rw [star_trivial, ← h]
    have h1 := p.Q_psd.dotProduct_mulVec_nonneg x
    have h2 := p.R_pd.posSemidef.dotProduct_mulVec_nonneg (-(p.K P *ᵥ x))
    have h3 := hP.dotProduct_mulVec_nonneg (p.A *ᵥ x + p.B *ᵥ (-(p.K P *ᵥ x)))
    rw [star_trivial] at h1 h2 h3
    linarith

/-- The Riccati matrices are positive semidefinite, so all the inverses in the recursion exist. -/
theorem riccati_posSemidef (j : ℕ) : (p.riccati j).PosSemidef := by
  induction j with
  | zero => exact p.Qf_psd
  | succ j ih => exact riccati_symm_step ih

/-- The excess of the cost over `x₀ · P_N x₀` is a sum of squares. -/
theorem cost_eq (N : ℕ) : ∀ (x₀ : n → ℝ) (u : ℕ → m → ℝ),
    p.cost N x₀ u = x₀ ⬝ᵥ p.riccati N *ᵥ x₀ + ∑ k ∈ range N,
      (u k + p.K (p.riccati (N - 1 - k)) *ᵥ p.state x₀ u k) ⬝ᵥ p.S (p.riccati (N - 1 - k)) *ᵥ
        (u k + p.K (p.riccati (N - 1 - k)) *ᵥ p.state x₀ u k) := by
  have hshift : ∀ (x₀ : n → ℝ) (u : ℕ → m → ℝ) k, p.state x₀ u (k + 1) =
      p.state (p.A *ᵥ x₀ + p.B *ᵥ u 0) (fun i => u (i + 1)) k := by
    intro x₀ u k
    induction k with
    | zero => rfl
    | succ k ih => rw [Problem.state, ih]; rfl
  induction N with
  | zero => intro x₀ u; simp [Problem.cost, Problem.state, Problem.riccati]
  | succ N ih =>
    intro x₀ u
    have h1 : p.cost (N + 1) x₀ u = x₀ ⬝ᵥ p.Q *ᵥ x₀ + u 0 ⬝ᵥ p.R *ᵥ u 0 +
        p.cost N (p.A *ᵥ x₀ + p.B *ᵥ u 0) (fun i => u (i + 1)) := by
      unfold Problem.cost
      rw [sum_range_succ', hshift]
      simp only [hshift]
      change _ + (x₀ ⬝ᵥ p.Q *ᵥ x₀ + u 0 ⬝ᵥ p.R *ᵥ u 0) + _ = _
      ring
    have h2 := one_step (p := p) (riccati_posSemidef (p := p) N) x₀ (u 0)
    rw [h1, ih, sum_range_succ', ← add_assoc, h2]
    have h3 : ∀ k, N + 1 - 1 - (k + 1) = N - 1 - k := fun k => by omega
    simp only [h3, hshift]
    change _ = x₀ ⬝ᵥ p.riccati (N + 1) *ᵥ x₀ + (_ +
      (u 0 + p.K (p.riccati N) *ᵥ x₀) ⬝ᵥ p.S (p.riccati N) *ᵥ (u 0 + p.K (p.riccati N) *ᵥ x₀))
    rw [show p.riccati (N + 1) = p.Q + p.Aᵀ * p.riccati N * p.A - p.Aᵀ * p.riccati N * p.B *
      (p.S (p.riccati N))⁻¹ * (p.Bᵀ * p.riccati N * p.A) from rfl]
    ring

variable (p) in
/-- The states and controls produced by the feedback `u_k = -K_k x_k`. -/
noncomputable def Problem.feedbackState (N : ℕ) (x₀ : n → ℝ) : ℕ → n → ℝ
  | 0 => x₀
  | k + 1 => p.A *ᵥ Problem.feedbackState N x₀ k +
      p.B *ᵥ (-(p.K (p.riccati (N - 1 - k)) *ᵥ Problem.feedbackState N x₀ k))

/-- Entry 50, **linear quadratic regulator** (finite horizon `N`, discrete time): every control has cost at
least `x₀ · P_N x₀`, where `P_N` comes from the Riccati recursion, with equality exactly for the
feedback `u_k = -(R + Bᵀ P B)⁻¹ Bᵀ P A x_k`, `P = P_{N-1-k}`. Such a control exists. -/
theorem lqr (N : ℕ) (x₀ : n → ℝ) :
    (∀ u, x₀ ⬝ᵥ p.riccati N *ᵥ x₀ ≤ p.cost N x₀ u) ∧
    (∀ u, p.cost N x₀ u = x₀ ⬝ᵥ p.riccati N *ᵥ x₀ ↔
      ∀ k < N, u k = -(p.K (p.riccati (N - 1 - k)) *ᵥ p.state x₀ u k)) ∧
    ∃ u, p.cost N x₀ u = x₀ ⬝ᵥ p.riccati N *ᵥ x₀ := by
  have hnn : ∀ (P : ℕ) (w : m → ℝ), 0 ≤ w ⬝ᵥ p.S (p.riccati P) *ᵥ w := fun P w => by
    have := (S_posDef (p := p) (riccati_posSemidef (p := p) P)).posSemidef.dotProduct_mulVec_nonneg w
    rwa [star_trivial] at this
  have hiff : ∀ u, p.cost N x₀ u = x₀ ⬝ᵥ p.riccati N *ᵥ x₀ ↔
      ∀ k < N, u k = -(p.K (p.riccati (N - 1 - k)) *ᵥ p.state x₀ u k) := by
    intro u
    rw [cost_eq, add_eq_left, sum_eq_zero_iff_of_nonneg fun k _ => hnn _ _]
    refine forall_congr' fun k => ?_
    rw [mem_range]
    refine imp_congr_right fun _ => ?_
    rw [← add_eq_zero_iff_eq_neg]
    constructor
    · intro h
      by_contra hne
      have := (S_posDef (p := p) (riccati_posSemidef (p := p) (N - 1 - k))).dotProduct_mulVec_pos hne
      rw [star_trivial] at this
      exact this.ne' h
    · intro h; rw [h, zero_dotProduct]
  refine ⟨fun u => ?_, hiff, ?_⟩
  · rw [cost_eq]
    exact le_add_of_nonneg_right (sum_nonneg fun k _ => hnn _ _)
  · refine ⟨fun k => -(p.K (p.riccati (N - 1 - k)) *ᵥ p.feedbackState N x₀ k), (hiff _).2 fun k _ => ?_⟩
    have : ∀ k, p.state x₀ (fun k => -(p.K (p.riccati (N - 1 - k)) *ᵥ p.feedbackState N x₀ k)) k =
        p.feedbackState N x₀ k := fun k => by
      induction k with
      | zero => rfl
      | succ k ih => rw [Problem.state, ih]; rfl
    rw [this]

end Discipline.LQR
