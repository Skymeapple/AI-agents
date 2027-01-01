import Discipline.EconomicsBrouwer

/-! # Netto's theorem: continuous bijections preserve the dimension

The proof goes through Brouwer's invariance of domain, derived from Brouwer's fixed point theorem. -/

open Set Metric MeasureTheory Topology
open scoped Manifold ContDiff

namespace Thousand.AlgebraNetto

/-- The inverse of a continuous injective map on a compact set is continuous. -/
theorem continuousOn_inverse {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y] [T2Space Y]
    {K : Set X} (hK : IsCompact K) {f : X → Y} {g : Y → X} (hf : ContinuousOn f K)
    (hg : ∀ x ∈ K, g (f x) = x) : ContinuousOn g (f '' K) := by
  rw [continuousOn_iff_isClosed]
  intro C hC
  refine ⟨f '' (C ∩ K), ((hK.inter_left hC).image_of_continuousOn
    (hf.mono inter_subset_right)).isClosed, ?_⟩
  ext y
  constructor
  · rintro ⟨hy, x, hx, rfl⟩
    rw [mem_preimage, hg x hx] at hy
    exact ⟨⟨x, ⟨hy, hx⟩, rfl⟩, x, hx, rfl⟩
  · rintro ⟨⟨x, ⟨hxC, hx⟩, rfl⟩, -⟩
    exact ⟨by rw [mem_preimage, hg x hx]; exact hxC, x, hx, rfl⟩

section Domain

variable {n : ℕ}

local notation "E" => EuclideanSpace ℝ (Fin n)

/-- The inverse of a continuous injective map on the ball extends to a continuous map `G`, and every map
close to `G` has a zero on the image of the ball. -/
theorem exists_inverse {f : E → E} (hf : ContinuousOn f (closedBall 0 1))
    (hi : InjOn f (closedBall 0 1)) :
    ∃ G : E → E, Continuous G ∧ (∀ x ∈ closedBall (0 : E) 1, G (f x) = x) ∧
      ∀ H : E → E, ContinuousOn H (f '' closedBall 0 1) →
        (∀ y ∈ f '' closedBall 0 1, ‖G y - H y‖ ≤ 1) → ∃ y ∈ f '' closedBall 0 1, H y = 0 := by
  set B : Set E := closedBall 0 1 with hB
  have hBc : IsCompact B := isCompact_closedBall _ _
  have h0B : (0 : E) ∈ B := by simp [hB]
  have hKc : IsCompact (f '' B) := hBc.image_of_continuousOn hf
  obtain ⟨G, hG, hGf⟩ : ∃ G : E → E, Continuous G ∧ ∀ x ∈ B, G (f x) = x := by
    have hg (x : E) (hx : x ∈ B) : Function.invFunOn f B (f x) = x := hi.leftInvOn_invFunOn hx
    have h1 := continuousOn_iff_continuous_restrict.1 (continuousOn_inverse hBc hf hg)
    obtain ⟨G, hG⟩ := ContinuousMap.exists_restrict_eq hKc.isClosed ⟨_, h1⟩
    refine ⟨G, G.continuous, fun x hx => ?_⟩
    have h2 := ContinuousMap.congr_fun hG ⟨f x, x, hx, rfl⟩
    exact Eq.trans h2 (hg x hx)
  refine ⟨G, hG, hGf, fun H hH hd => ?_⟩
  obtain ⟨x, hx, hfix⟩ := Discipline.Brouwer.brouwer (K := B) hBc (convex_closedBall _ _) ⟨0, h0B⟩
    (f := fun x => x - H (f x)) (continuousOn_id.sub (hH.comp hf (mapsTo_image _ _))) (by
      intro x hx
      have h1 := hd _ (mem_image_of_mem f hx)
      rw [hGf x hx] at h1
      simpa [hB] using h1)
  exact ⟨f x, mem_image_of_mem f hx, by simpa using hfix⟩

/-- Pushing a space away from `c`: points at distance at least `ε` stay, the others go to the sphere. -/
theorem exists_push {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] (c : F) {ε : ℝ} (hε0 : 0 < ε) :
    ∃ Φ : F → F, ContinuousOn Φ {c}ᶜ ∧ (∀ y, ε ≤ dist y c → Φ y = y) ∧
      ∀ y, y ≠ c → dist y c < ε → dist (Φ y) c = ε := by
  refine ⟨fun y => c + (max (ε / dist y c) 1) • (y - c), ?_, fun y h => ?_, fun y hy h => ?_⟩
  · have h1 : ContinuousOn (fun y : F => dist y c) {c}ᶜ := (continuous_id.dist continuous_const).continuousOn
    have h2 : ContinuousOn (fun y : F => max (ε / dist y c) 1) {c}ᶜ :=
      ContinuousOn.sup (ContinuousOn.div continuousOn_const h1 fun y hy => dist_ne_zero.2 hy)
        continuousOn_const
    have h3 : ContinuousOn (fun y : F => y - c) {c}ᶜ := (continuous_id.sub continuous_const).continuousOn
    exact continuousOn_const.add (h2.smul h3)
  · have : ε / dist y c ≤ 1 := div_le_one_of_le₀ h dist_nonneg
    simp [max_eq_right this]
  · have hpos : 0 < dist y c := dist_pos.2 hy
    have h1 : 1 ≤ ε / dist y c := (one_le_div hpos).2 h.le
    simp only [max_eq_left h1]
    rw [dist_eq_norm, add_sub_cancel_left, norm_smul, ← dist_eq_norm y c,
      Real.norm_of_nonneg (by positivity)]
    field_simp

/-- A continuous injective map on the closed unit ball has `f 0` in the interior of its image. -/
theorem zero_mem_interior {f : E → E} (hf : ContinuousOn f (closedBall 0 1))
    (hi : InjOn f (closedBall 0 1)) : f 0 ∈ interior (f '' closedBall 0 1) := by
  set B : Set E := closedBall 0 1 with hB
  have hBc : IsCompact B := isCompact_closedBall _ _
  have h0B : (0 : E) ∈ B := by simp [hB]
  have hKc : IsCompact (f '' B) := hBc.image_of_continuousOn hf
  -- a continuous extension `G` of the inverse of `f`
  obtain ⟨G, hG, hGf, hzero⟩ := exists_inverse hf hi
  by_contra hint
  -- `G` is small near `f 0`, and there is a point `c` near `f 0` outside the image
  obtain ⟨ε₀, hε₀, hGε⟩ := Metric.continuousAt_iff.1 (hG.continuousAt (x := f 0)) (1 / 10) (by norm_num)
  rw [hGf 0 h0B] at hGε
  set ε := ε₀ / 2 with hε
  have hε0 : 0 < ε := by positivity
  obtain ⟨c, hc, hcK⟩ : ∃ c, dist c (f 0) < ε ∧ c ∉ f '' B := by
    by_contra hcon
    push Not at hcon
    exact hint (mem_interior_iff_mem_nhds.2 (Metric.mem_nhds_iff.2 ⟨ε, hε0, fun c hc => hcon c hc⟩))
  have hsmall (y : E) (hy : dist y c ≤ ε) : ‖G y‖ < 1 / 10 := by
    have : dist y (f 0) < ε₀ := by
      have := dist_triangle y c (f 0); rw [hε] at hy hc; linarith
    simpa using hGε this
  -- `G` is bounded below on the part of the image away from `c`
  let S₁ : Set E := f '' B ∩ {y | ε ≤ dist y c}
  have hS₁ : IsCompact S₁ := hKc.inter_right (isClosed_le continuous_const (by fun_prop))
  obtain ⟨δ, hδ0, hδ1, hδ⟩ : ∃ δ : ℝ, 0 < δ ∧ δ ≤ 1 / 10 ∧ ∀ y ∈ S₁, δ ≤ ‖G y‖ := by
    rcases S₁.eq_empty_or_nonempty with h | h
    · exact ⟨1 / 10, by norm_num, le_rfl, by simp [h]⟩
    obtain ⟨y, hy, hmin⟩ := hS₁.exists_isMinOn h (f := fun y => ‖G y‖) hG.norm.continuousOn
    have hpos : 0 < ‖G y‖ := by
      obtain ⟨⟨x, hx, rfl⟩, hxc⟩ := hy
      rw [norm_pos_iff, hGf x hx]
      rintro rfl
      rw [mem_ofPred_eq, dist_comm] at hxc
      linarith
    exact ⟨min (1 / 10) ‖G y‖, lt_min (by norm_num) hpos, min_le_left _ _,
      fun z hz => (min_le_right _ _).trans (hmin hz)⟩
  -- a smooth approximation, shifted so that it has no zero on the sphere around `c`
  obtain ⟨P, hP, hPG, -⟩ := hG.exists_contDiff_approx 1 (continuous_const (y := δ / 2))
    fun _ => by positivity
  obtain ⟨v, hv, hvS⟩ : ∃ v ∈ ball (0 : E) (δ / 2), v ∉ P '' sphere c ε := by
    have h1 : volume (P '' sphere c ε) = 0 :=
      addHaar_image_eq_zero_of_differentiableOn_of_addHaar_eq_zero volume
        (hP.differentiable (by norm_num)).differentiableOn
        (Measure.addHaar_sphere_of_ne_zero _ _ hε0.ne')
    by_contra hcon
    push Not at hcon
    have h2 := measure_mono_null (fun v hv => hcon v hv) h1
    exact (measure_ball_pos volume (0 : E) (by positivity : 0 < δ / 2)).ne' h2
  let Q : E → E := fun y => P y - v
  have hQG (y : E) : ‖Q y - G y‖ < δ := by
    have h1 := hPG y
    rw [dist_eq_norm] at h1
    rw [mem_ball_zero_iff] at hv
    calc ‖Q y - G y‖ = ‖(P y - G y) - v‖ := by congr 1; simp only [Q]; abel
      _ ≤ ‖P y - G y‖ + ‖v‖ := norm_sub_le _ _
      _ < δ := by linarith
  -- push the image away from `c`
  have hne (y : E) (hy : y ∈ f '' B) : y ≠ c := by rintro rfl; exact hcK hy
  obtain ⟨Φ, hΦ', hΦ1, hΦ2'⟩ := exists_push c hε0
  have hΦ : ContinuousOn Φ (f '' B) := hΦ'.mono hne
  have hΦ2 (y : E) (hy : y ∈ f '' B) (h : dist y c < ε) : dist (Φ y) c = ε := hΦ2' y (hne y hy) h
  obtain ⟨y, hy, hy0⟩ := hzero (fun y => Q (Φ y))
    ((hP.continuous.sub continuous_const).comp_continuousOn hΦ) (fun y hy => by
      rcases le_or_gt ε (dist y c) with h | h
      · simp only [hΦ1 y h]
        rw [norm_sub_rev]; linarith [hQG y]
      · have h1 := hsmall y h.le
        have h2 := hsmall (Φ y) (hΦ2 y hy h).le
        have h3 := hQG (Φ y)
        calc ‖G y - Q (Φ y)‖ = ‖G y - G (Φ y) - (Q (Φ y) - G (Φ y))‖ := by congr 1; abel
          _ ≤ ‖G y - G (Φ y)‖ + ‖Q (Φ y) - G (Φ y)‖ := norm_sub_le _ _
          _ ≤ ‖G y‖ + ‖G (Φ y)‖ + ‖Q (Φ y) - G (Φ y)‖ := by gcongr; exact norm_sub_le _ _
          _ ≤ 1 := by linarith)
  rcases le_or_gt ε (dist y c) with h | h
  · rw [hΦ1 y h] at hy0
    have h1 := hδ y ⟨hy, h⟩
    have h2 := hQG y
    rw [hy0, zero_sub, norm_neg] at h2
    linarith
  · exact hvS ⟨Φ y, hΦ2 y hy h, sub_eq_zero.1 hy0⟩

/-- **Invariance of domain**: a continuous injective map from an open subset of `ℝⁿ` to `ℝⁿ` has an open
image. -/
theorem invariance_of_domain {U : Set E} (hU : IsOpen U) {f : E → E} (hf : ContinuousOn f U)
    (hi : InjOn f U) : IsOpen (f '' U) := by
  rw [isOpen_iff_mem_nhds]
  rintro _ ⟨x, hx, rfl⟩
  obtain ⟨r, hr, hrU⟩ := Metric.nhds_basis_closedBall.mem_iff.1 (hU.mem_nhds hx)
  let a : E → E := fun y => x + r • y
  have ha : MapsTo a (closedBall 0 1) U := fun y hy => hrU (by
    rw [mem_closedBall_zero_iff] at hy
    rw [mem_closedBall, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_of_nonneg hr.le]
    exact mul_le_of_le_one_right hr.le hy)
  have hai : Function.Injective a := fun y z h => by
    have := add_left_cancel h
    exact smul_right_injective _ hr.ne' this
  have h1 := zero_mem_interior (f := f ∘ a) (hf.comp (by fun_prop) ha) (hi.comp hai.injOn ha)
  have h2 : (f ∘ a) 0 = f x := by simp [a]
  rw [h2, mem_interior_iff_mem_nhds] at h1
  refine Filter.mem_of_superset h1 ?_
  rw [image_comp]
  exact image_mono ha.image_subset

end Domain

/-- There is no continuous injective map from a nonempty open subset of `ℝᵐ` to `ℝⁿ` if `n < m`. -/
theorem le_of_injOn {m n : ℕ} {U : Set (EuclideanSpace ℝ (Fin m))} (hU : IsOpen U) (hne : U.Nonempty)
    {f : EuclideanSpace ℝ (Fin m) → EuclideanSpace ℝ (Fin n)} (hf : ContinuousOn f U) (hi : InjOn f U) :
    m ≤ n := by
  by_contra hlt
  push Not at hlt
  obtain ⟨L, hL⟩ : ∃ L : EuclideanSpace ℝ (Fin n) →ₗ[ℝ] EuclideanSpace ℝ (Fin m),
      Function.Injective L := by
    refine rank_le_iff_exists_linearMap.1 ?_
    rw [← Module.finrank_eq_rank, ← Module.finrank_eq_rank]
    simpa using hlt.le
  have hLc : Continuous L := L.continuous_of_finiteDimensional
  have h1 := invariance_of_domain hU (hLc.comp_continuousOn hf) (hL.injOn.comp hi (mapsTo_univ _ _))
  have h2 : LinearMap.range L = ⊤ := by
    refine Submodule.eq_top_of_nonempty_interior' _ ?_
    refine Nonempty.mono (interior_maximal ?_ h1) (hne.image _)
    rintro _ ⟨x, -, rfl⟩; exact ⟨f x, rfl⟩
  have h3 := LinearMap.finrank_range_of_inj hL
  rw [h2, finrank_top] at h3
  simp at h3
  omega

section Manifold

variable {m n : ℕ} {M N : Type*} [TopologicalSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin m)) M]
  [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin n)) N]

/-- A continuous injective map from a nonempty open subset of a manifold of dimension `m` to a manifold
of dimension `n` exists only if `m ≤ n`. -/
theorem manifold_le {W : Set M} (hW : IsOpen W) (hne : W.Nonempty) {f : M → N} (hf : ContinuousOn f W)
    (hi : InjOn f W) : m ≤ n := by
  obtain ⟨x, hx⟩ := hne
  let φ := chartAt (EuclideanSpace ℝ (Fin m)) x
  let ψ := chartAt (EuclideanSpace ℝ (Fin n)) (f x)
  let V : Set M := φ.source ∩ (W ∩ f ⁻¹' ψ.source)
  have hV : IsOpen V := φ.open_source.inter (hf.isOpen_inter_preimage hW ψ.open_source)
  have hxV : x ∈ V := ⟨mem_chart_source _ x, hx, mem_chart_source _ (f x)⟩
  have hVφ : V ⊆ φ.source := inter_subset_left
  refine le_of_injOn (φ.isOpen_image_of_subset_source hV hVφ) ⟨φ x, x, hxV, rfl⟩
    (f := fun y => ψ (f (φ.symm y))) ?_ ?_
  · rintro _ ⟨y, hy, rfl⟩
    have h1 : ContinuousOn (fun y => ψ (f (φ.symm y))) (φ '' V) := by
      refine ψ.continuousOn.comp (hf.comp (φ.continuousOn_symm.mono ?_) ?_) ?_
      · rintro _ ⟨y, hy, rfl⟩; exact φ.map_source (hVφ hy)
      · rintro _ ⟨y, hy, rfl⟩; rw [φ.left_inv (hVφ hy)]; exact hy.2.1
      · rintro _ ⟨y, hy, rfl⟩; change f (φ.symm (φ y)) ∈ _; rw [φ.left_inv (hVφ hy)]; exact hy.2.2
    exact h1 _ ⟨y, hy, rfl⟩
  · rintro _ ⟨y, hy, rfl⟩ _ ⟨z, hz, rfl⟩ h
    simp only [φ.left_inv (hVφ hy), φ.left_inv (hVφ hz)] at h
    rw [hi hy.2.1 hz.2.1 (ψ.injOn hy.2.2 hz.2.2 h)]

/-- **Netto's theorem** for topological manifolds: a continuous bijection between manifolds preserves the
dimension. -/
theorem netto_topological [T2Space M] [SecondCountableTopology M] [T2Space N] [Nonempty M] {f : M → N}
    (hf : Continuous f) (hb : Function.Bijective f) : m = n := by
  refine le_antisymm (manifold_le isOpen_univ univ_nonempty hf.continuousOn hb.1.injOn) ?_
  have hMl : LocallyCompactSpace M := ChartedSpace.locallyCompactSpace (EuclideanSpace ℝ (Fin m)) M
  have hNl : LocallyCompactSpace N := ChartedSpace.locallyCompactSpace (EuclideanSpace ℝ (Fin n)) N
  have hNe : Nonempty N := ‹Nonempty M›.map f
  let K := compactCovering M
  have hK (i : ℕ) : IsCompact (f '' K i) := (isCompact_compactCovering M i).image hf
  obtain ⟨i, hi⟩ := nonempty_interior_of_iUnion_of_closed (f := fun i => f '' K i)
    (fun i => (hK i).isClosed) (by
      rw [← image_iUnion, iUnion_compactCovering, image_univ, hb.2.range_eq])
  obtain ⟨g, hg1, hg2⟩ := Function.bijective_iff_has_inverse.1 hb
  refine manifold_le isOpen_interior hi (f := g) ?_ hg2.injective.injOn
  exact (continuousOn_inverse (isCompact_compactCovering M i) hf.continuousOn fun x _ => hg1 x).mono
    interior_subset

/-- Q112740521, **Netto's theorem**: if there is a continuous bijection from a nonempty smooth manifold `M`
of dimension `m` onto a smooth manifold `N` of dimension `n` (Hausdorff, second countable, without
boundary), then `m = n`. In other words, there is no continuous bijection between two smooth manifolds of
different dimensions. -/
theorem netto [T2Space M] [SecondCountableTopology M] [IsManifold (𝓡 m) ∞ M]
    [T2Space N] [SecondCountableTopology N] [IsManifold (𝓡 n) ∞ N] [Nonempty M] {f : M → N}
    (hf : Continuous f) (hb : Function.Bijective f) : m = n :=
  netto_topological hf hb

end Manifold

/-- **Netto's theorem** in its original form: there is no continuous bijection from the unit interval to
the unit square. -/
theorem netto_interval_square {f : ℝ → ℝ × ℝ} (hf : ContinuousOn f (Icc 0 1)) :
    ¬ BijOn f (Icc 0 1) (Icc 0 1 ×ˢ Icc 0 1) := by
  intro hb
  let g := Function.invFunOn f (Icc 0 1)
  have hg : ContinuousOn g (Icc 0 1 ×ˢ Icc 0 1) := by
    rw [← hb.image_eq]
    exact continuousOn_inverse isCompact_Icc hf fun x hx => hb.injOn.leftInvOn_invFunOn hx
  have hgi : InjOn g (Icc 0 1 ×ˢ Icc 0 1) := by
    rw [← hb.image_eq]
    rintro _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩ h
    have h1 : g (f x) = x := hb.injOn.leftInvOn_invFunOn hx
    have h2 : g (f y) = y := hb.injOn.leftInvOn_invFunOn hy
    rw [h1, h2] at h; rw [h]
  let U : Set (EuclideanSpace ℝ (Fin 2)) := {v | v 0 ∈ Ioo (0 : ℝ) 1} ∩ {v | v 1 ∈ Ioo (0 : ℝ) 1}
  have hU : IsOpen U := (isOpen_Ioo.preimage (by fun_prop)).inter (isOpen_Ioo.preimage (by fun_prop))
  have hmaps : MapsTo (fun v : EuclideanSpace ℝ (Fin 2) => (v 0, v 1)) U (Icc 0 1 ×ˢ Icc 0 1) :=
    fun v hv => ⟨Ioo_subset_Icc_self hv.1, Ioo_subset_Icc_self hv.2⟩
  have h21 := le_of_injOn (m := 2) (n := 1) hU
    ⟨!₂[1 / 2, 1 / 2], by constructor <;> simp <;> norm_num⟩
    (f := fun v => WithLp.toLp 2 fun _ => g (v 0, v 1))
    ((PiLp.continuous_toLp 2 _).comp_continuousOn (continuousOn_pi.2 fun _ =>
      hg.comp (by fun_prop) hmaps))
    (fun v hv w hw h => by
      have h1 : g (v 0, v 1) = g (w 0, w 1) := congrArg (fun z : EuclideanSpace ℝ (Fin 1) => z 0) h
      have h2 := hgi (hmaps hv) (hmaps hw) h1
      rw [Prod.mk.injEq] at h2
      ext i; fin_cases i
      · exact h2.1
      · exact h2.2)
  omega

end Thousand.AlgebraNetto
