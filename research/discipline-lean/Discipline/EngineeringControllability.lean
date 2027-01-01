import Undergrad.ODELinear

/-! # Kalman's rank criteria for controllability and observability (48, 49) -/

namespace Discipline.Control

open Set Matrix MeasureTheory NormedSpace

variable {n m l : Type*} [Fintype n] [DecidableEq n] [Fintype m] [Fintype l]

/-- `x` solves `x' = A x + B u` for all times. -/
def IsTrajectory (A : Matrix n n ℝ) (B : Matrix n m ℝ) (u : ℝ → m → ℝ) (x : ℝ → n → ℝ) : Prop :=
  ∀ t, HasDerivAt x (A *ᵥ x t + B *ᵥ u t) t

/-- The system can be steered in time `T` from every state `x₀` to every state `x₁` by a continuous
control. -/
def ControllableIn (A : Matrix n n ℝ) (B : Matrix n m ℝ) (T : ℝ) : Prop :=
  ∀ x₀ x₁ : n → ℝ, ∃ (u : ℝ → m → ℝ) (x : ℝ → n → ℝ), Continuous u ∧ IsTrajectory A B u x ∧
    x 0 = x₀ ∧ x T = x₁

/-- The controllability matrix `(B, A B, …, A^{n-1} B)`. Its columns are indexed by pairs `(k, j)`. -/
def controllabilityMatrix (A : Matrix n n ℝ) (B : Matrix n m ℝ) :
    Matrix n (Fin (Fintype.card n) × m) ℝ := Matrix.of fun i kj => (A ^ (kj.1 : ℕ) * B) i kj.2

/-- The linear map of a matrix on `n → ℝ`, as a continuous linear map. -/
noncomputable def clm (A : Matrix n n ℝ) : (n → ℝ) →L[ℝ] (n → ℝ) :=
  LinearMap.toContinuousLinearMap A.mulVecLin

theorem clm_apply (A : Matrix n n ℝ) (x : n → ℝ) : clm A x = A *ᵥ x := rfl

/-- The trajectories are given by variation of constants. -/
theorem trajectory_iff (A : Matrix n n ℝ) (B : Matrix n m ℝ) {u : ℝ → m → ℝ} (hu : Continuous u)
    (x₀ : n → ℝ) (x : ℝ → n → ℝ) : (x 0 = x₀ ∧ IsTrajectory A B u x) ↔
      ∀ t, x t = exp (t • clm A) x₀ + ∫ s in (0 : ℝ)..t, exp ((t - s) • clm A) (B *ᵥ u s) := by
  have hc : Continuous fun t => B *ᵥ u t := by fun_prop
  have := Undergrad.ODE.constant_coeff (clm A) (b := fun t => B *ᵥ u t) isOpen_univ
    ordConnected_univ hc.continuousOn (mem_univ 0) x₀ x
  simpa [IsTrajectory, clm_apply] using this

/-- If a row vector annihilates `B, A B, …, A^{n-1} B`, it annihilates all `A^k B`
(Cayley-Hamilton). -/
theorem annihilate (A : Matrix n n ℝ) (B : Matrix n m ℝ) {v : n → ℝ}
    (h : v ᵥ* controllabilityMatrix A B = 0) (k : ℕ) : v ᵥ* (A ^ k * B) = 0 := by
  have h1 : ∀ i < Fintype.card n, v ᵥ* (A ^ i * B) = 0 := fun i hi => by
    funext j
    exact congrFun h (⟨i, hi⟩, j)
  cases isEmpty_or_nonempty n
  · funext j; simp [vecMul, dotProduct]
  rw [Matrix.pow_eq_aeval_mod_charpoly, Polynomial.aeval_eq_sum_range, Matrix.sum_mul,
    Matrix.vecMul_sum]
  refine Finset.sum_eq_zero fun i hi => ?_
  rw [Matrix.smul_mul, Matrix.vecMul_smul, h1, smul_zero]
  have h2 : ((Polynomial.X ^ k : Polynomial ℝ) %ₘ A.charpoly).natDegree < Fintype.card n := by
    rw [← A.charpoly_natDegree_eq_dim]
    refine Polynomial.natDegree_modByMonic_lt _ A.charpoly_monic fun h => ?_
    have := A.charpoly_natDegree_eq_dim
    rw [h, Polynomial.natDegree_one] at this
    exact Fintype.card_ne_zero this.symm
  rw [Finset.mem_range] at hi; omega

/-- The rank is full iff no nonzero row vector annihilates the matrix. -/
theorem rank_eq_iff {p : Type*} [Fintype p] (M : Matrix n p ℝ) :
    M.rank = Fintype.card n ↔ ∀ v, v ᵥ* M = 0 → v = 0 := by
  have h1 : LinearIndependent ℝ M.row ↔ M.rank = Fintype.card n := by
    rw [linearIndependent_iff_card_eq_finrank_span, M.rank_eq_finrank_span_row, eq_comm]; rfl
  rw [← h1, Fintype.linearIndependent_iff]
  refine forall_congr' fun v => ?_
  rw [vecMul_eq_sum, funext_iff (f := v)]; rfl

/-- A row vector, as a continuous functional. -/
noncomputable def row (v : n → ℝ) : (n → ℝ) →L[ℝ] ℝ :=
  LinearMap.toContinuousLinearMap (dotProductBilin ℝ ℝ v)

theorem row_apply (v x : n → ℝ) : row v x = v ⬝ᵥ x := rfl

theorem clm_pow (A : Matrix n n ℝ) (k : ℕ) (x : n → ℝ) : (clm A ^ k) x = A ^ k *ᵥ x := by
  induction k generalizing x with
  | zero => simp
  | succ k ih => rw [pow_succ, pow_succ, ← mulVec_mulVec]; exact ih _

/-- If `v` annihilates all `A^k b`, it annihilates `exp (t A) b`. -/
theorem row_exp_eq_zero (A : Matrix n n ℝ) {v b : n → ℝ} (h : ∀ k : ℕ, v ⬝ᵥ (A ^ k *ᵥ b) = 0)
    (t : ℝ) : row v (exp (t • clm A) b) = 0 := by
  have h1 := exp_series_hasSum_exp' (𝕂 := ℝ) (t • clm A)
  have h2 := ((row v).comp (ContinuousLinearMap.apply ℝ (n → ℝ) b)).hasSum h1
  refine h2.unique ?_
  convert hasSum_zero with k
  simp [smul_pow, clm_pow, row_apply, h, dotProduct_smul]

/-- Conversely, if `v` annihilates `exp (t A) b` for small positive `t`, it annihilates all `A^k b`. -/
theorem row_pow_eq_zero (A : Matrix n n ℝ) {v b : n → ℝ} {T : ℝ} (hT : 0 < T)
    (h : ∀ t ∈ Ioo 0 T, row v (exp (t • clm A) b) = 0) (k : ℕ) : v ⬝ᵥ (A ^ k *ᵥ b) = 0 := by
  have hd : ∀ c t, HasDerivAt (fun t : ℝ => row v (exp (t • clm A) c))
      (row v (exp (t • clm A) (A *ᵥ c))) t := fun c t => by
    have h1 := hasDerivAt_exp_smul_const (𝕂 := ℝ) (clm A) t
    have h2 := h1.clm_apply (hasDerivAt_const t c)
    have h3 := (row v).hasFDerivAt.comp_hasDerivAt t h2
    exact h3.congr_deriv (by simp [clm_apply])
  have key : ∀ k : ℕ, ∀ t ∈ Ioo 0 T, row v (exp (t • clm A) (A ^ k *ᵥ b)) = 0 := by
    intro k
    induction k with
    | zero => simpa using h
    | succ k ih =>
      intro t ht
      have h1 := hd (A ^ k *ᵥ b) t
      have h2 : HasDerivAt (fun t : ℝ => row v (exp (t • clm A) (A ^ k *ᵥ b))) 0 t :=
        (hasDerivAt_const t (0 : ℝ)).congr_of_eventuallyEq
          (Filter.eventuallyEq_of_mem (Ioo_mem_nhds ht.1 ht.2) ih)
      rw [pow_succ', ← mulVec_mulVec]
      exact h1.unique h2
  have hc : Continuous fun t : ℝ => row v (exp (t • clm A) (A ^ k *ᵥ b)) :=
    continuous_iff_continuousAt.2 fun t => (hd _ t).continuousAt
  have h0 : (0 : ℝ) ∈ closure (Ioo 0 T) := by
    rw [closure_Ioo hT.ne]; exact ⟨le_rfl, hT.le⟩
  have := EqOn.closure (f := fun t : ℝ => row v (exp (t • clm A) (A ^ k *ᵥ b))) (g := fun _ => 0)
    (key k) hc continuous_const h0
  simpa [row_apply] using this

theorem integrand_continuous (A : Matrix n n ℝ) (T : ℝ) {g : ℝ → n → ℝ} (hg : Continuous g) :
    Continuous fun s : ℝ => exp ((T - s) • clm A) (g s) := by
  have h1 : Continuous fun s : ℝ => exp ((T - s) • clm A) := by
    have : Continuous fun t : ℝ => exp (t • clm A) :=
      continuous_iff_continuousAt.2 fun t =>
        (hasDerivAt_exp_smul_const (𝕂 := ℝ) (clm A) t).continuousAt
    exact this.comp (by fun_prop)
  exact h1.clm_apply hg

/-- Entry 48, necessity with a larger class of controls: if the rank is not full, there is a nonzero row
vector `v` such that for every integrable control the end point of the trajectory from `0` (given by
variation of constants) lies in the hyperplane `v · x = 0`. -/
theorem unreachable (A : Matrix n n ℝ) (B : Matrix n m ℝ)
    (h : (controllabilityMatrix A B).rank ≠ Fintype.card n) :
    ∃ v : n → ℝ, v ≠ 0 ∧ ∀ (T : ℝ) (u : ℝ → m → ℝ),
      IntervalIntegrable (fun s => exp ((T - s) • clm A) (B *ᵥ u s)) volume 0 T →
      v ⬝ᵥ (∫ s in (0 : ℝ)..T, exp ((T - s) • clm A) (B *ᵥ u s)) = 0 := by
  rw [Ne, rank_eq_iff] at h
  push Not at h
  obtain ⟨v, hv, hv0⟩ := h
  refine ⟨v, hv0, fun T u hu => ?_⟩
  have h1 := (row v).intervalIntegral_comp_comm hu
  rw [← row_apply, ← h1]
  refine intervalIntegral.integral_zero_ae (.of_forall fun s _ => ?_)
  refine row_exp_eq_zero A (fun k => ?_) _
  rw [mulVec_mulVec, dotProduct_mulVec, annihilate A B hv, zero_dotProduct]

/-- Entry 48, **Kalman's controllability criterion**: for every `T > 0`, the system `x' = A x + B u` can
be steered from any state to any other in time `T` by a continuous control if and only if the
controllability matrix `(B, A B, …, A^{n-1} B)` has rank `n`. -/
theorem controllable_iff (A : Matrix n n ℝ) (B : Matrix n m ℝ) {T : ℝ} (hT : 0 < T) :
    ControllableIn A B T ↔ (controllabilityMatrix A B).rank = Fintype.card n := by
  constructor
  · intro h
    by_contra hr
    obtain ⟨v, hv0, hv⟩ := unreachable A B hr
    obtain ⟨u, x, hu, hx, h0, h1⟩ := h 0 v
    have h2 := (trajectory_iff A B hu 0 x).1 ⟨h0, hx⟩ T
    have h3 := hv T u ((integrand_continuous A T (by fun_prop)).intervalIntegrable _ _)
    rw [map_zero, zero_add, h1] at h2
    rw [← h2] at h3
    exact hv0 (dotProduct_self_eq_zero.1 h3)
  · intro h x₀ x₁
    -- the end points reached from `0` form a subspace
    let L : C(ℝ, m → ℝ) →ₗ[ℝ] (n → ℝ) :=
      { toFun := fun u => ∫ s in (0 : ℝ)..T, exp ((T - s) • clm A) (B *ᵥ u s)
        map_add' := fun u w => by
          rw [← intervalIntegral.integral_add
            ((integrand_continuous A T (by fun_prop)).intervalIntegrable _ _)
            ((integrand_continuous A T (by fun_prop)).intervalIntegrable _ _)]
          simp [mulVec_add]
        map_smul' := fun c u => by
          rw [RingHom.id_apply, ← intervalIntegral.integral_smul]
          simp [mulVec_smul] }
    have hL : LinearMap.range L = ⊤ := by
      by_contra hne
      obtain ⟨f, hf, hk⟩ := Submodule.exists_le_ker_of_lt_top _ (lt_top_iff_ne_top.2 hne)
      let v : n → ℝ := fun i => f (Pi.single i 1)
      have hfv : ∀ x, f x = v ⬝ᵥ x := fun x => by
        rw [LinearMap.pi_apply_eq_sum_univ f x, dotProduct]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [smul_eq_mul, mul_comm]
        congr 2
        funext j; simp [Pi.single_apply, eq_comm]
      have hv0 : v ≠ 0 := by
        intro hv
        exact hf (LinearMap.ext fun x => by rw [hfv, hv, zero_dotProduct]; rfl)
      -- use the control `uⱼ(s) = v · exp((T - s) A) Bⱼ`
      let u : C(ℝ, m → ℝ) := ⟨fun s j => row v (exp ((T - s) • clm A) (B.col j)),
        continuous_pi fun j => (row v).continuous.comp (integrand_continuous A T continuous_const)⟩
      have hint : ∀ s, v ⬝ᵥ exp ((T - s) • clm A) (B *ᵥ u s) = ∑ j, u s j ^ 2 := fun s => by
        have h1 : B *ᵥ u s = ∑ j, u s j • B.col j := by
          rw [Matrix.mulVec_eq_sum]; simp [Matrix.col]
        rw [← row_apply, h1, map_sum, map_sum]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [map_smul, map_smul, smul_eq_mul, pow_two]; rfl
      have hcont : Continuous fun s => ∑ j, u s j ^ 2 := by
        have := u.continuous
        fun_prop
      have hzero : ∫ s in (0 : ℝ)..T, ∑ j, u s j ^ 2 = 0 := by
        have h1 : f (L u) = 0 := hk ⟨u, rfl⟩
        rw [hfv, ← row_apply] at h1
        have h2 := (row v).intervalIntegral_comp_comm
          ((integrand_continuous A T (g := fun s => B *ᵥ u s)
            (by have := u.continuous; fun_prop)).intervalIntegrable (μ := volume) 0 T)
        refine Eq.trans ?_ (h2.trans h1)
        exact intervalIntegral.integral_congr fun s _ => (hint s).symm
      have hu0 : ∀ s ∈ Icc 0 T, ∀ j, u s j = 0 := by
        intro s hs j
        by_contra hne
        have hpos : 0 < ∫ s in (0 : ℝ)..T, ∑ j, u s j ^ 2 :=
          intervalIntegral.integral_pos hT hcont.continuousOn
            (fun s _ => Finset.sum_nonneg fun j _ => sq_nonneg _)
            ⟨s, hs, Finset.sum_pos' (fun j _ => sq_nonneg _)
              ⟨j, Finset.mem_univ _, by positivity⟩⟩
        exact hpos.ne' hzero
      refine hv0 ((rank_eq_iff _).1 h v ?_)
      funext ⟨k, j⟩
      have h1 := row_pow_eq_zero A (v := v) (b := B.col j) hT (fun t ht => by
        have := hu0 (T - t) ⟨by linarith [ht.2], by linarith [ht.1]⟩ j
        simpa [u] using this) k
      exact h1
    obtain ⟨u, hu⟩ : x₁ - exp (T • clm A) x₀ ∈ LinearMap.range L := hL ▸ Submodule.mem_top
    obtain ⟨h0, hx⟩ := (trajectory_iff A B u.continuous x₀ _).2 fun t => rfl
    refine ⟨u, _, u.continuous, hx, h0, ?_⟩
    change exp (T • clm A) x₀ + L u = x₁
    rw [hu]; abel

/-! ## Observability -/

/-- The system `x' = A x + B u`, `y = C x + D u` is observable in time `T`: if two trajectories with the
same input have the same output on `[0, T]`, they start from the same state. -/
def ObservableIn (A : Matrix n n ℝ) (B : Matrix n m ℝ) (C : Matrix l n ℝ) (D : Matrix l m ℝ)
    (T : ℝ) : Prop :=
  ∀ (u : ℝ → m → ℝ) (x x' : ℝ → n → ℝ), Continuous u → IsTrajectory A B u x →
    IsTrajectory A B u x' → (∀ t ∈ Icc 0 T, C *ᵥ x t + D *ᵥ u t = C *ᵥ x' t + D *ᵥ u t) → x 0 = x' 0

/-- The observability matrix with the blocks `C, C A, …, C A^{n-1}` on top of each other. -/
def observabilityMatrix (A : Matrix n n ℝ) (C : Matrix l n ℝ) :
    Matrix (Fin (Fintype.card n) × l) n ℝ := Matrix.of fun ki j => (C * A ^ (ki.1 : ℕ)) ki.2 j

/-- The observability matrix of `(A, C)` is the transposed controllability matrix of `(Aᵀ, Cᵀ)`. -/
theorem observabilityMatrix_eq (A : Matrix n n ℝ) (C : Matrix l n ℝ) :
    observabilityMatrix A C = (controllabilityMatrix Aᵀ Cᵀ)ᵀ := by
  ext ⟨k, i⟩ j
  change (C * A ^ (k : ℕ)) i j = (Aᵀ ^ (k : ℕ) * Cᵀ) j i
  rw [← transpose_pow, ← transpose_mul, transpose_apply]

/-- Entry 49, **rank criterion for observability**: for every `T > 0` the initial state is determined by
input and output on `[0, T]` if and only if the observability matrix has rank `n`. -/
theorem observable_iff (A : Matrix n n ℝ) (B : Matrix n m ℝ) (C : Matrix l n ℝ) (D : Matrix l m ℝ)
    {T : ℝ} (hT : 0 < T) :
    ObservableIn A B C D T ↔ (observabilityMatrix A C).rank = Fintype.card n := by
  rw [observabilityMatrix_eq, rank_transpose, rank_eq_iff]
  have hout : ∀ (i : l) (x : n → ℝ), (C *ᵥ x) i = C i ⬝ᵥ x := fun _ _ => rfl
  constructor
  · intro h v hv
    have hvk : ∀ k : ℕ, ∀ i, C i ⬝ᵥ (A ^ k *ᵥ v) = 0 := fun k i => by
      have h1 := congrFun (annihilate Aᵀ Cᵀ hv k) i
      rw [← transpose_pow, ← transpose_mul, vecMul_transpose, ← mulVec_mulVec] at h1
      exact h1
    have hc : Continuous fun _ : ℝ => (0 : m → ℝ) := continuous_const
    have h1 := ((trajectory_iff A B hc v fun t => exp (t • clm A) v).2 fun t => by simp)
    have h2 := ((trajectory_iff A B hc 0 fun _ => 0).2 fun t => by simp)
    have h3 := h _ _ _ hc h1.2 h2.2 fun t _ => by
      congr 1
      funext i
      rw [hout, hout, dotProduct_zero]
      exact row_exp_eq_zero A (fun k => hvk k i) t
    exact h1.1.symm.trans h3
  · intro h u x x' hu hx hx' hy
    have hc : Continuous fun _ : ℝ => (0 : m → ℝ) := continuous_const
    have hd : IsTrajectory A B (fun _ => 0) (fun t => x t - x' t) := fun t => by
      refine ((hx t).sub (hx' t)).congr_deriv ?_
      simp [mulVec_sub]
    have h1 := (trajectory_iff A B hc (x 0 - x' 0) _).1 ⟨rfl, hd⟩
    have h2 : ∀ i, ∀ t ∈ Ioo 0 T, row (C i) (exp (t • clm A) (x 0 - x' 0)) = 0 := fun i t ht => by
      have h3 := congrFun (add_right_cancel (hy t ⟨ht.1.le, ht.2.le⟩)) i
      have h4 := h1 t
      simp only [mulVec_zero, map_zero, intervalIntegral.integral_zero, add_zero] at h4
      rw [← h4, row_apply, dotProduct_sub, ← hout, ← hout, h3, sub_self]
    refine sub_eq_zero.1 (h _ ?_)
    funext ⟨k, i⟩
    change (x 0 - x' 0) ⬝ᵥ (fun j => (Aᵀ ^ (k : ℕ) * Cᵀ) j i) = 0
    have h3 := row_pow_eq_zero A hT (h2 i) k
    have h4 : (fun j => (Aᵀ ^ (k : ℕ) * Cᵀ) j i) = C i ᵥ* A ^ (k : ℕ) := by
      funext j
      rw [← transpose_pow, ← transpose_mul, transpose_apply]; rfl
    rw [h4, dotProduct_comm, ← dotProduct_mulVec]; exact h3

/-- Entry 49, **duality**: `(A, C)` is observable if and only if `(Aᵀ, Cᵀ)` is controllable. -/
theorem duality (A : Matrix n n ℝ) (B : Matrix n m ℝ) (C : Matrix l n ℝ) (D : Matrix l m ℝ)
    {T : ℝ} (hT : 0 < T) : ObservableIn A B C D T ↔ ControllableIn Aᵀ Cᵀ T := by
  rw [observable_iff A B C D hT, controllable_iff _ _ hT, observabilityMatrix_eq, rank_transpose]

end Discipline.Control
