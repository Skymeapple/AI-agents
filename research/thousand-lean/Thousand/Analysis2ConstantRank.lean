import Mathlib.Analysis.Calculus.InverseFunctionTheorem.ContDiff
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Topology.Algebra.Module.FiniteDimension
import Mathlib.LinearAlgebra.Dimension.DivisionRing

/-! # The constant rank theorem -/

open Set Filter Topology Module

namespace Thousand.ConstantRank

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- `φ` is a `C^n` diffeomorphism of an open set onto an open set. -/
structure IsDiffeo (n : WithTop ℕ∞) {G G' : Type*} [NormedAddCommGroup G] [NormedSpace ℝ G]
    [NormedAddCommGroup G'] [NormedSpace ℝ G'] (φ : OpenPartialHomeomorph G G') : Prop where
  contDiffOn : ContDiffOn ℝ n φ φ.source
  contDiffOn_symm : ContDiffOn ℝ n φ.symm φ.target

lemma IsDiffeo.restr {n : WithTop ℕ∞} {φ : OpenPartialHomeomorph E F} (h : IsDiffeo n φ) {s : Set E}
    (hs : IsOpen s) : IsDiffeo n (φ.restrOpen s hs) where
  contDiffOn := h.contDiffOn.mono inter_subset_left
  contDiffOn_symm := h.contDiffOn_symm.mono inter_subset_left

/-- A `C^n` map, `n ≥ 1`, whose derivative at a point is the identity is a diffeomorphism near that point. -/
lemma exists_diffeo [CompleteSpace E] {n : WithTop ℕ∞} (hn : n ≠ 0) {g : E → E} {U : Set E} (hU : IsOpen U)
    (hg : ContDiffOn ℝ n g U) {x₀ : E} (hx₀ : x₀ ∈ U)
    (hd : HasFDerivAt g (ContinuousLinearMap.id ℝ E) x₀) :
    ∃ φ : OpenPartialHomeomorph E E, x₀ ∈ φ.source ∧ φ.source ⊆ U ∧ (∀ x, φ x = g x) ∧ IsDiffeo n φ := by
  have hg0 := hg.contDiffAt (hU.mem_nhds hx₀)
  have hd' : HasFDerivAt g ((ContinuousLinearEquiv.refl ℝ E : E ≃L[ℝ] E) : E →L[ℝ] E) x₀ := hd
  let φ := hg0.toOpenPartialHomeomorph g hd' hn
  have hφ : ∀ x, φ x = g x := fun x => rfl
  have hcont : ContinuousOn (fderiv ℝ g) U :=
    hg.continuousOn_fderiv_of_isOpen hU (ENat.one_le_iff_ne_zero_withTop.2 hn)
  let N : Set (E →L[ℝ] E) := range ((↑) : (E ≃L[ℝ] E) → E →L[ℝ] E)
  have hN : IsOpen N := ContinuousLinearEquiv.isOpen
  let s := U ∩ fderiv ℝ g ⁻¹' N
  have hs : IsOpen s := hcont.isOpen_inter_preimage hU hN
  have hx₀s : x₀ ∈ s := ⟨hx₀, ⟨ContinuousLinearEquiv.refl ℝ E, by rw [hd.fderiv]; rfl⟩⟩
  refine ⟨φ.restrOpen s hs, ⟨hg0.mem_toOpenPartialHomeomorph_source hd' hn, hx₀s⟩, fun x hx => hx.2.1, hφ,
    ⟨hg.mono fun x hx => hx.2.1, fun y hy => ContDiffAt.contDiffWithinAt ?_⟩⟩
  have hys : (φ.restrOpen s hs).symm y ∈ (φ.restrOpen s hs).source := (φ.restrOpen s hs).map_target hy
  obtain ⟨A, hA⟩ := hys.2.2
  have h1 : ContDiffAt ℝ n g ((φ.restrOpen s hs).symm y) := hg.contDiffAt (hU.mem_nhds hys.2.1)
  refine (φ.restrOpen s hs).contDiffAt_symm (f₀' := A) hy ?_ h1
  rw [hA]
  exact (h1.differentiableAt hn).hasFDerivAt

/-- A generalized inverse of a linear map between finite-dimensional spaces. -/
lemma exists_gen_inverse [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] (L : E →L[ℝ] F) :
    ∃ S : F →L[ℝ] E, (∀ x, L (S (L x)) = L x) ∧ ∀ y, S (L (S y)) = S y := by
  obtain ⟨s, hs⟩ := (L : E →ₗ[ℝ] F).rangeRestrict.exists_rightInverse_of_surjective
    (LinearMap.range_eq_top.2 (LinearMap.surjective_rangeRestrict _))
  obtain ⟨r, hr⟩ := (LinearMap.range (L : E →ₗ[ℝ] F)).subtype.exists_leftInverse_of_injective
    (Submodule.ker_subtype _)
  have hs' : ∀ z : LinearMap.range (L : E →ₗ[ℝ] F), L (s z) = z := fun z =>
    congrArg Subtype.val (LinearMap.congr_fun hs z)
  have hr' : ∀ z : LinearMap.range (L : E →ₗ[ℝ] F), r z = z := fun z => LinearMap.congr_fun hr z
  refine ⟨LinearMap.toContinuousLinearMap (s ∘ₗ r), fun x => ?_, fun y => ?_⟩
  · change L (s (r (L x))) = L x
    rw [hr' ⟨L x, ⟨x, rfl⟩⟩, hs']
  · change s (r (L (s (r y)))) = s (r y)
    rw [hs', hr']

/-- Two operators of the same rank, one of which factors through the other, have the same kernel. -/
lemma ker_le_of_rank [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] {D L : E →L[ℝ] F} {P : F →L[ℝ] F}
    (hP : ∀ v, P (D v) = L v)
    (hr : finrank ℝ (LinearMap.range (D : E →ₗ[ℝ] F)) ≤ finrank ℝ (LinearMap.range (L : E →ₗ[ℝ] F))) {v : E}
    (hv : L v = 0) : D v = 0 := by
  have hle : LinearMap.ker (D : E →ₗ[ℝ] F) ≤ LinearMap.ker (L : E →ₗ[ℝ] F) := fun v hv => by
    change L v = 0
    rw [← hP, show D v = 0 from hv, map_zero]
  have h1 := LinearMap.finrank_range_add_finrank_ker (D : E →ₗ[ℝ] F)
  have h2 := LinearMap.finrank_range_add_finrank_ker (L : E →ₗ[ℝ] F)
  have h3 := Submodule.eq_of_le_of_finrank_le hle (by omega)
  have h4 : v ∈ LinearMap.ker (L : E →ₗ[ℝ] F) := hv
  rw [← h3] at h4; exact h4

/-- Q931001X, **constant rank theorem**: let `f` be a `C^n` map, `n ≥ 1`, from an open set `U` of a
finite-dimensional real vector space `E` to a finite-dimensional space `F`, whose derivative has the same rank
at all points of `U`, and let `x₀ ∈ U`. Then there are `C^n` diffeomorphisms `φ` from a neighbourhood of `x₀`
in `U` onto a neighbourhood of `0` in `E`, and `ψ` from a neighbourhood of `f x₀` onto a neighbourhood of `0`
in `F`, in which `f` is its derivative at `x₀`: `ψ (f x) = (D f x₀) (φ x)`. -/
theorem constant_rank [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] {n : WithTop ℕ∞} (hn : n ≠ 0)
    {f : E → F} {U : Set E} (hU : IsOpen U) (hf : ContDiffOn ℝ n f U) {r : ℕ}
    (hr : ∀ x ∈ U, finrank ℝ (LinearMap.range (fderiv ℝ f x : E →ₗ[ℝ] F)) = r) {x₀ : E} (hx₀ : x₀ ∈ U) :
    ∃ (φ : OpenPartialHomeomorph E E) (ψ : OpenPartialHomeomorph F F), IsDiffeo n φ ∧ IsDiffeo n ψ ∧
      x₀ ∈ φ.source ∧ φ.source ⊆ U ∧ φ x₀ = 0 ∧ f x₀ ∈ ψ.source ∧ ψ (f x₀) = 0 ∧
      ∀ x ∈ φ.source, f x ∈ ψ.source ∧ ψ (f x) = fderiv ℝ f x₀ (φ x) := by
  have : CompleteSpace E := FiniteDimensional.complete ℝ E
  have : CompleteSpace F := FiniteDimensional.complete ℝ F
  obtain ⟨L, hL⟩ : ∃ L, L = fderiv ℝ f x₀ := ⟨_, rfl⟩
  obtain ⟨b, hb⟩ : ∃ b, b = f x₀ := ⟨_, rfl⟩
  obtain ⟨S, hS1, hS2⟩ := exists_gen_inverse L
  have hfd : ∀ x ∈ U, HasFDerivAt f (fderiv ℝ f x) x := fun x hx =>
    ((hf.contDiffAt (hU.mem_nhds hx)).differentiableAt hn).hasFDerivAt
  -- the chart on the source side
  have hsub : ContDiffOn ℝ n (fun x : E => x - x₀) U :=
    (contDiff_id.sub contDiff_const).contDiffOn
  let p : E → E := fun x => S (f x - b) + ((x - x₀) - S (L (x - x₀)))
  have hpc : ContDiffOn ℝ n p U :=
    ((S.contDiff (n := n)).comp_contDiffOn (hf.sub contDiffOn_const)).add
      (hsub.sub (((S.comp L).contDiff (n := n)).comp_contDiffOn hsub))
  have hpd : HasFDerivAt p (ContinuousLinearMap.id ℝ E) x₀ := by
    have h1 := S.hasFDerivAt.comp x₀ ((hfd x₀ hx₀).sub_const b)
    have h2 := (hasFDerivAt_id (𝕜 := ℝ) x₀).sub_const x₀
    have h3 := (S.comp L).hasFDerivAt.comp x₀ h2
    refine (h1.add (h2.sub h3)).congr_fderiv ?_
    ext v
    rw [← hL]
    change S (L v) + (v - S (L v)) = v
    abel
  obtain ⟨φ, hφ0, hφU, hφ, hφd⟩ := exists_diffeo hn hU hpc hx₀ hpd
  have hφx₀ : φ x₀ = 0 := by rw [hφ]; simp [p, hb]
  have h0t : (0 : E) ∈ φ.target := hφx₀ ▸ φ.map_source hφ0
  have hsymm0 : φ.symm 0 = x₀ := by rw [← hφx₀, φ.left_inv hφ0]
  have hLp : ∀ x, L (p x) = L (S (f x - b)) := fun x => by
    change L (S (f x - b) + ((x - x₀) - S (L (x - x₀)))) = _
    rw [map_add, map_sub L (x - x₀), hS1, sub_self, add_zero]
  -- the map in the new chart
  let g : E → F := fun y => f (φ.symm y)
  have hgU : ∀ y ∈ φ.target, φ.symm y ∈ U := fun y hy => hφU (φ.map_target hy)
  have hgc : ContDiffOn ℝ n g φ.target := hf.comp hφd.contDiffOn_symm hgU
  have hgb : g 0 = b := by change f (φ.symm 0) = b; rw [hsymm0, hb]
  have hgL : ∀ y ∈ φ.target, L (S (g y - b)) = L y := fun y hy => by
    rw [← hLp, ← hφ, φ.right_inv hy]
  have hgd : ∀ y ∈ φ.target, HasFDerivAt g (fderiv ℝ g y) y := fun y hy =>
    ((hgc.contDiffAt (φ.open_target.mem_nhds hy)).differentiableAt hn).hasFDerivAt
  have hker : ∀ y ∈ φ.target, ∀ v, L v = 0 → fderiv ℝ g y v = 0 := fun y hy v hv => by
    have h1 : ∀ v, (L.comp S) (fderiv ℝ g y v) = L v := fun v => by
      have h2 : HasFDerivAt (fun y => L (S (g y - b))) ((L.comp S).comp (fderiv ℝ g y)) y :=
        (L.comp S).hasFDerivAt.comp y ((hgd y hy).sub_const b)
      have h3 : HasFDerivAt (fun y => L (S (g y - b))) L y :=
        L.hasFDerivAt.congr_of_eventuallyEq (by
          filter_upwards [φ.open_target.mem_nhds hy] with z hz using hgL z hz)
      exact congrArg (fun A : E →L[ℝ] F => A v) (h2.unique h3)
    refine ker_le_of_rank h1 ?_ hv
    have h4 : HasFDerivAt φ.symm (fderiv ℝ φ.symm y) y :=
      ((hφd.contDiffOn_symm.contDiffAt (φ.open_target.mem_nhds hy)).differentiableAt hn).hasFDerivAt
    have h5 : fderiv ℝ g y = (fderiv ℝ f (φ.symm y)).comp (fderiv ℝ φ.symm y) :=
      ((hfd _ (hgU y hy)).comp y h4).fderiv
    have h6 : LinearMap.range (fderiv ℝ g y : E →ₗ[ℝ] F) ≤ LinearMap.range (fderiv ℝ f (φ.symm y) : E →ₗ[ℝ] F) := by
      rw [h5]; rintro _ ⟨v, rfl⟩; exact ⟨_, rfl⟩
    refine (Submodule.finrank_mono h6).trans ?_
    rw [hr _ (hgU y hy), hL, hr _ hx₀]
  -- a neighbourhood of `0` stable under `S L`
  obtain ⟨δ, hδ, hball⟩ := Metric.isOpen_iff.1 φ.open_target 0 h0t
  let V : Set E := {y | ‖S (L y)‖ < δ / 2 ∧ ‖y - S (L y)‖ < δ / 2}
  have hVo : IsOpen V := (isOpen_lt (S.comp L).continuous.norm continuous_const).inter
    (isOpen_lt (continuous_id.sub (S.comp L).continuous).norm continuous_const)
  have hVt : V ⊆ φ.target := fun y hy => hball (by
    rw [mem_ball_zero_iff]
    calc ‖y‖ = ‖S (L y) + (y - S (L y))‖ := by rw [add_sub_cancel]
      _ ≤ _ := norm_add_le _ _
      _ < δ := by linarith [hy.1, hy.2])
  have hconst : ∀ y ∈ V, g y = g (S (L y)) := fun y hy => by
    let c : ℝ → E := fun t => S (L y) + t • (y - S (L y))
    have hLc : ∀ t, L (c t) = L y := fun t => by
      simp only [c, map_add, map_smul, map_sub, hS1, sub_self, smul_zero, add_zero]
    have hc : ∀ t ∈ Icc (0 : ℝ) 1, c t ∈ φ.target := fun t ht => hVt ⟨by rw [hLc]; exact hy.1, by
      rw [hLc]
      change ‖S (L y) + t • (y - S (L y)) - S (L y)‖ < δ / 2
      rw [add_sub_cancel_left, norm_smul, Real.norm_of_nonneg ht.1]
      exact (mul_le_of_le_one_left (norm_nonneg _) ht.2).trans_lt hy.2⟩
    have hcd : ∀ t, HasDerivAt c (y - S (L y)) t := fun t => by
      have := ((hasDerivAt_id t).smul_const (y - S (L y))).const_add (S (L y))
      rw [one_smul] at this; exact this
    have hd : ∀ t ∈ Icc (0 : ℝ) 1, HasDerivAt (fun t => g (c t)) 0 t := fun t ht => by
      have h1 := (hgd _ (hc t ht)).comp_hasDerivAt t (hcd t)
      rwa [hker _ (hc t ht) _ (by rw [map_sub, hS1, sub_self])] at h1
    have h1 := constant_of_has_deriv_right_zero (f := fun t => g (c t)) (a := 0) (b := 1)
      (fun t ht => (hd t ht).continuousAt.continuousWithinAt)
      (fun t ht => (hd t (Ico_subset_Icc_self ht)).hasDerivWithinAt) 1 (right_mem_Icc.2 zero_le_one)
    simpa [c] using h1
  -- the chart on the target side
  let q : F → F := fun w => (w - b) - ((g (S (w - b)) - b) - L (S (g (S (w - b)) - b)))
  let W : Set F := (fun w => S (w - b)) ⁻¹' φ.target
  have hW : IsOpen W := φ.open_target.preimage (by fun_prop)
  have hbW : b ∈ W := by change S (b - b) ∈ φ.target; rw [sub_self, map_zero]; exact h0t
  have hSw : ContDiffOn ℝ n (fun w : F => S (w - b)) W :=
    S.contDiff.comp_contDiffOn (contDiffOn_id.sub contDiffOn_const)
  have hgS : ContDiffOn ℝ n (fun w => g (S (w - b)) - b) W :=
    (hgc.comp hSw fun w hw => hw).sub contDiffOn_const
  have hqc : ContDiffOn ℝ n q W := (contDiffOn_id.sub contDiffOn_const).sub
    (hgS.sub ((L.comp S).contDiff.comp_contDiffOn hgS))
  have hg0 : ∀ v, L (S (fderiv ℝ g 0 v)) = L v := fun v => by
    have h2 : HasFDerivAt (fun y => L (S (g y - b))) ((L.comp S).comp (fderiv ℝ g 0)) 0 :=
      (L.comp S).hasFDerivAt.comp 0 ((hgd 0 h0t).sub_const b)
    have h3 : HasFDerivAt (fun y => L (S (g y - b))) L 0 :=
      L.hasFDerivAt.congr_of_eventuallyEq (by
        filter_upwards [φ.open_target.mem_nhds h0t] with z hz using hgL z hz)
    exact congrArg (fun A : E →L[ℝ] F => A v) (h2.unique h3)
  have hrange : ∀ v, fderiv ℝ g 0 v = L v := fun v => by
    -- the derivative of `φ` at `x₀` is the identity, hence so is that of `φ.symm` at `0`
    have h4 : HasFDerivAt φ.symm (fderiv ℝ φ.symm 0) 0 :=
      ((hφd.contDiffOn_symm.contDiffAt (φ.open_target.mem_nhds h0t)).differentiableAt hn).hasFDerivAt
    have h5 : HasFDerivAt (fun y => φ (φ.symm y)) ((ContinuousLinearMap.id ℝ E).comp (fderiv ℝ φ.symm 0)) 0 := by
      have h6 : HasFDerivAt φ (ContinuousLinearMap.id ℝ E) (φ.symm 0) := by
        rw [hsymm0]; exact hpd.congr_of_eventuallyEq (Eventually.of_forall hφ)
      exact h6.comp 0 h4
    have h7 : HasFDerivAt (fun y => φ (φ.symm y)) (ContinuousLinearMap.id ℝ E) 0 :=
      (hasFDerivAt_id 0).congr_of_eventuallyEq (by
        filter_upwards [φ.open_target.mem_nhds h0t] with z hz using φ.right_inv hz)
    have h8 : fderiv ℝ φ.symm 0 = ContinuousLinearMap.id ℝ E := h5.unique h7
    have h9 : HasFDerivAt g ((fderiv ℝ f (φ.symm 0)).comp (fderiv ℝ φ.symm 0)) 0 :=
      (hfd _ (hgU 0 h0t)).comp 0 h4
    rw [h9.fderiv, h8, hsymm0, ← hL]; rfl
  have hqd : HasFDerivAt q (ContinuousLinearMap.id ℝ F) b := by
    have h1 : HasFDerivAt (fun w : F => S (w - b)) S b := S.hasFDerivAt.comp b ((hasFDerivAt_id b).sub_const b)
    have h2 : HasFDerivAt g (fderiv ℝ g 0) (S (b - b)) := by rw [sub_self, map_zero]; exact hgd 0 h0t
    have h3 : HasFDerivAt (fun w => g (S (w - b)) - b) ((fderiv ℝ g 0).comp S) b :=
      (HasFDerivAt.comp (g := g) (f := fun w => S (w - b)) b h2 h1).sub_const b
    have h4 := (L.comp S).hasFDerivAt.comp b h3
    refine (((hasFDerivAt_id b).sub_const b).sub (h3.sub h4)).congr_fderiv ?_
    ext v
    change v - (fderiv ℝ g 0 (S v) - L (S (fderiv ℝ g 0 (S v)))) = v
    rw [hrange, hS1, sub_self, sub_zero]
  obtain ⟨ψ, hψ0, -, hψ, hψd⟩ := exists_diffeo hn hW hqc hbW hqd
  -- shrink the source
  have hfc : ContinuousOn f φ.source := hf.continuousOn.mono hφU
  let s := (φ.source ∩ φ ⁻¹' V) ∩ (φ.source ∩ f ⁻¹' ψ.source)
  have hs : IsOpen s := (φ.isOpen_inter_preimage hVo).inter (hfc.isOpen_inter_preimage φ.open_source ψ.open_source)
  have h0V : φ x₀ ∈ V := by rw [hφx₀]; simp [V, hδ]
  refine ⟨φ.restrOpen s hs, ψ, hφd.restr hs, hψd, ⟨hφ0, ⟨hφ0, h0V⟩, hφ0, ?_⟩, fun x hx => hφU hx.1, hφx₀,
    hb ▸ hψ0, ?_, fun x hx => ⟨hx.2.2.2, ?_⟩⟩
  · change f x₀ ∈ ψ.source; rw [← hb]; exact hψ0
  · rw [hψ, ← hb]
    change (b - b) - ((g (S (b - b)) - b) - L (S (g (S (b - b)) - b))) = 0
    rw [sub_self, map_zero, hgb]; simp
  · have hxs : x ∈ φ.source := hx.1
    have hxV : φ x ∈ V := hx.2.1.2
    have hgx : g (φ x) = f x := by change f (φ.symm (φ x)) = f x; rw [φ.left_inv hxs]
    have h1 : S (f x - b) = S (L (φ x)) := by
      rw [← hS2, ← hgx, hgL _ (φ.map_source hxs)]
    change ψ (f x) = fderiv ℝ f x₀ (φ x)
    rw [hψ, ← hL]
    change (f x - b) - ((g (S (f x - b)) - b) - L (S (g (S (f x - b)) - b))) = L (φ x)
    rw [h1, ← hconst _ hxV, hgx, sub_sub_cancel, h1, hS1]

end Thousand.ConstantRank
