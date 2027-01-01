import Thousand.Analysis2Eberlein
import Mathlib.Analysis.LocallyConvex.WeakSpace
import Mathlib.Analysis.Convex.Join
import Mathlib.Analysis.Convex.Jensen
import Mathlib.Topology.Baire.LocallyCompactRegular
import Mathlib.Topology.Baire.Lemmas

/-! # The Ryll-Nardzewski fixed-point theorem

The proof is that of Namioka and Asplund. We work in `X = WeakSpace ℝ E`, the normed space `E` with its weak
topology; the norm is that of `E`, through the identity map `nm`. -/

open Filter Topology Set

namespace Thousand.RyllNardzewski

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The identity map from `E` with its weak topology to `E` with its norm. -/
noncomputable abbrev nm : WeakSpace ℝ E ≃ₗ[ℝ] E := (toWeakSpace ℝ E).symm

lemma continuous_eval (f : StrongDual ℝ E) : Continuous fun x : WeakSpace ℝ E => f (nm x) :=
  Eberlein.continuous_eval f

/-- A convex set which is closed for the norm is weakly closed. -/
lemma isClosed_of_norm {C : Set (WeakSpace ℝ E)} (hC : Convex ℝ C)
    (h : IsClosed ((toWeakSpace ℝ E) ⁻¹' C)) : IsClosed C := by
  have h1 : Convex ℝ ((toWeakSpace ℝ E) ⁻¹' C) := hC.linear_preimage (toWeakSpace ℝ E).toLinearMap
  have h2 := h1.toWeakSpace_closure ℝ
  rw [h.closure_eq, image_preimage_eq _ (toWeakSpace ℝ E).surjective] at h2
  rw [h2]; exact isClosed_closure

/-- Separation of a point from a weakly closed convex set. -/
lemma separate {C : Set (WeakSpace ℝ E)} (hC : Convex ℝ C) (hCc : IsClosed C) {x : WeakSpace ℝ E} (hx : x ∉ C) :
    ∃ (f : StrongDual ℝ E) (u : ℝ), (∀ y ∈ C, f (nm y) < u) ∧ u < f (nm x) := by
  obtain ⟨f, u, h1, h2⟩ := geometric_hahn_banach_closed_point
    (hC.linear_preimage (toWeakSpace ℝ E).toLinearMap)
    (hCc.preimage WeakSpace.continuous_toWeakSpace : IsClosed ((toWeakSpace ℝ E) ⁻¹' C)) (x := nm x)
    (fun h => hx h)
  exact ⟨f, u, fun y hy => h1 (nm y) hy, h2⟩

lemma isClosed_ball (d : E) (r : ℝ) : IsClosed {x : WeakSpace ℝ E | ‖nm x - d‖ ≤ r} := by
  have h1 : {x : WeakSpace ℝ E | ‖nm x - d‖ ≤ r} = nm ⁻¹' (Metric.closedBall d r) := by
    ext x; simp [dist_eq_norm]
  rw [h1]
  refine isClosed_of_norm ((convex_closedBall d r).linear_preimage (nm (E := E)).toLinearMap) ?_
  exact Metric.isClosed_closedBall

lemma convex_ball (d : E) (r : ℝ) : Convex ℝ {x : WeakSpace ℝ E | ‖nm x - d‖ ≤ r} := by
  have h1 : {x : WeakSpace ℝ E | ‖nm x - d‖ ≤ r} = nm ⁻¹' (Metric.closedBall d r) := by
    ext x; simp [dist_eq_norm]
  rw [h1]; exact (convex_closedBall d r).linear_preimage (nm (E := E)).toLinearMap

lemma convex_le (f : StrongDual ℝ E) (c : ℝ) : Convex ℝ {x : WeakSpace ℝ E | f (nm x) ≤ c} :=
  (convex_Iic c).linear_preimage ((f : E →ₗ[ℝ] ℝ) ∘ₗ (nm (E := E)).toLinearMap)

/-- A weakly compact set is bounded. -/
lemma exists_bound {K : Set (WeakSpace ℝ E)} (hK : IsCompact K) :
    ∃ D : ℝ, 0 < D ∧ ∀ x ∈ K, ∀ y ∈ K, ‖nm x - nm y‖ ≤ D := by
  have h1 : Bornology.IsBounded (nm '' K) := by
    refine Eberlein.RelCountCompact.isBounded (𝕜 := ℝ) fun u hu => ?_
    have hu' : ∀ n, toWeakSpace ℝ E (u n) ∈ K := fun n => by
      obtain ⟨x, hx, h⟩ := hu n
      rw [← h]; exact hx
    obtain ⟨x, -, hx⟩ := hK.exists_mapClusterPt (f := atTop) (u := fun n => toWeakSpace ℝ E (u n))
      (le_principal_iff.2 (Filter.mem_map.2 (Eventually.of_forall hu')))
    exact ⟨nm x, hx⟩
  obtain ⟨C, hC⟩ := h1.exists_norm_le
  refine ⟨max (2 * C) 1, lt_max_of_lt_right one_pos, fun x hx y hy => ?_⟩
  have := norm_sub_le (nm x) (nm y)
  refine le_max_of_le_left ?_
  linarith [hC _ (mem_image_of_mem nm hx), hC _ (mem_image_of_mem nm hy)]

/-! ## Slices of small diameter -/

lemma isCompact_convexJoin {K L : Set (WeakSpace ℝ E)} (hK : IsCompact K) (hL : IsCompact L) :
    IsCompact (convexJoin ℝ K L) := by
  have h : convexJoin ℝ K L = (fun p : ℝ × WeakSpace ℝ E × WeakSpace ℝ E => (1 - p.1) • p.2.1 + p.1 • p.2.2) ''
      (Icc (0 : ℝ) 1 ×ˢ K ×ˢ L) := by
    ext z
    rw [mem_convexJoin]
    constructor
    · rintro ⟨a, ha, b, hb, hz⟩
      rw [segment_eq_image] at hz
      obtain ⟨t, ht, rfl⟩ := hz
      exact ⟨(t, a, b), ⟨ht, ha, hb⟩, rfl⟩
    · rintro ⟨⟨t, a, b⟩, ⟨ht, ha, hb⟩, rfl⟩
      refine ⟨a, ha, b, hb, ?_⟩
      rw [segment_eq_image]; exact ⟨t, ht, rfl⟩
  rw [h]
  refine (isCompact_Icc.prod (hK.prod hL)).image ?_
  fun_prop

/-- Among the weakly closed subsets of `Q` on which every functional has the same supremum as on `Q`, there
is a minimal one. -/
lemma exists_minimal {Q : Set (WeakSpace ℝ E)} (hQ : IsCompact Q) :
    ∃ P, Minimal (· ∈ {P : Set (WeakSpace ℝ E) | P ⊆ Q ∧ IsClosed P ∧
      ∀ (f : StrongDual ℝ E), ∀ x ∈ Q, ∃ p ∈ P, f (nm x) ≤ f (nm p)}) P := by
  refine (fun h => (zorn_superset_nonempty {P : Set (WeakSpace ℝ E) | P ⊆ Q ∧ IsClosed P ∧
      ∀ (f : StrongDual ℝ E), ∀ x ∈ Q, ∃ p ∈ P, f (nm x) ≤ f (nm p)} h Q ⟨Subset.rfl, hQ.isClosed, fun f x hx => ⟨x, hx, le_rfl⟩⟩).imp
    fun P hP => hP.2) fun c hc hch hne => ?_
  refine ⟨⋂₀ c, ⟨?_, isClosed_sInter fun P hP => (hc hP).2.1, fun f x hx => ?_⟩, fun P hP => sInter_subset_of_mem hP⟩
  · obtain ⟨P, hP⟩ := hne
    exact (sInter_subset_of_mem hP).trans (hc hP).1
  haveI : Nonempty c := hne.to_subtype
  have hcl : IsClosed {p : WeakSpace ℝ E | f (nm x) ≤ f (nm p)} := isClosed_le continuous_const (continuous_eval f)
  have h1 : (⋂ P : c, (P : Set (WeakSpace ℝ E)) ∩ {p | f (nm x) ≤ f (nm p)}).Nonempty := by
    refine IsCompact.nonempty_iInter_of_directed_nonempty_isCompact_isClosed _ (fun P P' => ?_) (fun P => ?_)
      (fun P => ?_) fun P => ?_
    · rcases hch.total P.2 P'.2 with h | h
      · exact ⟨P, inter_subset_inter_left _ Subset.rfl, inter_subset_inter_left _ h⟩
      · exact ⟨P', inter_subset_inter_left _ h, inter_subset_inter_left _ Subset.rfl⟩
    · obtain ⟨p, hp, h⟩ := (hc P.2).2.2 f x hx
      exact ⟨p, hp, h⟩
    · exact (hQ.of_isClosed_subset (hc P.2).2.1 (hc P.2).1).inter_right hcl
    · exact (hc P.2).2.1.inter hcl
  obtain ⟨p, hp⟩ := h1
  rw [mem_iInter] at hp
  exact ⟨p, fun P hP => (hp ⟨P, hP⟩).1, (hp ⟨_, (Classical.arbitrary c).2⟩).2⟩

/-- **Namioka–Asplund**: a norm-separable weakly compact convex set has slices of arbitrarily small diameter. -/
lemma exists_slice {Q : Set (WeakSpace ℝ E)} (hQ : IsCompact Q) (hQc : Convex ℝ Q) (hQn : Q.Nonempty)
    (hQs : TopologicalSpace.IsSeparable (nm '' Q)) {ε : ℝ} (hε : 0 < ε) :
    ∃ (f : StrongDual ℝ E) (c : ℝ), (∃ z ∈ Q, c < f (nm z)) ∧
      ∀ x ∈ Q, ∀ y ∈ Q, c < f (nm x) → c < f (nm y) → ‖nm x - nm y‖ ≤ ε := by
  obtain ⟨P, hP⟩ := exists_minimal hQ
  obtain ⟨hPQ, hPc, hPf⟩ := hP.prop
  have hPcomp : IsCompact P := hQ.of_isClosed_subset hPc hPQ
  haveI : CompactSpace P := isCompact_iff_compactSpace.1 hPcomp
  obtain ⟨q, hq⟩ := hQn
  haveI : Nonempty P := by obtain ⟨p, hp, -⟩ := hPf 0 q hq; exact ⟨⟨p, hp⟩⟩
  -- Baire: a weakly open subset of `P` lies in a small ball
  obtain ⟨d, W, hW, hWP, hWd⟩ : ∃ (d : E) (W : Set (WeakSpace ℝ E)), IsOpen W ∧ (W ∩ P).Nonempty ∧
      ∀ x ∈ W ∩ P, ‖nm x - d‖ ≤ ε / 4 := by
    obtain ⟨D, hD, hDQ⟩ := hQs
    haveI : Countable D := hD.to_subtype
    obtain ⟨d, hd⟩ := nonempty_interior_of_iUnion_of_closed
      (f := fun d : D => {x : P | ‖nm (x : WeakSpace ℝ E) - d‖ ≤ ε / 4})
      (fun d => (isClosed_ball (d : E) (ε / 4)).preimage continuous_subtypeVal) (by
        refine eq_univ_of_forall fun x => mem_iUnion.2 ?_
        obtain ⟨d, hd, h⟩ := Metric.mem_closure_iff.1 (hDQ (mem_image_of_mem nm (hPQ x.2))) (ε / 4) (by positivity)
        exact ⟨⟨d, hd⟩, by rw [mem_setOf_eq, ← dist_eq_norm]; exact h.le⟩)
    obtain ⟨W, hW, hWi⟩ := isOpen_induced_iff.1 (isOpen_interior
      (s := {x : P | ‖nm (x : WeakSpace ℝ E) - d‖ ≤ ε / 4}))
    obtain ⟨x, hx⟩ := hd
    refine ⟨d, W, hW, ⟨x, ?_, x.2⟩, fun y hy => ?_⟩
    · rw [← hWi] at hx; exact hx
    · have : (⟨y, hy.2⟩ : P) ∈ Subtype.val ⁻¹' W := hy.1
      rw [hWi] at this
      exact interior_subset this
  -- by minimality a functional is strictly smaller on the rest of `P`
  obtain ⟨f, x₀, hx₀, s, hs, hsP⟩ : ∃ (f : StrongDual ℝ E), ∃ x₀ ∈ Q, ∃ s < f (nm x₀), ∀ p ∈ P \ W, f (nm p) ≤ s := by
    have hcl : IsClosed (P \ W) := hPc.sdiff hW
    have h1 : ¬ ∀ (f : StrongDual ℝ E), ∀ x ∈ Q, ∃ p ∈ P \ W, f (nm x) ≤ f (nm p) := fun h => by
      obtain ⟨x, hx, hxP⟩ := hWP
      exact (hP.le_of_le ⟨diff_subset.trans hPQ, hcl, h⟩ diff_subset hxP).2 hx
    push Not at h1
    obtain ⟨f, x₀, hx₀, h⟩ := h1
    rcases (P \ W).eq_empty_or_nonempty with he | hne
    · exact ⟨f, x₀, hx₀, f (nm x₀) - 1, by linarith, fun p hp => by rw [he] at hp; exact hp.elim⟩
    · obtain ⟨p, hp, hmax⟩ := (hQ.of_isClosed_subset hcl (diff_subset.trans hPQ)).exists_isMaxOn hne
        (continuous_eval f).continuousOn
      exact ⟨f, x₀, hx₀, f (nm p), h p hp, fun p' hp' => hmax hp'⟩
  let K₁ : Set (WeakSpace ℝ E) := Q ∩ {x | f (nm x) ≤ s}
  let K₂ : Set (WeakSpace ℝ E) := Q ∩ {x | ‖nm x - d‖ ≤ ε / 4}
  have hK₁ : IsCompact K₁ := hQ.inter_right (isClosed_le (continuous_eval f) continuous_const)
  have hK₂ : IsCompact K₂ := hQ.inter_right (isClosed_ball d _)
  have hK₁c : Convex ℝ K₁ := hQc.inter (convex_le f s)
  have hK₂c : Convex ℝ K₂ := hQc.inter (convex_ball d _)
  have hK₂n : K₂.Nonempty := by
    obtain ⟨x, hx⟩ := hWP; exact ⟨x, hPQ hx.2, hWd x hx⟩
  have hPK : ∀ p ∈ P, p ∈ K₁ ∨ p ∈ K₂ := fun p hp => by
    by_cases hpW : p ∈ W
    · exact Or.inr ⟨hPQ hp, hWd p ⟨hpW, hp⟩⟩
    · exact Or.inl ⟨hPQ hp, hsP p ⟨hp, hpW⟩⟩
  -- every point of `Q` is a combination of a point where `f ≤ s` and a point of the small ball
  have hdec : ∀ x ∈ Q, ∃ x₁ ∈ Q, ∃ x₂ ∈ K₂, ∃ t : ℝ, 0 ≤ t ∧ t ≤ 1 ∧ (t = 0 ∨ f (nm x₁) ≤ s) ∧
      x = t • x₁ + (1 - t) • x₂ := fun x hx => by
    rcases K₁.eq_empty_or_nonempty with he | hne
    · have hxK : x ∈ K₂ := by
        by_contra hcon
        obtain ⟨g, u, h1, h2⟩ := separate hK₂c hK₂.isClosed hcon
        obtain ⟨p, hp, h3⟩ := hPf g x hx
        rcases hPK p hp with h | h
        · rw [he] at h; exact h
        · linarith [h1 p h]
      exact ⟨x, hx, x, hxK, 0, le_rfl, zero_le_one, Or.inl rfl, by simp⟩
    · have hxK : x ∈ convexJoin ℝ K₁ K₂ := by
        by_contra hcon
        obtain ⟨g, u, h1, h2⟩ := separate (hK₁c.convexJoin hK₂c) (isCompact_convexJoin hK₁ hK₂).isClosed hcon
        obtain ⟨p, hp, h3⟩ := hPf g x hx
        rcases hPK p hp with h | h
        · linarith [h1 p (subset_convexJoin_left hK₂n h)]
        · linarith [h1 p (subset_convexJoin_right hne h)]
      obtain ⟨x₁, hx₁, x₂, hx₂, a, b, ha, hb, hab, rfl⟩ := mem_convexJoin.1 hxK
      exact ⟨x₁, hx₁.1, x₂, hx₂, a, ha, by linarith, Or.inr hx₁.2, by rw [← hab, add_sub_cancel_left]⟩
  obtain ⟨m, hm, hmax⟩ := hQ.exists_isMaxOn ⟨q, hq⟩ (continuous_eval f).continuousOn
  have hMs : 0 < f (nm m) - s := by have : f (nm x₀) ≤ f (nm m) := hmax hx₀; linarith
  obtain ⟨D, hD, hDb⟩ := exists_bound hQ
  have hball : ∀ x ∈ Q, f (nm m) - (f (nm m) - s) * (ε / (4 * D)) < f (nm x) → ‖nm x - d‖ ≤ ε / 2 := by
    intro x hx hfx
    obtain ⟨x₁, hx₁, x₂, hx₂, t, ht0, ht1, hts, rfl⟩ := hdec x hx
    have h1 : f (nm x₂) ≤ f (nm m) := hmax hx₂.1
    have ht : t ≤ ε / (4 * D) := by
      rcases hts with rfl | hts
      · positivity
      · rw [map_add, map_add, map_smul, map_smul, map_smul, map_smul, smul_eq_mul, smul_eq_mul] at hfx
        by_contra hlt
        push Not at hlt
        nlinarith [mul_le_mul_of_nonneg_left hts ht0, mul_le_mul_of_nonneg_left h1 (sub_nonneg.2 ht1)]
    have h2 : nm (t • x₁ + (1 - t) • x₂) - d = t • (nm x₁ - nm x₂) + (nm x₂ - d) := by
      rw [map_add, map_smul, map_smul]; module
    rw [h2]
    have h3 : ‖t • (nm x₁ - nm x₂)‖ ≤ ε / 4 := by
      rw [norm_smul, Real.norm_of_nonneg ht0]
      calc t * ‖nm x₁ - nm x₂‖ ≤ ε / (4 * D) * D := by gcongr; exact hDb _ hx₁ _ hx₂.1
        _ = ε / 4 := by field_simp
    have h4 : ‖nm x₂ - d‖ ≤ ε / 4 := hx₂.2
    linarith [norm_add_le (t • (nm x₁ - nm x₂)) (nm x₂ - d)]
  refine ⟨f, f (nm m) - (f (nm m) - s) * (ε / (4 * D)), ⟨m, hm, sub_lt_self _ (by positivity)⟩, fun x hx y hy h1 h2 => ?_⟩
  have h3 := norm_sub_le (nm x - d) (nm y - d)
  rw [sub_sub_sub_cancel_right] at h3
  linarith [hball x hx h1, hball y hy h2]

/-! ## Fixed points -/

/-- `T` is affine on the convex set `K`. -/
def AffineOn {V : Type*} [AddCommGroup V] [Module ℝ V] (K : Set V) (T : V → V) : Prop :=
  ∀ x ∈ K, ∀ y ∈ K, ∀ a b : ℝ, 0 ≤ a → 0 ≤ b → a + b = 1 → T (a • x + b • y) = a • T x + b • T y

/-- Markov–Kakutani for one map. -/
lemma exists_fixed {K : Set (WeakSpace ℝ E)} (hK : IsCompact K) (hKc : Convex ℝ K) (hKn : K.Nonempty)
    {T : WeakSpace ℝ E → WeakSpace ℝ E} (hT : ContinuousOn T K) (hm : MapsTo T K K) (ha : AffineOn K T) :
    ∃ x ∈ K, T x = x := by
  obtain ⟨x, hx⟩ := hKn
  have hit : ∀ n, T^[n] x ∈ K := fun n => (hm.iterate n) hx
  have h1 : ∀ n : ℕ, ∃ y ∈ K, ((n : ℝ) + 1) • (T y - y) = T^[n + 1] x - x := fun n => by
    induction n with
    | zero => exact ⟨x, hx, by simp⟩
    | succ n ih =>
      obtain ⟨y, hy, h⟩ := ih
      have hpos : (0 : ℝ) < n + 2 := by positivity
      have hsum : ((n : ℝ) + 1) / (n + 2) + 1 / (n + 2) = 1 := by field_simp; ring
      refine ⟨(((n : ℝ) + 1) / (n + 2)) • y + (1 / ((n : ℝ) + 2)) • T^[n + 1] x,
        hKc hy (hit _) (by positivity) (by positivity) hsum, ?_⟩
      rw [ha _ hy _ (hit _) _ _ (by positivity) (by positivity) hsum, ← Function.iterate_succ_apply' T]
      have e1 : ((n + 1 : ℕ) : ℝ) + 1 = n + 2 := by push_cast; ring
      rw [e1]
      have e2 : ((n : ℝ) + 2) * (((n : ℝ) + 1) / (n + 2)) = n + 1 := by field_simp
      have e3 : ((n : ℝ) + 2) * (1 / ((n : ℝ) + 2)) = 1 := by field_simp
      calc ((n : ℝ) + 2) • ((((n : ℝ) + 1) / (n + 2)) • T y + (1 / ((n : ℝ) + 2)) • T^[n + 1 + 1] x -
            ((((n : ℝ) + 1) / (n + 2)) • y + (1 / ((n : ℝ) + 2)) • T^[n + 1] x))
          = (((n : ℝ) + 2) * (((n : ℝ) + 1) / (n + 2))) • (T y - y) +
            (((n : ℝ) + 2) * (1 / ((n : ℝ) + 2))) • (T^[n + 1 + 1] x - T^[n + 1] x) := by module
        _ = T^[n + 1 + 1] x - x := by rw [e2, e3, h, one_smul]; abel
  choose y hyK hy using h1
  obtain ⟨z, hz, hclus⟩ := hK.exists_mapClusterPt (f := atTop) (u := y)
    (le_principal_iff.2 (Filter.mem_map.2 (Eventually.of_forall hyK)))
  refine ⟨z, hz, ?_⟩
  obtain ⟨D, hD, hDb⟩ := exists_bound hK
  have h0 : ∀ f : StrongDual ℝ E, f (nm (T z) - nm z) = 0 := fun f => by
    have hc : ContinuousOn (fun w => f (nm (T w)) - f (nm w)) K :=
      ((continuous_eval f).comp_continuousOn hT).sub (continuous_eval f).continuousOn
    rw [map_sub]
    by_contra hne
    have hpos : 0 < |f (nm (T z)) - f (nm z)| / 2 := by have := abs_pos.2 hne; positivity
    have h2 : ∀ᶠ w in 𝓝[K] z, |f (nm (T z)) - f (nm z)| / 2 < |f (nm (T w)) - f (nm w)| :=
      (hc z hz).abs.eventually (lt_mem_nhds (by linarith))
    have h3 : ∃ᶠ n in atTop, |f (nm (T z)) - f (nm z)| / 2 < |f (nm (T (y n))) - f (nm (y n))| := by
      have h4 := hclus.frequently (mem_nhdsWithin_iff_eventually.1 h2)
      exact h4.mono fun n hn => hn (hyK n)
    have h5 : Tendsto (fun n : ℕ => ‖f‖ * D * (1 / ((n : ℝ) + 1))) atTop (𝓝 0) := by
      simpa using tendsto_one_div_add_atTop_nhds_zero_nat.const_mul (‖f‖ * D)
    obtain ⟨n, hn1, hn2⟩ := (h3.and_eventually (h5.eventually (gt_mem_nhds hpos))).exists
    have hn : (0 : ℝ) < n + 1 := by positivity
    have h6 : ((n : ℝ) + 1) * (f (nm (T (y n))) - f (nm (y n))) = f (nm (T^[n + 1] x) - nm x) := by
      rw [← map_sub nm, ← hy n, map_smul, map_smul, map_sub, map_sub, smul_eq_mul]
    have h7 : |f (nm (T (y n))) - f (nm (y n))| ≤ ‖f‖ * D * (1 / ((n : ℝ) + 1)) := by
      rw [mul_one_div, le_div_iff₀ hn]
      calc |f (nm (T (y n))) - f (nm (y n))| * ((n : ℝ) + 1)
          = |((n : ℝ) + 1) * (f (nm (T (y n))) - f (nm (y n)))| := by rw [abs_mul, abs_of_pos hn, mul_comm]
        _ ≤ ‖f‖ * D := by
          rw [h6]; exact (f.le_opNorm _).trans (by gcongr; exact hDb _ (hit _) _ hx)
    linarith
  have h1 := SeparatingDual.eq_zero_of_forall_dual_eq_zero (R := ℝ) h0
  exact (nm (E := E)).injective (sub_eq_zero.1 h1)

/-- The hypotheses on the semigroup, in `E` with its weak topology. -/
structure Good (K : Set (WeakSpace ℝ E)) (S : Set (WeakSpace ℝ E → WeakSpace ℝ E)) : Prop where
  id_mem : id ∈ S
  comp_mem : ∀ T ∈ S, ∀ T' ∈ S, T ∘ T' ∈ S
  mapsTo : ∀ T ∈ S, MapsTo T K K
  continuousOn : ∀ T ∈ S, ContinuousOn T K
  affine : ∀ T ∈ S, AffineOn K T
  distal : ∀ x ∈ K, ∀ y ∈ K, x ≠ y → ∃ ε > 0, ∀ T ∈ S, ε ≤ ‖nm (T x) - nm (T y)‖

/-- Common fixed points of finitely many maps. -/
lemma exists_fixed_finset {K : Set (WeakSpace ℝ E)} (hK : IsCompact K) (hKc : Convex ℝ K) (hKn : K.Nonempty)
    {S : Set (WeakSpace ℝ E → WeakSpace ℝ E)} (hS : Good K S) (s : Finset (WeakSpace ℝ E → WeakSpace ℝ E))
    (hs : ∀ T ∈ s, T ∈ S) : ∃ x ∈ K, ∀ T ∈ s, T x = x := by
  classical
  rcases s.eq_empty_or_nonempty with rfl | hsn
  · obtain ⟨x, hx⟩ := hKn; exact ⟨x, hx, by simp⟩
  -- a fixed point of the average
  have hn : (0 : ℝ) < s.card := by exact_mod_cast hsn.card_pos
  obtain ⟨x₀, hx₀, hfix⟩ := exists_fixed hK hKc hKn (T := fun x => ∑ T ∈ s, (s.card : ℝ)⁻¹ • T x)
    (continuousOn_finsetSum _ fun T hT => (hS.continuousOn T (hs T hT)).const_smul _)
    (fun x hx => hKc.sum_mem (fun _ _ => by positivity)
      (by rw [Finset.sum_const, nsmul_eq_mul, mul_inv_cancel₀ hn.ne']) fun T hT => hS.mapsTo T (hs T hT) hx)
    (fun x hx y hy a b ha hb hab => by
      simp only [Finset.smul_sum]
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun T hT => ?_
      rw [hS.affine T (hs T hT) x hx y hy a b ha hb hab]; module)
  refine ⟨x₀, hx₀, ?_⟩
  by_contra hcon
  push Not at hcon
  -- the maps that move `x₀`
  let s' := s.filter fun T => T x₀ ≠ x₀
  have hs' : ∀ T ∈ s', T ∈ S ∧ T x₀ ≠ x₀ := fun T hT =>
    ⟨hs T (Finset.mem_filter.1 hT).1, (Finset.mem_filter.1 hT).2⟩
  have hsn' : s'.Nonempty := by
    obtain ⟨T, hT, h⟩ := hcon; exact ⟨T, Finset.mem_filter.2 ⟨hT, h⟩⟩
  have hn' : (0 : ℝ) < s'.card := by exact_mod_cast hsn'.card_pos
  have havg : ∑ T ∈ s', (s'.card : ℝ)⁻¹ • T x₀ = x₀ := by
    have h1 : ∑ T ∈ s, (T x₀ - x₀) = 0 := by
      have h2 := congrArg (fun z => (s.card : ℝ) • z) hfix
      simp only [← Finset.smul_sum] at h2
      rw [smul_inv_smul₀ hn.ne'] at h2
      rw [Finset.sum_sub_distrib, h2, Finset.sum_const, ← Nat.cast_smul_eq_nsmul ℝ, sub_self]
    have h3 : ∑ T ∈ s', (T x₀ - x₀) = 0 := by
      rw [← h1]
      exact Finset.sum_subset (Finset.filter_subset _ _) fun T hT hT' => by
        rw [sub_eq_zero]; by_contra h; exact hT' (Finset.mem_filter.2 ⟨hT, h⟩)
    rw [Finset.sum_sub_distrib, Finset.sum_const, ← Nat.cast_smul_eq_nsmul ℝ, sub_eq_zero] at h3
    rw [← Finset.smul_sum, h3, inv_smul_smul₀ hn'.ne']
  -- words in these maps
  let w : List s' → (WeakSpace ℝ E → WeakSpace ℝ E) := fun l => l.foldr (fun T g => (T : WeakSpace ℝ E → _) ∘ g) id
  have hwS : ∀ l, w l ∈ S := fun l => by
    induction l with
    | nil => exact hS.id_mem
    | cons T l ih => exact hS.comp_mem _ (hs' T T.2).1 _ ih
  have hwa : ∀ l (T : s'), w l ((T : WeakSpace ℝ E → _) x₀) = w (l ++ [T]) x₀ := fun l T => by
    induction l with
    | nil => rfl
    | cons T' l ih => exact congrArg T'.1 ih
  let Q : Set (WeakSpace ℝ E) := closure (convexHull ℝ (range fun l => w l x₀))
  have hQK : Q ⊆ K := closure_minimal (convexHull_min (by
    rintro _ ⟨l, rfl⟩; exact hS.mapsTo _ (hwS l) hx₀) hKc) hK.isClosed
  have hwQ : ∀ l, w l x₀ ∈ Q := fun l => subset_closure (subset_convexHull ℝ _ ⟨l, rfl⟩)
  have hQs : TopologicalSpace.IsSeparable (nm '' Q) := by
    have h1 : nm '' Q = closure (convexHull ℝ (range fun l => nm (w l x₀))) := by
      have h2 := (convex_convexHull ℝ (range fun l => nm (w l x₀))).toWeakSpace_closure ℝ
      have h3 : toWeakSpace ℝ E '' convexHull ℝ (range fun l => nm (w l x₀)) =
          convexHull ℝ (range fun l => w l x₀) := by
        have h4 := (toWeakSpace ℝ E).toLinearMap.image_convexHull (range fun l => nm (w l x₀))
        rw [← range_comp] at h4; exact h4
      rw [h3] at h2
      change nm '' closure _ = _
      rw [← h2, ← image_comp]
      exact (image_congr fun x _ => rfl).trans (image_id _)
    rw [h1]
    exact ((countable_range _).isSeparable.span (R := ℝ)).closure.mono (closure_mono (convexHull_min Submodule.subset_span (Submodule.convex _)))
  -- the uniform distance between the orbits
  obtain ⟨ε, hε, hεT⟩ : ∃ ε : ℝ, 0 < ε ∧ ∀ T ∈ s', ∀ R ∈ S, ε ≤ ‖nm (R (T x₀)) - nm (R x₀)‖ := by
    have h1 : ∀ T ∈ s', ∃ ε : ℝ, 0 < ε ∧ ∀ R ∈ S, ε ≤ ‖nm (R (T x₀)) - nm (R x₀)‖ := fun T hT =>
      hS.distal _ (hS.mapsTo T (hs' T hT).1 hx₀) _ hx₀ (hs' T hT).2
    choose! δ hδ hδS using h1
    exact ⟨s'.inf' hsn' δ, (Finset.lt_inf'_iff hsn').2 hδ, fun T hT R hR =>
      (Finset.inf'_le δ hT).trans (hδS T hT R hR)⟩
  obtain ⟨f, c, ⟨z, hz, hcz⟩, hsl⟩ := exists_slice (hK.of_isClosed_subset isClosed_closure hQK)
    (convex_convexHull ℝ _).closure ⟨_, hwQ []⟩ hQs (half_pos hε)
  obtain ⟨l, hl⟩ : ∃ l, c < f (nm (w l x₀)) := by
    by_contra hno
    push Not at hno
    have h1 : Q ⊆ {x | f (nm x) ≤ c} := closure_minimal (convexHull_min (by
      rintro _ ⟨l, rfl⟩; exact hno l) (convex_le f c)) (isClosed_le (continuous_eval f) continuous_const)
    exact absurd (h1 hz) (not_le.2 hcz)
  have hconv : ConvexOn ℝ K fun x => f (nm (w l x)) := ⟨hKc, fun x hx y hy a b ha hb hab => by
    change f (nm (w l (a • x + b • y))) ≤ a • f (nm (w l x)) + b • f (nm (w l y))
    rw [hS.affine _ (hwS l) x hx y hy a b ha hb hab, map_add, map_add, map_smul, map_smul, map_smul, map_smul]⟩
  have hJ := hconv.map_sum_le (t := s') (w := fun _ => (s'.card : ℝ)⁻¹) (p := fun T => T x₀)
    (fun _ _ => by positivity) (by rw [Finset.sum_const, nsmul_eq_mul, mul_inv_cancel₀ hn'.ne'])
    (fun T hT => hS.mapsTo T (hs' T hT).1 hx₀)
  rw [havg] at hJ
  obtain ⟨T, hT, hcT⟩ : ∃ T ∈ s', c < f (nm (w l (T x₀))) := by
    by_contra hno
    push Not at hno
    have h1 : ∑ T ∈ s', (s'.card : ℝ)⁻¹ • f (nm (w l (T x₀))) ≤ ∑ T ∈ s', (s'.card : ℝ)⁻¹ • c :=
      Finset.sum_le_sum fun T hT => by rw [smul_eq_mul, smul_eq_mul]; gcongr; exact hno T hT
    rw [Finset.sum_const, nsmul_eq_mul, smul_eq_mul, mul_inv_cancel_left₀ hn'.ne'] at h1
    linarith
  have h1 := hsl (w l (T x₀)) (by rw [hwa l ⟨T, hT⟩]; exact hwQ _) _ (hwQ l) hcT hl
  have h2 := hεT T hT _ (hwS l)
  linarith

theorem exists_fixed_good {K : Set (WeakSpace ℝ E)} (hK : IsCompact K) (hKc : Convex ℝ K) (hKn : K.Nonempty)
    {S : Set (WeakSpace ℝ E → WeakSpace ℝ E)} (hS : Good K S) : ∃ x ∈ K, ∀ T ∈ S, T x = x := by
  classical
  have hcl : ∀ T : S, IsClosed {x | x ∈ K ∧ (T : WeakSpace ℝ E → _) x = x} := fun T =>
    ((hS.continuousOn T T.2).prodMk continuousOn_id).preimage_isClosed_of_isClosed hK.isClosed isClosed_diagonal
  obtain ⟨x, hxK, hx⟩ := hK.inter_iInter_nonempty _ hcl fun u => by
    obtain ⟨x, hx, h⟩ := exists_fixed_finset hK hKc hKn hS (u.image Subtype.val) fun T hT => by
      obtain ⟨T', -, rfl⟩ := Finset.mem_image.1 hT; exact T'.2
    exact ⟨x, hx, mem_iInter₂.2 fun T hT => ⟨hx, h _ (Finset.mem_image_of_mem _ hT)⟩⟩
  exact ⟨x, hxK, fun T hT => (mem_iInter.1 hx ⟨T, hT⟩).2⟩

/-- Ryll-Nardzewski's theorem for noncontracting (distal) semigroups: let `K` be a nonempty convex weakly
compact subset of a normed space, and `S` a semigroup of weakly continuous affine maps of `K` to itself such that
for `x ≠ y` in `K` the distances `‖T x - T y‖`, `T ∈ S`, are bounded below by a positive number. Then the maps
in `S` have a common fixed point in `K`. -/
theorem ryll_nardzewski_distal {K : Set E} (hK : IsCompact (toWeakSpace ℝ E '' K)) (hKc : Convex ℝ K)
    (hKn : K.Nonempty) {S : Set (E → E)} (hcomp : ∀ T ∈ S, ∀ T' ∈ S, T ∘ T' ∈ S) (hm : ∀ T ∈ S, MapsTo T K K)
    (hc : ∀ T ∈ S, ContinuousOn (fun x : WeakSpace ℝ E => toWeakSpace ℝ E (T ((toWeakSpace ℝ E).symm x)))
      (toWeakSpace ℝ E '' K))
    (ha : ∀ T ∈ S, AffineOn K T)
    (hd : ∀ x ∈ K, ∀ y ∈ K, x ≠ y → ∃ ε > 0, ∀ T ∈ S, ε ≤ ‖T x - T y‖) :
    ∃ x ∈ K, ∀ T ∈ S, T x = x := by
  obtain ⟨_, ⟨x, hx, rfl⟩, h⟩ := exists_fixed_good hK (hKc.linear_image (toWeakSpace ℝ E).toLinearMap) (hKn.image _)
    (S := insert id {T | ∃ T' ∈ S, T = fun x => toWeakSpace ℝ E (T' ((toWeakSpace ℝ E).symm x))})
    { id_mem := mem_insert _ _
      comp_mem := by
        rintro T (rfl | ⟨T, hT, rfl⟩) T' hT'
        · exact hT'
        · rcases hT' with rfl | ⟨T', hT', rfl⟩
          · exact Or.inr ⟨T, hT, rfl⟩
          · exact Or.inr ⟨T ∘ T', hcomp T hT T' hT', rfl⟩
      mapsTo := by
        rintro T (rfl | ⟨T, hT, rfl⟩)
        · exact mapsTo_id _
        · rintro _ ⟨x, hx, rfl⟩; exact ⟨T x, hm T hT hx, rfl⟩
      continuousOn := by
        rintro T (rfl | ⟨T, hT, rfl⟩)
        · exact continuousOn_id
        · exact hc T hT
      affine := by
        rintro T (rfl | ⟨T, hT, rfl⟩)
        · intro x _ y _ a b _ _ _; rfl
        · rintro _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩ a b h1 h2 h3
          exact congrArg (toWeakSpace ℝ E) (ha T hT x hx y hy a b h1 h2 h3)
      distal := by
        rintro _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩ hxy
        have hne : x ≠ y := fun h => hxy (by rw [h])
        obtain ⟨ε, hε, h⟩ := hd x hx y hy hne
        refine ⟨min ε ‖x - y‖, lt_min hε (norm_pos_iff.2 (sub_ne_zero.2 hne)), ?_⟩
        rintro T (rfl | ⟨T, hT, rfl⟩)
        · exact min_le_right _ _
        · exact (min_le_left _ _).trans (h T hT) }
  exact ⟨x, hx, fun T hT => h _ (Or.inr ⟨T, hT, rfl⟩)⟩

/-- An affine map of a convex set which is continuous for the norm is weakly continuous. -/
lemma continuousOn_weak {K : Set E} (hK : IsClosed K) (hKc : Convex ℝ K) {T : E → E} (hT : ContinuousOn T K)
    (ha : AffineOn K T) :
    ContinuousOn (fun x : WeakSpace ℝ E => toWeakSpace ℝ E (T ((toWeakSpace ℝ E).symm x)))
      (toWeakSpace ℝ E '' K) := by
  rw [continuousOn_iff_continuous_domRestrict]
  refine WeakSpace.continuous_of_continuous_eval fun f => ?_
  have key : ∀ (g : StrongDual ℝ E) (c : ℝ), IsClosed {x : WeakSpace ℝ E | x ∈ toWeakSpace ℝ E '' K ∧ g (T (nm x)) ≤ c} :=
    fun g c => by
      refine isClosed_of_norm ?_ ?_
      · rintro _ ⟨⟨x, hx, rfl⟩, h1⟩ _ ⟨⟨y, hy, rfl⟩, h2⟩ a b h3 h4 h5
        refine ⟨⟨a • x + b • y, hKc hx hy h3 h4 h5, rfl⟩, ?_⟩
        change g (T (a • x + b • y)) ≤ c
        rw [ha x hx y hy a b h3 h4 h5, map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]
        have h1 : g (T x) ≤ c := h1
        have h2 : g (T y) ≤ c := h2
        calc a * g (T x) + b * g (T y) ≤ a * c + b * c := by gcongr
          _ = c := by rw [← add_mul, h5, one_mul]
      · have h1 : toWeakSpace ℝ E ⁻¹' {x : WeakSpace ℝ E | x ∈ toWeakSpace ℝ E '' K ∧ g (T (nm x)) ≤ c} =
            K ∩ (fun x => g (T x)) ⁻¹' Iic c := by
          ext x
          constructor
          · rintro ⟨⟨y, hy, h⟩, h'⟩
            have : y = x := (toWeakSpace ℝ E).injective h
            exact ⟨this ▸ hy, h'⟩
          · rintro ⟨h, h'⟩; exact ⟨⟨x, h, rfl⟩, h'⟩
        rw [h1]
        exact (g.continuous.comp_continuousOn hT).preimage_isClosed_of_isClosed hK isClosed_Iic
  refine OrderTopology.continuous_iff.2 fun c => ⟨?_, ?_⟩
  · have h1 := ((key f c).preimage (continuous_subtypeVal (p := (· ∈ toWeakSpace ℝ E '' K)))).isOpen_compl
    convert h1 using 1
    ext x
    simp only [mem_preimage, mem_Ioi, mem_compl_iff, mem_ofPred_eq, not_and, not_le]
    exact ⟨fun h _ => h, fun h => h x.2⟩
  · have h1 := ((key (-f) (-c)).preimage (continuous_subtypeVal (p := (· ∈ toWeakSpace ℝ E '' K)))).isOpen_compl
    convert h1 using 1
    ext x
    simp only [mem_preimage, mem_Iio, mem_compl_iff, mem_ofPred_eq, not_and, not_le]
    exact ⟨fun h _ => neg_lt_neg h, fun h => neg_lt_neg_iff.1 (h x.2)⟩

/-- Q1422083, **Ryll-Nardzewski fixed-point theorem**: let `K` be a nonempty convex subset of a real normed
space that is compact for the weak topology. Then every group, every semigroup and indeed every set `S` of affine
isometries of `K` into itself has a common fixed point in `K`. -/
theorem ryll_nardzewski {K : Set E} (hK : IsCompact (toWeakSpace ℝ E '' K)) (hKc : Convex ℝ K)
    (hKn : K.Nonempty) {S : Set (E → E)} (hm : ∀ T ∈ S, MapsTo T K K)
    (hiso : ∀ T ∈ S, ∀ x ∈ K, ∀ y ∈ K, ‖T x - T y‖ = ‖x - y‖) (ha : ∀ T ∈ S, AffineOn K T) :
    ∃ x ∈ K, ∀ T ∈ S, T x = x := by
  have hKcl : IsClosed K := by
    have := hK.isClosed.preimage WeakSpace.continuous_toWeakSpace
    rwa [preimage_image_eq _ (toWeakSpace ℝ E).injective] at this
  obtain ⟨x, hx, h⟩ := ryll_nardzewski_distal hK hKc hKn
    (S := {T | MapsTo T K K ∧ (∀ x ∈ K, ∀ y ∈ K, ‖T x - T y‖ = ‖x - y‖) ∧ AffineOn K T})
    (fun T hT T' hT' => ⟨hT.1.comp hT'.1, fun x hx y hy => by
      rw [Function.comp_apply, Function.comp_apply, hT.2.1 _ (hT'.1 hx) _ (hT'.1 hy), hT'.2.1 x hx y hy],
      fun x hx y hy a b h1 h2 h3 => by
        rw [Function.comp_apply, hT'.2.2 x hx y hy a b h1 h2 h3,
          hT.2.2 _ (hT'.1 hx) _ (hT'.1 hy) a b h1 h2 h3]; rfl⟩)
    (fun T hT => hT.1)
    (fun T hT => continuousOn_weak hKcl hKc (by
      refine Metric.continuousOn_iff.2 fun x hx ε hε => ⟨ε, hε, fun y hy h => ?_⟩
      rwa [dist_eq_norm, hT.2.1 y hy x hx, ← dist_eq_norm]) hT.2.2)
    (fun T hT => hT.2.2)
    (fun x hx y hy hxy => ⟨‖x - y‖, norm_pos_iff.2 (sub_ne_zero.2 hxy), fun T hT => (hT.2.1 x hx y hy).ge⟩)
  exact ⟨x, hx, fun T hT => h T ⟨hm T hT, hiso T hT, ha T hT⟩⟩

end Thousand.RyllNardzewski
