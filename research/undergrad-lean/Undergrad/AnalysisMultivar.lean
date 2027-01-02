import Mathlib

/-!
# Differential calculus in several variables (entries 72, 73, 74, 75)
-/

open Filter Topology Set Metric Matrix

namespace Undergrad.Multivar

variable {ι κ μ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ] [Fintype μ]
variable {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
variable {f : (ι → ℝ) → F} {x : ι → ℝ} {U : Set (ι → ℝ)}

/-- Entry 72. The partial derivative `∂f/∂x_i` at `x`: the derivative at `x i` of the function of one
variable `t ↦ f (x with i-th coordinate t)`. -/
noncomputable def partialDeriv (i : ι) (f : (ι → ℝ) → F) (x : ι → ℝ) : F :=
  deriv (fun t ↦ f (Function.update x i t)) (x i)

/-- Entry 72. `f` has a partial derivative with respect to the `i`-th variable at `x`. -/
def HasPartialDeriv (i : ι) (f : (ι → ℝ) → F) (x : ι → ℝ) : Prop :=
  DifferentiableAt ℝ (fun t ↦ f (Function.update x i t)) (x i)

omit [Fintype ι] in
theorem HasPartialDeriv.hasDerivAt {i : ι} {t : ℝ} (h : HasPartialDeriv i f (Function.update x i t)) :
    HasDerivAt (fun t ↦ f (Function.update x i t)) (partialDeriv i f (Function.update x i t)) t := by
  have := DifferentiableAt.hasDerivAt h
  simpa only [partialDeriv, Function.update_idem, Function.update_self] using this

/-- Entry 72. If `f` is differentiable at `x`, its partial derivatives exist and are the values of the
differential on the canonical basis. -/
theorem _root_.DifferentiableAt.hasPartialDeriv (h : DifferentiableAt ℝ f x) (i : ι) :
    HasPartialDeriv i f x ∧ partialDeriv i f x = fderiv ℝ f x (Pi.single i 1) := by
  have h1 : HasDerivAt (fun t ↦ f (Function.update x i t)) (fderiv ℝ f x (Pi.single i 1)) (x i) := by
    have h2 := hasDerivAt_update x i (x i)
    have h3 : HasFDerivAt f (fderiv ℝ f x) (Function.update x i (x i)) := by
      rw [Function.update_eq_self]; exact h.hasFDerivAt
    exact h3.comp_hasDerivAt _ h2
  exact ⟨h1.differentiableAt, h1.deriv⟩

/-- Entry 72. The differential in terms of partial derivatives: `df_x(h) = ∑ i, h i ∂f/∂x_i (x)`. -/
theorem fderiv_apply_eq_sum (h : DifferentiableAt ℝ f x) (v : ι → ℝ) :
    fderiv ℝ f x v = ∑ i, v i • partialDeriv i f x := by
  have hv : v = ∑ i, v i • (Pi.single i (1 : ℝ) : ι → ℝ) := by
    ext j; simp [Finset.sum_apply, Pi.single_apply]
  conv_lhs => rw [hv]
  simp only [map_sum, map_smul, (h.hasPartialDeriv _).2]

/-- Entry 72. If the partial derivatives exist near `x` and are continuous at `x`, then `f` is
differentiable at `x`. -/
theorem differentiableAt_of_partialDeriv (hex : ∀ i, ∀ᶠ y in 𝓝 x, HasPartialDeriv i f y)
    (hc : ∀ i, ContinuousAt (partialDeriv i f) x) : DifferentiableAt ℝ f x := by
  let L : (ι → ℝ) →L[ℝ] F :=
    ∑ i, (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : ι ↦ ℝ) i).smulRight (partialDeriv i f x)
  have hL : ∀ v, L v = ∑ i, v i • partialDeriv i f x := fun v ↦ by
    simp [L]
  refine (show HasFDerivAt f L x from ?_).differentiableAt
  rw [hasFDerivAt_iff_isLittleO, Asymptotics.isLittleO_iff]
  intro c hc0
  set ε := c / (Fintype.card ι + 1) with hε
  have hε0 : 0 < ε := by positivity
  have hev : ∀ᶠ y in 𝓝 x, ∀ i, HasPartialDeriv i f y ∧
      ‖partialDeriv i f y - partialDeriv i f x‖ ≤ ε := by
    rw [eventually_all]
    intro i
    filter_upwards [hex i, (hc i).eventually (closedBall_mem_nhds _ hε0)] with y h1 h2
    exact ⟨h1, by rw [← dist_eq_norm]; exact h2⟩
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff_ball.1 hev
  filter_upwards [ball_mem_nhds x hδ] with y hy
  have hyc : ∀ j, |y j - x j| < δ := fun j ↦ by
    rw [← Real.dist_eq]; exact (dist_le_pi_dist y x j).trans_lt hy
  -- change the coordinates one at a time
  have key : ∀ s : Finset ι,
      ‖f (s.piecewise y x) - f x - ∑ i ∈ s, (y i - x i) • partialDeriv i f x‖ ≤
        ∑ i ∈ s, ε * |y i - x i| := by
    intro s
    induction s using Finset.induction_on with
    | empty => simp
    | insert i s hi ih =>
      set z := s.piecewise y x with hz
      have hzi : z i = x i := by simp [hz, hi]
      have hmem : ∀ t ∈ uIcc (x i) (y i), Function.update z i t ∈ ball x δ := by
        intro t ht
        rw [mem_ball, dist_pi_lt_iff hδ]
        intro j
        rcases eq_or_ne j i with rfl | hj
        · rw [Function.update_self, Real.dist_eq]
          exact (abs_sub_left_of_mem_uIcc ht).trans_lt (hyc j)
        · rw [Function.update_of_ne hj, Real.dist_eq]
          by_cases hjs : j ∈ s
          · simpa [hz, hjs] using hyc j
          · simpa [hz, hjs] using hδ
      have hstep : ‖(f (Function.update z i (y i)) - y i • partialDeriv i f x) -
          (f (Function.update z i (x i)) - x i • partialDeriv i f x)‖ ≤ ε * ‖y i - x i‖ := by
        refine (convex_uIcc (x i) (y i)).norm_image_sub_le_of_norm_hasDerivWithin_le
          (f := fun t ↦ f (Function.update z i t) - t • partialDeriv i f x)
          (f' := fun t ↦ partialDeriv i f (Function.update z i t) - partialDeriv i f x)
          (fun t ht ↦ ?_) (fun t ht ↦ (hball _ (hmem t ht) i).2) left_mem_uIcc right_mem_uIcc
        have h1 := (hball _ (hmem t ht) i).1.hasDerivAt
        have h2 := (hasDerivAt_id t).smul_const (partialDeriv i f x)
        rw [one_smul] at h2
        exact (h1.sub h2).hasDerivWithinAt
      have hup : Function.update z i (x i) = z := by rw [← hzi, Function.update_eq_self]
      rw [hup] at hstep
      rw [Finset.piecewise_insert, Finset.sum_insert hi, Finset.sum_insert hi, ← hz]
      calc _ = ‖((f (Function.update z i (y i)) - y i • partialDeriv i f x) -
              (f z - x i • partialDeriv i f x)) +
              (f z - f x - ∑ i ∈ s, (y i - x i) • partialDeriv i f x)‖ := by
            congr 1; rw [sub_smul]; abel
        _ ≤ _ := (norm_add_le _ _).trans (add_le_add hstep ih)
  have h1 := key Finset.univ
  rw [Finset.piecewise_univ] at h1
  rw [hL]
  refine h1.trans ?_
  calc ∑ i, ε * |y i - x i| ≤ ∑ _i : ι, ε * ‖y - x‖ := by
        refine Finset.sum_le_sum fun i _ ↦ ?_
        gcongr
        exact norm_le_pi_norm (y - x) i
    _ = (Fintype.card ι * ε) * ‖y - x‖ := by simp; ring
    _ ≤ c * ‖y - x‖ := by
        gcongr
        rw [hε, mul_div_assoc', div_le_iff₀ (by positivity)]
        nlinarith

/-- Entry 72. On an open set, `f` is `C^1` if and only if all its partial derivatives exist and are
continuous. -/
theorem contDiffOn_one_iff_partialDeriv (hU : IsOpen U) :
    ContDiffOn ℝ 1 f U ↔
      ∀ i, (∀ y ∈ U, HasPartialDeriv i f y) ∧ ContinuousOn (partialDeriv i f) U := by
  rw [show (1 : WithTop ℕ∞) = 0 + 1 by simp, contDiffOn_succ_iff_fderiv_of_isOpen hU]
  simp only [contDiffOn_zero]
  constructor
  · rintro ⟨hd, -, hc⟩ i
    have hda : ∀ y ∈ U, DifferentiableAt ℝ f y := fun y hy ↦ hd.differentiableAt (hU.mem_nhds hy)
    refine ⟨fun y hy ↦ ((hda y hy).hasPartialDeriv i).1, ?_⟩
    exact (hc.clm_apply continuousOn_const).congr fun y hy ↦ ((hda y hy).hasPartialDeriv i).2
  · intro h
    have hda : ∀ y ∈ U, DifferentiableAt ℝ f y := fun y hy ↦
      differentiableAt_of_partialDeriv
        (fun i ↦ eventually_of_mem (hU.mem_nhds hy) (h i).1)
        fun i ↦ (h i).2.continuousAt (hU.mem_nhds hy)
    refine ⟨fun y hy ↦ (hda y hy).differentiableWithinAt, by simp, ?_⟩
    refine continuousOn_clm_apply.2 fun v ↦ ?_
    exact (continuousOn_finsetSum Finset.univ fun i _ ↦ (h i).2.const_smul (v i)).congr fun y hy ↦
      fderiv_apply_eq_sum (hda y hy) v

section Jacobian

variable {g : (ι → ℝ) → (κ → ℝ)}

/-- Entry 73. The Jacobian matrix of `g : ℝ^n → ℝ^m` at `x`, with entries `∂g_i/∂x_j (x)`. -/
noncomputable def jacobianMatrix (g : (ι → ℝ) → (κ → ℝ)) (x : ι → ℝ) : Matrix κ ι ℝ :=
  Matrix.of fun i j ↦ partialDeriv j (fun y ↦ g y i) x

omit [Fintype κ] [DecidableEq κ] in
/-- Entry 73. The Jacobian matrix of a differentiable map is the matrix of its differential in the
canonical bases. -/
theorem jacobianMatrix_eq_toMatrix' (h : DifferentiableAt ℝ g x) :
    jacobianMatrix g x = LinearMap.toMatrix' (fderiv ℝ g x : (ι → ℝ) →ₗ[ℝ] (κ → ℝ)) := by
  ext i j
  have h1 : DifferentiableAt ℝ (fun y ↦ g y i) x := differentiableAt_pi.1 h i
  rw [jacobianMatrix, Matrix.of_apply, (h1.hasPartialDeriv j).2, LinearMap.toMatrix'_apply,
    fderiv_apply h i]
  simp [Pi.single]

omit [Fintype κ] [DecidableEq κ] in
/-- Entry 73. `dg_x(v)` is the product of the Jacobian matrix and the vector `v`. -/
theorem fderiv_apply_eq_mulVec (h : DifferentiableAt ℝ g x) (v : ι → ℝ) :
    fderiv ℝ g x v = jacobianMatrix g x *ᵥ v := by
  rw [jacobianMatrix_eq_toMatrix' h, LinearMap.toMatrix'_mulVec]
  rfl

omit [Fintype μ] in
/-- Entry 73. Chain rule: the Jacobian matrix of a composition is the product of the Jacobian
matrices. -/
theorem jacobianMatrix_comp [Finite μ] {k : (κ → ℝ) → (μ → ℝ)} (hk : DifferentiableAt ℝ k (g x))
    (hg : DifferentiableAt ℝ g x) :
    jacobianMatrix (k ∘ g) x = jacobianMatrix k (g x) * jacobianMatrix g x := by
  have := Fintype.ofFinite μ
  rw [jacobianMatrix_eq_toMatrix' (hk.comp x hg), jacobianMatrix_eq_toMatrix' hk,
    jacobianMatrix_eq_toMatrix' hg, ← LinearMap.toMatrix'_comp, fderiv_comp x hk hg]
  rfl

end Jacobian

omit [Fintype ι] [NormedAddCommGroup F] [NormedSpace ℝ F] in
theorem eventuallyEq_update {g : (ι → ℝ) → F} (h : f =ᶠ[𝓝 x] g) (i : ι) :
    (fun t ↦ f (Function.update x i t)) =ᶠ[𝓝 (x i)] fun t ↦ g (Function.update x i t) := by
  have : Tendsto (fun t ↦ Function.update x i t) (𝓝 (x i)) (𝓝 x) := by
    have h1 : Continuous fun t ↦ Function.update x i t := continuous_const.update i continuous_id
    simpa using h1.tendsto (x i)
  exact this.eventually h

omit [Fintype ι] in
theorem partialDeriv_congr {g : (ι → ℝ) → F} (h : f =ᶠ[𝓝 x] g) (i : ι) :
    partialDeriv i f x = partialDeriv i g x := (eventuallyEq_update h i).deriv_eq

/-- Second partial derivatives in terms of the second differential. -/
theorem partialDeriv_partialDeriv (h : ContDiffAt ℝ 2 f x) (i j : ι) :
    partialDeriv i (partialDeriv j f) x =
      fderiv ℝ (fderiv ℝ f) x (Pi.single i 1) (Pi.single j 1) := by
  have h1 : partialDeriv j f =ᶠ[𝓝 x] fun y ↦ fderiv ℝ f y (Pi.single j 1) := by
    filter_upwards [h.eventually (by simp)] with y hy
    exact ((hy.differentiableAt (by simp)).hasPartialDeriv j).2
  have h2 : DifferentiableAt ℝ (fderiv ℝ f) x :=
    (h.fderiv_right (m := 1) (by norm_num)).differentiableAt (by simp)
  rw [partialDeriv_congr h1, ((h2.clm_apply (differentiableAt_const _)).hasPartialDeriv i).2,
    fderiv_clm_apply h2 (differentiableAt_const _)]
  simp

section Hessian

variable {f : (ι → ℝ) → ℝ}

/-- Entry 74. The Hessian matrix of `f : ℝ^n → ℝ` at `x`, with entries `∂²f/∂x_i∂x_j (x)`. -/
noncomputable def hessianMatrix (f : (ι → ℝ) → ℝ) (x : ι → ℝ) : Matrix ι ι ℝ :=
  Matrix.of fun i j ↦ partialDeriv i (partialDeriv j f) x

/-- Entry 74. Schwarz: the Hessian matrix of a `C^2` function is symmetric. -/
theorem hessianMatrix_isSymm (h : ContDiffAt ℝ 2 f x) : (hessianMatrix f x).IsSymm := by
  ext i j
  simp only [hessianMatrix, Matrix.transpose_apply, Matrix.of_apply, partialDeriv_partialDeriv h]
  exact (h.isSymmSndFDerivAt (by simp)).eq _ _

/-- Entry 74. The Hessian matrix represents the second differential: `D²f_x(v, w) = vᵀ H w`. -/
theorem fderiv_fderiv_eq_dotProduct (h : ContDiffAt ℝ 2 f x) (v w : ι → ℝ) :
    fderiv ℝ (fderiv ℝ f) x v w = v ⬝ᵥ hessianMatrix f x *ᵥ w := by
  have hv : ∀ u : ι → ℝ, u = ∑ i, u i • (Pi.single i (1 : ℝ) : ι → ℝ) := fun u ↦ by
    ext j; simp [Finset.sum_apply, Pi.single_apply]
  conv_lhs => rw [hv v, hv w]
  simp only [map_sum, map_smul, FunLike.coe_sum, Finset.sum_apply,
    FunLike.coe_smul, Pi.smul_apply, smul_eq_mul, dotProduct, mulVec, hessianMatrix,
    Matrix.of_apply, partialDeriv_partialDeriv h, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
  ring

end Hessian

section Iterated

/-- Entry 75. Iterated partial derivative `∂^k f / ∂x_{i_1} ... ∂x_{i_k}` along the list of indices
`[i_1, ..., i_k]` (the derivative with respect to the last index is taken first). -/
noncomputable def iteratedPartialDeriv : List ι → ((ι → ℝ) → F) → (ι → ℝ) → F
  | [], f => f
  | i :: l, f => partialDeriv i (iteratedPartialDeriv l f)

/-- On an open set, partial derivatives lower the regularity by one. -/
theorem contDiffOn_partialDeriv (hU : IsOpen U) {m : WithTop ℕ∞} (h : ContDiffOn ℝ (m + 1) f U) (i : ι) :
    ContDiffOn ℝ m (partialDeriv i f) U := by
  have h1 : ContDiffOn ℝ m (fun y ↦ fderiv ℝ f y (Pi.single i 1)) U :=
    (h.fderiv_of_isOpen hU le_rfl).clm_apply contDiffOn_const
  refine h1.congr fun y hy ↦ ?_
  exact (((h.contDiffAt (hU.mem_nhds hy)).differentiableAt (by simp)).hasPartialDeriv i).2

/-- Entry 75. If `f` is `C^(m + k)` on an open set `U`, its partial derivatives of order `k` are `C^m`
on `U`. -/
theorem contDiffOn_iteratedPartialDeriv (hU : IsOpen U) (l : List ι) {m : ℕ}
    (h : ContDiffOn ℝ (m + l.length : ℕ) f U) : ContDiffOn ℝ m (iteratedPartialDeriv l f) U := by
  induction l generalizing m with
  | nil => simpa [iteratedPartialDeriv] using h
  | cons i l ih =>
    have h1 : ContDiffOn ℝ ((m + 1 : ℕ)) (iteratedPartialDeriv l f) U :=
      ih (h.of_le (by simp only [List.length_cons]; exact_mod_cast (by omega)))
    exact contDiffOn_partialDeriv hU (by exact_mod_cast h1) i

omit [Fintype ι] in
theorem partialDeriv_eqOn (hU : IsOpen U) {g : (ι → ℝ) → F} (h : EqOn f g U) (i : ι) :
    EqOn (partialDeriv i f) (partialDeriv i g) U := fun _ hy ↦
  partialDeriv_congr (h.eventuallyEq_of_mem (hU.mem_nhds hy)) i

/-- Entry 75. Partial derivatives of order `k` of a `C^k` function do not depend on the order of the
differentiations. -/
theorem iteratedPartialDeriv_perm (hU : IsOpen U) {l l' : List ι} (hl : l.Perm l')
    (h : ContDiffOn ℝ l.length f U) :
    EqOn (iteratedPartialDeriv l f) (iteratedPartialDeriv l' f) U := by
  induction hl with
  | nil => exact fun _ _ ↦ rfl
  | cons i _ ih =>
    exact partialDeriv_eqOn hU (ih (h.of_le (by simp))) i
  | swap i j l =>
    intro y hy
    have h1 : ContDiffOn ℝ (2 : ℕ) (iteratedPartialDeriv l f) U :=
      contDiffOn_iteratedPartialDeriv hU l
        (h.of_le (by simp only [List.length_cons]; exact_mod_cast (by omega)))
    have h2 : ContDiffAt ℝ 2 (iteratedPartialDeriv l f) y := by
      exact_mod_cast h1.contDiffAt (hU.mem_nhds hy)
    simp only [iteratedPartialDeriv]
    rw [partialDeriv_partialDeriv h2, partialDeriv_partialDeriv h2]
    exact (h2.isSymmSndFDerivAt (by simp)).eq _ _
  | trans h12 _ ih1 ih2 =>
    exact (ih1 h).trans (ih2 (by rwa [← h12.length_eq]))

/-- Entry 75. The partial derivatives of order `k` of a `C^k` function are the values of its `k`-th
differential on vectors of the canonical basis. -/
theorem iteratedPartialDeriv_eq_iteratedFDeriv (hU : IsOpen U) (l : List ι)
    (h : ContDiffOn ℝ l.length f U) {y : ι → ℝ} (hy : y ∈ U) :
    iteratedPartialDeriv l f y =
      iteratedFDeriv ℝ l.length f y fun j ↦ Pi.single (l.get j) 1 := by
  induction l generalizing y with
  | nil => simp [iteratedPartialDeriv]
  | cons i l ih =>
    have h1 : ContDiffOn ℝ l.length f U := h.of_le (by simp)
    have h2 : iteratedPartialDeriv l f =ᶠ[𝓝 y]
        fun z ↦ iteratedFDeriv ℝ l.length f z fun j ↦ Pi.single (l.get j) 1 := by
      filter_upwards [hU.mem_nhds hy] with z hz using ih h1 hz
    have h3 : DifferentiableAt ℝ (iteratedFDeriv ℝ l.length f) y :=
      (h.contDiffAt (hU.mem_nhds hy)).differentiableAt_iteratedFDeriv (by
        simp only [List.length_cons]; exact_mod_cast Nat.lt_succ_self _)
    simp only [iteratedPartialDeriv]
    have h4 : DifferentiableAt ℝ
        (fun z ↦ iteratedFDeriv ℝ l.length f z fun j ↦ Pi.single (l.get j) 1) y :=
      h3.continuousMultilinear_apply_const _
    rw [partialDeriv_congr h2, (h4.hasPartialDeriv i).2,
      fderiv_continuousMultilinear_apply_const_apply h3]
    change _ = iteratedFDeriv ℝ (l.length + 1) f y
      fun j : Fin (l.length + 1) ↦ Pi.single ((i :: l).get j) 1
    rw [iteratedFDeriv_succ_apply_left]
    rfl

end Iterated

end Undergrad.Multivar
