import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Calculus.Deriv.Inv

/-! # The Sturm–Picone comparison theorem -/

open Set Filter Topology

namespace Thousand.Picone

/-- `u`, with derivative `u'`, solves `(p u')' + q u = 0` on `[a, b]`: `u` is differentiable with derivative
`u'` and `p u'` is differentiable with derivative `- q u` (one-sided derivatives at the ends). -/
structure IsSol (p q : ℝ → ℝ) (a b : ℝ) (u u' : ℝ → ℝ) : Prop where
  deriv : ∀ x ∈ Icc a b, HasDerivWithinAt u (u' x) (Icc a b) x
  deriv₂ : ∀ x ∈ Icc a b, HasDerivWithinAt (fun y => p y * u' y) (-(q x * u x)) (Icc a b) x

variable {p q p₁ q₁ p₂ q₂ u u' v v' : ℝ → ℝ} {a b : ℝ}

/-- A solution with a double zero vanishes. -/
theorem IsSol.eq_zero (h : IsSol p q a b u u') (hp : ContinuousOn p (Icc a b)) (hq : ContinuousOn q (Icc a b))
    (hp0 : ∀ x ∈ Icc a b, 0 < p x) {z : ℝ} (hz : z ∈ Icc a b) (h0 : u z = 0) (h1 : u' z = 0) :
    ∀ x ∈ Icc a b, u x = 0 := by
  obtain ⟨K₁, hK₁⟩ := isCompact_Icc.exists_bound_of_continuousOn (hp.inv₀ fun x hx => (hp0 x hx).ne')
  obtain ⟨K₂, hK₂⟩ := isCompact_Icc.exists_bound_of_continuousOn hq
  let K : NNReal := Real.toNNReal (max K₁ K₂)
  have hKK : max K₁ K₂ ≤ (K : ℝ) := Real.le_coe_toNNReal _
  let F : ℝ → ℝ × ℝ → ℝ × ℝ := fun t y => ((p t)⁻¹ * y.2, -(q t * y.1))
  let f : ℝ → ℝ × ℝ := fun t => (u t, p t * u' t)
  have hlip : ∀ t ∈ Icc a b, LipschitzOnWith K (F t) univ := fun t ht =>
    LipschitzOnWith.of_dist_le_mul fun x _ y _ => by
      have h1 : ‖(p t)⁻¹‖ ≤ K := (hK₁ t ht).trans ((le_max_left _ _).trans hKK)
      have h2 : ‖q t‖ ≤ K := (hK₂ t ht).trans ((le_max_right _ _).trans hKK)
      rw [Prod.dist_eq, Prod.dist_eq]
      refine max_le ?_ ?_
      · change dist ((p t)⁻¹ * x.2) ((p t)⁻¹ * y.2) ≤ _
        rw [dist_eq_norm, ← mul_sub, norm_mul, ← dist_eq_norm]
        exact mul_le_mul h1 (le_max_right _ _) dist_nonneg K.2
      · change dist (-(q t * x.1)) (-(q t * y.1)) ≤ _
        rw [dist_neg_neg, dist_eq_norm, ← mul_sub, norm_mul, ← dist_eq_norm]
        exact mul_le_mul h2 (le_max_left _ _) dist_nonneg K.2
  have hf : ∀ t ∈ Icc a b, HasDerivWithinAt f (F t (f t)) (Icc a b) t := fun t ht => by
    have h3 := (h.deriv t ht).prodMk (h.deriv₂ t ht)
    refine h3.congr_deriv ?_
    have := (hp0 t ht).ne'
    simp only [F, f]; congr 1; field_simp
  have hg : ∀ (t : ℝ) (s : Set ℝ), HasDerivWithinAt (fun _ => (0 : ℝ × ℝ)) (F t 0) s t := fun t s => by
    have : F t 0 = 0 := by simp [F]
    rw [this]; exact hasDerivWithinAt_const _ _ _
  have hfz : f z = 0 := by simp [f, h0, h1]
  have hcont : ContinuousOn f (Icc a b) := fun t ht => (hf t ht).continuousWithinAt
  intro x hx
  rcases le_total z x with hzx | hzx
  · have := ODE_solution_unique_of_mem_Icc_right (v := F) (s := fun _ => univ) (K := K) (f := f)
      (g := fun _ => 0) (a := z) (b := b) (fun t ht => hlip t ⟨hz.1.trans ht.1, ht.2.le⟩)
      (hcont.mono (Icc_subset_Icc_left hz.1))
      (fun t ht => (hf t ⟨hz.1.trans ht.1, ht.2.le⟩).mono_of_mem_nhdsWithin
        (mem_of_superset (Icc_mem_nhdsGE ht.2) (Icc_subset_Icc_left (hz.1.trans ht.1))))
      (fun _ _ => mem_univ _) continuousOn_const (fun t _ => hg t _) (fun _ _ => mem_univ _) hfz
      ⟨hzx, hx.2⟩
    exact congrArg Prod.fst this
  · have := ODE_solution_unique_of_mem_Icc_left (v := F) (s := fun _ => univ) (K := K) (f := f)
      (g := fun _ => 0) (a := a) (b := z) (fun t ht => hlip t ⟨ht.1.le, ht.2.trans hz.2⟩)
      (hcont.mono (Icc_subset_Icc_right hz.2))
      (fun t ht => (hf t ⟨ht.1.le, ht.2.trans hz.2⟩).mono_of_mem_nhdsWithin
        (mem_of_superset (Icc_mem_nhdsLE ht.1) (Icc_subset_Icc_right (ht.2.trans hz.2))))
      (fun _ _ => mem_univ _) continuousOn_const (fun t _ => hg t _) (fun _ _ => mem_univ _) hfz
      ⟨hx.1, hzx⟩
    exact congrArg Prod.fst this

/-- Picone's function. -/
noncomputable def W (p₁ p₂ u u' v v' : ℝ → ℝ) (x : ℝ) : ℝ :=
  u x * (p₁ x * u' x) - u x * (u x / v x) * (p₂ x * v' x)

/-- **Picone's identity**. -/
lemma hasDerivAt_W (hu : IsSol p₁ q₁ a b u u') (hv : IsSol p₂ q₂ a b v v') {x : ℝ} (hx : x ∈ Ioo a b)
    (hvx : v x ≠ 0) :
    HasDerivAt (W p₁ p₂ u u' v v') ((q₂ x - q₁ x) * u x ^ 2 + (p₁ x - p₂ x) * u' x ^ 2 +
      p₂ x * (u' x - u x * v' x / v x) ^ 2) x := by
  have hn : Icc a b ∈ 𝓝 x := Icc_mem_nhds hx.1 hx.2
  have hI := Ioo_subset_Icc_self hx
  have h1 := (hu.deriv x hI).hasDerivAt hn
  have h2 := (hu.deriv₂ x hI).hasDerivAt hn
  have h3 := (hv.deriv x hI).hasDerivAt hn
  have h4 := (hv.deriv₂ x hI).hasDerivAt hn
  refine ((h1.mul h2).sub ((h1.mul (h1.div h3 hvx)).mul h4)).congr_deriv ?_
  simp only [Pi.mul_apply, Pi.div_apply]
  field_simp
  ring

/-- Picone's function tends to `0` at a zero of `u`, within the region where `v` has no zero. -/
lemma tendsto_W (hu : IsSol p₁ q₁ a b u u') (hv : IsSol p₂ q₂ a b v v') (hp : ContinuousOn p₂ (Icc a b))
    (hq : ContinuousOn q₂ (Icc a b)) (hp0 : ∀ x ∈ Icc a b, 0 < p₂ x) (hv0 : ∃ x ∈ Icc a b, v x ≠ 0)
    {z : ℝ} (hz : z ∈ Icc a b) (huz : u z = 0) {s : Set ℝ} (hs : s ⊆ Icc a b) (hzs : z ∉ s) :
    Tendsto (W p₁ p₂ u u' v v') (𝓝[s] z) (𝓝 0) := by
  have h1 : Tendsto u (𝓝[s] z) (𝓝 0) := by
    have := ((hu.deriv z hz).continuousWithinAt.mono hs).tendsto; rwa [huz] at this
  have h2 : Tendsto (fun y => p₁ y * u' y) (𝓝[s] z) (𝓝 _) :=
    ((hu.deriv₂ z hz).continuousWithinAt.mono hs).tendsto
  have h3 : Tendsto v (𝓝[s] z) (𝓝 (v z)) := ((hv.deriv z hz).continuousWithinAt.mono hs).tendsto
  have h4 : Tendsto (fun y => p₂ y * v' y) (𝓝[s] z) (𝓝 _) :=
    ((hv.deriv₂ z hz).continuousWithinAt.mono hs).tendsto
  have h5 : ∃ l, Tendsto (fun y => u y / v y) (𝓝[s] z) (𝓝 l) := by
    by_cases hvz : v z = 0
    · have hv' : v' z ≠ 0 := fun h => by
        obtain ⟨x, hx, hne⟩ := hv0
        exact hne (hv.eq_zero hp hq hp0 hz hvz h x hx)
      have h6 := (hasDerivWithinAt_iff_tendsto_slope' hzs).1 ((hu.deriv z hz).mono hs)
      have h7 := (hasDerivWithinAt_iff_tendsto_slope' hzs).1 ((hv.deriv z hz).mono hs)
      refine ⟨_, (h6.div h7 hv').congr' ?_⟩
      filter_upwards [self_mem_nhdsWithin] with y hy
      have hne : y - z ≠ 0 := sub_ne_zero.2 fun h => hzs (h ▸ hy)
      simp only [Pi.div_apply, slope_def_field, huz, hvz, sub_zero]
      exact div_div_div_cancel_right₀ hne _ _
    · exact ⟨_, h1.div h3 hvz⟩
  obtain ⟨l, hl⟩ := h5
  have := (h1.mul h2).sub ((h1.mul hl).mul h4)
  simp only [zero_mul, sub_zero] at this
  exact this

/-- Q3983968, **Sturm–Picone comparison theorem**: let `p₁, q₁, p₂, q₂` be continuous on `[a, b]` with
`0 < p₂ ≤ p₁` and `q₁ ≤ q₂`. Let `u` solve `(p₁ u')' + q₁ u = 0` and have successive zeros `z₁ < z₂` in
`[a, b]` (no zero in between), and let `v` be a nontrivial solution of `(p₂ v')' + q₂ v = 0`. Then either `v`
has a zero in `(z₁, z₂)`, or `v` is a constant multiple of `u` on `[z₁, z₂]`. -/
theorem sturm_picone (hp₂ : ContinuousOn p₂ (Icc a b)) (hq₂ : ContinuousOn q₂ (Icc a b))
    (hp0 : ∀ x ∈ Icc a b, 0 < p₂ x) (hp : ∀ x ∈ Icc a b, p₂ x ≤ p₁ x) (hq : ∀ x ∈ Icc a b, q₁ x ≤ q₂ x)
    (hu : IsSol p₁ q₁ a b u u') (hv : IsSol p₂ q₂ a b v v') (hv0 : ∃ x ∈ Icc a b, v x ≠ 0)
    {z₁ z₂ : ℝ} (hz₁ : z₁ ∈ Icc a b) (hz₂ : z₂ ∈ Icc a b) (hz : z₁ < z₂) (h1 : u z₁ = 0) (h2 : u z₂ = 0)
    (hu0 : ∀ x ∈ Ioo z₁ z₂, u x ≠ 0) :
    (∃ x ∈ Ioo z₁ z₂, v x = 0) ∨ ∃ c : ℝ, ∀ x ∈ Icc z₁ z₂, v x = c * u x := by
  by_cases hzero : ∃ x ∈ Ioo z₁ z₂, v x = 0
  · exact Or.inl hzero
  right
  push Not at hzero
  have hab : Ioo z₁ z₂ ⊆ Ioo a b := Ioo_subset_Ioo hz₁.1 hz₂.2
  have hab' := hab.trans Ioo_subset_Icc_self
  have hder := fun x (hx : x ∈ Ioo z₁ z₂) => hasDerivAt_W hu hv (hab hx) (hzero x hx)
  have hmono : MonotoneOn (W p₁ p₂ u u' v v') (Ioo z₁ z₂) := by
    refine monotoneOn_of_deriv_nonneg (convex_Ioo _ _)
      (fun x hx => (hder x hx).continuousAt.continuousWithinAt)
      (fun x hx => (hder x (interior_subset hx)).differentiableAt.differentiableWithinAt) fun x hx => ?_
    have hx := interior_subset hx
    rw [(hder x hx).deriv]
    have h3 := sub_nonneg.2 (hp x (hab' hx))
    have h4 := sub_nonneg.2 (hq x (hab' hx))
    have h5 := (hp0 x (hab' hx)).le
    positivity
  have hW : ∀ x ∈ Ioo z₁ z₂, W p₁ p₂ u u' v v' x = 0 := fun x hx => by
    have h3 := tendsto_W hu hv hp₂ hq₂ hp0 hv0 hz₁ h1 hab' (by simp)
    have h4 := tendsto_W hu hv hp₂ hq₂ hp0 hv0 hz₂ h2 hab' (by simp)
    haveI := left_nhdsWithin_Ioo_neBot hz
    haveI := right_nhdsWithin_Ioo_neBot hz
    refine le_antisymm (ge_of_tendsto h4 ?_) (le_of_tendsto h3 ?_)
    · filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (Ioi_mem_nhds hx.2)] with y hy hxy
      exact hmono hx hy (le_of_lt hxy)
    · filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds hx.1)] with y hy hxy
      exact hmono hy hx (le_of_lt hxy)
  have hrel : ∀ x ∈ Ioo z₁ z₂, u' x - u x * v' x / v x = 0 := fun x hx => by
    have h3 : HasDerivAt (W p₁ p₂ u u' v v') 0 x := by
      refine (hasDerivAt_const x (0 : ℝ)).congr_of_eventuallyEq ?_
      filter_upwards [isOpen_Ioo.mem_nhds hx] with y hy using hW y hy
    have h4 := (hder x hx).unique h3
    have h5 := mul_nonneg (sub_nonneg.2 (hq x (hab' hx))) (sq_nonneg (u x))
    have h6 := mul_nonneg (sub_nonneg.2 (hp x (hab' hx))) (sq_nonneg (u' x))
    have h7 := mul_nonneg (hp0 x (hab' hx)).le (sq_nonneg (u' x - u x * v' x / v x))
    have h8 : p₂ x * (u' x - u x * v' x / v x) ^ 2 = 0 := by linarith
    have h9 := (mul_eq_zero.1 h8).resolve_left (hp0 x (hab' hx)).ne'
    exact pow_eq_zero_iff (two_ne_zero) |>.1 h9
  have hconst : ∀ x ∈ Ioo z₁ z₂, HasDerivAt (fun y => v y / u y) 0 x := fun x hx => by
    have hn : Icc a b ∈ 𝓝 x := Icc_mem_nhds (hab hx).1 (hab hx).2
    have h3 := (hu.deriv x (hab' hx)).hasDerivAt hn
    have h4 := (hv.deriv x (hab' hx)).hasDerivAt hn
    refine (h4.div h3 (hu0 x hx)).congr_deriv ?_
    have h5 := hrel x hx
    have h6 := hzero x hx
    have h7 : u' x * v x = u x * v' x := by field_simp at h5; linarith
    rw [show v' x * u x - v x * u' x = 0 by linarith, zero_div]
  have hmid : (z₁ + z₂) / 2 ∈ Ioo z₁ z₂ := ⟨by linarith, by linarith⟩
  obtain ⟨c, hc⟩ : ∃ c, ∀ x ∈ Ioo z₁ z₂, v x / u x = c :=
    ⟨_, fun x hx => isOpen_Ioo.is_const_of_deriv_eq_zero (convex_Ioo z₁ z₂).isPreconnected
      (fun y hy => (hconst y hy).differentiableAt.differentiableWithinAt)
      (fun y hy => (hconst y hy).deriv) hx hmid⟩
  refine ⟨c, fun x hx => ?_⟩
  have hsub : Icc z₁ z₂ ⊆ Icc a b := Icc_subset_Icc hz₁.1 hz₂.2
  have hcu : ContinuousOn u (Icc z₁ z₂) := fun y hy => (hu.deriv y (hsub hy)).continuousWithinAt.mono hsub
  have hcv : ContinuousOn v (Icc z₁ z₂) := fun y hy => (hv.deriv y (hsub hy)).continuousWithinAt.mono hsub
  have hE : EqOn v (fun x => c * u x) (Ioo z₁ z₂) := fun y hy => (div_eq_iff (hu0 y hy)).1 (hc y hy)
  exact hE.of_subset_closure hcv (continuousOn_const.mul hcu) Ioo_subset_Icc_self
    (by rw [closure_Ioo hz.ne]) hx

end Thousand.Picone
