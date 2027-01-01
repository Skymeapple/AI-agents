import Mathlib

/-! # The particle in a box: Dirichlet eigenvalues of `-u''` on `[0, L]` -/

namespace Discipline.Box

open Set Complex

/-- `u` is a solution of `-u'' = lam u`, `u(0) = u(L) = 0`, of class `C²` on `[0, L]`. Functions are
complex valued, and `lam` may be any complex number. -/
structure IsSolution (L : ℝ) (lam : ℂ) (u : ℝ → ℂ) : Prop where
  contDiffOn : ContDiffOn ℝ 2 u (Icc 0 L)
  eqn : ∀ x ∈ Ioo 0 L, -deriv (deriv u) x = lam * u x
  left : u 0 = 0
  right : u L = 0

/-- A function continuous on `[0, L]` with derivative zero inside is constant. -/
theorem eq_of_deriv_zero {f : ℝ → ℂ} {L : ℝ} (hc : ContinuousOn f (Icc 0 L))
    (hd : ∀ x ∈ Ioo 0 L, HasDerivAt f 0 x) {x : ℝ} (hx : x ∈ Icc 0 L) : f x = f 0 := by
  rcases hx.1.eq_or_lt with rfl | hpos
  · rfl
  have hre : ∀ g : ℂ →L[ℝ] ℝ, g (f x) = g (f 0) := fun g => by
    obtain ⟨c, hcm, hc'⟩ := exists_hasDerivAt_eq_slope (fun y => g (f y)) (fun _ => 0) hpos
      (g.continuous.comp_continuousOn (hc.mono (Icc_subset_Icc_right hx.2)))
      (fun y hy => (g.hasFDerivAt.comp_hasDerivAt y (hd y ⟨hy.1, hy.2.trans_le hx.2⟩)).congr_deriv
        (map_zero g))
    have := (div_eq_zero_iff.1 hc'.symm).resolve_right (by linarith)
    exact sub_eq_zero.1 this
  exact Complex.ext (hre reCLM) (hre imCLM)

/-- The derivative up to the boundary. -/
theorem IsSolution.exists_deriv {L : ℝ} (hL : 0 < L) {lam : ℂ} {u : ℝ → ℂ} (h : IsSolution L lam u) :
    ∃ v : ℝ → ℂ, ContinuousOn v (Icc 0 L) ∧ (∀ x ∈ Ioo 0 L, HasDerivAt u (v x) x) ∧
      ∀ x ∈ Ioo 0 L, HasDerivAt v (-(lam * u x)) x := by
  have hU : UniqueDiffOn ℝ (Icc 0 L) := uniqueDiffOn_Icc hL
  have hv : ContDiffOn ℝ 1 (derivWithin u (Icc 0 L)) (Icc 0 L) :=
    h.contDiffOn.derivWithin hU (by norm_num)
  have hn : ∀ x ∈ Ioo 0 L, Icc 0 L ∈ nhds x := fun x hx => Icc_mem_nhds hx.1 hx.2
  have he : ∀ x ∈ Ioo 0 L, derivWithin u (Icc 0 L) x = deriv u x := fun x hx =>
    derivWithin_of_mem_nhds (hn x hx)
  refine ⟨derivWithin u (Icc 0 L), hv.continuousOn, fun x hx => ?_, fun x hx => ?_⟩
  · rw [he x hx]
    exact ((h.contDiffOn.contDiffAt (hn x hx)).differentiableAt (by norm_num)).hasDerivAt
  · have h1 := ((hv.contDiffAt (hn x hx)).differentiableAt (by norm_num)).hasDerivAt
    have h2 : derivWithin u (Icc 0 L) =ᶠ[nhds x] deriv u :=
      Filter.eventually_of_mem (Ioo_mem_nhds hx.1 hx.2) he
    rwa [h2.deriv_eq, ← neg_neg (deriv (deriv u) x), h.eqn x hx] at h1

theorem hasDerivAt_ofReal (x : ℝ) : HasDerivAt (fun x : ℝ => (x : ℂ)) 1 x := by
  simpa using (hasDerivAt_id x).ofReal_comp

theorem hasDerivAt_sin_mul (k : ℂ) (x : ℝ) :
    HasDerivAt (fun x : ℝ => sin (k * x)) (k * cos (k * x)) x := by
  have h1 : HasDerivAt (fun x : ℝ => k * (x : ℂ)) (k * 1) x := (hasDerivAt_ofReal x).const_mul k
  exact ((hasDerivAt_sin _).comp x h1).congr_deriv (by ring)

theorem hasDerivAt_cos_mul (k : ℂ) (x : ℝ) :
    HasDerivAt (fun x : ℝ => cos (k * x)) (-(k * sin (k * x))) x := by
  have h1 : HasDerivAt (fun x : ℝ => k * (x : ℂ)) (k * 1) x := (hasDerivAt_ofReal x).const_mul k
  exact ((hasDerivAt_cos _).comp x h1).congr_deriv (by ring)

/-- All solutions, for an eigenvalue parameter `k² ≠ 0`. -/
theorem IsSolution.eq_sin {L : ℝ} (hL : 0 < L) {k : ℂ} (hk : k ≠ 0) {u : ℝ → ℂ}
    (h : IsSolution L (k ^ 2) u) : ∃ A : ℂ, ∀ x ∈ Icc 0 L, u x = A * sin (k * x) := by
  obtain ⟨v, hvc, hu, hv⟩ := h.exists_deriv hL
  have huc := h.contDiffOn.continuousOn
  have hsc : Continuous fun x : ℝ => sin (k * x) := by fun_prop
  have hcc : Continuous fun x : ℝ => cos (k * x) := by fun_prop
  refine ⟨v 0 / k, fun x hx => ?_⟩
  have h1 := eq_of_deriv_zero (f := fun x => k * (u x * cos (k * x)) - v x * sin (k * x))
    ((continuousOn_const.mul (huc.mul hcc.continuousOn)).sub (hvc.mul hsc.continuousOn))
    (fun y hy => ((((hu y hy).fun_mul (hasDerivAt_cos_mul k y)).const_mul k).fun_sub
      ((hv y hy).fun_mul (hasDerivAt_sin_mul k y))).congr_deriv (by ring)) hx
  have h2 := eq_of_deriv_zero (f := fun x => k * (u x * sin (k * x)) + v x * cos (k * x))
    ((continuousOn_const.mul (huc.mul hsc.continuousOn)).add (hvc.mul hcc.continuousOn))
    (fun y hy => ((((hu y hy).fun_mul (hasDerivAt_sin_mul k y)).const_mul k).fun_add
      ((hv y hy).fun_mul (hasDerivAt_cos_mul k y))).congr_deriv (by ring)) hx
  simp only [h.left, ofReal_zero, mul_zero, zero_mul, sin_zero, cos_zero, sub_self, mul_one,
    zero_add] at h1 h2
  field_simp
  linear_combination cos (k * x) * h1 + sin (k * x) * h2 - k * u x * sin_sq_add_cos_sq (k * x)

theorem isSolution_sin {L : ℝ} (hL : 0 < L) (n : ℕ) (A : ℂ) {u : ℝ → ℂ}
    (h : ∀ x ∈ Icc 0 L, u x = A * sin ((n * Real.pi / L : ℝ) * x)) :
    IsSolution L (((n * Real.pi / L) ^ 2 : ℝ) : ℂ) u := by
  set k : ℂ := ((n * Real.pi / L : ℝ) : ℂ) with hk
  have hd : ∀ x ∈ Ioo 0 L, deriv u x = A * (k * cos (k * x)) := fun x hx => by
    have : u =ᶠ[nhds x] fun x : ℝ => A * sin (k * x) :=
      Filter.eventually_of_mem (Icc_mem_nhds hx.1 hx.2) h
    rw [this.deriv_eq, ((hasDerivAt_sin_mul k x).const_mul A).deriv]
  refine ⟨ContDiffOn.congr (f := fun x : ℝ => A * sin (k * x)) ?_ h, fun x hx => ?_, ?_, ?_⟩
  · have h1 : ContDiff ℝ 2 fun x : ℝ => k * (x : ℂ) := contDiff_const.mul ofRealCLM.contDiff
    exact (contDiff_const.mul ((contDiff_sin.restrict_scalars ℝ).comp h1)).contDiffOn
  · have : deriv u =ᶠ[nhds x] fun x : ℝ => A * (k * cos (k * x)) :=
      Filter.eventually_of_mem (Ioo_mem_nhds hx.1 hx.2) hd
    rw [this.deriv_eq, (((hasDerivAt_cos_mul k x).const_mul k).const_mul A).deriv,
      h x (Ioo_subset_Icc_self hx), ofReal_pow, ← hk]
    ring
  · rw [h 0 (left_mem_Icc.2 hL.le)]; simp
  · rw [h L (right_mem_Icc.2 hL.le), hk, ← ofReal_mul, div_mul_cancel₀ _ hL.ne']
    simp [sin_nat_mul_pi]

/-- Entry 12, **the Dirichlet eigenvalues**: for `L > 0` and a complex number `lam`, the problem
`-u'' = lam u`, `u(0) = u(L) = 0` has a `C²` solution on `[0, L]` other than `0` if and only if
`lam = (n π / L)²` for some integer `n ≥ 1`. -/
theorem eigenvalue_iff {L : ℝ} (hL : 0 < L) (lam : ℂ) :
    (∃ u, IsSolution L lam u ∧ ∃ x ∈ Icc 0 L, u x ≠ 0) ↔
      ∃ n : ℕ, 1 ≤ n ∧ lam = (((n * Real.pi / L) ^ 2 : ℝ) : ℂ) := by
  have hLC : (L : ℂ) ≠ 0 := ofReal_ne_zero.2 hL.ne'
  constructor
  · rintro ⟨u, h, x, hx, hux⟩
    obtain ⟨k, rfl⟩ := IsAlgClosed.exists_pow_nat_eq lam (n := 2) two_pos
    by_cases hk : k = 0
    · subst hk
      obtain ⟨v, hvc, hu, hv⟩ := h.exists_deriv hL
      have h1 : ∀ x ∈ Icc 0 L, v x = v 0 := fun x hx =>
        eq_of_deriv_zero hvc (fun y hy => (hv y hy).congr_deriv (by ring)) hx
      have h2 : ∀ x ∈ Icc 0 L, u x = x * v 0 := fun x hx => by
        have := eq_of_deriv_zero (f := fun x => u x - x * v 0)
          (h.contDiffOn.continuousOn.sub (by fun_prop)) (fun y hy =>
            ((hu y hy).fun_sub ((hasDerivAt_ofReal y).mul_const (v 0))).congr_deriv (by
              rw [h1 y (Ioo_subset_Icc_self hy)]; ring)) hx
        simpa [h.left, sub_eq_zero] using this
      have h3 := h2 L (right_mem_Icc.2 hL.le)
      rw [h.right] at h3
      have h4 : v 0 = 0 := (mul_eq_zero.1 h3.symm).resolve_left hLC
      exact absurd (by rw [h2 x hx, h4, mul_zero]) hux
    · obtain ⟨A, hA⟩ := h.eq_sin hL hk
      have hA0 : A ≠ 0 := by rintro rfl; exact hux (by rw [hA x hx, zero_mul])
      have h1 := hA L (right_mem_Icc.2 hL.le)
      rw [h.right] at h1
      obtain ⟨m, hm⟩ := sin_eq_zero_iff.1 ((mul_eq_zero.1 h1.symm).resolve_left hA0)
      have hm0 : m ≠ 0 := by
        rintro rfl
        rw [Int.cast_zero, zero_mul] at hm
        exact (mul_ne_zero hk hLC) hm
      have hk' : k = m * Real.pi / L := by rw [← hm]; field_simp
      refine ⟨m.natAbs, Int.natAbs_pos.2 hm0, ?_⟩
      have : ((m.natAbs : ℝ)) ^ 2 = (m : ℝ) ^ 2 := by
        rw [Nat.cast_natAbs, Int.cast_abs, sq_abs]
      rw [div_pow, mul_pow, this, hk']; push_cast; ring
  · rintro ⟨n, hn, rfl⟩
    refine ⟨fun x => 1 * sin ((n * Real.pi / L : ℝ) * x), isSolution_sin hL n 1 fun _ _ => rfl,
      L / (2 * n), ⟨by positivity, ?_⟩, ?_⟩
    · have : (1 : ℝ) ≤ n := by exact_mod_cast hn
      rw [div_le_iff₀ (by positivity)]; nlinarith
    · have hn0 : (n : ℝ) ≠ 0 := by positivity
      have : n * Real.pi / L * (L / (2 * n)) = Real.pi / 2 := by field_simp
      simp only [one_mul]
      rw [← ofReal_mul, this]; simp

/-- Entry 12, all `C²` solutions for the eigenvalue `(n π / L)²`, `n ≥ 1`: on `[0, L]` they are the
multiples of `sin (n π x / L)`. -/
theorem isSolution_iff {L : ℝ} (hL : 0 < L) {n : ℕ} (hn : 1 ≤ n) (u : ℝ → ℂ) :
    IsSolution L (((n * Real.pi / L) ^ 2 : ℝ) : ℂ) u ↔
      ∃ A : ℂ, ∀ x ∈ Icc 0 L, u x = A * sin ((n * Real.pi / L : ℝ) * x) := by
  constructor
  · intro h
    rw [ofReal_pow] at h
    exact h.eq_sin hL (by
      have : (0 : ℝ) < n := by exact_mod_cast hn
      exact ofReal_ne_zero.2 (by have := Real.pi_pos; positivity))
  · rintro ⟨A, hA⟩; exact isSolution_sin hL n A hA

/-- The eigenspace: the functions on `[0, L]` that are (restrictions of) solutions. -/
def eigenspace (L : ℝ) (hL : 0 < L) (lam : ℂ) : Submodule ℂ (Icc 0 L → ℂ) where
  carrier := {w | ∃ u, IsSolution L lam u ∧ ∀ x : Icc 0 L, w x = u x}
  zero_mem' := ⟨fun _ => 0, ⟨contDiffOn_const, by simp, rfl, rfl⟩, fun _ => rfl⟩
  add_mem' := by
    rintro _ _ ⟨u, hu, h⟩ ⟨u', hu', h'⟩
    obtain ⟨v, -, a, b⟩ := hu.exists_deriv hL
    obtain ⟨v', -, a', b'⟩ := hu'.exists_deriv hL
    refine ⟨fun x => u x + u' x, ⟨hu.contDiffOn.add hu'.contDiffOn, fun x hx => ?_, by
      simp [hu.left, hu'.left], by simp [hu.right, hu'.right]⟩, fun x => by simp [h, h']⟩
    have : deriv (fun x => u x + u' x) =ᶠ[nhds x] fun x => v x + v' x :=
      Filter.eventually_of_mem (Ioo_mem_nhds hx.1 hx.2) fun y hy => ((a y hy).fun_add (a' y hy)).deriv
    rw [this.deriv_eq, ((b x hx).fun_add (b' x hx)).deriv]; ring
  smul_mem' := by
    rintro c _ ⟨u, hu, h⟩
    obtain ⟨v, -, a, b⟩ := hu.exists_deriv hL
    refine ⟨fun x => c * u x, ⟨contDiffOn_const.mul hu.contDiffOn, fun x hx => ?_, by
      simp [hu.left], by simp [hu.right]⟩, fun x => by simp [h]⟩
    have : deriv (fun x => c * u x) =ᶠ[nhds x] fun x => c * v x :=
      Filter.eventually_of_mem (Ioo_mem_nhds hx.1 hx.2) fun y hy => ((a y hy).const_mul c).deriv
    rw [this.deriv_eq, ((b x hx).const_mul c).deriv]; ring

/-- Entry 12, **the eigenspaces are one-dimensional**. -/
theorem finrank_eigenspace {L : ℝ} (hL : 0 < L) {n : ℕ} (hn : 1 ≤ n) :
    Module.finrank ℂ (eigenspace L hL (((n * Real.pi / L) ^ 2 : ℝ) : ℂ)) = 1 := by
  obtain ⟨u, hu, x, hx, hux⟩ := (eigenvalue_iff hL _).2 ⟨n, hn, rfl⟩
  obtain ⟨A, hA⟩ := (isSolution_iff hL hn u).1 hu
  have hA0 : A ≠ 0 := by rintro rfl; exact hux (by rw [hA x hx, zero_mul])
  refine finrank_eq_one (⟨fun x => u x, u, hu, fun _ => rfl⟩) (fun h => ?_) ?_
  · exact hux (congrFun (congrArg Subtype.val h) ⟨x, hx⟩)
  · rintro ⟨w, u', hu', hw⟩
    obtain ⟨A', hA'⟩ := (isSolution_iff hL hn u').1 hu'
    refine ⟨A' / A, Subtype.ext (funext fun y => ?_)⟩
    change A' / A * u y = w y
    rw [hw, hA y y.2, hA' y y.2]; field_simp

end Discipline.Box
