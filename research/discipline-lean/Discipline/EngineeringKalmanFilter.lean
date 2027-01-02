import Mathlib

/-! # The Kalman filter (51) -/

namespace Discipline.KalmanFilter

open Matrix MeasureTheory

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
  {n m k l : Type*} [Fintype n] [Fintype m] [Fintype k] [Fintype l]

/-! ## Second moments of random vectors -/

/-- The random vector `X` has square integrable components. -/
def SqInt (μ : Measure Ω) (X : Ω → n → ℝ) : Prop := ∀ i, MemLp (fun ω => X ω i) 2 μ

/-- The matrix of second moments `E[X Yᵀ]`; for vectors of mean zero, the covariance matrix. -/
noncomputable def mom (μ : Measure Ω) (X : Ω → n → ℝ) (Y : Ω → m → ℝ) : Matrix n m ℝ :=
  Matrix.of fun i j => ∫ ω, X ω i * Y ω j ∂μ

theorem SqInt.lin {X : Ω → n → ℝ} {Y : Ω → m → ℝ} (hX : SqInt μ X) (hY : SqInt μ Y)
    (A : Matrix k n ℝ) (B : Matrix k m ℝ) : SqInt μ fun ω => A *ᵥ X ω + B *ᵥ Y ω := fun i => by
  have h1 : MemLp (fun ω => ∑ j, A i j * X ω j) 2 μ :=
    memLp_finsetSum _ fun j _ => (hX j).const_mul _
  have h2 : MemLp (fun ω => ∑ j, B i j * Y ω j) 2 μ :=
    memLp_finsetSum _ fun j _ => (hY j).const_mul _
  exact h1.add h2

theorem mom_transpose (X : Ω → n → ℝ) (Y : Ω → m → ℝ) : (mom μ X Y)ᵀ = mom μ Y X := by
  ext i j; simp [mom, mul_comm]

theorem mom_lin {X : Ω → n → ℝ} {Y : Ω → m → ℝ} {Z : Ω → l → ℝ} (hX : SqInt μ X) (hY : SqInt μ Y)
    (hZ : SqInt μ Z) (A : Matrix k n ℝ) (B : Matrix k m ℝ) :
    mom μ (fun ω => A *ᵥ X ω + B *ᵥ Y ω) Z = A * mom μ X Z + B * mom μ Y Z := by
  ext i j
  have h1 : ∀ a, Integrable (fun ω => A i a * (X ω a * Z ω j)) μ := fun a =>
    ((hX a).integrable_mul (hZ j)).const_mul _
  have h2 : ∀ a, Integrable (fun ω => B i a * (Y ω a * Z ω j)) μ := fun a =>
    ((hY a).integrable_mul (hZ j)).const_mul _
  simp only [mom, Matrix.of_apply, Matrix.add_apply, Matrix.mul_apply]
  simp_rw [← integral_const_mul]
  rw [← integral_finsetSum _ fun a _ => h1 a, ← integral_finsetSum _ fun a _ => h2 a,
    ← integral_add (integrable_finsetSum _ fun a _ => h1 a) (integrable_finsetSum _ fun a _ => h2 a)]
  refine integral_congr_ae (.of_forall fun ω => ?_)
  simp only [Pi.add_apply, mulVec, dotProduct, add_mul, Finset.sum_mul, mul_assoc]

/-- The second moments of `A X + B Y` when `X` and `Y` are uncorrelated. -/
theorem mom_lin_self {X : Ω → n → ℝ} {Y : Ω → m → ℝ} (hX : SqInt μ X) (hY : SqInt μ Y)
    (h : mom μ X Y = 0) (A : Matrix k n ℝ) (B : Matrix k m ℝ) :
    mom μ (fun ω => A *ᵥ X ω + B *ᵥ Y ω) (fun ω => A *ᵥ X ω + B *ᵥ Y ω) =
      A * mom μ X X * Aᵀ + B * mom μ Y Y * Bᵀ := by
  have h' : mom μ Y X = 0 := by rw [← mom_transpose, h, transpose_zero]
  have hL := hX.lin hY A B
  rw [mom_lin hX hY hL, ← mom_transpose _ X, ← mom_transpose _ Y, mom_lin hX hY hX,
    mom_lin hX hY hY, h, h']
  simp [Matrix.transpose_mul, mom_transpose, Matrix.mul_assoc]

theorem mom_posSemidef {X : Ω → n → ℝ} (hX : SqInt μ X) : (mom μ X X).PosSemidef := by
  refine PosSemidef.of_dotProduct_mulVec_nonneg ?_ fun x => ?_
  · rw [IsHermitian, conjTranspose_eq_transpose_of_trivial, mom_transpose]
  · have h1 : mom μ (fun ω => (Matrix.of fun (_ : Unit) => x) *ᵥ X ω +
        (0 : Matrix Unit n ℝ) *ᵥ X ω) X = (Matrix.of fun (_ : Unit) => x) * mom μ X X := by
      rw [mom_lin hX hX hX, Matrix.zero_mul, add_zero]
    have h2 : x ⬝ᵥ mom μ X X *ᵥ x = ∫ ω, (x ⬝ᵥ X ω) ^ 2 ∂μ := by
      have h3 : ∀ a, Integrable (fun ω => (x ⬝ᵥ X ω) * X ω a * x a) μ := fun a => by
        have : MemLp (fun ω => x ⬝ᵥ X ω) 2 μ := memLp_finsetSum _ fun j _ => (hX j).const_mul _
        exact (this.integrable_mul (hX a)).mul_const _
      have h4 : ∀ a, (x ᵥ* mom μ X X) a = ∫ ω, (x ⬝ᵥ X ω) * X ω a ∂μ := fun a => by
        have := congrFun (congrFun h1 ()) a
        simp only [mom, Matrix.of_apply, Matrix.mul_apply, zero_mulVec, add_zero] at this
        exact this.symm
      rw [dotProduct_mulVec, dotProduct]
      simp_rw [h4, ← integral_mul_const]
      rw [← integral_finsetSum _ fun a _ => h3 a]
      refine integral_congr_ae (.of_forall fun ω => ?_)
      simp only [pow_two]
      calc ∑ a, (x ⬝ᵥ X ω) * X ω a * x a = (x ⬝ᵥ X ω) * ∑ a, x a * X ω a := by
            rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun a _ => by ring
        _ = _ := rfl
    rw [star_trivial, h2]
    exact integral_nonneg fun ω => sq_nonneg _

/-- The mean square length of `X` is the trace of its second moment matrix. -/
theorem trace_mom {X : Ω → n → ℝ} (hX : SqInt μ X) : (mom μ X X).trace = ∫ ω, ∑ i, X ω i ^ 2 ∂μ := by
  rw [integral_finsetSum _ fun i _ => (hX i).integrable_sq]
  simp [Matrix.trace, mom, pow_two]

/-! ## One update -/

section Update

variable [DecidableEq n] [DecidableEq m]

/-- The error covariance after an update with the gain `K`, if it was `P` before:
`(1 - K H) P (1 - K H)ᵀ + K R Kᵀ` (Joseph's form). -/
def joseph (H : Matrix m n ℝ) (R : Matrix m m ℝ) (P : Matrix n n ℝ) (K : Matrix n m ℝ) :
    Matrix n n ℝ := (1 - K * H) * P * (1 - K * H)ᵀ + K * R * Kᵀ

/-- The Kalman gain `P Hᵀ (H P Hᵀ + R)⁻¹`. -/
noncomputable def gain (H : Matrix m n ℝ) (R : Matrix m m ℝ) (P : Matrix n n ℝ) : Matrix n m ℝ :=
  P * Hᵀ * (H * P * Hᵀ + R)⁻¹

omit [DecidableEq m] in
theorem joseph_sub (H : Matrix m n ℝ) (R : Matrix m m ℝ) (P P' : Matrix n n ℝ) (K : Matrix n m ℝ) :
    joseph H R P K - joseph H R P' K = (1 - K * H) * (P - P') * (1 - K * H)ᵀ := by
  unfold joseph
  generalize 1 - K * H = M
  rw [Matrix.mul_sub, Matrix.sub_mul]; abel

omit [DecidableEq n] [DecidableEq m] in
theorem psd_conj {P : Matrix n n ℝ} (hP : P.PosSemidef) (M : Matrix m n ℝ) :
    (M * P * Mᵀ).PosSemidef := by
  have := hP.mul_mul_conjTranspose_same M
  rwa [conjTranspose_eq_transpose_of_trivial] at this

omit [DecidableEq n] [DecidableEq m] in
theorem innov_posDef {H : Matrix m n ℝ} {R : Matrix m m ℝ} {P : Matrix n n ℝ} (hP : P.PosSemidef)
    (hR : R.PosDef) : (H * P * Hᵀ + R).PosDef :=
  PosDef.posSemidef_add (by simpa using hP.mul_mul_conjTranspose_same H) hR

/-- Completing the square in the gain. -/
theorem joseph_eq {H : Matrix m n ℝ} {R : Matrix m m ℝ} {P : Matrix n n ℝ} (hP : P.PosSemidef)
    (hR : R.PosDef) (K : Matrix n m ℝ) : joseph H R P K = (1 - gain H R P * H) * P +
      (K - gain H R P) * (H * P * Hᵀ + R) * (K - gain H R P)ᵀ := by
  have hS := innov_posDef (H := H) hP hR
  have hPt : Pᵀ = P := by simpa using hP.isHermitian.eq
  have hSt : (H * P * Hᵀ + R)ᵀ = H * P * Hᵀ + R := by simpa using hS.isHermitian.eq
  have h1 : gain H R P * (H * P * Hᵀ + R) = P * Hᵀ := by
    unfold gain
    rw [Matrix.mul_assoc, Matrix.nonsing_inv_mul _ ((isUnit_iff_isUnit_det _).1 hS.isUnit),
      Matrix.mul_one]
  have h2 : (H * P * Hᵀ + R) * (gain H R P)ᵀ = H * P := by
    have := congrArg transpose h1
    rwa [transpose_mul, hSt, transpose_mul, transpose_transpose, hPt] at this
  have h3 : (K - gain H R P) * (H * P * Hᵀ + R) * (K - gain H R P)ᵀ =
      K * (H * P * Hᵀ + R) * Kᵀ - K * (H * P) - P * Hᵀ * Kᵀ + gain H R P * (H * P) := by
    rw [transpose_sub, Matrix.mul_sub, Matrix.sub_mul, h1, Matrix.sub_mul,
      Matrix.sub_mul, Matrix.mul_assoc K _ (gain H R P)ᵀ, h2]
    have : P * Hᵀ * (gain H R P)ᵀ = gain H R P * (H * P) := by
      rw [← h1, Matrix.mul_assoc, h2]
    rw [this]; abel
  rw [h3]
  unfold joseph
  simp only [transpose_sub, transpose_one, transpose_mul, Matrix.sub_mul, Matrix.mul_sub,
    Matrix.one_mul, Matrix.mul_one, Matrix.mul_add, Matrix.add_mul, Matrix.mul_assoc]
  abel

/-- The gain minimises the error covariance, in the order of symmetric matrices. -/
theorem joseph_min {H : Matrix m n ℝ} {R : Matrix m m ℝ} {P : Matrix n n ℝ} (hP : P.PosSemidef)
    (hR : R.PosDef) (K : Matrix n m ℝ) :
    joseph H R P (gain H R P) = (1 - gain H R P * H) * P ∧
    (joseph H R P K - joseph H R P (gain H R P)).PosSemidef ∧
    ((joseph H R P K).trace = (joseph H R P (gain H R P)).trace → K = gain H R P) := by
  have hS := innov_posDef (H := H) hP hR
  have h0 : joseph H R P (gain H R P) = (1 - gain H R P * H) * P := by
    rw [joseph_eq hP hR]; simp
  have h1 : joseph H R P K - joseph H R P (gain H R P) =
      (K - gain H R P) * (H * P * Hᵀ + R) * (K - gain H R P)ᵀ := by
    rw [h0, joseph_eq hP hR K]; abel
  refine ⟨h0, ?_, fun h => ?_⟩
  · rw [h1]; simpa using hS.posSemidef.mul_mul_conjTranspose_same (K - gain H R P)
  · have h2 : ((K - gain H R P) * (H * P * Hᵀ + R) * (K - gain H R P)ᵀ).trace = 0 := by
      rw [← h1, trace_sub, h, sub_self]
    have h3 : ∀ i, ((K - gain H R P) * (H * P * Hᵀ + R) * (K - gain H R P)ᵀ) i i =
        (K - gain H R P) i ⬝ᵥ (H * P * Hᵀ + R) *ᵥ (K - gain H R P) i := fun i => by
      rw [Matrix.mul_assoc]; rfl
    have h4 : ∀ i, (K - gain H R P) i = 0 := fun i => by
      by_contra hne
      have h5 := hS.dotProduct_mulVec_pos hne
      rw [star_trivial] at h5
      have h6 : 0 < ((K - gain H R P) * (H * P * Hᵀ + R) * (K - gain H R P)ᵀ).trace :=
        Finset.sum_pos' (fun j _ => by
          rw [diag_apply, h3]
          have := hS.posSemidef.dotProduct_mulVec_nonneg ((K - gain H R P) j)
          rwa [star_trivial] at this) ⟨i, Finset.mem_univ _, by rw [diag_apply, h3]; exact h5⟩
      exact h6.ne' h2
    exact sub_eq_zero.1 (Matrix.ext fun i j => congrFun (h4 i) j)

/-- Entry 51, **the optimal gain of a linear update**: let `x` be the state, `z` its prediction, and let
`y = H x + v` be measured with a noise `v` that is uncorrelated with the error `x - z` and has positive
definite covariance `R`. Let `P` be the covariance (second moment matrix) of `x - z`. The mean square
error of the estimate `z + K (y - H z)` is minimal exactly for the Kalman gain `K = P Hᵀ (H P Hᵀ + R)⁻¹`;
the error covariance is then `(1 - K H) P`. -/
theorem optimal_gain {H : Matrix m n ℝ} {x z : Ω → n → ℝ} {v : Ω → m → ℝ}
    (he : SqInt μ fun ω => x ω - z ω) (hv : SqInt μ v) (hev : mom μ (fun ω => x ω - z ω) v = 0)
    (hR : (mom μ v v).PosDef) :
    let P := mom μ (fun ω => x ω - z ω) (fun ω => x ω - z ω)
    let err : Matrix n m ℝ → Ω → n → ℝ := fun K ω =>
      x ω - (z ω + K *ᵥ (H *ᵥ x ω + v ω - H *ᵥ z ω))
    let Ko := gain H (mom μ v v) P
    (∀ K, ∫ ω, ∑ i, err Ko ω i ^ 2 ∂μ ≤ ∫ ω, ∑ i, err K ω i ^ 2 ∂μ) ∧
    (∀ K, ∫ ω, ∑ i, err K ω i ^ 2 ∂μ = ∫ ω, ∑ i, err Ko ω i ^ 2 ∂μ → K = Ko) ∧
    mom μ (err Ko) (err Ko) = (1 - Ko * H) * P := by
  intro P err Ko
  have hP : P.PosSemidef := mom_posSemidef he
  have herr : ∀ K, err K = fun ω => (1 - K * H) *ᵥ (x ω - z ω) + (-K) *ᵥ v ω := fun K => by
    funext ω
    simp only [err, mulVec_sub, mulVec_add, sub_mulVec, one_mulVec, neg_mulVec, ← mulVec_mulVec]
    abel
  have hsq : ∀ K, SqInt μ (err K) := fun K => by rw [herr]; exact he.lin hv _ _
  have hmom : ∀ K, mom μ (err K) (err K) = joseph H (mom μ v v) P K := fun K => by
    rw [herr, mom_lin_self he hv hev]; simp [joseph, P]
  have htr : ∀ K, ∫ ω, ∑ i, err K ω i ^ 2 ∂μ = (joseph H (mom μ v v) P K).trace := fun K => by
    rw [← trace_mom (hsq K), hmom]
  refine ⟨fun K => ?_, fun K hK => ?_, ?_⟩
  · rw [htr, htr]
    have := (joseph_min (H := H) hP hR K).2.1.trace_nonneg
    rw [trace_sub] at this; linarith
  · rw [htr, htr] at hK
    exact (joseph_min hP hR K).2.2 hK
  · rw [hmom]; exact (joseph_min hP hR Ko).1

end Update

/-! ## The filter -/

section Filter

variable [DecidableEq n] [DecidableEq m]

/-- A linear system `x_{t+1} = F_t x_t + w_t` observed through `y_t = H_t x_t + v_t`, with an initial guess
`z₀`. The noises and the initial error are square integrable and pairwise uncorrelated, and the
measurement noises have positive definite covariance. -/
structure System (μ : Measure Ω) (n m : Type*) [Fintype n] [Fintype m] where
  F : ℕ → Matrix n n ℝ
  H : ℕ → Matrix m n ℝ
  x₀ : Ω → n → ℝ
  z₀ : Ω → n → ℝ
  w : ℕ → Ω → n → ℝ
  v : ℕ → Ω → m → ℝ
  sq_e : SqInt μ fun ω => x₀ ω - z₀ ω
  sq_w : ∀ t, SqInt μ (w t)
  sq_v : ∀ t, SqInt μ (v t)
  ew : ∀ t, mom μ (fun ω => x₀ ω - z₀ ω) (w t) = 0
  ev : ∀ t, mom μ (fun ω => x₀ ω - z₀ ω) (v t) = 0
  ww : ∀ s t, s ≠ t → mom μ (w s) (w t) = 0
  vv : ∀ s t, s ≠ t → mom μ (v s) (v t) = 0
  vw : ∀ s t, mom μ (v s) (w t) = 0
  R_pd : ∀ t, (mom μ (v t) (v t)).PosDef

variable (s : System μ n m)

/-- The states. -/
def System.x : ℕ → Ω → n → ℝ
  | 0 => s.x₀
  | t + 1 => fun ω => s.F t *ᵥ System.x t ω + s.w t ω

/-- The measurements. -/
def System.y (t : ℕ) (ω : Ω) : m → ℝ := s.H t *ᵥ s.x t ω + s.v t ω

/-- The update of a prediction `z` by the measurement at time `t` with the gain `K`. -/
def System.update (K : Matrix n m ℝ) (t : ℕ) (z : Ω → n → ℝ) : Ω → n → ℝ := fun ω =>
  z ω + K *ᵥ (s.y t ω - s.H t *ᵥ z ω)

/-- The predictions of the filter with gains `K t`: update by the measurement, then apply `F t`. -/
def System.pred (K : ℕ → Matrix n m ℝ) : ℕ → Ω → n → ℝ
  | 0 => s.z₀
  | t + 1 => fun ω => s.F t *ᵥ s.update (K t) t (System.pred K t) ω

/-- The covariance recursion for gains `K t`: `P ↦ F ((1 - K H) P (1 - K H)ᵀ + K R Kᵀ) Fᵀ + Q`. -/
noncomputable def System.cov (K : ℕ → Matrix n m ℝ) : ℕ → Matrix n n ℝ
  | 0 => mom μ (fun ω => s.x₀ ω - s.z₀ ω) (fun ω => s.x₀ ω - s.z₀ ω)
  | t + 1 => s.F t * joseph (s.H t) (mom μ (s.v t) (s.v t)) (System.cov K t) (K t) * (s.F t)ᵀ +
      mom μ (s.w t) (s.w t)

/-- The Riccati recursion of the Kalman filter: `P ↦ F (1 - K H) P Fᵀ + Q`, `K = P Hᵀ (H P Hᵀ + R)⁻¹`. -/
noncomputable def System.kcov : ℕ → Matrix n n ℝ
  | 0 => mom μ (fun ω => s.x₀ ω - s.z₀ ω) (fun ω => s.x₀ ω - s.z₀ ω)
  | t + 1 => s.F t * ((1 - gain (s.H t) (mom μ (s.v t) (s.v t)) (System.kcov t) * s.H t) *
      System.kcov t) * (s.F t)ᵀ + mom μ (s.w t) (s.w t)

/-- The Kalman gains. -/
noncomputable def System.kgain (t : ℕ) : Matrix n m ℝ :=
  gain (s.H t) (mom μ (s.v t) (s.v t)) (s.kcov t)

variable {s}

theorem update_err (K : Matrix n m ℝ) (t : ℕ) (z : Ω → n → ℝ) :
    (fun ω => s.x t ω - s.update K t z ω) =
      fun ω => (1 - K * s.H t) *ᵥ (s.x t ω - z ω) + (-K) *ᵥ s.v t ω := by
  funext ω
  simp only [System.update, System.y, mulVec_sub, mulVec_add, sub_mulVec, one_mulVec, neg_mulVec,
    ← mulVec_mulVec]
  abel

/-- The prediction errors: square integrable, uncorrelated with present and future noise, with the
covariance of the recursion. -/
theorem pred_err (K : ℕ → Matrix n m ℝ) (t : ℕ) :
    SqInt μ (fun ω => s.x t ω - s.pred K t ω) ∧
    (∀ r, t ≤ r → mom μ (fun ω => s.x t ω - s.pred K t ω) (s.w r) = 0) ∧
    (∀ r, t ≤ r → mom μ (fun ω => s.x t ω - s.pred K t ω) (s.v r) = 0) ∧
    mom μ (fun ω => s.x t ω - s.pred K t ω) (fun ω => s.x t ω - s.pred K t ω) = s.cov K t := by
  induction t with
  | zero => exact ⟨s.sq_e, fun r _ => s.ew r, fun r _ => s.ev r, rfl⟩
  | succ t ih =>
    obtain ⟨h1, h2, h3, h4⟩ := ih
    have hu := update_err (s := s) (K t) t (s.pred K t)
    have hu1 : SqInt μ fun ω => s.x t ω - s.update (K t) t (s.pred K t) ω := by
      rw [hu]; exact h1.lin (s.sq_v t) _ _
    have hu2 : ∀ r, t ≤ r →
        mom μ (fun ω => s.x t ω - s.update (K t) t (s.pred K t) ω) (s.w r) = 0 := fun r hr => by
      rw [hu, mom_lin h1 (s.sq_v t) (s.sq_w r), h2 r hr, s.vw]; simp
    have hu3 : ∀ r, t < r →
        mom μ (fun ω => s.x t ω - s.update (K t) t (s.pred K t) ω) (s.v r) = 0 := fun r hr => by
      rw [hu, mom_lin h1 (s.sq_v t) (s.sq_v r), h3 r hr.le, s.vv t r hr.ne]; simp
    have hu4 : mom μ (fun ω => s.x t ω - s.update (K t) t (s.pred K t) ω)
        (fun ω => s.x t ω - s.update (K t) t (s.pred K t) ω) =
        joseph (s.H t) (mom μ (s.v t) (s.v t)) (s.cov K t) (K t) := by
      rw [hu, mom_lin_self h1 (s.sq_v t) (h3 t le_rfl), h4]; simp [joseph]
    have hp : (fun ω => s.x (t + 1) ω - s.pred K (t + 1) ω) = fun ω =>
        s.F t *ᵥ (s.x t ω - s.update (K t) t (s.pred K t) ω) + (1 : Matrix n n ℝ) *ᵥ s.w t ω := by
      funext ω
      simp only [System.x, System.pred, mulVec_sub, one_mulVec]; abel
    have hwv : ∀ r, mom μ (s.w t) (s.v r) = 0 := fun r => by
      rw [← mom_transpose, s.vw, transpose_zero]
    rw [hp]
    refine ⟨hu1.lin (s.sq_w t) _ _, fun r hr => ?_, fun r hr => ?_, ?_⟩
    · rw [mom_lin hu1 (s.sq_w t) (s.sq_w r), hu2 r (by omega), s.ww t r (by omega)]; simp
    · rw [mom_lin hu1 (s.sq_w t) (s.sq_v r), hu3 r (by omega), hwv]; simp
    · rw [mom_lin_self hu1 (s.sq_w t) (hu2 t le_rfl), hu4]; simp [System.cov]

theorem cov_posSemidef (K : ℕ → Matrix n m ℝ) (t : ℕ) : (s.cov K t).PosSemidef := by
  have h := pred_err (s := s) K t
  rw [← h.2.2.2]; exact mom_posSemidef h.1

/-- With the Kalman gains the covariance recursion is the Riccati recursion. -/
theorem cov_kgain (t : ℕ) : s.cov s.kgain t = s.kcov t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    have hP := cov_posSemidef (s := s) s.kgain t
    rw [ih] at hP
    rw [System.cov, System.kcov, ih]
    unfold System.kgain
    rw [(joseph_min (H := s.H t) hP (s.R_pd t) (0 : Matrix n m ℝ)).1]

/-- No choice of gains gives a smaller error covariance than the Kalman gains. -/
theorem kcov_le (K : ℕ → Matrix n m ℝ) (t : ℕ) : (s.cov K t - s.kcov t).PosSemidef := by
  induction t with
  | zero => rw [System.cov, System.kcov, sub_self]; exact PosSemidef.zero
  | succ t ih =>
    have hP := cov_posSemidef (s := s) s.kgain t
    rw [cov_kgain] at hP
    obtain ⟨h0, h1, -⟩ := joseph_min (H := s.H t) hP (s.R_pd t) (K t)
    have h2 : joseph (s.H t) (mom μ (s.v t) (s.v t)) (s.cov K t) (K t) -
        joseph (s.H t) (mom μ (s.v t) (s.v t)) (s.kcov t) (K t) =
        (1 - K t * s.H t) * (s.cov K t - s.kcov t) * (1 - K t * s.H t)ᵀ := joseph_sub _ _ _ _ _
    have h3 := psd_conj ih (1 - K t * s.H t)
    rw [← h2] at h3
    have h4 := psd_conj (h3.add h1) (s.F t)
    convert h4 using 1
    rw [h0, System.cov, System.kcov, sub_add_sub_cancel, add_sub_add_right_eq_sub,
      ← Matrix.sub_mul, ← Matrix.mul_sub]

/-- Entry 51, **the Kalman filter**: the prediction errors of the filter with the Kalman gains have the
covariance matrices `P_t` given by the Riccati recursion `P_{t+1} = F (1 - K H) P_t Fᵀ + Q`, and the
updated estimates have the error covariance `(1 - K H) P_t`. At every time, the mean square errors of
the prediction and of the updated estimate are at most those obtained with any other sequence of gains. -/
theorem kalman_filter (t : ℕ) :
    mom μ (fun ω => s.x t ω - s.pred s.kgain t ω) (fun ω => s.x t ω - s.pred s.kgain t ω) = s.kcov t ∧
    mom μ (fun ω => s.x t ω - s.update (s.kgain t) t (s.pred s.kgain t) ω)
      (fun ω => s.x t ω - s.update (s.kgain t) t (s.pred s.kgain t) ω) =
      (1 - s.kgain t * s.H t) * s.kcov t ∧
    ∀ K : ℕ → Matrix n m ℝ,
      ∫ ω, ∑ i, (s.x t ω - s.pred s.kgain t ω) i ^ 2 ∂μ ≤
        ∫ ω, ∑ i, (s.x t ω - s.pred K t ω) i ^ 2 ∂μ ∧
      ∫ ω, ∑ i, (s.x t ω - s.update (s.kgain t) t (s.pred s.kgain t) ω) i ^ 2 ∂μ ≤
        ∫ ω, ∑ i, (s.x t ω - s.update (K t) t (s.pred K t) ω) i ^ 2 ∂μ := by
  have hP := cov_posSemidef (s := s) s.kgain t
  rw [cov_kgain] at hP
  have hup : ∀ K : ℕ → Matrix n m ℝ,
      SqInt μ (fun ω => s.x t ω - s.update (K t) t (s.pred K t) ω) ∧
      mom μ (fun ω => s.x t ω - s.update (K t) t (s.pred K t) ω)
        (fun ω => s.x t ω - s.update (K t) t (s.pred K t) ω) =
        joseph (s.H t) (mom μ (s.v t) (s.v t)) (s.cov K t) (K t) := fun K => by
    obtain ⟨h1, -, h3, h4⟩ := pred_err (s := s) K t
    rw [update_err]
    exact ⟨h1.lin (s.sq_v t) _ _, by rw [mom_lin_self h1 (s.sq_v t) (h3 t le_rfl), h4]; simp [joseph]⟩
  have hk : mom μ (fun ω => s.x t ω - s.update (s.kgain t) t (s.pred s.kgain t) ω)
      (fun ω => s.x t ω - s.update (s.kgain t) t (s.pred s.kgain t) ω) =
      (1 - s.kgain t * s.H t) * s.kcov t := by
    rw [(hup s.kgain).2, cov_kgain]
    exact (joseph_min (H := s.H t) hP (s.R_pd t) (0 : Matrix n m ℝ)).1
  refine ⟨(pred_err s.kgain t).2.2.2.trans (cov_kgain t), hk, fun K => ⟨?_, ?_⟩⟩
  · rw [← trace_mom (pred_err s.kgain t).1, ← trace_mom (pred_err K t).1, (pred_err K t).2.2.2,
      (pred_err s.kgain t).2.2.2, cov_kgain]
    have := (kcov_le (s := s) K t).trace_nonneg
    rw [trace_sub] at this; linarith
  · rw [← trace_mom (hup s.kgain).1, ← trace_mom (hup K).1, hk, (hup K).2]
    obtain ⟨h0, h1, -⟩ := joseph_min (H := s.H t) hP (s.R_pd t) (K t)
    have h2 : (joseph (s.H t) (mom μ (s.v t) (s.v t)) (s.cov K t) (K t) -
        joseph (s.H t) (mom μ (s.v t) (s.v t)) (s.kcov t) (K t)).PosSemidef := by
      rw [joseph_sub]; exact psd_conj (kcov_le K t) _
    have h3 := h1.trace_nonneg
    have h4 := h2.trace_nonneg
    rw [trace_sub] at h3 h4
    rw [h0] at h3
    unfold System.kgain
    linarith

end Filter

/-- The conditions on the noises can hold: on `ℕ` with a probability measure that charges every point, the
measurement noises `v t = 1_{t}` are pairwise orthogonal and have positive second moments. -/
noncomputable def exampleSystem (μ : Measure ℕ) [IsFiniteMeasure μ] (hμ : ∀ t, μ {t} ≠ 0) :
    System μ Unit Unit where
  F _ := 1
  H _ := 1
  x₀ _ _ := 0
  z₀ _ _ := 0
  w _ _ _ := 0
  v t ω _ := ({t} : Set ℕ).indicator (fun _ => 1) ω
  sq_e i := by simp
  sq_w t i := by simp
  sq_v t i := memLp_indicator_const 2 (measurableSet_singleton t).nullMeasurableSet 1 (Or.inr (measure_ne_top _ _))
  ew t := by ext; simp [mom]
  ev t := by ext; simp [mom]
  ww s t _ := by ext; simp [mom]
  vv s t h := by
    ext i j
    have : ∀ ω : ℕ, ({s} : Set ℕ).indicator (fun _ => (1 : ℝ)) ω *
        ({t} : Set ℕ).indicator (fun _ => 1) ω = 0 := fun ω => by
      by_cases h1 : ω = s
      · subst h1; simp [h]
      · simp [h1]
    simp only [mom, Matrix.of_apply, this, integral_zero, Matrix.zero_apply]
  vw s t := by ext; simp [mom]
  R_pd t := by
    have h : ∀ ω : ℕ, ({t} : Set ℕ).indicator (fun _ => (1 : ℝ)) ω *
        ({t} : Set ℕ).indicator (fun _ => 1) ω = ({t} : Set ℕ).indicator (fun _ => 1) ω := fun ω => by
      by_cases h1 : ω = t <;> simp [h1]
    have h2 : mom μ (fun ω (_ : Unit) => ({t} : Set ℕ).indicator (fun _ => (1 : ℝ)) ω)
        (fun ω (_ : Unit) => ({t} : Set ℕ).indicator (fun _ => 1) ω) = Matrix.diagonal fun _ => μ.real {t} := by
      ext i j
      simp only [mom, Matrix.of_apply, h]
      rw [integral_indicator (measurableSet_singleton t)]; simp [measureReal_def]
    rw [h2]
    exact Matrix.PosDef.diagonal fun _ => ENNReal.toReal_pos (hμ t) (measure_ne_top _ _)

/-- Such a probability measure exists, so the model is satisfiable. -/
example : ∃ μ : Measure ℕ, IsProbabilityMeasure μ ∧ Nonempty (System μ Unit Unit) := by
  refine ⟨ProbabilityTheory.poissonMeasure 1, inferInstance, ⟨exampleSystem _ fun t => ?_⟩⟩
  rw [ProbabilityTheory.poissonMeasure_singleton]
  positivity

end Discipline.KalmanFilter
