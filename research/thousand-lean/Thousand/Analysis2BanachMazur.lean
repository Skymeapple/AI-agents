import Mathlib.Analysis.Normed.Module.WeakDual
import Mathlib.Analysis.Normed.Module.HahnBanach
import Mathlib.Analysis.InnerProductSpace.Projection.Minimal
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Topology.MetricSpace.HausdorffAlexandroff
import Mathlib.Topology.TietzeExtension
import Mathlib.Topology.ContinuousMap.Compact

/-! # The Banach–Mazur theorem: `C([0, 1])` contains every separable Banach space -/

open Set Filter Topology Metric

namespace Thousand.BanachMazur

section Projection

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]

/-- The nearest point projection on a compact convex set, as a continuous retraction. -/
lemma exists_retraction {K : Set H} (hne : K.Nonempty) (hc : IsCompact K) (hconv : Convex ℝ K) :
    ∃ P : H → H, Continuous P ∧ (∀ u, P u ∈ K) ∧ ∀ u ∈ K, P u = u := by
  choose P hPK hP using exists_norm_eq_iInf_of_complete_convex hne hc.isComplete hconv
  have hP' : ∀ u, ∀ w ∈ K, inner ℝ (u - P u) (w - P u) ≤ 0 := fun u =>
    (norm_eq_iInf_iff_real_inner_le_zero hconv (hPK u)).1 (hP u)
  refine ⟨P, ?_, hPK, fun u hu => ?_⟩
  · refine LipschitzWith.continuous (K := 1) (LipschitzWith.of_dist_le_mul fun u w => ?_)
    rw [NNReal.coe_one, one_mul, dist_eq_norm, dist_eq_norm]
    have h1 := hP' u (P w) (hPK w)
    have h2 := hP' w (P u) (hPK u)
    have h3 : inner ℝ (P u - P w) (P u - P w) ≤ inner ℝ (u - w) (P u - P w) := by
      have : inner ℝ (u - w) (P u - P w) - inner ℝ (P u - P w) (P u - P w) =
          -inner ℝ (u - P u) (P w - P u) - inner ℝ (w - P w) (P u - P w) := by
        rw [← neg_sub (P u) (P w), inner_neg_right, neg_neg, ← inner_sub_left, ← inner_sub_left]
        congr 1; abel
      linarith
    rw [real_inner_self_eq_norm_sq] at h3
    have h4 := h3.trans (real_inner_le_norm _ _)
    by_contra hlt
    push Not at hlt
    nlinarith [norm_nonneg (u - w)]
  · have h1 := hP' u u hu
    rw [real_inner_self_nonpos] at h1
    exact (sub_eq_zero.1 h1).symm

end Projection

/-- The Hilbert space `ℓ²` and its standard basis. -/
abbrev L2 := lp (fun _ : ℕ => ℝ) 2

noncomputable def e : HilbertBasis ℕ ℝ L2 := ⟨LinearIsometryEquiv.refl ℝ L2⟩

/-- The weighted embedding of the cube `[-1, 1]^ℕ` into `ℓ²`. -/
noncomputable def S (c : ℕ → ℝ) : L2 := ∑' n, ((1 / 2 : ℝ) ^ n * c n) • e n

lemma norm_term {c : ℕ → ℝ} (hc : ∀ n, |c n| ≤ 1) (n : ℕ) :
    ‖((1 / 2 : ℝ) ^ n * c n) • e n‖ ≤ (1 / 2 : ℝ) ^ n := by
  rw [norm_smul, e.orthonormal.1, mul_one, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs,
    abs_of_pos (by positivity)]
  exact mul_le_of_le_one_right (by positivity) (hc n)

lemma summable_half : Summable fun n : ℕ => (1 / 2 : ℝ) ^ n :=
  summable_geometric_of_lt_one (by norm_num) (by norm_num)

lemma summable_term {c : ℕ → ℝ} (hc : ∀ n, |c n| ≤ 1) :
    Summable fun n => ((1 / 2 : ℝ) ^ n * c n) • e n :=
  Summable.of_norm_bounded summable_half (norm_term hc)

lemma S_injective {c d : ℕ → ℝ} (hc : ∀ n, |c n| ≤ 1) (hd : ∀ n, |d n| ≤ 1) (h : S c = S d) : c = d := by
  have key : ∀ {c : ℕ → ℝ}, (∀ n, |c n| ≤ 1) → ∀ m, inner ℝ (e m) (S c) = (1 / 2 : ℝ) ^ m * c m := by
    intro c hc m
    rw [S, ← innerSL_apply_apply ℝ, ContinuousLinearMap.map_tsum _ (summable_term hc),
      tsum_eq_single m fun n hn => ?_]
    · rw [map_smul, innerSL_apply_apply, real_inner_self_eq_norm_sq, e.orthonormal.1]; simp
    · rw [map_smul, innerSL_apply_apply, e.orthonormal.2 hn.symm, smul_zero]
  ext m
  have h1 := key hc m
  rw [h, key hd m] at h1
  exact (mul_left_cancel₀ (by positivity) h1).symm

lemma continuous_S {α : Type*} [TopologicalSpace α] {c : α → ℕ → ℝ} (hc : ∀ n, Continuous fun a => c a n)
    (hb : ∀ a n, |c a n| ≤ 1) : Continuous fun a => S (c a) :=
  continuous_tsum (fun n => (continuous_const.mul (hc n)).smul continuous_const) summable_half
    fun n a => norm_term (hb a) n

lemma S_affine {c d : ℕ → ℝ} (hc : ∀ n, |c n| ≤ 1) (hd : ∀ n, |d n| ≤ 1) (a b : ℝ) :
    a • S c + b • S d = S (a • c + b • d) := by
  rw [S, S, S, ← (summable_term hc).tsum_const_smul, ← (summable_term hd).tsum_const_smul,
    ← ((summable_term hc).const_smul a).tsum_add ((summable_term hd).const_smul b)]
  refine tsum_congr fun n => ?_
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, smul_smul, ← add_smul]
  congr 1; ring

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- A continuous surjection of `[0, 1]` onto the dual unit ball of a separable space. -/
lemma exists_surjection [TopologicalSpace.SeparableSpace E] :
    ∃ Ψ : unitInterval → WeakDual ℝ E, Continuous Ψ ∧
      range Ψ = WeakDual.toStrongDual ⁻¹' closedBall (0 : StrongDual ℝ E) 1 := by
  obtain ⟨K, hK⟩ : ∃ K, K = WeakDual.toStrongDual ⁻¹' closedBall (0 : StrongDual ℝ E) 1 := ⟨_, rfl⟩
  rw [← hK]
  have hKc : IsCompact K := hK ▸ WeakDual.isCompact_closedBall 0 1
  have hKm : ∀ f, f ∈ K ↔ ‖WeakDual.toStrongDual f‖ ≤ 1 := fun f => by rw [hK]; simp
  haveI : CompactSpace K := isCompact_iff_compactSpace.1 hKc
  haveI : TopologicalSpace.MetrizableSpace K := WeakDual.metrizable_of_isCompact ℝ E K hKc
  letI : MetricSpace K := TopologicalSpace.metrizableSpaceMetric K
  haveI : Nonempty K := ⟨⟨0, by rw [hKm]; simp⟩⟩
  -- the coordinates
  let w : ℕ → E := TopologicalSpace.denseSeq E
  let u : ℕ → E := fun n => (1 + ‖w n‖)⁻¹ • w n
  have hu : ∀ n, ‖u n‖ ≤ 1 := fun n => by
    rw [norm_smul, norm_inv, Real.norm_of_nonneg (by positivity), inv_mul_le_iff₀ (by positivity)]; linarith
  let c : WeakDual ℝ E → ℕ → ℝ := fun f n => f (u n)
  have hc : ∀ f ∈ K, ∀ n, |c f n| ≤ 1 := fun f hf n => by
    have h1 := (WeakDual.toStrongDual f).le_opNorm (u n)
    exact h1.trans (mul_le_one₀ ((hKm f).1 hf) (norm_nonneg _) (hu n))
  have hcc : ∀ n, Continuous fun f => c f n := fun n => WeakDual.eval_continuous (u n)
  have hcinj : ∀ f g, c f = c g → f = g := fun f g h => by
    have h1 : ∀ n, f (w n) = g (w n) := fun n => by
      have h2 : f (u n) = g (u n) := congrFun h n
      simp only [u, map_smul] at h2
      exact smul_right_injective ℝ (inv_ne_zero (by positivity)) h2
    exact DFunLike.ext'_iff.2 ((map_continuous f).ext_on (TopologicalSpace.denseRange_denseSeq E)
      (map_continuous g) (by rintro _ ⟨n, rfl⟩; exact h1 n))
  let J : K → L2 := fun f => S (c f)
  have hJc : Continuous J := continuous_S (fun n => (hcc n).comp continuous_subtypeVal) fun f => hc f f.2
  have hJi : Function.Injective J := fun f g h =>
    Subtype.ext (hcinj _ _ (S_injective (hc f f.2) (hc g g.2) h))
  have hJe : IsClosedEmbedding J := hJc.isClosedEmbedding hJi
  have hJconv : Convex ℝ (range J) := by
    rintro _ ⟨f, rfl⟩ _ ⟨g, rfl⟩ a b ha hb hab
    have hmem : a • (f : WeakDual ℝ E) + b • (g : WeakDual ℝ E) ∈ K := by
      refine (Set.ext_iff.1 hK _).2 ?_
      have := convex_closedBall (0 : StrongDual ℝ E) 1 (x := WeakDual.toStrongDual (f : WeakDual ℝ E))
        (by simpa using (hKm f).1 f.2) (y := WeakDual.toStrongDual (g : WeakDual ℝ E))
        (by simpa using (hKm g).1 g.2) ha hb hab
      exact this
    refine ⟨⟨_, hmem⟩, ?_⟩
    change S (c (a • (f : WeakDual ℝ E) + b • (g : WeakDual ℝ E))) = a • S (c f) + b • S (c g)
    rw [S_affine (hc f f.2) (hc g g.2)]; rfl
  obtain ⟨P, hPc, hPK, hPid⟩ := exists_retraction (range_nonempty J) (isCompact_range hJc) hJconv
  -- the map on the Cantor set and its extension
  obtain ⟨q, hqc, hqs⟩ := exists_nat_bool_continuous_surjective_of_compact K
  let s : Set unitInterval := Subtype.val ⁻¹' cantorSet
  have hs : IsClosed s := isClosed_cantorSet.preimage continuous_subtypeVal
  let r : s → K := fun t => q (cantorSetHomeomorphNatToBool ⟨t, t.2⟩)
  have hrc : Continuous r := hqc.comp (cantorSetHomeomorphNatToBool.continuous.comp
    (Continuous.subtype_mk (continuous_subtypeVal.comp continuous_subtypeVal) _))
  have hrs : Function.Surjective r := fun f => by
    obtain ⟨b, rfl⟩ := hqs f
    have hb := (cantorSetHomeomorphNatToBool.symm b).2
    refine ⟨⟨⟨_, cantorSet_subset_unitInterval hb⟩, hb⟩, ?_⟩
    exact congrArg q (cantorSetHomeomorphNatToBool.apply_symm_apply b)
  have hext : ∀ n, ∃ g : C(unitInterval, ℝ), g.restrict s = ⟨fun t => c (r t) n,
      (hcc n).comp (continuous_subtypeVal.comp hrc)⟩ := fun n => ContinuousMap.exists_restrict_eq hs _
  choose g hg using hext
  let d : unitInterval → ℕ → ℝ := fun t n => max (-1) (min 1 (g n t))
  have hd : ∀ t n, |d t n| ≤ 1 := fun t n => abs_le.2 ⟨le_max_left _ _, max_le (by norm_num) (min_le_left _ _)⟩
  have hdr : ∀ t : s, d t = c (r t) := fun t => by
    ext n
    have h1 : g n t = c (r t) n := congrArg (fun F : C(s, ℝ) => F t) (hg n)
    have h2 := abs_le.1 (hc (r t) (r t).2 n)
    change max (-1) (min 1 (g n t)) = _
    rw [h1, min_eq_right h2.2, max_eq_right h2.1]
  have hdc : Continuous fun t => S (d t) :=
    continuous_S (fun n => continuous_const.max (continuous_const.min (g n).continuous)) hd
  choose Φ hΦ using fun t => hPK (S (d t))
  have hΦc : Continuous Φ := by
    rw [hJe.isInducing.continuous_iff]
    have : J ∘ Φ = fun t => P (S (d t)) := funext hΦ
    rw [this]; exact hPc.comp hdc
  refine ⟨fun t => Φ t, continuous_subtypeVal.comp hΦc, ?_⟩
  ext f
  constructor
  · rintro ⟨t, rfl⟩; exact (Φ t).2
  · intro hf
    obtain ⟨t, ht⟩ := hrs ⟨f, hf⟩
    refine ⟨t, ?_⟩
    have h1 : J (Φ t) = J (r t) := by rw [hΦ, hdr]; exact hPid _ ⟨r t, rfl⟩
    change (Φ t : WeakDual ℝ E) = f
    rw [hJi h1, ht]

/-- Q2226610, **Banach–Mazur theorem**: every real separable Banach space is isometrically isomorphic to a
closed subspace of the space `C([0, 1], ℝ)` of continuous functions with the supremum norm: there is a linear
isometry `T : E → C([0, 1], ℝ)`, and its range is closed. -/
theorem banach_mazur [CompleteSpace E] [TopologicalSpace.SeparableSpace E] :
    ∃ T : E →ₗᵢ[ℝ] C(unitInterval, ℝ), IsClosed (range T) := by
  obtain ⟨Ψ, hΨc, hΨ⟩ := exists_surjection (E := E)
  have hb : ∀ t, ‖WeakDual.toStrongDual (Ψ t)‖ ≤ 1 := fun t => by
    have : Ψ t ∈ WeakDual.toStrongDual ⁻¹' closedBall (0 : StrongDual ℝ E) 1 := hΨ ▸ mem_range_self t
    simpa using this
  let T : E →ₗᵢ[ℝ] C(unitInterval, ℝ) :=
    { toFun := fun x => ⟨fun t => Ψ t x, (WeakDual.eval_continuous x).comp hΨc⟩
      map_add' := fun x y => by ext t; exact map_add (Ψ t) x y
      map_smul' := fun a x => by ext t; exact map_smul (Ψ t) a x
      norm_map' := fun x => by
        refine le_antisymm ((ContinuousMap.norm_le _ (norm_nonneg _)).2 fun t => ?_) ?_
        · exact ((WeakDual.toStrongDual (Ψ t)).le_of_opNorm_le (hb t) x).trans_eq (one_mul _)
        · obtain ⟨f, hf1, hf2⟩ := exists_dual_vector'' ℝ x
          have hf : StrongDual.toWeakDual f ∈ range Ψ := by rw [hΨ]; simpa using hf1
          obtain ⟨t, ht⟩ := hf
          have h1 : Ψ t x = ‖x‖ := by rw [ht]; exact hf2
          calc ‖x‖ = ‖Ψ t x‖ := by rw [h1, norm_norm]
            _ ≤ _ := ContinuousMap.norm_coe_le_norm
              (⟨fun t => Ψ t x, (WeakDual.eval_continuous x).comp hΨc⟩ : C(unitInterval, ℝ)) t }
  exact ⟨T, T.isometry.isClosedEmbedding.isClosed_range⟩

end Thousand.BanachMazur
