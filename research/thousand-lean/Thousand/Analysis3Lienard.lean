import Thousand.Analysis2PoincareBendixson

/-! # Liénard's theorem -/

open Set Filter Topology MeasureTheory
open scoped Interval
open Undergrad.ODE

namespace Thousand.Lienard

/-! ## Calculus lemmas -/

/-- A function whose derivative is negative at its zeros is negative after a zero. -/
lemma neg_after {h h' : ℝ → ℝ} {t₀ t₁ : ℝ} (hd : ∀ t ∈ Icc t₀ t₁, HasDerivAt h (h' t) t)
    (hz : ∀ t ∈ Icc t₀ t₁, h t = 0 → h' t < 0) (h0 : h t₀ ≤ 0) : ∀ t ∈ Ioc t₀ t₁, h t < 0 := by
  have h1 : ∀ t ∈ Icc t₀ t₁, h t ≤ 0 := fun t ht =>
    image_le_of_deriv_right_lt_deriv_boundary (f := h) (f' := h') (B := fun _ => 0) (B' := fun _ => 0)
      (fun t ht => (hd t ht).continuousAt.continuousWithinAt)
      (fun t ht => (hd t (Ico_subset_Icc_self ht)).hasDerivWithinAt) h0 (fun t => hasDerivAt_const t 0)
      (fun t ht h => hz t (Ico_subset_Icc_self ht) h) ht
  intro t ht
  refine lt_of_le_of_ne (h1 t (Ioc_subset_Icc_self ht)) fun h2 => ?_
  have h3 := hz t (Ioc_subset_Icc_self ht) h2
  have h4 := (hasDerivAt_iff_tendsto_slope_left_right.1 (hd t (Ioc_subset_Icc_self ht))).1
  have h5 : ∀ᶠ r in 𝓝[<] t, slope h t r < 0 := h4.eventually (gt_mem_nhds h3)
  have h6 : ∀ᶠ r in 𝓝[<] t, r ∈ Ioo t₀ t := Ioo_mem_nhdsLT ht.1
  obtain ⟨r, hr1, hr2⟩ := (h5.and h6).exists
  have h7 := h1 r ⟨hr2.1.le, hr2.2.le.trans ht.2⟩
  rw [slope_def_field, h2, sub_zero] at hr1
  have h9 : 0 ≤ h r / (r - t) := div_nonneg_of_nonpos h7 (by linarith [hr2.2])
  linarith

/-- Inverse function with positive derivative on an interval. -/
lemma param {x x' : ℝ → ℝ} {a b : ℝ} (hab : a ≤ b) (hd : ∀ t ∈ Icc a b, HasDerivAt x (x' t) t)
    (hpos : ∀ t ∈ Ioo a b, 0 < x' t) : ∃ θ : ℝ → ℝ, ContinuousOn θ (Icc (x a) (x b)) ∧
      (∀ s ∈ Icc (x a) (x b), θ s ∈ Icc a b ∧ x (θ s) = s) ∧ θ (x a) = a ∧ θ (x b) = b ∧ (∀ t ∈ Icc a b, θ (x t) = t) ∧
      (∀ t ∈ Icc a b, x t ∈ Icc (x a) (x b)) ∧
      ∀ s ∈ Ioo (x a) (x b), θ s ∈ Ioo a b ∧ HasDerivAt θ (x' (θ s))⁻¹ s := by
  have hc : ContinuousOn x (Icc a b) := fun t ht => (hd t ht).continuousAt.continuousWithinAt
  have hmono : StrictMonoOn x (Icc a b) := strictMonoOn_of_deriv_pos (convex_Icc a b) hc fun t ht => by
    rw [interior_Icc] at ht
    rw [(hd t (Ioo_subset_Icc_self ht)).deriv]; exact hpos t ht
  have hmap : ∀ t ∈ Icc a b, x t ∈ Icc (x a) (x b) := fun t ht =>
    ⟨hmono.monotoneOn (left_mem_Icc.2 hab) ht ht.1, hmono.monotoneOn ht (right_mem_Icc.2 hab) ht.2⟩
  let θ := Function.invFunOn x (Icc a b)
  have hsurj : ∀ s ∈ Icc (x a) (x b), s ∈ x '' Icc a b := fun s hs => intermediate_value_Icc hab hc hs
  have h1 : ∀ s ∈ Icc (x a) (x b), θ s ∈ Icc a b ∧ x (θ s) = s := fun s hs =>
    ⟨Function.invFunOn_mem (hsurj s hs), Function.invFunOn_eq (hsurj s hs)⟩
  have h2 : ∀ t ∈ Icc a b, θ (x t) = t := fun t ht => hmono.injOn (h1 _ (hmap t ht)).1 ht (h1 _ (hmap t ht)).2
  have hcont : ContinuousOn θ (Icc (x a) (x b)) := by
    rw [continuousOn_iff_isClosed]
    intro K hK
    refine ⟨x '' (Icc a b ∩ K), ((isCompact_Icc.inter_right hK).image_of_continuousOn (hc.mono inter_subset_left)).isClosed, ?_⟩
    ext s
    constructor
    · rintro ⟨hs, hs'⟩; exact ⟨⟨θ s, ⟨(h1 s hs').1, hs⟩, (h1 s hs').2⟩, hs'⟩
    · rintro ⟨⟨t, ⟨ht, htK⟩, rfl⟩, hs'⟩
      refine ⟨?_, hs'⟩
      change θ (x t) ∈ K
      rw [h2 t ht]; exact htK
  refine ⟨θ, hcont, h1, h2 a (left_mem_Icc.2 hab), h2 b (right_mem_Icc.2 hab), h2, hmap, fun s hs => ?_⟩
  have h3 := h1 s (Ioo_subset_Icc_self hs)
  have h4 : θ s ∈ Ioo a b := by
    refine ⟨lt_of_le_of_ne h3.1.1 fun h => ?_, lt_of_le_of_ne h3.1.2 fun h => ?_⟩
    · have := h3.2; rw [← h] at this; exact hs.1.ne this
    · have := h3.2; rw [h] at this; exact hs.2.ne this.symm
  refine ⟨h4, HasDerivAt.of_local_left_inverse (hcont.continuousAt (Icc_mem_nhds hs.1 hs.2)) (hd _ h3.1) (hpos _ h4).ne' ?_⟩
  filter_upwards [Icc_mem_nhds hs.1 hs.2] with r hr using (h1 r hr).2

/-- Inverse function with negative derivative on an interval. -/
lemma param_anti {x x' : ℝ → ℝ} {a b : ℝ} (hab : a ≤ b) (hd : ∀ t ∈ Icc a b, HasDerivAt x (x' t) t)
    (hneg : ∀ t ∈ Ioo a b, x' t < 0) : ∃ θ : ℝ → ℝ, ContinuousOn θ (Icc (x b) (x a)) ∧
      (∀ s ∈ Icc (x b) (x a), θ s ∈ Icc a b ∧ x (θ s) = s) ∧ θ (x a) = a ∧ θ (x b) = b ∧ (∀ t ∈ Icc a b, θ (x t) = t) ∧
      (∀ t ∈ Icc a b, x t ∈ Icc (x b) (x a)) ∧
      ∀ s ∈ Ioo (x b) (x a), θ s ∈ Ioo a b ∧ HasDerivAt θ (x' (θ s))⁻¹ s := by
  obtain ⟨θ, h1, h2, h3, h4, h5, h6, h7⟩ := param (x := fun t => x (-t)) (x' := fun t => -x' (-t)) (neg_le_neg hab)
    (fun t ht => by
      have := (hd (-t) ⟨by linarith [ht.2], by linarith [ht.1]⟩).comp t (hasDerivAt_neg t)
      simpa using! this)
    (fun t ht => by have := hneg (-t) ⟨by linarith [ht.2], by linarith [ht.1]⟩; linarith)
  simp only [neg_neg] at h1 h2 h3 h4 h6 h7
  refine ⟨fun s => -θ s, h1.neg, fun s hs => ⟨⟨by linarith [(h2 s hs).1.2], by linarith [(h2 s hs).1.1]⟩, (h2 s hs).2⟩,
    by change -θ (x a) = a; rw [h4, neg_neg], by change -θ (x b) = b; rw [h3, neg_neg], fun t ht => ?_, fun t ht => ?_, fun s hs => ⟨⟨by linarith [(h7 s hs).1.2], by linarith [(h7 s hs).1.1]⟩, ?_⟩⟩
  · have := h5 (-t) ⟨by linarith [ht.2], by linarith [ht.1]⟩
    rw [neg_neg] at this
    change -θ (x t) = t
    rw [this, neg_neg]
  · have := h6 (-t) ⟨by linarith [ht.2], by linarith [ht.1]⟩
    rwa [neg_neg] at this
  · have := (h7 s hs).2.neg
    rwa [← inv_neg, neg_neg] at this

/-! ## The system in the Liénard plane -/

/-- The conditions of Liénard's theorem on `F(x) = ∫₀ˣ f` and `g`. -/
structure Cond (F g : ℝ → ℝ) (p : ℝ) : Prop where
  F_diff : ContDiff ℝ 1 F
  g_diff : ContDiff ℝ 1 g
  F_odd : ∀ x, F (-x) = -F x
  g_odd : ∀ x, g (-x) = -g x
  g_pos : ∀ x, 0 < x → 0 < g x
  p_pos : 0 < p
  F_neg : ∀ x ∈ Ioo 0 p, F x < 0
  F_pos : ∀ x, p < x → 0 < F x
  F_mono : MonotoneOn F (Ici p)
  F_top : Tendsto F atTop atTop

/-- `(x, y)` solves `x' = y - F(x)`, `y' = -g(x)` for all times. -/
def Orbit (F g x y : ℝ → ℝ) : Prop := ∀ t, HasDerivAt x (y t - F (x t)) t ∧ HasDerivAt y (-g (x t)) t

variable {F g : ℝ → ℝ} {p : ℝ}

namespace Cond

lemma F_zero (C : Cond F g p) : F 0 = 0 := by have := C.F_odd 0; rw [neg_zero] at this; linarith

lemma g_zero (C : Cond F g p) : g 0 = 0 := by have := C.g_odd 0; rw [neg_zero] at this; linarith

lemma F_p (C : Cond F g p) : F p = 0 := by
  have hc := C.F_diff.continuous
  have h1 : F p ≤ 0 := by
    refine le_of_tendsto (hc.continuousAt.tendsto.mono_left nhdsWithin_le_nhds : Tendsto F (𝓝[<] p) _) ?_
    filter_upwards [Ioo_mem_nhdsLT C.p_pos] with x hx using (C.F_neg x hx).le
  have h2 : 0 ≤ F p := by
    refine ge_of_tendsto (hc.continuousAt.tendsto.mono_left nhdsWithin_le_nhds : Tendsto F (𝓝[>] p) _) ?_
    filter_upwards [self_mem_nhdsWithin] with x hx using (C.F_pos x hx).le
  exact le_antisymm h1 h2

lemma F_hasDeriv (C : Cond F g p) (x : ℝ) : HasDerivAt F (deriv F x) x :=
  (C.F_diff.differentiable one_ne_zero x).hasDerivAt

end Cond

/-- The mirror image of an orbit. -/
lemma Orbit.mirror (C : Cond F g p) {x y : ℝ → ℝ} (h : Orbit F g x y) : Orbit F g (fun t => -x t) fun t => -y t := fun t => by
  constructor
  · convert! (h t).1.neg using 1; rw [C.F_odd]; ring
  · convert! (h t).2.neg using 1; rw [C.g_odd]

/-- The vector field on `ℂ`. -/
noncomputable def field (F g : ℝ → ℝ) (z : ℂ) : ℂ := ⟨z.im - F z.re, -g z.re⟩

lemma contDiff_field (C : Cond F g p) : ContDiff ℝ 1 (field F g) := by
  have h1 : field F g = fun z : ℂ => ((z.im - F z.re : ℝ) : ℂ) + ((-g z.re : ℝ) : ℂ) * Complex.I := by
    ext z; exact Complex.mk_eq_add_mul_I _ _
  rw [h1]
  have hre : ContDiff ℝ 1 fun z : ℂ => z.re := Complex.reCLM.contDiff
  have him : ContDiff ℝ 1 fun z : ℂ => z.im := Complex.imCLM.contDiff
  have h2 : ContDiff ℝ 1 fun z : ℂ => ((z.im - F z.re : ℝ) : ℂ) :=
    Complex.ofRealCLM.contDiff.comp (him.sub (C.F_diff.comp hre))
  have h3 : ContDiff ℝ 1 fun z : ℂ => ((-g z.re : ℝ) : ℂ) := Complex.ofRealCLM.contDiff.comp (C.g_diff.comp hre).neg
  exact h2.add (h3.mul contDiff_const)

lemma hasDerivAt_mk {x y : ℝ → ℝ} {a b t : ℝ} (hx : HasDerivAt x a t) (hy : HasDerivAt y b t) :
    HasDerivAt (fun t => (⟨x t, y t⟩ : ℂ)) ⟨a, b⟩ t := by
  have h := hx.ofReal_comp.add (hy.ofReal_comp.mul_const Complex.I)
  have e1 : (fun t => (⟨x t, y t⟩ : ℂ)) = fun t => ((x t : ℝ) : ℂ) + ((y t : ℝ) : ℂ) * Complex.I := by
    ext t; exact Complex.mk_eq_add_mul_I _ _
  rw [e1, show (⟨a, b⟩ : ℂ) = (a : ℂ) + (b : ℂ) * Complex.I from Complex.mk_eq_add_mul_I _ _]
  exact h

/-- Two orbits with a common point are translates of each other. -/
lemma Orbit.eq_shift (C : Cond F g p) {x₁ y₁ x₂ y₂ : ℝ → ℝ} (h₁ : Orbit F g x₁ y₁) (h₂ : Orbit F g x₂ y₂) {t₁ t₂ : ℝ}
    (hx : x₁ t₁ = x₂ t₂) (hy : y₁ t₁ = y₂ t₂) (t : ℝ) : x₂ (t₂ + t) = x₁ (t₁ + t) ∧ y₂ (t₂ + t) = y₁ (t₁ + t) := by
  have hF : Field (fun _ => field F g) (univ ×ˢ univ) := Field.of_contDiffOn isOpen_univ (contDiff_field C).contDiffOn
  have key : ∀ {x y : ℝ → ℝ}, Orbit F g x y → ∀ s, Sol (fun _ => field F g) (univ ×ˢ univ) 0 (⟨x s, y s⟩ : ℂ) univ
      fun t => ⟨x (s + t), y (s + t)⟩ := fun {x y} h s =>
    { isOpen := isOpen_univ
      conn := ordConnected_univ
      mem := mem_univ _
      init := by rw [add_zero]
      graph := fun _ _ => ⟨trivial, trivial⟩
      deriv := fun t _ => by
        have h1 : HasDerivAt (fun t => s + t) 1 t := (hasDerivAt_id t).const_add s
        have h2 := (h (s + t)).1.comp t h1
        have h3 := (h (s + t)).2.comp t h1
        rw [mul_one] at h2 h3
        exact hasDerivAt_mk h2 h3 }
  have h3 := key h₂ t₂
  rw [← hx, ← hy] at h3
  have h4 := h3.eqOn hF (key h₁ t₁) (x := t) ⟨trivial, trivial⟩
  exact ⟨congrArg Complex.re h4, congrArg Complex.im h4⟩

/-! ## Arcs in the right half plane -/

/-- The orbit runs from `(0, a)` to `(0, -b)` through the half plane `x > 0` during `[s, e]`. -/
structure Arc (F g x y : ℝ → ℝ) (s e a b : ℝ) : Prop where
  orbit : Orbit F g x y
  lt : s < e
  a_pos : 0 < a
  b_pos : 0 < b
  xs : x s = 0
  ys : y s = a
  xe : x e = 0
  ye : y e = -b
  pos : ∀ t ∈ Ioo s e, 0 < x t

/-- The arc as the union of two graphs over `[0, α]`; its part with `x ≥ β` is a graph over the `y`-axis. -/
structure Graphs (F g x y : ℝ → ℝ) (s e a b α : ℝ) (u l : ℝ → ℝ) : Prop where
  pos : 0 < α
  u_cont : ContinuousOn u (Icc 0 α)
  l_cont : ContinuousOn l (Icc 0 α)
  u_zero : u 0 = a
  l_zero : l 0 = -b
  u_top : u α = F α
  l_top : l α = F α
  lt_u : ∀ r ∈ Ico 0 α, F r < u r
  l_lt : ∀ r ∈ Ico 0 α, l r < F r
  u_deriv : ∀ r ∈ Ioo 0 α, HasDerivAt u (-g r / (u r - F r)) r
  l_deriv : ∀ r ∈ Ioo 0 α, HasDerivAt l (-g r / (l r - F r)) r
  u_mem : ∀ r ∈ Icc 0 α, ∃ t ∈ Icc s e, x t = r ∧ y t = u r
  l_mem : ∀ r ∈ Icc 0 α, ∃ t ∈ Icc s e, x t = r ∧ y t = l r
  le : ∀ t ∈ Icc s e, x t ≤ α
  right : ∀ β ∈ Ioo 0 α, ∃ w : ℝ → ℝ, ContinuousOn w (Icc (l β) (u β)) ∧ w (u β) = β ∧ w (l β) = β ∧
    (∀ r ∈ Ioo (l β) (u β), β < w r ∧ HasDerivAt w ((r - F (w r)) / -g (w r)) r) ∧
    ∀ r ∈ Icc (l β) (u β), ∃ t ∈ Icc s e, x t = w r ∧ y t = r

lemma Arc.exists_graphs (C : Cond F g p) {x y : ℝ → ℝ} {s e a b : ℝ} (h : Arc F g x y s e a b) :
    ∃ α u l, Graphs F g x y s e a b α u l := by
  have hF0 := C.F_zero
  have hx := fun t => (h.orbit t).1
  have hy := fun t => (h.orbit t).2
  let k : ℝ → ℝ := fun t => y t - F (x t)
  have hk : ∀ t, HasDerivAt k (-g (x t) - deriv F (x t) * (y t - F (x t))) t := fun t =>
    (hy t).sub ((C.F_hasDeriv (x t)).comp t (hx t))
  have hkc : Continuous k := continuous_iff_continuousAt.2 fun t => (hk t).continuousAt
  have hks : k s = a := by simp only [k, h.xs, h.ys, hF0, sub_zero]
  have hke : k e = -b := by simp only [k, h.xe, h.ye, hF0, sub_zero]
  obtain ⟨m, hm, hkm⟩ := intermediate_value_Icc' h.lt.le hkc.continuousOn
    (show (0 : ℝ) ∈ Icc (k e) (k s) from ⟨by rw [hke]; linarith [h.b_pos], by rw [hks]; exact h.a_pos.le⟩)
  have hsm : s < m := lt_of_le_of_ne hm.1 fun h1 => by rw [← h1, hks] at hkm; exact h.a_pos.ne' hkm
  have hme : m < e := lt_of_le_of_ne hm.2 fun h1 => by rw [h1, hke] at hkm; linarith [h.b_pos]
  have hz : ∀ t ∈ Icc s e, k t = 0 → -g (x t) - deriv F (x t) * (y t - F (x t)) < 0 := fun t ht h1 => by
    have h2 : t ∈ Ioo s e := by
      refine ⟨lt_of_le_of_ne ht.1 fun h3 => ?_, lt_of_le_of_ne ht.2 fun h3 => ?_⟩
      · rw [← h3, hks] at h1; exact h.a_pos.ne' h1
      · rw [h3, hke] at h1; linarith [h.b_pos]
    have h3 : y t - F (x t) = 0 := h1
    rw [h3, mul_zero, sub_zero]; linarith [C.g_pos _ (h.pos t h2)]
  have hneg : ∀ t ∈ Ioc m e, k t < 0 := neg_after (fun t _ => hk t) (fun t ht => hz t ⟨hsm.le.trans ht.1, ht.2⟩) hkm.le
  have hposk : ∀ t ∈ Ico s m, 0 < k t := fun t ht => by
    have h1 := neg_after (h := fun t => -k (-t)) (h' := fun t => -g (x (-t)) - deriv F (x (-t)) * (y (-t) - F (x (-t))))
      (t₀ := -m) (t₁ := -s) (fun t _ => by
        have := ((hk (-t)).comp t (hasDerivAt_neg t)).neg
        simpa using! this)
      (fun t ht h1 => hz (-t) ⟨by linarith [ht.2], by linarith [ht.1, hme]⟩ (by linarith)) (by rw [neg_neg, hkm, neg_zero])
      (-t) ⟨by linarith [ht.2], by linarith [ht.1]⟩
    rw [neg_neg] at h1; linarith
  obtain ⟨θ, i1, i2, i3, i4, i5, i6, i7⟩ := param hsm.le (fun t _ => hx t) fun t ht => hposk t ⟨ht.1.le, ht.2⟩
  obtain ⟨φ, j1, j2, j3, j4, j5, j6, j7⟩ := param_anti hme.le (fun t _ => hx t) fun t ht => hneg t ⟨ht.1, ht.2.le⟩
  rw [h.xs] at i1 i2 i3 i6 i7
  rw [h.xe] at j1 j2 j4 j6 j7
  have hyc : Continuous y := continuous_iff_continuousAt.2 fun t => (hy t).continuousAt
  have hα : 0 < x m := h.pos m ⟨hsm, hme⟩
  have hθm : ∀ r ∈ Ico 0 (x m), θ r ∈ Ico s m := fun r hr => by
    have h1 := i2 r (Ico_subset_Icc_self hr)
    exact ⟨h1.1.1, lt_of_le_of_ne h1.1.2 fun h2 => by rw [h2] at h1; exact hr.2.ne h1.2.symm⟩
  have hφm : ∀ r ∈ Ico 0 (x m), φ r ∈ Ioc m e := fun r hr => by
    have h1 := j2 r (Ico_subset_Icc_self hr)
    exact ⟨lt_of_le_of_ne h1.1.1 fun h2 => by rw [← h2] at h1; exact hr.2.ne h1.2.symm, h1.1.2⟩
  have hkm' : y m = F (x m) := by have : y m - F (x m) = 0 := hkm; linarith
  refine ⟨x m, fun r => y (θ r), fun r => y (φ r),
    { pos := hα
      u_cont := hyc.comp_continuousOn i1
      l_cont := hyc.comp_continuousOn j1
      u_zero := by rw [i3, h.ys]
      l_zero := by rw [j4, h.ye]
      u_top := by rw [i4, hkm']
      l_top := by rw [j3, hkm']
      lt_u := fun r hr => by
        have h1 : 0 < y (θ r) - F (x (θ r)) := hposk _ (hθm r hr)
        rw [(i2 r (Ico_subset_Icc_self hr)).2] at h1; linarith
      l_lt := fun r hr => by
        have h1 : y (φ r) - F (x (φ r)) < 0 := hneg _ (hφm r hr)
        rw [(j2 r (Ico_subset_Icc_self hr)).2] at h1; linarith
      u_deriv := fun r hr => by
        have h1 := (hy (θ r)).comp r (i7 r hr).2
        rw [(i2 r (Ioo_subset_Icc_self hr)).2] at h1
        exact h1
      l_deriv := fun r hr => by
        have h1 := (hy (φ r)).comp r (j7 r hr).2
        rw [(j2 r (Ioo_subset_Icc_self hr)).2] at h1
        exact h1
      u_mem := fun r hr => ⟨θ r, ⟨(i2 r hr).1.1, (i2 r hr).1.2.trans hme.le⟩, (i2 r hr).2, rfl⟩
      l_mem := fun r hr => ⟨φ r, ⟨hsm.le.trans (j2 r hr).1.1, (j2 r hr).1.2⟩, (j2 r hr).2, rfl⟩
      le := fun t ht => by
        rcases le_total t m with h1 | h1
        exacts [(i6 t ⟨ht.1, h1⟩).2, (j6 t ⟨h1, ht.2⟩).2]
      right := fun β hβ => ?_ }⟩
  -- the part with `x ≥ β`
  have h1 := (i7 β hβ).1
  have h2 := (j7 β hβ).1
  have hlt : θ β < φ β := h1.2.trans h2.1
  have hxpos : ∀ t ∈ Icc (θ β) (φ β), 0 < x t := fun t ht => h.pos t ⟨h1.1.trans_le ht.1, ht.2.trans_lt h2.2⟩
  obtain ⟨τ, q1, q2, q3, q4, q5, q6, q7⟩ := param_anti hlt.le (fun t _ => hy t) fun t ht => by
    linarith [C.g_pos _ (hxpos t (Ioo_subset_Icc_self ht))]
  have hxc : Continuous x := continuous_iff_continuousAt.2 fun t => (hx t).continuousAt
  have hxθ : x (θ β) = β := (i2 β (Ioo_subset_Icc_self hβ)).2
  have hxφ : x (φ β) = β := (j2 β (Ioo_subset_Icc_self hβ)).2
  refine ⟨fun r => x (τ r), hxc.comp_continuousOn q1, by change x (τ (y (θ β))) = β; rw [q3, hxθ], by change x (τ (y (φ β))) = β; rw [q4, hxφ], fun r hr => ⟨?_, ?_⟩, fun r hr => ?_⟩
  · have h3 := (q7 r hr).1
    have hmono1 : StrictMonoOn x (Icc s m) := strictMonoOn_of_deriv_pos (convex_Icc _ _) hxc.continuousOn fun t ht => by
      rw [interior_Icc] at ht; rw [(hx t).deriv]; exact hposk t ⟨ht.1.le, ht.2⟩
    have hmono2 : StrictAntiOn x (Icc m e) := strictAntiOn_of_deriv_neg (convex_Icc _ _) hxc.continuousOn fun t ht => by
      rw [interior_Icc] at ht; rw [(hx t).deriv]; exact hneg t ⟨ht.1, ht.2.le⟩
    rcases le_total (τ r) m with h4 | h4
    · have := hmono1 ⟨h1.1.le, h1.2.le⟩ ⟨h1.1.le.trans h3.1.le, h4⟩ h3.1
      rwa [hxθ] at this
    · have := hmono2 ⟨h4, h3.2.le.trans h2.2.le⟩ ⟨h2.1.le, h2.2.le⟩ h3.2
      rwa [hxφ] at this
  · have h3 := (hx (τ r)).comp r (q7 r hr).2
    rw [(q2 r (Ioo_subset_Icc_self hr)).2] at h3
    exact h3
  · have h3 := q2 r hr
    exact ⟨τ r, ⟨h1.1.le.trans h3.1.1, h3.1.2.trans h2.2.le⟩, rfl, h3.2⟩

/-! ## Comparison of two arcs -/

lemma Arc.zero {x y : ℝ → ℝ} {s e a b : ℝ} (h : Arc F g x y s e a b) {t : ℝ} (ht : t ∈ Icc s e) (h0 : x t = 0) :
    y t = a ∨ y t = -b := by
  rcases ht.1.eq_or_lt with rfl | h1
  · exact .inl h.ys
  rcases ht.2.eq_or_lt with rfl | h2
  · exact .inr h.ye
  exact absurd h0 (h.pos t ⟨h1, h2⟩).ne'

/-- Arcs with a common point agree. -/
lemma Arc.eq_of_common (C : Cond F g p) {x₁ y₁ x₂ y₂ : ℝ → ℝ} {s₁ e₁ a₁ b₁ s₂ e₂ a₂ b₂ : ℝ} (h₁ : Arc F g x₁ y₁ s₁ e₁ a₁ b₁)
    (h₂ : Arc F g x₂ y₂ s₂ e₂ a₂ b₂) {t₁ t₂ : ℝ} (ht₁ : t₁ ∈ Icc s₁ e₁) (ht₂ : t₂ ∈ Icc s₂ e₂) (hx : x₁ t₁ = x₂ t₂)
    (hy : y₁ t₁ = y₂ t₂) : a₁ = a₂ ∧ b₁ = b₂ := by
  have hs := h₁.orbit.eq_shift C h₂.orbit hx hy
  have ha₁ := h₁.a_pos
  have ha₂ := h₂.a_pos
  have hb₁ := h₁.b_pos
  have hb₂ := h₂.b_pos
  constructor
  · rcases le_total (s₁ - t₁) (s₂ - t₂) with h | h
    · have h1 := hs (s₂ - t₂)
      rw [add_sub_cancel, h₂.xs, h₂.ys] at h1
      rcases h₁.zero (t := t₁ + (s₂ - t₂)) ⟨by linarith, by linarith [ht₁.2, ht₂.1]⟩ h1.1.symm with h2 | h2
      · linarith
      · linarith
    · have h1 := hs (s₁ - t₁)
      rw [add_sub_cancel t₁, h₁.xs, h₁.ys] at h1
      rcases h₂.zero (t := t₂ + (s₁ - t₁)) ⟨by linarith, by linarith [ht₂.2, ht₁.1]⟩ h1.1 with h2 | h2
      · linarith
      · linarith
  · rcases le_total (e₁ - t₁) (e₂ - t₂) with h | h
    · have h1 := hs (e₁ - t₁)
      rw [add_sub_cancel t₁, h₁.xe, h₁.ye] at h1
      rcases h₂.zero (t := t₂ + (e₁ - t₁)) ⟨by linarith [ht₂.1, ht₁.2], by linarith⟩ h1.1 with h2 | h2
      · linarith
      · linarith
    · have h1 := hs (e₂ - t₂)
      rw [add_sub_cancel, h₂.xe, h₂.ye] at h1
      rcases h₁.zero (t := t₁ + (e₂ - t₂)) ⟨by linarith [ht₁.1, ht₂.2], by linarith⟩ h1.1.symm with h2 | h2
      · linarith
      · linarith

/-- A continuous function without zeros keeps its sign. -/
lemma pos_of_ne {d : ℝ → ℝ} {a b r₀ : ℝ} (hd : ContinuousOn d (Icc a b)) (hne : ∀ r ∈ Icc a b, d r ≠ 0) (hr₀ : r₀ ∈ Icc a b)
    (h0 : 0 < d r₀) : ∀ r ∈ Icc a b, 0 < d r := fun r hr => by
  by_contra hcon
  obtain ⟨r', hr', h1⟩ := isPreconnected_Icc.intermediate_value hr hr₀ hd ⟨not_lt.1 hcon, h0.le⟩
  exact hne r' hr' h1

/-- The potential `∫₀ˣ g`. -/
noncomputable def pot (g : ℝ → ℝ) (x : ℝ) : ℝ := ∫ t in (0 : ℝ)..x, g t

lemma pot_deriv (C : Cond F g p) (x : ℝ) : HasDerivAt (pot g) (g x) x :=
  intervalIntegral.integral_hasDerivAt_right (C.g_diff.continuous.intervalIntegrable _ _)
    C.g_diff.continuous.aestronglyMeasurable.stronglyMeasurableAtFilter C.g_diff.continuous.continuousAt

/-- An arc that does not go beyond `p` gains energy. -/
lemma Graphs.small (C : Cond F g p) {x y : ℝ → ℝ} {s e a b α : ℝ} {u l : ℝ → ℝ} (h : Graphs F g x y s e a b α u l)
    (ha : 0 < a) (hb : 0 < b) (hα : α ≤ p) : a < b := by
  have hpc : Continuous (pot g) := continuous_iff_continuousAt.2 fun t => (pot_deriv C t).continuousAt
  have hsign : ∀ r ∈ Ioo 0 α, 0 < g r ∧ F r < 0 := fun r hr => ⟨C.g_pos r hr.1, C.F_neg r ⟨hr.1, hr.2.trans_le hα⟩⟩
  have h1 : StrictMonoOn (fun r => u r ^ 2 / 2 + pot g r) (Icc 0 α) := by
    refine strictMonoOn_of_deriv_pos (convex_Icc _ _) (((h.u_cont.pow 2).div_const 2).add hpc.continuousOn) fun r hr => ?_
    rw [interior_Icc] at hr
    have h2 := ((((h.u_deriv r hr).pow 2).div_const 2).add (pot_deriv C r)).deriv
    have h3 := h.lt_u r (Ioo_subset_Ico_self hr)
    have h4 : 0 < u r - F r := by linarith
    obtain ⟨h5, h6⟩ := hsign r hr
    refine lt_of_lt_of_eq ?_ h2.symm
    have h7 : ((2 : ℕ) * u r ^ (2 - 1) * (-g r / (u r - F r))) / 2 + g r = g r * (-F r) / (u r - F r) := by
      field_simp; push_cast; ring
    rw [h7]; exact div_pos (mul_pos h5 (by linarith)) h4
  have h1' : StrictAntiOn (fun r => l r ^ 2 / 2 + pot g r) (Icc 0 α) := by
    refine strictAntiOn_of_deriv_neg (convex_Icc _ _) (((h.l_cont.pow 2).div_const 2).add hpc.continuousOn) fun r hr => ?_
    rw [interior_Icc] at hr
    have h2 := ((((h.l_deriv r hr).pow 2).div_const 2).add (pot_deriv C r)).deriv
    have h3 := h.l_lt r (Ioo_subset_Ico_self hr)
    have h4 : l r - F r < 0 := by linarith
    obtain ⟨h5, h6⟩ := hsign r hr
    refine lt_of_eq_of_lt h2 ?_
    have h7 : ((2 : ℕ) * l r ^ (2 - 1) * (-g r / (l r - F r))) / 2 + g r = g r * (-F r) / (l r - F r) := by
      have := h4.ne
      field_simp; push_cast; ring
    rw [h7]; exact div_neg_of_pos_of_neg (mul_pos h5 (by linarith)) h4
  have h2 := h1 (left_mem_Icc.2 h.pos.le) (right_mem_Icc.2 h.pos.le) h.pos
  have h3 := h1' (left_mem_Icc.2 h.pos.le) (right_mem_Icc.2 h.pos.le) h.pos
  simp only [h.u_zero, h.l_zero, h.u_top, h.l_top] at h2 h3
  nlinarith

set_option maxHeartbeats 1000000 in
/-- The comparison of two arcs: the larger one stays outside, and beyond `p` it loses more energy. -/
lemma compare (C : Cond F g p) {x₁ y₁ x₂ y₂ : ℝ → ℝ} {s₁ e₁ a₁ b₁ s₂ e₂ a₂ b₂ : ℝ} (h₁ : Arc F g x₁ y₁ s₁ e₁ a₁ b₁)
    (h₂ : Arc F g x₂ y₂ s₂ e₂ a₂ b₂) (hlt : a₁ < a₂) :
    b₁ < b₂ ∧ (b₁ ≤ a₁ → b₂ ^ 2 - a₂ ^ 2 < b₁ ^ 2 - a₁ ^ 2) := by
  obtain ⟨α₁, u₁, l₁, G₁⟩ := h₁.exists_graphs C
  obtain ⟨α₂, u₂, l₂, G₂⟩ := h₂.exists_graphs C
  have hdis : ∀ t₁ ∈ Icc s₁ e₁, ∀ t₂ ∈ Icc s₂ e₂, x₁ t₁ = x₂ t₂ → y₁ t₁ ≠ y₂ t₂ := fun t₁ ht₁ t₂ ht₂ hx hy =>
    hlt.ne (h₁.eq_of_common C h₂ ht₁ ht₂ hx hy).1
  have hu : ∀ r ∈ Icc 0 (min α₁ α₂), 0 < u₂ r - u₁ r := by
    have i1 : Icc 0 (min α₁ α₂) ⊆ Icc 0 α₁ := Icc_subset_Icc_right (min_le_left _ _)
    have i2 : Icc 0 (min α₁ α₂) ⊆ Icc 0 α₂ := Icc_subset_Icc_right (min_le_right _ _)
    refine pos_of_ne ((G₂.u_cont.mono i2).sub (G₁.u_cont.mono i1)) (fun r hr h0 => ?_)
      (left_mem_Icc.2 (lt_min G₁.pos G₂.pos).le) (by rw [G₁.u_zero, G₂.u_zero]; linarith)
    obtain ⟨t₁, ht₁, q1, q2⟩ := G₁.u_mem r (i1 hr)
    obtain ⟨t₂, ht₂, q3, q4⟩ := G₂.u_mem r (i2 hr)
    exact hdis t₁ ht₁ t₂ ht₂ (q1.trans q3.symm) (by rw [q2, q4]; linarith)
  have hα : α₁ < α₂ := by
    by_contra hcon
    have h1 := not_lt.1 hcon
    have h2 := hu α₂ ⟨G₂.pos.le, by rw [min_eq_right h1]⟩
    rw [G₂.u_top] at h2
    rcases h1.eq_or_lt with h3 | h3
    · rw [h3, G₁.u_top] at h2; linarith
    · linarith [G₁.lt_u α₂ ⟨G₂.pos.le, h3⟩]
  rw [min_eq_left hα.le] at hu
  have i2 : Icc 0 α₁ ⊆ Icc 0 α₂ := Icc_subset_Icc_right hα.le
  have hl : ∀ r ∈ Icc 0 α₁, 0 < l₁ r - l₂ r := by
    refine pos_of_ne (G₁.l_cont.sub (G₂.l_cont.mono i2)) (fun r hr h0 => ?_) (right_mem_Icc.2 G₁.pos.le)
      (by rw [G₁.l_top]; linarith [G₂.l_lt α₁ ⟨G₁.pos.le, hα⟩])
    obtain ⟨t₁, ht₁, q1, q2⟩ := G₁.l_mem r hr
    obtain ⟨t₂, ht₂, q3, q4⟩ := G₂.l_mem r (i2 hr)
    exact hdis t₁ ht₁ t₂ ht₂ (q1.trans q3.symm) (by rw [q2, q4]; linarith)
  have hb : b₁ < b₂ := by
    have := hl 0 (left_mem_Icc.2 G₁.pos.le)
    rw [G₁.l_zero, G₂.l_zero] at this; linarith
  refine ⟨hb, fun hba => ?_⟩
  have hp : p < α₁ := by
    by_contra hcon
    exact absurd (G₁.small C h₁.a_pos h₁.b_pos (not_lt.1 hcon)) (not_lt.2 hba)
  have hp0 := C.p_pos
  have j1 : Icc 0 p ⊆ Icc 0 α₁ := Icc_subset_Icc_right hp.le
  -- the upper strip
  have hup : StrictAntiOn (fun r => u₂ r ^ 2 - u₁ r ^ 2) (Icc 0 p) := by
    refine strictAntiOn_of_deriv_neg (convex_Icc _ _)
      (((G₂.u_cont.mono (j1.trans i2)).pow 2).sub ((G₁.u_cont.mono j1).pow 2)) fun r hr => ?_
    rw [interior_Icc] at hr
    have r1 : r ∈ Ioo 0 α₁ := ⟨hr.1, hr.2.trans hp⟩
    have r2 : r ∈ Ioo 0 α₂ := ⟨hr.1, r1.2.trans hα⟩
    refine lt_of_eq_of_lt (((G₂.u_deriv r r2).pow 2).sub ((G₁.u_deriv r r1).pow 2)).deriv ?_
    have q1 : 0 < u₁ r - F r := by linarith [G₁.lt_u r (Ioo_subset_Ico_self r1)]
    have q2 : 0 < u₂ r - F r := by linarith [G₂.lt_u r (Ioo_subset_Ico_self r2)]
    have q3 := hu r (Ioo_subset_Icc_self r1)
    have q4 : (2 : ℕ) * u₂ r ^ (2 - 1) * (-g r / (u₂ r - F r)) - (2 : ℕ) * u₁ r ^ (2 - 1) * (-g r / (u₁ r - F r))
        = -(2 * (g r * -F r * (u₂ r - u₁ r)) / ((u₂ r - F r) * (u₁ r - F r))) := by
      field_simp; push_cast; ring
    rw [q4]
    exact neg_neg_of_pos (div_pos (mul_pos two_pos (mul_pos (mul_pos (C.g_pos r hr.1) (by linarith [C.F_neg r hr])) q3)) (mul_pos q2 q1))
  -- the lower strip
  have hlo : StrictMonoOn (fun r => l₂ r ^ 2 - l₁ r ^ 2) (Icc 0 p) := by
    refine strictMonoOn_of_deriv_pos (convex_Icc _ _)
      (((G₂.l_cont.mono (j1.trans i2)).pow 2).sub ((G₁.l_cont.mono j1).pow 2)) fun r hr => ?_
    rw [interior_Icc] at hr
    have r1 : r ∈ Ioo 0 α₁ := ⟨hr.1, hr.2.trans hp⟩
    have r2 : r ∈ Ioo 0 α₂ := ⟨hr.1, r1.2.trans hα⟩
    refine lt_of_lt_of_eq ?_ (((G₂.l_deriv r r2).pow 2).sub ((G₁.l_deriv r r1).pow 2)).deriv.symm
    have q1 : 0 < F r - l₁ r := by linarith [G₁.l_lt r (Ioo_subset_Ico_self r1)]
    have q2 : 0 < F r - l₂ r := by linarith [G₂.l_lt r (Ioo_subset_Ico_self r2)]
    have q1' : l₁ r - F r ≠ 0 := by linarith
    have q2' : l₂ r - F r ≠ 0 := by linarith
    have q3 := hl r (Ioo_subset_Icc_self r1)
    have q4 : (2 : ℕ) * l₂ r ^ (2 - 1) * (-g r / (l₂ r - F r)) - (2 : ℕ) * l₁ r ^ (2 - 1) * (-g r / (l₁ r - F r))
        = 2 * (g r * -F r * (l₁ r - l₂ r)) / ((F r - l₂ r) * (F r - l₁ r)) := by
      rw [show (F r - l₂ r) * (F r - l₁ r) = (l₂ r - F r) * (l₁ r - F r) by ring]
      field_simp; push_cast; ring
    rw [q4]
    exact div_pos (mul_pos two_pos (mul_pos (mul_pos (C.g_pos r hr.1) (by linarith [C.F_neg r hr])) q3)) (mul_pos q2 q1)
  have k1 := hup (left_mem_Icc.2 hp0.le) (right_mem_Icc.2 hp0.le) hp0
  have k2 := hlo (left_mem_Icc.2 hp0.le) (right_mem_Icc.2 hp0.le) hp0
  simp only [G₁.u_zero, G₂.u_zero, G₁.l_zero, G₂.l_zero, neg_sq] at k1 k2
  -- the part beyond `p`
  have p1 : p ∈ Ioo 0 α₁ := ⟨hp0, hp⟩
  have p2 : p ∈ Ioo 0 α₂ := ⟨hp0, hp.trans hα⟩
  obtain ⟨w₁, wc1, wu1, wl1, wd1, wm1⟩ := G₁.right p p1
  obtain ⟨w₂, wc2, wu2, wl2, wd2, wm2⟩ := G₂.right p p2
  have m1 := hu p (Ioo_subset_Icc_self p1)
  have m2 := hl p (Ioo_subset_Icc_self p1)
  have m3 : l₁ p < u₁ p := (G₁.l_lt p (Ioo_subset_Ico_self p1)).trans (G₁.lt_u p (Ioo_subset_Ico_self p1))
  have hsub : Icc (l₁ p) (u₁ p) ⊆ Icc (l₂ p) (u₂ p) := Icc_subset_Icc (by linarith) (by linarith)
  have hw : ∀ r ∈ Icc (l₁ p) (u₁ p), 0 < w₂ r - w₁ r := by
    refine pos_of_ne ((wc2.mono hsub).sub wc1) (fun r hr h0 => ?_) (right_mem_Icc.2 m3.le)
      (by rw [wu1]; linarith [(wd2 (u₁ p) ⟨by linarith, by linarith⟩).1])
    obtain ⟨t₁, ht₁, q1, q2⟩ := wm1 r hr
    obtain ⟨t₂, ht₂, q3, q4⟩ := wm2 r (hsub hr)
    exact hdis t₁ ht₁ t₂ ht₂ (by rw [q1, q3]; linarith) (q2.trans q4.symm)
  have hpc : Continuous (pot g) := continuous_iff_continuousAt.2 fun t => (pot_deriv C t).continuousAt
  have hde : ∀ {w : ℝ → ℝ} {r : ℝ}, p < w r → HasDerivAt w ((r - F (w r)) / -g (w r)) r →
      HasDerivAt (fun r => r ^ 2 / 2 + pot g (w r)) (F (w r)) r := fun {w r} h1 h2 => by
    have h3 := (((hasDerivAt_id r).pow 2).div_const 2).add ((pot_deriv C (w r)).comp r h2)
    have h4 := (C.g_pos (w r) (hp0.trans h1)).ne'
    refine h3.congr_deriv ?_
    simp only [id]
    field_simp; push_cast; ring
  have hm2 : MonotoneOn (fun r => r ^ 2 / 2 + pot g (w₂ r)) (Icc (l₂ p) (u₂ p)) := by
    refine monotoneOn_of_deriv_nonneg (convex_Icc _ _) ((by fun_prop : Continuous fun r : ℝ => r ^ 2 / 2).continuousOn.add
      (hpc.comp_continuousOn wc2)) (fun r hr => ?_) fun r hr => ?_ <;> rw [interior_Icc] at hr
    · exact (hde (wd2 r hr).1 (wd2 r hr).2).differentiableAt.differentiableWithinAt
    · rw [(hde (wd2 r hr).1 (wd2 r hr).2).deriv]; exact (C.F_pos _ (wd2 r hr).1).le
  have hm1 : MonotoneOn (fun r => (r ^ 2 / 2 + pot g (w₂ r)) - (r ^ 2 / 2 + pot g (w₁ r))) (Icc (l₁ p) (u₁ p)) := by
    have hd : ∀ r ∈ Ioo (l₁ p) (u₁ p), HasDerivAt (fun r => (r ^ 2 / 2 + pot g (w₂ r)) - (r ^ 2 / 2 + pot g (w₁ r)))
        (F (w₂ r) - F (w₁ r)) r := fun r hr => by
      have h2 := wd2 r ⟨by linarith [hr.1], by linarith [hr.2]⟩
      exact (hde h2.1 h2.2).sub (hde (wd1 r hr).1 (wd1 r hr).2)
    have hqc : Continuous fun r : ℝ => r ^ 2 / 2 := by fun_prop
    refine monotoneOn_of_deriv_nonneg (convex_Icc _ _) ((hqc.continuousOn.add
      (hpc.comp_continuousOn (wc2.mono hsub))).sub (hqc.continuousOn.add (hpc.comp_continuousOn wc1)))
      (fun r hr => ?_) fun r hr => ?_ <;> rw [interior_Icc] at hr
    · exact (hd r hr).differentiableAt.differentiableWithinAt
    · rw [(hd r hr).deriv]
      have h3 := (wd1 r hr).1.le
      have h4 := hw r (Ioo_subset_Icc_self hr)
      linarith [C.F_mono h3 (show p ≤ w₂ r by linarith) (by linarith : w₁ r ≤ w₂ r)]
  have c1 := hm2 (left_mem_Icc.2 (by linarith)) (show l₁ p ∈ Icc (l₂ p) (u₂ p) from ⟨by linarith, by linarith⟩) (by linarith)
  have c2 := hm2 (show u₁ p ∈ Icc (l₂ p) (u₂ p) from ⟨by linarith, by linarith⟩) (right_mem_Icc.2 (by linarith)) (by linarith)
  have c3 := hm1 (left_mem_Icc.2 m3.le) (right_mem_Icc.2 m3.le) m3.le
  simp only [wu1, wl1, wu2, wl2] at c1 c2 c3
  linarith

/-- There is at most one symmetric arc. -/
lemma Arc.unique (C : Cond F g p) {x₁ y₁ x₂ y₂ : ℝ → ℝ} {s₁ e₁ a₁ s₂ e₂ a₂ : ℝ} (h₁ : Arc F g x₁ y₁ s₁ e₁ a₁ a₁)
    (h₂ : Arc F g x₂ y₂ s₂ e₂ a₂ a₂) : a₁ = a₂ := by
  rcases lt_trichotomy a₁ a₂ with h | h | h
  · have := (compare C h₁ h₂ h).2 le_rfl; linarith
  · exact h
  · have := (compare C h₂ h₁ h).2 le_rfl; linarith

/-! ## Periodic orbits -/

/-- An orbit that enters the right half plane leaves it again, if `y` is periodic. -/
lemma hit_after {H : ℝ → ℝ} (hH : H 0 = 0) (hg : ∀ x, 0 < x → 0 < g x) {x y : ℝ → ℝ} (h : Orbit H g x y) {T : ℝ} (hT : 0 < T)
    (hper : Function.Periodic y T) (hne : ∀ t, x t = 0 → y t ≠ 0) {s : ℝ} (hs : x s = 0) (hys : 0 < y s) :
    ∃ e, s < e ∧ x e = 0 ∧ y e < 0 ∧ ∀ t ∈ Ioo s e, 0 < x t := by
  have hxc : Continuous x := continuous_iff_continuousAt.2 fun t => (h t).1.continuousAt
  obtain ⟨t₀, ht₀, hpos⟩ : ∃ t₀ > s, ∀ t ∈ Ioc s t₀, 0 < x t := by
    have h1 := (hasDerivAt_iff_tendsto_slope_left_right.1 (h s).1).2
    rw [hs, hH, sub_zero] at h1
    obtain ⟨u, hu, hu'⟩ := mem_nhdsGT_iff_exists_Ioo_subset.1 (h1.eventually (lt_mem_nhds hys))
    have hu : s < u := hu
    refine ⟨(s + u) / 2, by change s < _; linarith, fun t ht => ?_⟩
    have h2 : 0 < slope x s t := hu' ⟨ht.1, by linarith [ht.2]⟩
    rw [slope_def_field, hs, sub_zero] at h2
    exact (div_pos_iff_of_pos_right (by linarith [ht.1])).1 h2
  have ht₀ : s < t₀ := ht₀
  obtain ⟨t₂, ht₂, hx₂⟩ : ∃ t₂ ≥ t₀, x t₂ ≤ 0 := by
    by_contra! hcon
    have h1 : StrictAntiOn y (Ici t₀) := by
      refine strictAntiOn_of_deriv_neg (convex_Ici _) (fun t _ => (h t).2.continuousAt.continuousWithinAt) fun t ht => ?_
      rw [interior_Ici] at ht
      rw [(h t).2.deriv]; linarith [hg _ (hcon t (le_of_lt ht))]
    have h2 := h1 (show t₀ ∈ Ici t₀ from self_mem_Ici) (show t₀ + T ∈ Ici t₀ by change t₀ ≤ _; linarith) (by linarith)
    rw [hper] at h2; exact lt_irrefl _ h2
  have hS : (Icc t₀ t₂ ∩ x ⁻¹' {0}).Nonempty := by
    obtain ⟨t, ht, h1⟩ := intermediate_value_Icc' ht₂ hxc.continuousOn ⟨hx₂, (hpos t₀ ⟨ht₀, le_rfl⟩).le⟩
    exact ⟨t, ht, h1⟩
  obtain ⟨e, ⟨he, hxe⟩, hmin⟩ := (isCompact_Icc.inter_right (isClosed_singleton.preimage hxc)).exists_isLeast hS
  have hxe : x e = 0 := hxe
  have hlt : ∀ t ∈ Ioo s e, 0 < x t := fun t ht => by
    rcases le_total t t₀ with h1 | h1
    · exact hpos t ⟨ht.1, h1⟩
    · refine pos_of_ne (a := t₀) (b := t) (r₀ := t₀) hxc.continuousOn (fun r hr h0 => ?_) (left_mem_Icc.2 h1)
        (hpos t₀ ⟨ht₀, le_rfl⟩) t (right_mem_Icc.2 h1)
      have := hmin ⟨⟨hr.1, (hr.2.trans ht.2.le).trans he.2⟩, h0⟩
      linarith [hr.2, ht.2]
  have hse : s < e := ht₀.trans_le he.1
  refine ⟨e, hse, hxe, lt_of_le_of_ne ?_ (hne e hxe), hlt⟩
  have h1 := (hasDerivAt_iff_tendsto_slope_left_right.1 (h e).1).1
  rw [hxe, hH, sub_zero] at h1
  refine le_of_tendsto h1 ?_
  filter_upwards [Ioo_mem_nhdsLT hse] with t ht
  rw [slope_def_field, hxe, sub_zero]
  exact div_nonpos_of_nonneg_of_nonpos (hlt t ht).le (by linarith [ht.2])

/-- The same backwards in time. -/
lemma hit_before {H : ℝ → ℝ} (hH : H 0 = 0) (hg : ∀ x, 0 < x → 0 < g x) {x y : ℝ → ℝ} (h : Orbit H g x y) {T : ℝ} (hT : 0 < T)
    (hper : Function.Periodic y T) (hne : ∀ t, x t = 0 → y t ≠ 0) {e : ℝ} (he : x e = 0) (hye : y e < 0) :
    ∃ s, s < e ∧ x s = 0 ∧ 0 < y s ∧ ∀ t ∈ Ioo s e, 0 < x t := by
  have h' : Orbit (fun r => -H r) g (fun t => x (-t)) fun t => -y (-t) := fun t => by
    constructor
    · have := (h (-t)).1.comp t (hasDerivAt_neg t)
      exact this.congr_deriv (by ring)
    · have := ((h (-t)).2.comp t (hasDerivAt_neg t)).neg
      exact this.congr_deriv (by ring)
  obtain ⟨s, h1, h2, h3, h4⟩ := hit_after (by rw [hH, neg_zero]) hg h' hT
    (fun t => by
      change -y (-(t + T)) = -y (-t)
      rw [neg_add, ← sub_eq_add_neg, hper.sub_eq])
    (fun t ht => neg_ne_zero.2 (hne _ ht)) (s := -e) (by rw [neg_neg]; exact he) (by rw [neg_neg]; linarith)
  refine ⟨-s, by linarith, h2, by linarith, fun t ht => ?_⟩
  have := h4 (-t) ⟨by linarith [ht.2], by linarith [ht.1]⟩
  rwa [neg_neg] at this

/-- A periodic orbit contains a symmetric arc. -/
lemma exists_symm_arc (C : Cond F g p) {x y : ℝ → ℝ} (h : Orbit F g x y) {T : ℝ} (hT : 0 < T) (hpx : Function.Periodic x T)
    (hpy : Function.Periodic y T) (hne : ∀ t, x t = 0 → y t ≠ 0) : ∃ M s e, Arc F g x y s e M M := by
  have hxc : Continuous x := continuous_iff_continuousAt.2 fun t => (h t).1.continuousAt
  have hyc : Continuous y := continuous_iff_continuousAt.2 fun t => (h t).2.continuousAt
  have hm := h.mirror C
  have hpy' : Function.Periodic (fun t => -y t) T := fun t => by change -y (t + T) = -y t; rw [hpy]
  have hne' : ∀ t, -x t = 0 → -y t ≠ 0 := fun t ht => neg_ne_zero.2 (hne t (neg_eq_zero.1 ht))
  -- `x` vanishes somewhere
  have hz : ∃ t, x t = 0 := by
    have key : ∀ {x y : ℝ → ℝ}, Orbit F g x y → Function.Periodic y T → ¬ ∀ t, 0 < x t := fun {x y} h hpy hcon => by
      have h1 : StrictAnti y := strictAnti_of_deriv_neg fun t => by
        rw [(h t).2.deriv]; linarith [C.g_pos _ (hcon t)]
      have h2 := h1 (show (0 : ℝ) < 0 + T by linarith)
      rw [hpy] at h2; exact lt_irrefl _ h2
    by_contra! hcon
    rcases lt_or_gt_of_ne (hcon 0) with h0 | h0
    · refine key hm hpy' fun t => ?_
      by_contra h1
      obtain ⟨r, hr⟩ := mem_range_of_exists_le_of_exists_ge hxc ⟨0, h0.le⟩ ⟨t, by linarith⟩
      exact hcon r hr
    · refine key h hpy fun t => ?_
      by_contra h1
      obtain ⟨r, hr⟩ := mem_range_of_exists_le_of_exists_ge hxc ⟨t, not_lt.1 h1⟩ ⟨0, h0.le⟩
      exact hcon r hr
  -- the largest value of `|y|` on the `y`-axis
  obtain ⟨t₀, hx₀, hmax⟩ : ∃ t₀, x t₀ = 0 ∧ ∀ t, x t = 0 → |y t| ≤ |y t₀| := by
    have hred : ∀ t, ∃ r ∈ Icc 0 T, x r = x t ∧ y r = y t := fun t => by
      refine ⟨toIcoMod hT 0 t, ?_, ?_, ?_⟩
      · have := toIcoMod_mem_Ico hT 0 t
        rw [zero_add] at this; exact Ico_subset_Icc_self this
      · rw [toIcoMod, hpx.sub_zsmul_eq]
      · rw [toIcoMod, hpy.sub_zsmul_eq]
    obtain ⟨t, ht⟩ := hz
    obtain ⟨r, hr, h1, -⟩ := hred t
    obtain ⟨t₀, ht₀, h2⟩ := (isCompact_Icc.inter_right (isClosed_singleton.preimage hxc)).exists_isMaxOn
      (⟨r, hr, h1.trans ht⟩ : (Icc 0 T ∩ x ⁻¹' {0}).Nonempty) hyc.abs.continuousOn
    refine ⟨t₀, ht₀.2, fun t ht => ?_⟩
    obtain ⟨r, hr, h3, h4⟩ := hred t
    rw [← h4]; exact h2 ⟨hr, h3.trans ht⟩
  -- an arc ending at the largest value is symmetric
  have key : ∀ {x y : ℝ → ℝ}, Orbit F g x y → Function.Periodic y T → (∀ t, x t = 0 → y t ≠ 0) → ∀ t₀, x t₀ = 0 → y t₀ < 0 →
      (∀ t, x t = 0 → |y t| ≤ |y t₀|) →
      ∃ s, Arc F g x y s t₀ (-y t₀) (-y t₀) ∧ ∃ e, Arc F g (fun t => -x t) (fun t => -y t) t₀ e (-y t₀) (-y t₀) := by
    intro x y h hpy hne t₀ hx₀ hy₀ hmax
    have hm := h.mirror C
    obtain ⟨s, h1, h2, h3, h4⟩ := hit_before C.F_zero C.g_pos h hT hpy hne hx₀ hy₀
    have A₁ : Arc F g x y s t₀ (y s) (-y t₀) := ⟨h, h1, h3, by linarith, h2, rfl, hx₀, by ring, h4⟩
    obtain ⟨e, i1, i2, i3, i4⟩ := hit_after C.F_zero C.g_pos hm hT (fun t => by change -y (t + T) = -y t; rw [hpy])
      (fun t ht => neg_ne_zero.2 (hne t (neg_eq_zero.1 ht))) (s := t₀) (by rw [hx₀, neg_zero]) (by linarith)
    have A₂ : Arc F g (fun t => -x t) (fun t => -y t) t₀ e (-y t₀) (y e) :=
      ⟨hm, i1, by linarith, by linarith, by rw [hx₀, neg_zero], rfl, i2, rfl, i4⟩
    have h5 := hmax s h2
    have h6 := hmax e (neg_eq_zero.1 i2)
    rw [abs_of_pos h3, abs_of_neg hy₀] at h5
    rw [abs_of_pos (by linarith), abs_of_neg hy₀] at h6
    have h7 : y s = -y t₀ := by
      refine le_antisymm h5 (not_lt.1 fun h8 => ?_)
      linarith [(compare C A₁ A₂ h8).1]
    rw [h7] at A₁
    have h8 := (A₁.eq_of_common C A₂ (left_mem_Icc.2 h1.le) (left_mem_Icc.2 i1.le) (by rw [h2, hx₀, neg_zero]) h7).2
    rw [← h8] at A₂
    exact ⟨s, A₁, e, A₂⟩
  rcases lt_or_gt_of_ne (hne t₀ hx₀) with h0 | h0
  · obtain ⟨s, A, -⟩ := key h hpy hne t₀ hx₀ h0 hmax
    exact ⟨_, _, _, A⟩
  · obtain ⟨-, -, e, A⟩ := key hm hpy' hne' t₀ (by rw [hx₀, neg_zero]) (by linarith)
      (fun t ht => by rw [abs_neg, abs_neg]; exact hmax t (neg_eq_zero.1 ht))
    simp only [neg_neg] at A
    exact ⟨_, _, _, A⟩

/-- Two periodic orbits are translates of each other. -/
lemma periodic_unique (C : Cond F g p) {x₁ y₁ x₂ y₂ : ℝ → ℝ} (h₁ : Orbit F g x₁ y₁) (h₂ : Orbit F g x₂ y₂) {T₁ T₂ : ℝ}
    (hT₁ : 0 < T₁) (hT₂ : 0 < T₂) (hx₁ : Function.Periodic x₁ T₁) (hy₁ : Function.Periodic y₁ T₁) (hx₂ : Function.Periodic x₂ T₂)
    (hy₂ : Function.Periodic y₂ T₂) (hn₁ : ∀ t, x₁ t = 0 → y₁ t ≠ 0) (hn₂ : ∀ t, x₂ t = 0 → y₂ t ≠ 0) :
    ∃ c, ∀ t, x₂ t = x₁ (t + c) ∧ y₂ t = y₁ (t + c) := by
  obtain ⟨M₁, s₁, e₁, A₁⟩ := exists_symm_arc C h₁ hT₁ hx₁ hy₁ hn₁
  obtain ⟨M₂, s₂, e₂, A₂⟩ := exists_symm_arc C h₂ hT₂ hx₂ hy₂ hn₂
  have hM := A₁.unique C A₂
  refine ⟨s₁ - s₂, fun t => ?_⟩
  have := h₁.eq_shift C h₂ (A₁.xs.trans A₂.xs.symm) (by rw [A₁.ys, A₂.ys, hM]) (t - s₂)
  rwa [show s₂ + (t - s₂) = t by ring, show s₁ + (t - s₂) = t + (s₁ - s₂) by ring] at this

/-! ## Bounds -/

/-- A function that decreases above the level `L` stays bounded. -/
lemma barrier {φ φ' : ℝ → ℝ} {L τ : ℝ} (hd : ∀ t ∈ Icc 0 τ, HasDerivAt φ (φ' t) t) (h : ∀ t ∈ Icc 0 τ, L < φ t → φ' t ≤ 0) :
    ∀ t ∈ Icc 0 τ, φ t ≤ max (φ 0) L := by
  intro t ht
  by_contra! hcon
  have hc : ContinuousOn φ (Icc 0 t) := fun r hr => (hd r ⟨hr.1, hr.2.trans ht.2⟩).continuousAt.continuousWithinAt
  have hcl : IsCompact (Icc 0 t ∩ φ ⁻¹' Iic (max (φ 0) L)) :=
    isCompact_Icc.of_isClosed_subset (hc.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Iic) inter_subset_left
  obtain ⟨r, ⟨hr, hφr⟩, hmax⟩ := hcl.exists_isGreatest ⟨0, left_mem_Icc.2 ht.1, (le_max_left (φ 0) L : φ 0 ≤ _)⟩
  have hφr : φ r ≤ max (φ 0) L := hφr
  have h1 : AntitoneOn φ (Icc r t) := by
    refine antitoneOn_of_deriv_nonpos (convex_Icc _ _) (hc.mono (Icc_subset_Icc_left hr.1)) (fun q hq => ?_) fun q hq => ?_ <;>
      rw [interior_Icc] at hq <;> have hq' : q ∈ Icc 0 τ := ⟨hr.1.trans hq.1.le, hq.2.le.trans ht.2⟩
    · exact (hd q hq').differentiableAt.differentiableWithinAt
    · rw [(hd q hq').deriv]
      refine h q hq' (lt_of_le_of_lt (le_max_right (φ 0) L) ?_)
      by_contra h2
      exact absurd (hmax ⟨⟨hq'.1, hq.2.le⟩, not_lt.1 h2⟩) (not_le.2 hq.1)
  linarith [h1 (left_mem_Icc.2 hr.2) (right_mem_Icc.2 hr.2) hr.2]

lemma pot_neg (C : Cond F g p) (x : ℝ) : pot g (-x) = pot g x := by
  have h1 := intervalIntegral.integral_comp_neg (f := g) (a := x) (b := 0)
  rw [neg_zero] at h1
  change ∫ t in (0 : ℝ)..-x, g t = ∫ t in (0 : ℝ)..x, g t
  rw [← h1, intervalIntegral.integral_congr (g := fun t => -g t) fun t _ => C.g_odd t, intervalIntegral.integral_neg,
    intervalIntegral.integral_symm, neg_neg]

lemma pot_strictMono (C : Cond F g p) : StrictMonoOn (pot g) (Ici 0) :=
  strictMonoOn_of_deriv_pos (convex_Ici _) (fun t _ => (pot_deriv C t).continuousAt.continuousWithinAt) fun t ht => by
    rw [interior_Ici] at ht
    rw [(pot_deriv C t).deriv]; exact C.g_pos t ht

lemma pot_zero : pot g 0 = 0 := intervalIntegral.integral_same

lemma pot_abs (C : Cond F g p) (x : ℝ) : pot g |x| = pot g x := by
  rcases abs_choice x with h | h <;> rw [h]
  exact pot_neg C x

lemma pot_pos (C : Cond F g p) {x : ℝ} (hx : x ≠ 0) : 0 < pot g x := by
  rw [← pot_abs C, ← pot_zero (g := g)]
  exact pot_strictMono C self_mem_Ici (abs_nonneg x) (abs_pos.2 hx)

lemma pot_nonneg (C : Cond F g p) (x : ℝ) : 0 ≤ pot g x := by
  rcases eq_or_ne x 0 with rfl | h
  exacts [pot_zero.ge, (pot_pos C h).le]

/-- A monotone odd function that is constant outside `[-q, q]`. -/
lemma cutoff {q : ℝ} (hq : 0 < q) : ∃ χ w : ℝ → ℝ, Continuous w ∧ (∀ x, HasDerivAt χ (w x) x) ∧ (∀ x, 0 ≤ w x) ∧ (∀ x, q ≤ |x| → w x = 0) ∧
    (∀ x, 1 - |x| / q ≤ w x) ∧ (∀ x, 0 ≤ x → 0 ≤ χ x ∧ χ x ≤ q) ∧ ∀ x, χ (-x) = -χ x := by
  let w : ℝ → ℝ := fun x => max 0 (1 - |x| / q)
  have hw : Continuous w := by fun_prop
  let χ : ℝ → ℝ := fun x => ∫ t in (0 : ℝ)..x, w t
  have hd : ∀ x, HasDerivAt χ (w x) x := fun x => intervalIntegral.integral_hasDerivAt_right (hw.intervalIntegrable _ _)
    hw.aestronglyMeasurable.stronglyMeasurableAtFilter hw.continuousAt
  have hc : Continuous χ := continuous_iff_continuousAt.2 fun t => (hd t).continuousAt
  have h0 : χ 0 = 0 := intervalIntegral.integral_same
  have hz : ∀ x, q ≤ |x| → w x = 0 := fun x hx => max_eq_left (by rw [sub_nonpos, le_div_iff₀ hq]; linarith)
  have hn : ∀ x, 0 ≤ w x := fun x => le_max_left _ _
  have h1 : Monotone χ := monotone_of_deriv_nonneg (fun x => (hd x).differentiableAt) fun x => by rw [(hd x).deriv]; exact hn x
  have hd' : ∀ x, HasDerivAt (fun x => x - χ x) (1 - w x) x := fun x => (hasDerivAt_id x).sub (hd x)
  have h2 : Monotone fun x => x - χ x := monotone_of_deriv_nonneg
    (fun x => (hd' x).differentiableAt) fun x => by
      rw [(hd' x).deriv, sub_nonneg]
      exact max_le zero_le_one (by linarith [div_nonneg (abs_nonneg x) hq.le])
  have h3 : AntitoneOn χ (Ici q) := by
    refine antitoneOn_of_deriv_nonpos (convex_Ici _) hc.continuousOn (fun x _ => (hd x).differentiableAt.differentiableWithinAt)
      fun x hx => ?_
    rw [interior_Ici] at hx
    rw [(hd x).deriv, hz x ((le_of_lt hx).trans (le_abs_self x))]
  refine ⟨χ, w, hw, hd, hn, hz, fun x => le_max_right _ _, fun x hx => ⟨h0 ▸ h1 hx, ?_⟩, fun x => ?_⟩
  · have h4 : ∀ r, 0 ≤ r → r ≤ q → χ r ≤ q := fun r hr hr' => by
      have := h2 hr
      simp only [h0] at this; linarith
    rcases le_total x q with h | h
    · exact h4 x hx h
    · exact (h3 self_mem_Ici h h).trans (h4 q hq.le le_rfl)
  · have h1 := intervalIntegral.integral_comp_neg (f := w) (a := x) (b := 0)
    rw [neg_zero] at h1
    change ∫ t in (0 : ℝ)..-x, w t = -∫ t in (0 : ℝ)..x, w t
    rw [← h1, intervalIntegral.integral_congr (g := w) fun t _ => by simp [w], intervalIntegral.integral_symm]

/-- A solution on `[0, τ]`. -/
def OrbitOn (F g x y : ℝ → ℝ) (τ : ℝ) : Prop :=
  ∀ t ∈ Icc 0 τ, HasDerivAt x (y t - F (x t)) t ∧ HasDerivAt y (-g (x t)) t

set_option maxHeartbeats 1000000 in
/-- Solutions stay bounded for positive times. -/
lemma bound (C : Cond F g p) (a b : ℝ) : ∃ R, ∀ (τ : ℝ) (x y : ℝ → ℝ), OrbitOn F g x y τ → x 0 = a → y 0 = b →
    ∀ t ∈ Icc 0 τ, |x t| ≤ R ∧ |y t| ≤ R := by
  have hp := C.p_pos
  have hFc := C.F_diff.continuous
  have hgc := C.g_diff.continuous
  have hpc : Continuous (pot g) := continuous_iff_continuousAt.2 fun t => (pot_deriv C t).continuousAt
  let q := p + 2
  have hq : 0 < q := by change 0 < p + 2; linarith
  obtain ⟨χ, w, hwc, hχd, hw0, hwz, hwl, hχb, hχo⟩ := cutoff hq
  have hχc : Continuous χ := continuous_iff_continuousAt.2 fun t => (hχd t).continuousAt
  let a₀ := F (p + 1)
  have ha₀ : 0 < a₀ := C.F_pos _ (by linarith)
  let c := a₀ / q
  have hc : 0 < c := div_pos ha₀ hq
  have hcq : c * q = a₀ := div_mul_cancel₀ _ hq.ne'
  have hχa : ∀ x, 0 ≤ x → 0 ≤ c * χ x ∧ c * χ x ≤ a₀ := fun x hx =>
    ⟨mul_nonneg hc.le (hχb x hx).1, hcq ▸ mul_le_mul_of_nonneg_left (hχb x hx).2 hc.le⟩
  have hχabs : ∀ x, |c * χ x| ≤ a₀ := fun x => by
    rcases le_total 0 x with h | h
    · rw [abs_of_nonneg (hχa x h).1]; exact (hχa x h).2
    · have := hχa (-x) (by linarith)
      rw [hχo] at this
      rw [abs_le]; constructor <;> linarith [this.1, this.2]
  -- the derivative of the modified energy
  let W : ℝ → ℝ → ℝ := fun x y => (y - c * χ x) ^ 2 / 2 + pot g x
  let W' : ℝ → ℝ → ℝ := fun x y => -(g x * (F x - c * χ x)) - c * w x * ((y - c * χ x) * (y - F x))
  have hWd : ∀ (τ : ℝ) (x y : ℝ → ℝ), OrbitOn F g x y τ → ∀ t ∈ Icc 0 τ, HasDerivAt (fun t => W (x t) (y t)) (W' (x t) (y t)) t := by
    intro τ x y h t ht
    have h1 := (h t ht).1
    have h2 := (h t ht).2
    have h3 := (((h2.sub (((hχd (x t)).comp t h1).const_mul c)).pow 2).div_const 2).add ((pot_deriv C (x t)).comp t h1)
    refine h3.congr_deriv ?_
    change (2 : ℕ) * (y t - c * χ (x t)) ^ (2 - 1) * _ / 2 + _ = -(g (x t) * (F (x t) - c * χ (x t))) - c * w (x t) * ((y t - c * χ (x t)) * (y t - F (x t)))
    push_cast; ring
  -- the first term is nonpositive away from the strip
  have hterm : ∀ x, p + 1 ≤ |x| → 0 ≤ g x * (F x - c * χ x) := by
    have h1 : ∀ x, p + 1 ≤ x → 0 ≤ g x * (F x - c * χ x) := fun x hx => by
      refine mul_nonneg (C.g_pos x (by linarith)).le ?_
      have h2 := C.F_mono (show p ≤ p + 1 by linarith) (show p ≤ x by linarith) hx
      have h3 := (hχa x (by linarith)).2
      change a₀ ≤ F x at h2
      linarith
    intro x hx
    rcases abs_choice x with h | h
    · rw [h] at hx; exact h1 x hx
    · rw [h] at hx
      have := h1 (-x) hx
      rw [C.g_odd, C.F_odd, hχo] at this
      linarith
  obtain ⟨M₁, hM₁⟩ := (isCompact_Icc (a := -q) (b := q)).exists_bound_of_continuousOn hFc.continuousOn
  obtain ⟨M₂, hM₂⟩ := (isCompact_Icc (a := -q) (b := q)).exists_bound_of_continuousOn
    (f := fun x => g x * (F x - c * χ x)) (by fun_prop)
  have h0q : (0 : ℝ) ∈ Icc (-q) q := ⟨by linarith, hq.le⟩
  have hM₁0 : 0 ≤ M₁ := (norm_nonneg _).trans (hM₁ 0 h0q)
  have hM₂0 : 0 ≤ M₂ := (norm_nonneg _).trans (hM₂ 0 h0q)
  let δ := 1 / q
  have hδ : 0 < δ := div_pos one_pos hq
  let K := a₀ + M₁ + 1 + M₂ / (c * δ)
  have hKd : 0 ≤ M₂ / (c * δ) := div_nonneg hM₂0 (mul_pos hc hδ).le
  have hW'neg : ∀ x y, (q < |x| ∨ K < |y|) → W' x y ≤ 0 := by
    intro x y h
    rcases le_or_gt q |x| with hx | hx
    · change -(g x * (F x - c * χ x)) - c * w x * _ ≤ 0
      rw [hwz x hx, mul_zero, zero_mul, sub_zero, neg_nonpos]
      exact hterm x (by change p + 2 ≤ |x| at hx; linarith)
    have hy : K < |y| := h.resolve_left (not_lt.2 hx.le)
    have hxq : x ∈ Icc (-q) q := abs_le.1 hx.le
    have hF := abs_le.1 (hM₁ x hxq)
    have hX := abs_le.1 (hχabs x)
    have hprod : M₂ / (c * δ) ≤ (y - c * χ x) * (y - F x) := by
      have hK1 : a₀ + M₁ + 1 + M₂ / (c * δ) < |y| := hy
      rcases abs_choice y with h1 | h1
      · rw [h1] at hK1
        have e1 : 1 ≤ y - c * χ x := by linarith [hX.2]
        have e2 : M₂ / (c * δ) ≤ y - F x := by linarith [hF.2]
        nlinarith
      · rw [h1] at hK1
        have e1 : 1 ≤ -(y - c * χ x) := by linarith [hX.1]
        have e2 : M₂ / (c * δ) ≤ -(y - F x) := by linarith [hF.1]
        nlinarith
    change -(g x * (F x - c * χ x)) - c * w x * _ ≤ 0
    have hprod0 := hKd.trans hprod
    rcases le_or_gt (p + 1) |x| with hx1 | hx1
    · have := hterm x hx1
      have h2 := mul_nonneg (mul_nonneg hc.le (hw0 x)) hprod0
      linarith
    · have h2 : δ ≤ w x := by
        refine le_trans ?_ (hwl x)
        change 1 / q ≤ 1 - |x| / q
        rw [le_sub_iff_add_le, ← add_div, div_le_one hq]
        change 1 + |x| ≤ p + 2; linarith
      have h3 : M₂ ≤ c * w x * ((y - c * χ x) * (y - F x)) := by
        have h4 : M₂ = c * δ * (M₂ / (c * δ)) := (mul_div_cancel₀ _ (mul_pos hc hδ).ne').symm
        rw [h4]
        exact mul_le_mul (mul_le_mul_of_nonneg_left h2 hc.le) hprod hKd (mul_nonneg hc.le (hw0 x))
      have h5 := (abs_le.1 (hM₂ x hxq)).1
      linarith
  obtain ⟨L, hL⟩ := ((isCompact_Icc (a := -q) (b := q)).prod (isCompact_Icc (a := -K) (b := K))).exists_bound_of_continuousOn
    (f := fun z : ℝ × ℝ => W z.1 z.2) (by fun_prop)
  -- the bound of `y`
  let B := max (W a b) L
  have hB : 0 ≤ B := le_trans (add_nonneg (by positivity) (pot_nonneg C a)) (le_max_left _ _)
  let Y := a₀ + √(2 * B)
  have hY0 : 0 ≤ Y := add_nonneg ha₀.le (Real.sqrt_nonneg _)
  have hy : ∀ (τ : ℝ) (x y : ℝ → ℝ), OrbitOn F g x y τ → x 0 = a → y 0 = b → ∀ t ∈ Icc 0 τ, |y t| ≤ Y := by
    intro τ x y h hxa hyb t ht
    have h1 := barrier (hWd τ x y h) (L := L) (fun t ht hlt => hW'neg _ _ (by
      by_contra! hcon
      have := (le_abs_self _).trans (hL (x t, y t) ⟨abs_le.1 hcon.1, abs_le.1 hcon.2⟩)
      exact absurd hlt (not_lt.2 this))) t ht
    rw [hxa, hyb] at h1
    have h2 : (y t - c * χ (x t)) ^ 2 ≤ 2 * B := by
      have h3 : (y t - c * χ (x t)) ^ 2 / 2 + pot g (x t) ≤ B := h1
      linarith [pot_nonneg C (x t)]
    have h3 := Real.abs_le_sqrt h2
    have h4 : |y t| ≤ |y t - c * χ (x t)| + |c * χ (x t)| := by
      have := abs_add_le (y t - c * χ (x t)) (c * χ (x t)); rwa [sub_add_cancel] at this
    change _ ≤ a₀ + _
    linarith [hχabs (x t)]
  -- the bound of `x`
  obtain ⟨X₀, hX₀⟩ := (tendsto_atTop_atTop.1 C.F_top) Y
  let X := max |a| X₀
  have hx : ∀ (τ : ℝ) (x y : ℝ → ℝ), OrbitOn F g x y τ → |x 0| ≤ |a| → (∀ t ∈ Icc 0 τ, |y t| ≤ Y) → ∀ t ∈ Icc 0 τ, x t ≤ X := by
    intro τ x y h hxa hyb t ht
    refine (barrier (fun t ht => (h t ht).1) (L := X₀) (fun t ht hlt => ?_) t ht).trans
      (max_le_max ((le_abs_self _).trans hxa) le_rfl)
    linarith [hX₀ (x t) hlt.le, (abs_le.1 (hyb t ht)).2]
  refine ⟨max X Y, fun τ x y h hxa hyb t ht => ⟨(abs_le.2 ⟨?_, ?_⟩).trans (le_max_left _ _), (hy τ x y h hxa hyb t ht).trans (le_max_right _ _)⟩⟩
  · have h1 : OrbitOn F g (fun t => -x t) (fun t => -y t) τ := fun t ht => by
      constructor
      · exact (h t ht).1.neg.congr_deriv (by rw [C.F_odd]; ring)
      · exact (h t ht).2.neg.congr_deriv (by rw [C.g_odd])
    have := hx τ _ _ h1 (by rw [abs_neg, hxa]) (fun t ht => by rw [abs_neg]; exact hy τ x y h hxa hyb t ht) t ht
    linarith
  · exact hx τ x y h (by rw [hxa]) (hy τ x y h hxa hyb) t ht

/-- Solutions stay away from the equilibrium. -/
lemma away (C : Cond F g p) {τ : ℝ} {x y : ℝ → ℝ} (h : OrbitOn F g x y τ) : ∀ t ∈ Icc 0 τ,
    min (y 0 ^ 2 / 2 + pot g (x 0)) (pot g p) ≤ y t ^ 2 / 2 + pot g (x t) := by
  have hd : ∀ t ∈ Icc 0 τ, HasDerivAt (fun t => -(y t ^ 2 / 2 + pot g (x t))) (g (x t) * F (x t)) t := fun t ht => by
    refine ((((h t ht).2.pow 2).div_const 2).add ((pot_deriv C (x t)).comp t (h t ht).1)).neg.congr_deriv ?_
    push_cast; ring
  have hsign : ∀ x, |x| < p → g x * F x ≤ 0 := by
    have h1 : ∀ x, 0 ≤ x → x < p → g x * F x ≤ 0 := fun x hx hxp => by
      rcases hx.eq_or_lt with rfl | h0
      · rw [C.F_zero, mul_zero]
      · exact (mul_neg_of_pos_of_neg (C.g_pos x h0) (C.F_neg x ⟨h0, hxp⟩)).le
    intro x hx
    rcases abs_choice x with h2 | h2
    · rw [h2] at hx; exact h1 x (by rw [← h2]; exact abs_nonneg x) hx
    · rw [h2] at hx
      have := h1 (-x) (by rw [← h2]; exact abs_nonneg x) hx
      rwa [C.g_odd, C.F_odd, neg_mul_neg] at this
  intro t ht
  have h1 := barrier hd (L := -pot g p) (fun t ht hlt => hsign _ (by
    by_contra! hcon
    have h2 := (pot_strictMono C).monotoneOn C.p_pos.le (abs_nonneg (x t)) hcon
    rw [pot_abs C] at h2
    nlinarith [sq_nonneg (y t)])) t ht
  rcases max_choice (-(y 0 ^ 2 / 2 + pot g (x 0))) (-pot g p) with h2 | h2
  · rw [h2] at h1; exact (min_le_left _ _).trans (by linarith)
  · rw [h2] at h1; exact (min_le_right _ _).trans (by linarith)

/-! ## Convergence to the limit cycle -/

lemma re_im_deriv {γ : ℝ → ℂ} {t : ℝ} (h : HasDerivAt γ (field F g (γ t)) t) :
    HasDerivAt (fun t => (γ t).re) ((γ t).im - F (γ t).re) t ∧ HasDerivAt (fun t => (γ t).im) (-g (γ t).re) t :=
  ⟨(Complex.reCLM.hasFDerivAt.comp_hasDerivAt t h), (Complex.imCLM.hasFDerivAt.comp_hasDerivAt t h)⟩

lemma field_ne (C : Cond F g p) {z : ℂ} (hz : z ≠ 0) : field F g z ≠ 0 := by
  intro h
  have h1 : z.im - F z.re = 0 := congrArg Complex.re h
  have h2 : -g z.re = 0 := congrArg Complex.im h
  have h3 : z.re = 0 := by
    rcases lt_trichotomy z.re 0 with h4 | h4 | h4
    · have := C.g_pos (-z.re) (by linarith); rw [C.g_odd] at this; linarith
    · exact h4
    · have := C.g_pos z.re h4; linarith
  rw [h3, C.F_zero, sub_zero] at h1
  exact hz (Complex.ext h3 h1)

/-- Every solution other than the equilibrium exists for all positive times and approaches a periodic orbit. -/
lemma attracted (C : Cond F g p) {z : ℂ} (hz : z ≠ 0) {J : Set ℝ} {γ : ℝ → ℂ} (hγ : AMax (field F g) univ 0 z J γ) :
    Ici 0 ⊆ J ∧ ∃ (x y : ℝ → ℝ) (T : ℝ), 0 < T ∧ Orbit F g x y ∧ Function.Periodic x T ∧ Function.Periodic y T ∧
      InjOn (fun t => (x t, y t)) (Ico 0 T) ∧ (∀ t, x t = 0 → y t ≠ 0) ∧
      Tendsto (fun t => Metric.infDist (γ t) (range fun t => (⟨x t, y t⟩ : ℂ))) atTop (𝓝 0) := by
  have hf : ContDiffOn ℝ 1 (field F g) univ := (contDiff_field C).contDiffOn
  obtain ⟨R, hR⟩ := bound C z.re z.im
  have hon : ∀ τ ∈ J, OrbitOn F g (fun t => (γ t).re) (fun t => (γ t).im) τ := fun τ hτ t ht =>
    re_im_deriv (hγ.1.deriv t (hγ.1.conn.out hγ.1.mem hτ ht))
  have hinit : γ 0 = z := hγ.1.init
  have hK : IsCompact (Icc (-R) R ×ℂ Icc (-R) R) := isCompact_Icc.reProdIm isCompact_Icc
  have hstay : ∀ t ∈ J, 0 ≤ t → γ t ∈ Icc (-R) R ×ℂ Icc (-R) R := fun t ht h0 => by
    have := hR t _ _ (hon t ht) (by rw [hinit]) (by rw [hinit]) t ⟨h0, le_rfl⟩
    exact Complex.mem_reProdIm.2 ⟨abs_le.1 this.1, abs_le.1 this.2⟩
  have hJ : Ici 0 ⊆ J := global_of_compact (Field.of_contDiffOn isOpen_univ hf) hγ hK (subset_univ _) hstay
  let E : ℂ → ℝ := fun w => w.im ^ 2 / 2 + pot g w.re
  have hEc : Continuous E := by
    have hpc : Continuous (pot g) := continuous_iff_continuousAt.2 fun t => (pot_deriv C t).continuousAt
    exact ((Complex.continuous_im.pow 2).div_const 2).add (hpc.comp Complex.continuous_re)
  have hE0 : E 0 = 0 := by simp [E, pot_zero]
  have hEpos : ∀ w ≠ 0, 0 < E w := fun w hw => by
    by_cases h : w.re = 0
    · have h1 : w.im ≠ 0 := fun h1 => hw (Complex.ext h h1)
      exact add_pos_of_pos_of_nonneg (by positivity) (pot_nonneg C _)
    · exact add_pos_of_nonneg_of_pos (by positivity) (pot_pos C h)
  have hm : 0 < min (E z) (pot g p) := lt_min (hEpos z hz) (pot_pos C C.p_pos.ne')
  have haway : ∀ t, 0 ≤ t → min (E z) (pot g p) ≤ E (γ t) := fun t ht => by
    have := away C (hon t (hJ ht)) t ⟨ht, le_rfl⟩
    rwa [hinit] at this
  have h0 : ∀ q ∈ PoincareBendixson.omegaSet γ, field F g q ≠ 0 := fun q hq => field_ne C fun h => by
    have h1 : E q < min (E z) (pot g p) := by rw [h, hE0]; exact hm
    have h2 := (MapClusterPt.frequently hq (hEc.continuousAt.eventually (gt_mem_nhds h1))).and_eventually (eventually_ge_atTop 0)
    obtain ⟨t, ht, ht0⟩ := h2.exists
    exact absurd ht (not_lt.2 (haway t ht0))
  obtain ⟨η, T, hT, hper, hinj, hη, hω⟩ := PoincareBendixson.limit_cycle isOpen_univ hf hγ hK (subset_univ _) hstay h0
  have e : (fun t => (⟨(η t).re, (η t).im⟩ : ℂ)) = η := rfl
  refine ⟨hJ, fun t => (η t).re, fun t => (η t).im, T, hT, fun t => re_im_deriv (hη t).2, fun t => by simp only [hper t],
    fun t => by simp only [hper t], fun s hs t ht h => hinj hs ht (Complex.ext (congrArg Prod.fst h) (congrArg Prod.snd h)),
    fun t h1 h2 => (hη t).1 ?_, ?_⟩
  · have h3 : η t = 0 := Complex.ext h1 h2
    rw [h3]; apply Complex.ext
    · change (0 : ℂ).im - F (0 : ℂ).re = 0; rw [Complex.zero_re, Complex.zero_im, C.F_zero, sub_zero]
    · change -g (0 : ℂ).re = 0; rw [Complex.zero_re, C.g_zero, neg_zero]
  · rw [e, ← hω]
    rw [Metric.tendsto_atTop]
    by_contra! hcon
    obtain ⟨ε, hε, hcon⟩ := hcon
    have hfreq : ∃ᶠ t in atTop, γ t ∈ (Icc (-R) R ×ℂ Icc (-R) R) ∩ {w | ε ≤ Metric.infDist w (PoincareBendixson.omegaSet γ)} := by
      rw [frequently_atTop]
      intro N
      obtain ⟨t, ht, h1⟩ := hcon (max N 0)
      refine ⟨t, (le_max_left _ _).trans ht, hstay t (hJ ((le_max_right _ _).trans ht)) ((le_max_right _ _).trans ht), ?_⟩
      rwa [Real.dist_eq, sub_zero, abs_of_nonneg Metric.infDist_nonneg] at h1
    obtain ⟨q, hq, hq'⟩ := (hK.inter_right (isClosed_le continuous_const (Metric.continuous_infDist_pt _))).exists_mapClusterPt_of_frequently hfreq
    have h1 : ε ≤ Metric.infDist q (PoincareBendixson.omegaSet γ) := hq.2
    rw [Metric.infDist_zero_of_mem (show q ∈ PoincareBendixson.omegaSet γ from hq')] at h1
    linarith

/-! ## The cycle surrounds the origin -/

set_option maxHeartbeats 1000000 in
lemma surrounds (C : Cond F g p) {x y : ℝ → ℝ} (h : Orbit F g x y) {T : ℝ} (hT : 0 < T) (hpx : Function.Periodic x T)
    (hpy : Function.Periodic y T) (hne : ∀ t, x t = 0 → y t ≠ 0) : ∃ B, ∀ S : Set (ℝ × ℝ), IsPreconnected S → (0, 0) ∈ S →
      Disjoint S (range fun t => (x t, y t)) → ∀ z ∈ S, |z.1| ≤ B ∧ |z.2| ≤ B := by
  obtain ⟨M, s, e, A⟩ := exists_symm_arc C h hT hpx hpy hne
  obtain ⟨α, u, l, G⟩ := A.exists_graphs C
  -- the orbit is symmetric
  obtain ⟨c, hc⟩ := periodic_unique C h (h.mirror C) hT hT hpx hpy (fun t => by change -x (t + T) = -x t; rw [hpx])
    (fun t => by change -y (t + T) = -y t; rw [hpy]) hne (fun t ht => neg_ne_zero.2 (hne t (neg_eq_zero.1 ht)))
  have hsymm : ∀ r η, (r, η) ∈ range (fun t => (x t, y t)) → (-r, -η) ∈ range (fun t => (x t, y t)) := by
    rintro r η ⟨t, ht⟩
    have h1 : x t = r := congrArg Prod.fst ht
    have h2 : y t = η := congrArg Prod.snd ht
    refine ⟨t + c, Prod.ext ?_ ?_⟩
    · change x (t + c) = -r; rw [← (hc t).1, h1]
    · change y (t + c) = -η; rw [← (hc t).2, h2]
  have hα := G.pos
  let pr : ℝ → ℝ := fun r => max 0 (min r α)
  have hpr : Continuous pr := by fun_prop
  have hprm : ∀ r, pr r ∈ Icc 0 α := fun r => ⟨le_max_left _ _, max_le hα.le (min_le_right _ _)⟩
  have hprid : ∀ r ∈ Icc 0 α, pr r = r := fun r hr => by
    change max 0 (min r α) = r; rw [min_eq_left hr.2, max_eq_right hr.1]
  let U : ℝ → ℝ := fun r => if 0 ≤ r then u (pr r) else -l (pr (-r))
  have hpr0 : pr 0 = 0 := hprid 0 (left_mem_Icc.2 hα.le)
  have hU : Continuous U := by
    refine Continuous.if_le (G.u_cont.comp_continuous hpr hprm) (G.l_cont.comp_continuous (hpr.comp continuous_neg) fun r => hprm (-r)).neg
      continuous_const continuous_id fun r hr => ?_
    have hr : 0 = r := hr
    rw [← hr, neg_zero, hpr0, G.u_zero, G.l_zero, neg_neg]
  have hU1 : ∀ r, 0 ≤ r → U r = u (pr r) := fun r hr => if_pos hr
  have hU2 : ∀ r, r ≤ 0 → U r = -l (pr (-r)) := fun r hr => by
    rcases hr.eq_or_lt with rfl | h1
    · rw [hU1 0 le_rfl, neg_zero, hpr0, G.u_zero, G.l_zero, neg_neg]
    · exact if_neg (not_le.2 h1)
  have hmemU : ∀ r ∈ Icc (-α) α, (r, U r) ∈ range fun t => (x t, y t) := fun r hr => by
    rcases le_total 0 r with h0 | h0
    · rw [hU1 r h0, hprid r ⟨h0, hr.2⟩]
      obtain ⟨t, -, h1, h2⟩ := G.u_mem r ⟨h0, hr.2⟩
      exact ⟨t, Prod.ext h1 h2⟩
    · rw [hU2 r h0, hprid (-r) ⟨by linarith, by linarith [hr.1]⟩]
      obtain ⟨t, -, h1, h2⟩ := G.l_mem (-r) ⟨by linarith, by linarith [hr.1]⟩
      have := hsymm (-r) (l (-r)) ⟨t, Prod.ext h1 h2⟩
      rwa [neg_neg] at this
  have hmemL : ∀ r ∈ Icc (-α) α, (r, -U (-r)) ∈ range fun t => (x t, y t) := fun r hr => by
    have := hsymm _ _ (hmemU (-r) ⟨by linarith [hr.2], by linarith [hr.1]⟩)
    rwa [neg_neg] at this
  have hend : U α = -U (-α) ∧ U (-α) = -U (- -α) := by
    have h1 : U α = F α := by rw [hU1 α hα.le, hprid α (right_mem_Icc.2 hα.le), G.u_top]
    have h2 : U (-α) = -F α := by rw [hU2 (-α) (by linarith), neg_neg, hprid α (right_mem_Icc.2 hα.le), G.l_top]
    rw [neg_neg, h1, h2, neg_neg]; exact ⟨rfl, rfl⟩
  let I : Set (ℝ × ℝ) := {z | |z.1| < α ∧ -U (-z.1) < z.2 ∧ z.2 < U z.1}
  let O : Set (ℝ × ℝ) := {z | α < |z.1| ∨ z.2 < -U (-z.1) ∨ U z.1 < z.2}
  have c1 : Continuous fun z : ℝ × ℝ => |z.1| := by fun_prop
  have c2 : Continuous fun z : ℝ × ℝ => -U (-z.1) := (hU.comp (continuous_fst.neg)).neg
  have c3 : Continuous fun z : ℝ × ℝ => U z.1 := hU.comp continuous_fst
  have hI : IsOpen I := (isOpen_lt c1 continuous_const).inter ((isOpen_lt c2 continuous_snd).inter (isOpen_lt continuous_snd c3))
  have hO : IsOpen O := (isOpen_lt continuous_const c1).union ((isOpen_lt continuous_snd c2).union (isOpen_lt c3 continuous_snd))
  obtain ⟨B, hB⟩ := (isCompact_Icc (a := -α) (b := α)).exists_bound_of_continuousOn hU.continuousOn
  refine ⟨max α B, fun S hS h0 hdis z hz => ?_⟩
  have hcov : S ⊆ I ∪ O := fun w hw => by
    by_contra hcon
    simp only [I, O, mem_union, mem_ofPred_eq, not_or, not_and, not_lt] at hcon
    obtain ⟨h1, h2, h3, h4⟩ := hcon
    have hw1 : w.1 ∈ Icc (-α) α := abs_le.1 h2
    refine disjoint_left.1 hdis hw ?_
    have hw2 : w = (w.1, w.2) := rfl
    rw [hw2]
    rcases h2.eq_or_lt with h5 | h5
    · have h6 : U w.1 = -U (-w.1) := by
        rcases abs_choice w.1 with h7 | h7
        · rw [show w.1 = α from h7.symm.trans h5]; exact hend.1
        · rw [show w.1 = -α by linarith]; exact hend.2
      rw [show w.2 = U w.1 by linarith]; exact hmemU _ hw1
    · rcases h3.eq_or_lt with h6 | h6
      · rw [← h6]; exact hmemL _ hw1
      · rw [show w.2 = U w.1 from le_antisymm h4 (h1 h5 h6)]; exact hmemU _ hw1
  have hSI : S ⊆ I := by
    refine hS.subset_left_of_subset_union hI hO (disjoint_left.2 fun w h1 h2 => ?_) hcov ⟨(0, 0), h0, ?_⟩
    · rcases h2 with h2 | h2 | h2
      · exact lt_asymm h1.1 h2
      · exact lt_asymm h1.2.1 h2
      · exact lt_asymm h1.2.2 h2
    · have h1 : U 0 = M := by rw [hU1 0 le_rfl, hpr0, G.u_zero]
      refine ⟨by simpa using hα, ?_, ?_⟩
      · change -U (-0) < 0; rw [neg_zero, h1]; linarith [A.a_pos]
      · change 0 < U 0; rw [h1]; exact A.a_pos
  obtain ⟨h1, h2, h3⟩ := hSI hz
  have h4 := abs_le.1 h1.le
  refine ⟨h1.le.trans (le_max_left _ _), (abs_le.2 ⟨?_, ?_⟩).trans (le_max_right _ _)⟩
  · have := (abs_le.1 (hB (-z.1) ⟨by linarith [h4.2], by linarith [h4.1]⟩)).2; linarith
  · have := (abs_le.1 (hB z.1 h4)).2; linarith

/-! ## Liénard's equation -/

/-- `x` is a solution with velocity `v` of Liénard's equation `x'' + f(x) x' + g(x) = 0` on the set `I` of times. -/
def IsSolution (f g x v : ℝ → ℝ) (I : Set ℝ) : Prop :=
  ∀ t ∈ I, HasDerivAt x (v t) t ∧ HasDerivAt v (-(f (x t) * v t) - g (x t)) t

variable {f : ℝ → ℝ}

lemma toPlane (hf : ∀ x, HasDerivAt F (f x) x) {x v : ℝ → ℝ} {t : ℝ} (h1 : HasDerivAt x (v t) t)
    (h2 : HasDerivAt v (-(f (x t) * v t) - g (x t)) t) :
    HasDerivAt x ((v t + F (x t)) - F (x t)) t ∧ HasDerivAt (fun t => v t + F (x t)) (-g (x t)) t :=
  ⟨by rwa [add_sub_cancel_right], (h2.add ((hf (x t)).comp t h1)).congr_deriv (by ring)⟩

lemma fromPlane (hf : ∀ x, HasDerivAt F (f x) x) {x y : ℝ → ℝ} {t : ℝ} (h1 : HasDerivAt x (y t - F (x t)) t)
    (h2 : HasDerivAt y (-g (x t)) t) :
    HasDerivAt x (y t - F (x t)) t ∧ HasDerivAt (fun t => y t - F (x t)) (-(f (x t) * (y t - F (x t))) - g (x t)) t :=
  ⟨h1, (h2.sub ((hf (x t)).comp t h1)).congr_deriv (by ring)⟩

/-- Q2500406, **Liénard's theorem**: let `f` be continuous and even, `g` continuously differentiable and odd with `g(x) > 0` for
`x > 0`, and let `F(x) = ∫₀ˣ f`. Assume that `F` is negative on `(0, p)`, positive and monotone on `(p, ∞)` for some `p > 0`
(so that `p` is its only positive zero) and that `F(x) → ∞` for `x → ∞`. Then `x'' + f(x) x' + g(x) = 0` has a limit cycle
in the phase plane of the points `(x, x')` that is
* a simple closed orbit (the points `(x(t), v(t))`, `0 ≤ t < T`, are distinct, and `(x, v)` has the period `T`);
* around the origin: it does not pass through the origin, and a connected set that contains the origin and does not meet the cycle is bounded;
* unique: each periodic solution other than `x = 0` is a translate in time of this one;
* stable: each solution for `t > 0` other than `x = 0` approaches the cycle for `t → ∞`. Moreover the solution exists
for all `t ≥ 0` for arbitrary initial values. -/
theorem lienard (hf : Continuous f) (hg : ContDiff ℝ 1 g) (hfe : ∀ x, f (-x) = f x) (hgo : ∀ x, g (-x) = -g x)
    (hgp : ∀ x, 0 < x → 0 < g x) (hp : 0 < p) (hF1 : ∀ x ∈ Ioo 0 p, ∫ s in (0 : ℝ)..x, f s < 0)
    (hF2 : ∀ x, p < x → 0 < ∫ s in (0 : ℝ)..x, f s) (hF3 : MonotoneOn (fun x => ∫ s in (0 : ℝ)..x, f s) (Ioi p))
    (hF4 : Tendsto (fun x => ∫ s in (0 : ℝ)..x, f s) atTop atTop) :
    ∃ (x v : ℝ → ℝ) (T : ℝ), 0 < T ∧ IsSolution f g x v univ ∧
      Function.Periodic x T ∧ Function.Periodic v T ∧ InjOn (fun t => (x t, v t)) (Ico 0 T) ∧
      (∀ t, (x t, v t) ≠ (0, 0)) ∧ (∀ S : Set (ℝ × ℝ), IsPreconnected S → (0, 0) ∈ S → Disjoint S (range fun t => (x t, v t)) → Bornology.IsBounded S) ∧
      (∀ (x₁ v₁ : ℝ → ℝ) (T₁ : ℝ), 0 < T₁ → IsSolution f g x₁ v₁ univ → Function.Periodic x₁ T₁ → (∃ t, x₁ t ≠ 0) →
        ∃ c, ∀ t, x₁ t = x (t + c)) ∧
      (∀ x₁ v₁ : ℝ → ℝ, IsSolution f g x₁ v₁ (Ioi 0) → (∃ t > 0, x₁ t ≠ 0) →
        Tendsto (fun t => Metric.infDist (x₁ t, v₁ t) (range fun t => (x t, v t))) atTop (𝓝 0)) ∧
      ∀ a b : ℝ, ∃ x₁ v₁ : ℝ → ℝ, IsSolution f g x₁ v₁ (Ici 0) ∧ x₁ 0 = a ∧ v₁ 0 = b := by
  let F : ℝ → ℝ := fun x => ∫ s in (0 : ℝ)..x, f s
  have hFd : ∀ x, HasDerivAt F (f x) x := fun x => intervalIntegral.integral_hasDerivAt_right (hf.intervalIntegrable _ _)
    hf.aestronglyMeasurable.stronglyMeasurableAtFilter hf.continuousAt
  have hFc : Continuous F := continuous_iff_continuousAt.2 fun t => (hFd t).continuousAt
  have hFp : 0 ≤ F p := by
    refine ge_of_tendsto (hFc.continuousAt.tendsto.mono_left nhdsWithin_le_nhds : Tendsto F (𝓝[>] p) _) ?_
    filter_upwards [self_mem_nhdsWithin] with x hx using (hF2 x hx).le
  have hFp' : F p ≤ 0 := by
    refine le_of_tendsto (hFc.continuousAt.tendsto.mono_left nhdsWithin_le_nhds : Tendsto F (𝓝[<] p) _) ?_
    filter_upwards [Ioo_mem_nhdsLT hp] with x hx using (hF1 x hx).le
  have C : Cond F g p :=
    { F_diff := contDiff_one_iff_deriv.2 ⟨fun x => (hFd x).differentiableAt, by
        rw [show deriv F = f from funext fun x => (hFd x).deriv]; exact hf⟩
      g_diff := hg
      F_odd := fun x => by
        have h1 := intervalIntegral.integral_comp_neg (f := f) (a := x) (b := 0)
        rw [neg_zero] at h1
        change ∫ t in (0 : ℝ)..-x, f t = -∫ t in (0 : ℝ)..x, f t
        rw [← h1, intervalIntegral.integral_congr (g := f) fun t _ => hfe t, intervalIntegral.integral_symm]
      g_odd := hgo
      g_pos := hgp
      p_pos := hp
      F_neg := hF1
      F_pos := hF2
      F_mono := fun a ha b hb hab => by
        rcases (show p ≤ a from ha).eq_or_lt with h1 | h1
        · rw [← h1]
          rcases (show p ≤ b from hb).eq_or_lt with h2 | h2
          · rw [← h2]
          · exact hFp'.trans (hF2 b h2).le
        · exact hF3 h1 (h1.trans_le hab) hab
      F_top := hF4 }
  have hField : Field (fun _ => field F g) (univ ×ˢ univ) := Field.of_contDiffOn isOpen_univ (contDiff_field C).contDiffOn
  have hmax : ∀ z : ℂ, ∃ J γ, AMax (field F g) univ 0 z J γ := fun z => exists_maximal hField ⟨trivial, trivial⟩
  have hzero : Orbit F g (fun _ => 0) fun _ => 0 := fun t => by
    constructor
    · simpa only [C.F_zero, sub_zero] using hasDerivAt_const t (0 : ℝ)
    · simpa only [C.g_zero, neg_zero] using hasDerivAt_const t (0 : ℝ)
  obtain ⟨J₀, γ₀, hγ₀⟩ := hmax Complex.I
  obtain ⟨-, x, y, T, hT, hxy, hpx, hpy, hinj, hne, -⟩ := attracted C Complex.I_ne_zero hγ₀
  have hxc : Continuous x := continuous_iff_continuousAt.2 fun t => (hxy t).1.continuousAt
  have hyc : Continuous y := continuous_iff_continuousAt.2 fun t => (hxy t).2.continuousAt
  refine ⟨x, fun t => y t - F (x t), T, hT, fun t _ => fromPlane hFd (hxy t).1 (hxy t).2, hpx,
    fun t => by simp only [hpx t, hpy t], fun s hs t ht h => hinj hs ht ?_, fun t h => ?_, ?_, ?_, ?_, ?_⟩
  · have h1 : x s = x t := congrArg Prod.fst h
    have h2 : y s - F (x s) = y t - F (x t) := congrArg Prod.snd h
    refine Prod.ext h1 ?_
    change y s = y t
    rw [h1] at h2; linarith
  · have h1 : x t = 0 := congrArg Prod.fst h
    have h2 : y t - F (x t) = 0 := congrArg Prod.snd h
    rw [h1, C.F_zero, sub_zero] at h2
    exact hne t h1 h2
  -- around the origin
  · intro S hS h0 hdis
    obtain ⟨B, hB⟩ := surrounds C hxy hT hpx hpy hne
    have hΦ : Continuous fun z : ℝ × ℝ => (z.1, z.2 + F z.1) := by fun_prop
    have h1 := hB ((fun z : ℝ × ℝ => (z.1, z.2 + F z.1)) '' S) (hS.image _ hΦ.continuousOn)
      ⟨(0, 0), h0, by simp [C.F_zero]⟩ (by
        rw [disjoint_left]
        rintro _ ⟨z, hz, rfl⟩ ⟨t, ht⟩
        have h2 : x t = z.1 := congrArg Prod.fst ht
        have h3 : y t = z.2 + F z.1 := congrArg Prod.snd ht
        exact disjoint_left.1 hdis hz ⟨t, Prod.ext h2 (by change y t - F (x t) = z.2; rw [h2, h3]; ring)⟩)
    have hK : IsCompact ((fun z : ℝ × ℝ => (z.1, z.2 - F z.1)) '' (Icc (-B) B ×ˢ Icc (-B) B)) :=
      (isCompact_Icc.prod isCompact_Icc).image (by fun_prop)
    refine hK.isBounded.subset fun z hz => ?_
    have h2 := h1 _ ⟨z, hz, rfl⟩
    exact ⟨(z.1, z.2 + F z.1), ⟨abs_le.1 h2.1, abs_le.1 h2.2⟩, Prod.ext rfl (by simp)⟩
  -- uniqueness
  · rintro x₁ v₁ T₁ hT₁ h₁ hp₁ ⟨t₁, ht₁⟩
    have hv₁ : Function.Periodic v₁ T₁ := fun t => by
      have h2 := (h₁ (t + T₁) trivial).1.comp_add_const t T₁
      rw [show (fun t => x₁ (t + T₁)) = x₁ from funext hp₁] at h2
      exact h2.unique (h₁ t trivial).1
    have ho : Orbit F g x₁ fun t => v₁ t + F (x₁ t) := fun t => toPlane hFd (h₁ t trivial).1 (h₁ t trivial).2
    obtain ⟨c, hc⟩ := periodic_unique C hxy ho hT hT₁ hpx hpy hp₁ (fun t => by simp only [hp₁ t, hv₁ t]) hne fun t h2 h3 => ht₁ (by
      have h4 := (hzero.eq_shift C ho (t₁ := 0) (t₂ := t) h2.symm h3.symm (t₁ - t)).1
      rwa [add_sub_cancel] at h4)
    exact ⟨c, fun t => (hc t).1⟩
  -- stability
  · rintro x₁ v₁ h₁ ⟨t₁, ht₁, hxt₁⟩
    have hsol : ∀ t ∈ Ioi (-1 : ℝ), HasDerivAt (fun t => (⟨x₁ (t + 1), v₁ (t + 1) + F (x₁ (t + 1))⟩ : ℂ))
        (field F g ⟨x₁ (t + 1), v₁ (t + 1) + F (x₁ (t + 1))⟩) t := fun t ht => by
      have h2 := h₁ (t + 1) (by have : -1 < t := ht; change 0 < t + 1; linarith)
      have h3 := toPlane hFd h2.1 h2.2
      exact hasDerivAt_mk (h3.1.comp_add_const t 1) (h3.2.comp_add_const t 1)
    have hSol : Sol (fun _ => field F g) (univ ×ˢ univ) 0 (⟨x₁ (0 + 1), v₁ (0 + 1) + F (x₁ (0 + 1))⟩ : ℂ) (Ioi (-1))
        fun t => ⟨x₁ (t + 1), v₁ (t + 1) + F (x₁ (t + 1))⟩ :=
      { isOpen := isOpen_Ioi
        conn := ordConnected_Ioi
        mem := by change (-1 : ℝ) < 0; norm_num
        init := rfl
        graph := fun _ _ => ⟨trivial, trivial⟩
        deriv := hsol }
    have hz : (⟨x₁ (0 + 1), v₁ (0 + 1) + F (x₁ (0 + 1))⟩ : ℂ) ≠ 0 := fun h0 => hxt₁ (by
      have h2 : Sol (fun _ => field F g) (univ ×ˢ univ) 0 (⟨x₁ (0 + 1), v₁ (0 + 1) + F (x₁ (0 + 1))⟩ : ℂ) univ fun _ => (⟨0, 0⟩ : ℂ) :=
        { isOpen := isOpen_univ
          conn := ordConnected_univ
          mem := trivial
          init := by rw [h0]; rfl
          graph := fun _ _ => ⟨trivial, trivial⟩
          deriv := fun t _ => hasDerivAt_mk (hzero t).1 (hzero t).2 }
      have h3 := hSol.eqOn hField h2 (x := t₁ - 1) ⟨by change -1 < t₁ - 1; linarith, trivial⟩
      have h4 : x₁ (t₁ - 1 + 1) = 0 := congrArg Complex.re h3
      rwa [sub_add_cancel] at h4)
    obtain ⟨J, γ, hγ⟩ := hmax (⟨x₁ (0 + 1), v₁ (0 + 1) + F (x₁ (0 + 1))⟩ : ℂ)
    obtain ⟨-, heq⟩ := hγ.2 _ _ hSol
    obtain ⟨-, x₂, y₂, T₂, hT₂, h₂, hpx₂, hpy₂, -, hne₂, hlim⟩ := attracted C hz hγ
    obtain ⟨c, hc⟩ := periodic_unique C hxy h₂ hT hT₂ hpx hpy hpx₂ hpy₂ hne hne₂
    have hrange : (range fun t => (⟨x₂ t, y₂ t⟩ : ℂ)) = range fun t => (⟨x t, y t⟩ : ℂ) := by
      ext w; constructor
      · rintro ⟨t, rfl⟩; exact ⟨t + c, by simp only [(hc t).1, (hc t).2]⟩
      · rintro ⟨t, rfl⟩; exact ⟨t - c, by simp only [(hc (t - c)).1, (hc (t - c)).2, sub_add_cancel]⟩
    rw [hrange] at hlim
    have hcyc : Continuous fun t => (⟨x t, y t⟩ : ℂ) := continuous_iff_continuousAt.2 fun t =>
      (hasDerivAt_mk (hxy t).1 (hxy t).2).continuousAt
    have hKc : IsCompact (range fun t => (⟨x t, y t⟩ : ℂ)) :=
      Function.Periodic.compact_of_continuous (c := T) (fun t => by simp only [hpx t, hpy t]) hT.ne' hcyc
    have hΨ : Continuous fun w : ℂ => (w.re, w.im - F w.re) := by fun_prop
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨δ, hδ, hsub⟩ := hKc.exists_thickening_subset_open
      ((Metric.isOpen_thickening (δ := ε) (E := range fun t => (x t, y t - F (x t)))).preimage hΨ) (by
        rintro _ ⟨t, rfl⟩
        exact Metric.self_subset_thickening hε _ ⟨t, rfl⟩)
    obtain ⟨N, hN⟩ := (Metric.tendsto_atTop.1 hlim) δ hδ
    refine ⟨max N 0 + 1, fun t ht => ?_⟩
    have h3 := hN (t - 1) (by linarith [le_max_left N 0])
    have h4 : γ (t - 1) = ⟨x₁ t, v₁ t + F (x₁ t)⟩ := by
      have := heq (show t - 1 ∈ Ioi (-1 : ℝ) by change -1 < t - 1; linarith [le_max_right N 0])
      simp only [sub_add_cancel] at this
      exact this.symm
    rw [Real.dist_eq, sub_zero, abs_of_nonneg Metric.infDist_nonneg, h4] at h3
    have h5 := hsub ((Metric.mem_thickening_iff_infDist_lt (range_nonempty _)).2 h3)
    have h6 := (Metric.mem_thickening_iff_infDist_lt (range_nonempty _)).1 h5
    rw [Real.dist_eq, sub_zero, abs_of_nonneg Metric.infDist_nonneg]
    simpa only [add_sub_cancel_right] using h6
  -- global existence
  · intro a b
    by_cases h0 : (⟨a, b + F a⟩ : ℂ) = 0
    · have h1 : a = 0 := congrArg Complex.re h0
      have h2 : b + F a = 0 := congrArg Complex.im h0
      rw [h1, C.F_zero, add_zero] at h2
      refine ⟨fun _ => 0, fun _ => 0, fun t _ => ⟨hasDerivAt_const t 0, ?_⟩, h1.symm, h2.symm⟩
      simpa [C.g_zero] using hasDerivAt_const t (0 : ℝ)
    · obtain ⟨J, γ, hγ⟩ := hmax ⟨a, b + F a⟩
      have hJ := (attracted C h0 hγ).1
      have hi : γ 0 = ⟨a, b + F a⟩ := hγ.1.init
      refine ⟨fun t => (γ t).re, fun t => (γ t).im - F (γ t).re, fun t ht => ?_, by simp only [hi], by simp only [hi]; ring⟩
      have h1 := re_im_deriv (hγ.1.deriv t (hJ ht))
      exact fromPlane (x := fun t => (γ t).re) (y := fun t => (γ t).im) hFd h1.1 h1.2

/-- Example: the Van der Pol equation `x'' + μ (x² - 1) x' + x = 0` with `μ > 0` satisfies the conditions with `p = √3`. -/
theorem van_der_pol {μ : ℝ} (hμ : 0 < μ) : ∃ (x v : ℝ → ℝ) (T : ℝ), 0 < T ∧ IsSolution (fun x => μ * (x ^ 2 - 1)) id x v univ ∧
    Function.Periodic x T ∧ InjOn (fun t => (x t, v t)) (Ico 0 T) := by
  have hF : ∀ x : ℝ, ∫ s in (0 : ℝ)..x, μ * (s ^ 2 - 1) = μ * (x * (x ^ 2 - 3) / 3) := fun x => by
    rw [intervalIntegral.integral_const_mul, intervalIntegral.integral_sub (by simp) (by simp)]
    simp; ring_nf; simp
  have h3 : (√3 : ℝ) ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  have hs : (0 : ℝ) < √3 := Real.sqrt_pos.2 (by norm_num)
  obtain ⟨x, v, T, h1, h2, h3, -, h4, -⟩ := lienard (f := fun x => μ * (x ^ 2 - 1)) (g := id) (p := √3) (by fun_prop) contDiff_id
    (fun x => by ring) (fun x => rfl) (fun x hx => hx) hs
    (fun x hx => by
      rw [hF]
      have : x ^ 2 < 3 := by nlinarith [hx.1, hx.2]
      exact mul_neg_of_pos_of_neg hμ (by nlinarith [hx.1, mul_pos hx.1 (sub_pos.2 this)]))
    (fun x hx => by
      rw [hF]
      have h0 : 0 < x := hs.trans hx
      have : 3 < x ^ 2 := by nlinarith
      exact mul_pos hμ (by nlinarith [mul_pos h0 (sub_pos.2 this)]))
    (fun a ha b hb hab => by
      simp only [hF]
      have ha : √3 < a := ha
      have h0 : 0 < a := hs.trans ha
      have h5 : 3 < a ^ 2 := by nlinarith
      refine mul_le_mul_of_nonneg_left ?_ hμ.le
      have h6 : 0 ≤ (b - a) * (b ^ 2 + a * b + a ^ 2 - 3) := mul_nonneg (by linarith) (by nlinarith [mul_pos h0 (h0.trans_le hab)])
      nlinarith)
    (by
      refine tendsto_atTop_mono' atTop (f₁ := fun x => μ / 3 * x) ?_ (tendsto_id.const_mul_atTop (by positivity))
      filter_upwards [eventually_ge_atTop 2] with x hx
      rw [hF]
      have h6 : 1 ≤ x ^ 2 - 3 := by nlinarith
      have h7 : x ≤ x * (x ^ 2 - 3) := by nlinarith
      calc μ / 3 * x = μ * (x / 3) := by ring
        _ ≤ _ := mul_le_mul_of_nonneg_left (by linarith) hμ.le)
  exact ⟨x, v, T, h1, h2, h3, h4⟩

end Thousand.Lienard
