import Mathlib.Analysis.InnerProductSpace.WeakOperatorTopology
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Topology.Algebra.Module.Spaces.PointwiseConvergenceCLM

/-! # Von Neumann's bicommutant theorem -/

open Set Topology
open scoped InnerProductSpace

namespace Thousand.Bicommutant

variable {𝕜 H : Type*} [RCLike 𝕜] [NormedAddCommGroup H] [InnerProductSpace 𝕜 H] [CompleteSpace H]

section Amplification

variable {ι : Type*} [Fintype ι]

/-- The diagonal action of an operator on `H^ι`. -/
noncomputable def diag (ι : Type*) [Fintype ι] (A : H →L[𝕜] H) :
    PiLp 2 (fun _ : ι => H) →L[𝕜] PiLp 2 (fun _ : ι => H) :=
  (PiLp.continuousLinearEquiv 2 𝕜 (fun _ : ι => H)).symm.toContinuousLinearMap.comp
    ((ContinuousLinearMap.pi fun i => A.comp (ContinuousLinearMap.proj i)).comp
      (PiLp.continuousLinearEquiv 2 𝕜 (fun _ : ι => H)).toContinuousLinearMap)

@[simp] lemma diag_apply (A : H →L[𝕜] H) (v : PiLp 2 (fun _ : ι => H)) (i : ι) : diag ι A v i = A (v i) := rfl

/-- The inclusion of the `j`-th summand. -/
noncomputable def inj (ι : Type*) [Fintype ι] [DecidableEq ι] (j : ι) : H →L[𝕜] PiLp 2 (fun _ : ι => H) :=
  (PiLp.continuousLinearEquiv 2 𝕜 (fun _ : ι => H)).symm.toContinuousLinearMap.comp
    (ContinuousLinearMap.single 𝕜 (fun _ : ι => H) j)

lemma inj_apply [DecidableEq ι] (j i : ι) (x : H) : inj (𝕜 := 𝕜) ι j x i = if i = j then x else 0 := by
  change (Pi.single j x : ι → H) i = _
  rw [Pi.single_apply]

lemma sum_inj [DecidableEq ι] (v : PiLp 2 (fun _ : ι => H)) : ∑ j, inj (𝕜 := 𝕜) ι j (v j) = v := by
  ext i
  simp [inj_apply]

end Amplification

/-- **Density**: an operator in the bicommutant is approximated on finitely many vectors by the algebra. -/
theorem density (S : StarSubalgebra 𝕜 (H →L[𝕜] H)) {T : H →L[𝕜] H}
    (hT : T ∈ centralizer (centralizer (S : Set (H →L[𝕜] H)))) {ι : Type*} [Fintype ι] (x : ι → H) {ε : ℝ}
    (hε : 0 < ε) : ∃ A ∈ S, ∀ i, ‖(T - A) (x i)‖ < ε := by
  classical
  let V := PiLp 2 (fun _ : ι => H)
  let ξ : V := WithLp.toLp 2 x
  have hξ : ∀ i, ξ i = x i := fun i => rfl
  let K₀ : Submodule 𝕜 V :=
    { carrier := {v | ∃ A ∈ S, v = diag ι A ξ}
      add_mem' := by
        rintro _ _ ⟨A, hA, rfl⟩ ⟨B, hB, rfl⟩
        exact ⟨A + B, add_mem hA hB, by ext i; rfl⟩
      zero_mem' := ⟨0, zero_mem S, by ext i; rfl⟩
      smul_mem' := by
        rintro c _ ⟨A, hA, rfl⟩
        exact ⟨c • A, S.smul_mem hA c, by ext i; rfl⟩ }
  let K := K₀.topologicalClosure
  have hinv : ∀ A ∈ S, ∀ v ∈ K, diag ι A v ∈ K := fun A hA v hv => by
    have h1 : MapsTo (diag ι A) K₀ K₀ := by
      rintro _ ⟨B, hB, rfl⟩; exact ⟨A * B, mul_mem hA hB, by ext i; rfl⟩
    exact map_mem_closure (diag ι A).continuous hv h1
  have hinv' : ∀ A ∈ S, ∀ v ∈ Kᗮ, diag ι A v ∈ Kᗮ := fun A hA v hv => by
    rw [Submodule.mem_orthogonal] at hv ⊢
    intro u hu
    have h1 := hv _ (hinv (star A) (star_mem hA) u hu)
    rw [PiLp.inner_apply] at h1 ⊢
    rw [← h1]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [diag_apply, diag_apply, ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_left]
  haveI : CompleteSpace K := K₀.isClosed_topologicalClosure.completeSpace_coe
  let P : V →L[𝕜] V := K.starProjection
  have hPmem : ∀ v, P v ∈ K := fun v => K.starProjection_apply_mem v
  have hcomm : ∀ A ∈ S, ∀ v, P (diag ι A v) = diag ι A (P v) := fun A hA v => by
    refine (Submodule.eq_starProjection_of_mem_of_inner_eq_zero (hinv A hA _ (hPmem v)) fun w hw => ?_)
    rw [← map_sub]
    have h1 : v - P v ∈ Kᗮ := Submodule.sub_starProjection_mem_orthogonal v
    exact (Submodule.mem_orthogonal' _ _).1 (hinv' A hA _ h1) w hw
  let E : ι → ι → H →L[𝕜] H := fun i j =>
    (PiLp.proj 2 (𝕜 := 𝕜) (fun _ : ι => H) i).comp (P.comp (inj ι j))
  have hE : ∀ i j z, E i j z = P (inj (𝕜 := 𝕜) ι j z) i := fun i j z => rfl
  have hinj : ∀ (A : H →L[𝕜] H) j z, inj (𝕜 := 𝕜) ι j (A z) = diag ι A (inj (𝕜 := 𝕜) ι j z) := fun A j z => by
    ext i; rw [diag_apply, inj_apply, inj_apply]; split_ifs <;> simp
  have hEc : ∀ i j, E i j ∈ centralizer (S : Set (H →L[𝕜] H)) := fun i j A hA => by
    ext z
    change A (E i j z) = E i j (A z)
    rw [hE, hE, hinj, hcomm A hA]; rfl
  have hP : ∀ v i, P v i = ∑ j, E i j (v j) := fun v i => by
    conv_lhs => rw [← sum_inj (𝕜 := 𝕜) v, map_sum]
    simp only [hE]
    exact map_sum (PiLp.proj 2 (𝕜 := 𝕜) (fun _ : ι => H) i) _ _
  have hTP : P (diag ι T ξ) = diag ι T (P ξ) := by
    ext i
    rw [diag_apply, hP, hP, map_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    exact congrArg (fun L : H →L[𝕜] H => L (ξ j)) (hT _ (hEc i j))
  have hξK : ξ ∈ K := K₀.le_topologicalClosure ⟨1, one_mem S, by ext i; rfl⟩
  have hTξ : diag ι T ξ ∈ K := by
    have h1 : P ξ = ξ := Submodule.starProjection_eq_self_iff.2 hξK
    rw [h1] at hTP
    rw [← hTP]; exact hPmem _
  obtain ⟨_, ⟨A, hA, rfl⟩, hd⟩ := Metric.mem_closure_iff.1 hTξ ε hε
  refine ⟨A, hA, fun i => ?_⟩
  rw [dist_eq_norm] at hd
  exact (PiLp.norm_apply_le (diag ι T ξ - diag ι A ξ) i).trans_lt hd

/-- The closure in the strong operator topology: approximation on finite sets of vectors. -/
theorem mem_closure_strong {S : Set (H →L[𝕜] H)} {T : H →L[𝕜] H} :
    ContinuousLinearMap.toPointwiseConvergenceCLM 𝕜 (RingHom.id 𝕜) H H T ∈
      closure (ContinuousLinearMap.toPointwiseConvergenceCLM 𝕜 (RingHom.id 𝕜) H H '' S) ↔
    ∀ (s : Finset H) (ε : ℝ), 0 < ε → ∃ A ∈ S, ∀ x ∈ s, ‖(T - A) x‖ < ε := by
  rw [(PointwiseConvergenceCLM.isEmbedding_coeFn (RingHom.id 𝕜) H H).isInducing.closure_eq_preimage_closure_image,
    mem_preimage, mem_closure_iff]
  constructor
  · intro h s ε hε
    obtain ⟨_, hA, _, ⟨A, hAS, rfl⟩, rfl⟩ := h ((s : Set H).pi fun x => Metric.ball (T x) ε)
      (isOpen_set_pi s.finite_toSet fun _ _ => Metric.isOpen_ball) fun x _ => Metric.mem_ball_self hε
    refine ⟨A, hAS, fun x hx => ?_⟩
    have := hA x hx
    rwa [Metric.mem_ball, dist_comm, dist_eq_norm] at this
  · intro h O hO hTO
    obtain ⟨I, u, hu, hsub⟩ := isOpen_pi_iff.1 hO _ hTO
    have h1 : ∀ x ∈ I, ∃ ε : ℝ, 0 < ε ∧ Metric.ball (T x) ε ⊆ u x := fun x hx =>
      Metric.isOpen_iff.1 (hu x hx).1 _ (hu x hx).2
    choose! δ hδ hδu using h1
    obtain ⟨ε, hε, hεδ⟩ : ∃ ε : ℝ, 0 < ε ∧ ∀ x ∈ I, ε ≤ δ x := by
      rcases I.eq_empty_or_nonempty with rfl | hI
      · exact ⟨1, one_pos, by simp⟩
      · exact ⟨I.inf' hI δ, (Finset.lt_inf'_iff hI).2 hδ, fun x hx => Finset.inf'_le δ hx⟩
    obtain ⟨A, hA, hAx⟩ := h I ε hε
    refine ⟨A, hsub fun x hx => hδu x hx ?_, _, ⟨A, hA, rfl⟩, rfl⟩
    rw [Metric.mem_ball, dist_comm, dist_eq_norm]; exact (hAx x hx).trans_le (hεδ x hx)

/-- The identity map from the strong to the weak operator topology is continuous. -/
lemma continuous_strong_weak : Continuous fun A : H →Lₚₜ[𝕜] H =>
    (ContinuousLinearMapWOT.ofCLM (A : H →L[𝕜] H) : H →WOT[𝕜] H) :=
  ContinuousLinearMapWOT.continuous_iff.2 fun x _ =>
    continuous_const.inner (PointwiseConvergenceCLM.evalCLM (RingHom.id 𝕜) H x).continuous

/-- A commutant is closed in the weak operator topology. -/
lemma isClosed_centralizer (C : Set (H →L[𝕜] H)) :
    IsClosed ((ContinuousLinearMapWOT.ofCLM : (H →L[𝕜] H) → H →WOT[𝕜] H) '' centralizer C) := by
  have h1 : (ContinuousLinearMapWOT.ofCLM : (H →L[𝕜] H) → H →WOT[𝕜] H) '' centralizer C =
      ⋂ (B : C) (x : H) (y : H), {A : H →WOT[𝕜] H | ⟪star (B : H →L[𝕜] H) y, A x⟫_𝕜 = ⟪y, A ((B : H →L[𝕜] H) x)⟫_𝕜} := by
    ext A
    simp only [mem_iInter, mem_setOf_eq, ContinuousLinearMap.star_eq_adjoint,
      ContinuousLinearMap.adjoint_inner_left]
    constructor
    · rintro ⟨A, hA, rfl⟩ B x y
      exact congrArg (fun L : H →L[𝕜] H => ⟪y, L x⟫_𝕜) (hA B B.2)
    · intro h
      refine ⟨ContinuousLinearMapWOT.toCLM A, fun B hB => ?_, rfl⟩
      ext x
      exact ext_inner_left 𝕜 fun y => h ⟨B, hB⟩ x y
  rw [h1]
  have hc := (ContinuousLinearMapWOT.continuous_iff (𝕜 := 𝕜) (E := H) (F := H)).1 continuous_id
  exact isClosed_iInter fun B => isClosed_iInter fun x => isClosed_iInter fun y => isClosed_eq (hc _ _) (hc _ _)

/-- Q528987, **von Neumann bicommutant theorem**: let `S` be an algebra of bounded operators on a Hilbert space
`H` (real or complex), containing the identity and closed under taking adjoints. Then the closures of `S` in
the strong operator topology and in the weak operator topology are both equal to the bicommutant of `S`. -/
theorem bicommutant (S : StarSubalgebra 𝕜 (H →L[𝕜] H)) :
    closure (ContinuousLinearMap.toPointwiseConvergenceCLM 𝕜 (RingHom.id 𝕜) H H '' (S : Set (H →L[𝕜] H))) =
      ContinuousLinearMap.toPointwiseConvergenceCLM 𝕜 (RingHom.id 𝕜) H H '' centralizer (centralizer S) ∧
    closure ((ContinuousLinearMapWOT.ofCLM : (H →L[𝕜] H) → H →WOT[𝕜] H) '' (S : Set (H →L[𝕜] H))) =
      (ContinuousLinearMapWOT.ofCLM : (H →L[𝕜] H) → H →WOT[𝕜] H) '' centralizer (centralizer S) := by
  have h1 : ContinuousLinearMap.toPointwiseConvergenceCLM 𝕜 (RingHom.id 𝕜) H H '' centralizer (centralizer S) ⊆
      closure (ContinuousLinearMap.toPointwiseConvergenceCLM 𝕜 (RingHom.id 𝕜) H H '' (S : Set (H →L[𝕜] H))) := by
    rintro _ ⟨T, hT, rfl⟩
    refine mem_closure_strong.2 fun s ε hε => ?_
    obtain ⟨A, hA, h⟩ := density S hT (fun x : s => (x : H)) hε
    exact ⟨A, hA, fun x hx => h ⟨x, hx⟩⟩
  have h2 : closure ((ContinuousLinearMapWOT.ofCLM : (H →L[𝕜] H) → H →WOT[𝕜] H) '' (S : Set (H →L[𝕜] H))) ⊆
      (ContinuousLinearMapWOT.ofCLM : (H →L[𝕜] H) → H →WOT[𝕜] H) '' centralizer (centralizer S) :=
    (isClosed_centralizer _).closure_subset_iff.2 (image_mono subset_centralizer_centralizer)
  have h3 : ∀ T ∈ closure (ContinuousLinearMap.toPointwiseConvergenceCLM 𝕜 (RingHom.id 𝕜) H H '' (S : Set (H →L[𝕜] H))),
      (ContinuousLinearMapWOT.ofCLM (T : H →L[𝕜] H) : H →WOT[𝕜] H) ∈
        closure ((ContinuousLinearMapWOT.ofCLM : (H →L[𝕜] H) → H →WOT[𝕜] H) '' (S : Set (H →L[𝕜] H))) :=
    fun T hT => map_mem_closure continuous_strong_weak hT (by rintro _ ⟨A, hA, rfl⟩; exact ⟨A, hA, rfl⟩)
  refine ⟨(subset_antisymm fun T hT => ?_) h1, h2.antisymm ?_⟩
  · obtain ⟨A, hA, h⟩ := h2 (h3 T hT)
    exact ⟨A, hA, ContinuousLinearMapWOT.ofCLM_injective h⟩
  · rintro _ ⟨T, hT, rfl⟩
    exact h3 _ (h1 ⟨T, hT, rfl⟩)

end Thousand.Bicommutant
