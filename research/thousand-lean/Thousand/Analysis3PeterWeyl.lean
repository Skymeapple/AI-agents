import Mathlib.Analysis.InnerProductSpace.Spectrum
import Mathlib.Analysis.InnerProductSpace.Positive
import Mathlib.Analysis.InnerProductSpace.l2Space
import Mathlib.Analysis.Convex.Integral
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.LinearAlgebra.Eigenspace.Triangularizable
import Mathlib.MeasureTheory.Function.ContinuousMapDense
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Function.LpSpace.DomAct.Continuous
import Mathlib.MeasureTheory.Function.LpSpace.ContinuousCompMeasurePreserving
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.Topology.ContinuousMap.StoneWeierstrass
import Mathlib.LinearAlgebra.UnitaryGroup

/-! # The Peter-Weyl theorem -/

open MeasureTheory Filter Topology Set
open scoped InnerProductSpace ENNReal Pointwise

namespace Thousand.PeterWeyl

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G] [T2Space G]

/-! ## Unitary representations on Hilbert spaces -/

section Hilbert

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A subspace invariant under the unitary representation `ρ`. -/
def Invariant (ρ : G →* (H ≃ₗᵢ[ℂ] H)) (W : Submodule ℂ H) : Prop := ∀ g, ∀ v ∈ W, ρ g v ∈ W

/-- A nonzero invariant subspace without proper nonzero invariant subspaces. -/
structure Irreducible (ρ : G →* (H ≃ₗᵢ[ℂ] H)) (W : Submodule ℂ H) : Prop where
  ne_bot : W ≠ ⊥
  invariant : Invariant ρ W
  minimal : ∀ W' ≤ W, Invariant ρ W' → W' = ⊥ ∨ W' = W

variable {ρ : G →* (H ≃ₗᵢ[ℂ] H)}

lemma mul_apply' (g h : G) (v : H) : ρ (g * h) v = ρ g (ρ h v) := by rw [map_mul]; rfl

/-- Every nonzero closed invariant subspace contains a nonzero finite-dimensional invariant subspace: an eigenspace of the
compact operator `∫ ρ(g) P ρ(g)⁻¹ dg`, `P` a projection onto a line. -/
lemma exists_finiteDimensional (hρ : ∀ v, Continuous fun g => ρ g v) {K : Submodule ℂ H} (hKc : IsClosed (K : Set H))
    (hK : Invariant ρ K) (hK0 : K ≠ ⊥) : ∃ W ≤ K, W ≠ ⊥ ∧ FiniteDimensional ℂ W ∧ Invariant ρ W := by
  borelize G
  let μ : Measure G := Measure.haarMeasure ⊤
  haveI : IsProbabilityMeasure μ := ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts G))⟩
  obtain ⟨v, hvK, hv0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hK0
  have hint : ∀ {V : Type _} [NormedAddCommGroup V] {φ : G → V}, Continuous φ → Integrable φ μ := fun hφ =>
    hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  let F : G → H →L[ℂ] H := fun g => InnerProductSpace.rankOne ℂ (ρ g v) (ρ g v)
  have hF : Continuous F := by
    refine continuous_iff_continuousAt.2 fun g₀ => tendsto_iff_norm_sub_tendsto_zero.2 ?_
    have h1 : Tendsto (fun g => ‖ρ g v - ρ g₀ v‖ * ‖v‖ + ‖v‖ * ‖ρ g v - ρ g₀ v‖) (𝓝 g₀) (𝓝 0) := by
      have h2 := tendsto_iff_norm_sub_tendsto_zero.1 ((hρ v).tendsto g₀)
      simpa using (h2.mul_const ‖v‖).add (h2.const_mul ‖v‖)
    refine squeeze_zero (fun _ => norm_nonneg _) (fun g => ?_) h1
    have h2 : F g - F g₀ = InnerProductSpace.rankOne ℂ (ρ g v - ρ g₀ v) (ρ g v)
        + InnerProductSpace.rankOne ℂ (ρ g₀ v) (ρ g v - ρ g₀ v) := by
      ext w
      change ⟪ρ g v, w⟫_ℂ • ρ g v - ⟪ρ g₀ v, w⟫_ℂ • ρ g₀ v
        = ⟪ρ g v, w⟫_ℂ • (ρ g v - ρ g₀ v) + ⟪ρ g v - ρ g₀ v, w⟫_ℂ • ρ g₀ v
      rw [inner_sub_left]; module
    rw [h2]
    refine (norm_add_le _ _).trans (le_of_eq ?_)
    rw [InnerProductSpace.norm_rankOne, InnerProductSpace.norm_rankOne, LinearIsometryEquiv.norm_map, LinearIsometryEquiv.norm_map]
  let T : H →L[ℂ] H := ∫ g, F g ∂μ
  have hT : ∀ w, T w = ∫ g, ⟪ρ g v, w⟫_ℂ • ρ g v ∂μ := fun w => ContinuousLinearMap.integral_apply (hint hF) w
  have hcomp : IsCompactOperator T := by
    let C : Submodule ℂ (H →L[ℂ] H) := compactOperator (RingHom.id ℂ) H H
    have h1 : T ∈ (C : Set (H →L[ℂ] H)) := by
      refine Convex.integral_mem (C.restrictScalars ℝ).convex isClosed_setOfPred_isCompactOperator
        (Eventually.of_forall fun g => ?_) (hint hF)
      change IsCompactOperator (F g)
      exact (isCompactOperator_of_locallyCompactSpace_rng (ContinuousLinearMap.toSpanSingleton ℂ (ρ g v))).comp_clm
        (innerSL ℂ (ρ g v))
    exact h1
  have hsymm : T.IsSymmetric := by
    have h1 : T ∈ {S : H →L[ℂ] H | ∀ x y, ⟪S x, y⟫_ℂ = ⟪x, S y⟫_ℂ} := by
      refine Convex.integral_mem ?_ ?_ (Eventually.of_forall fun g => ?_) (hint hF)
      · intro A hA B hB a b _ _ _ x y
        change ⟪a • A x + b • B x, y⟫_ℂ = ⟪x, a • A y + b • B y⟫_ℂ
        rw [inner_add_left, inner_add_right, inner_smul_left_eq_star_smul, inner_smul_left_eq_star_smul,
          inner_smul_right_eq_smul, inner_smul_right_eq_smul, hA x y, hB x y]
        simp
      · simp only [setOf_forall]
        refine isClosed_iInter fun x => isClosed_iInter fun y => isClosed_eq ?_ ?_
        · exact ((ContinuousLinearMap.apply ℂ H x).continuous).inner continuous_const
        · exact continuous_const.inner (ContinuousLinearMap.apply ℂ H y).continuous
      · exact (InnerProductSpace.isPositive_rankOne_self (ρ g v)).isSymmetric
    exact h1
  have hT0 : T ≠ 0 := by
    intro h0
    have h1 : ⟪v, T v⟫_ℂ = ∫ g, ((‖⟪ρ g v, v⟫_ℂ‖ ^ 2 : ℝ) : ℂ) ∂μ := by
      have hc : Continuous fun g => ⟪ρ g v, v⟫_ℂ • ρ g v := ((hρ v).inner continuous_const).smul (hρ v)
      rw [hT, ← integral_inner (hint hc)]
      refine integral_congr_ae (Eventually.of_forall fun g => ?_)
      change ⟪v, ⟪ρ g v, v⟫_ℂ • ρ g v⟫_ℂ = _
      rw [inner_smul_right, ← inner_conj_symm v, RCLike.mul_conj]; norm_num
    rw [h0, integral_complex_ofReal] at h1
    have h2 : ∫ g, ‖⟪ρ g v, v⟫_ℂ‖ ^ 2 ∂μ = 0 := by
      have h3 : ⟪v, (0 : H →L[ℂ] H) v⟫_ℂ = 0 := by simp
      rw [h3] at h1; exact_mod_cast h1.symm
    have h4 : 0 < ∫ g, ‖⟪ρ g v, v⟫_ℂ‖ ^ 2 ∂μ := by
      refine Continuous.integral_pos_of_hasCompactSupport_nonneg_ne_zero (x := 1) (((hρ v).inner continuous_const).norm.pow 2)
        (HasCompactSupport.of_compactSpace _) (fun g => by positivity) ?_
      have h5 : ρ 1 v = v := by rw [map_one]; rfl
      rw [h5]
      exact pow_ne_zero 2 (norm_ne_zero_iff.2 (inner_self_ne_zero.2 hv0))
    exact h4.ne' h2
  have hcomm : ∀ h w, T (ρ h w) = ρ h (T w) := fun h w => by
    have hc : Continuous fun g => ⟪ρ g v, w⟫_ℂ • ρ g v := ((hρ v).inner continuous_const).smul (hρ v)
    rw [hT, hT, ← integral_mul_left_eq_self _ h]
    have h1 := (ρ h).toContinuousLinearEquiv.toContinuousLinearMap.integral_comp_comm (hint hc)
    refine Eq.trans (integral_congr_ae (Eventually.of_forall fun g => ?_)) h1
    change ⟪ρ (h * g) v, ρ h w⟫_ℂ • ρ (h * g) v = ρ h (⟪ρ g v, w⟫_ℂ • ρ g v)
    rw [mul_apply', LinearIsometryEquiv.inner_map_map, map_smul]
  have hTK : ∀ w, T w ∈ K := fun w => by
    rw [hT]
    refine Convex.integral_mem (s := (K : Set H)) (K.restrictScalars ℝ).convex hKc (Eventually.of_forall fun g => ?_) ?_
    · exact K.smul_mem _ (hK g v hvK)
    · exact hint (((hρ v).inner continuous_const).smul (hρ v))
  obtain ⟨c, hc, hc0⟩ : ∃ c, Module.End.HasEigenvalue (T : Module.End ℂ H) c ∧ c ≠ 0 := by
    by_contra! hcon
    exact hT0 ((ContinuousLinearMap.eq_zero_of_forall_hasEigenvalue_eq_zero hcomp hsymm).1 hcon)
  refine ⟨Module.End.eigenspace (T : Module.End ℂ H) c, fun w hw => ?_, hc,
    ContinuousLinearMap.finite_dimensional_eigenspace hcomp c hc0, fun g w hw => ?_⟩
  · have h1 : T w = c • w := Module.End.mem_eigenspace_iff.1 hw
    rw [← inv_smul_smul₀ hc0 w, ← h1]; exact K.smul_mem _ (hTK w)
  · have h1 : T w = c • w := Module.End.mem_eigenspace_iff.1 hw
    refine Module.End.mem_eigenspace_iff.2 ?_
    change T (ρ g w) = c • ρ g w
    rw [hcomm, h1, map_smul]

/-- A nonzero finite-dimensional invariant subspace contains an irreducible one. -/
lemma exists_irreducible {W : Submodule ℂ H} (hW0 : W ≠ ⊥) [hWf : FiniteDimensional ℂ W] (hW : Invariant ρ W) :
    ∃ V ≤ W, FiniteDimensional ℂ V ∧ Irreducible ρ V := by
  classical
  have hex : ∃ n, ∃ V ≤ W, V ≠ ⊥ ∧ Invariant ρ V ∧ Module.finrank ℂ V = n := ⟨_, W, le_rfl, hW0, hW, rfl⟩
  obtain ⟨V, hVW, hV0, hV, hVn⟩ := Nat.find_spec hex
  haveI : FiniteDimensional ℂ V := Submodule.finiteDimensional_of_le hVW
  refine ⟨V, hVW, this, hV0, hV, fun V' hV' hi => ?_⟩
  by_cases h0 : V' = ⊥
  · exact .inl h0
  · refine .inr (Submodule.eq_of_le_of_finrank_le hV' ?_)
    rw [hVn]; exact Nat.find_min' hex ⟨V', hV'.trans hVW, h0, hi, rfl⟩

/-- The orthogonal complement of an invariant subspace is invariant. -/
lemma Invariant.orthogonal {W : Submodule ℂ H} (hW : Invariant ρ W) : Invariant ρ Wᗮ := by
  intro g v hv
  rw [Submodule.mem_orthogonal] at hv ⊢
  intro u hu
  have h1 : u = ρ g (ρ g⁻¹ u) := by rw [← mul_apply', mul_inv_cancel, map_one]; rfl
  rw [h1, LinearIsometryEquiv.inner_map_map]
  exact hv _ (hW _ _ hu)

/-- Q1529941, **Peter-Weyl theorem**, second part: every strongly continuous unitary representation of a compact Hausdorff
group on a complex Hilbert space is a Hilbert sum of pairwise orthogonal finite-dimensional irreducible subrepresentations. -/
theorem decomposition (hρ : ∀ v, Continuous fun g => ρ g v) :
    ∃ 𝓢 : Set (Submodule ℂ H), (∀ W ∈ 𝓢, FiniteDimensional ℂ W ∧ Irreducible ρ W) ∧
      IsHilbertSum ℂ (fun W : 𝓢 => (W : Submodule ℂ H)) fun W => (W : Submodule ℂ H).subtypeₗᵢ := by
  let P : Set (Set (Submodule ℂ H)) := {𝓢 | (∀ W ∈ 𝓢, FiniteDimensional ℂ W ∧ Irreducible ρ W) ∧ 𝓢.Pairwise fun V W => V ⟂ W}
  obtain ⟨𝓢, h𝓢⟩ := zorn_subset P fun c hcP hc => by
    refine ⟨⋃₀ c, ⟨fun W hW => ?_, ?_⟩, fun s hs => subset_sUnion_of_mem hs⟩
    · obtain ⟨s, hs, hWs⟩ := hW
      exact (hcP hs).1 W hWs
    · exact (pairwise_sUnion hc.directedOn).2 fun s hs => (hcP hs).2
  have hP := h𝓢.prop
  refine ⟨𝓢, hP.1, ?_⟩
  haveI : ∀ W : 𝓢, CompleteSpace (W : Submodule ℂ H) := fun W => by
    haveI := (hP.1 W W.2).1; exact FiniteDimensional.complete ℂ _
  refine IsHilbertSum.mkInternal (F := fun W : 𝓢 => (W : Submodule ℂ H)) ?_ ?_
  · intro V W hVW v w
    exact (Submodule.isOrtho_iff_inner_eq.1 (hP.2 V.2 W.2 fun h => hVW (Subtype.ext h))) v v.2 w w.2
  · rw [top_le_iff, Submodule.topologicalClosure_eq_top_iff]
    by_contra hne
    have hinv : Invariant ρ (⨆ W : 𝓢, (W : Submodule ℂ H)) := fun g => by
      change (⨆ W : 𝓢, (W : Submodule ℂ H)) ≤ (⨆ W : 𝓢, (W : Submodule ℂ H)).comap (ρ g).toLinearEquiv.toLinearMap
      exact iSup_le fun W w hw => Submodule.mem_iSup_of_mem W ((hP.1 W W.2).2.invariant g w hw)
    obtain ⟨W, hW, hW0, _, hWi⟩ := exists_finiteDimensional hρ (Submodule.isClosed_orthogonal _) hinv.orthogonal hne
    obtain ⟨V, hVW, hVf, hV⟩ := exists_irreducible hW0 hWi
    have hVo : ∀ U ∈ 𝓢, V ⟂ U := fun U hU => by
      refine Submodule.IsOrtho.symm ?_
      rw [Submodule.isOrtho_iff_le]
      refine (le_iSup (fun W : 𝓢 => (W : Submodule ℂ H)) ⟨U, hU⟩).trans ?_
      exact (Submodule.le_orthogonal_orthogonal _).trans (Submodule.orthogonal_le (hVW.trans hW))
    have h1 : insert V 𝓢 ∈ P := by
      refine ⟨fun U hU => ?_, ?_⟩
      · rcases hU with rfl | hU
        exacts [⟨hVf, hV⟩, hP.1 U hU]
      · refine hP.2.insert fun U hU _ => ⟨hVo U hU, (hVo U hU).symm⟩
    have h2 : V ∈ 𝓢 := h𝓢.le_of_ge h1 (subset_insert _ _) (mem_insert _ _)
    exact hV.ne_bot (Submodule.isOrtho_self.1 (hVo V h2))

end Hilbert

/-! ## Irreducible representations on `ℂⁿ` and the regular representations -/

/-- A homomorphism into the unitary group from a multiplicative family of linear isometries. -/
noncomputable def mkRep {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] (S : G → H →ₗᵢ[ℂ] H) (h1 : ∀ v, S 1 v = v)
    (hmul : ∀ g h v, S (g * h) v = S g (S h v)) : G →* (H ≃ₗᵢ[ℂ] H) where
  toFun g :=
    { toFun := S g
      map_add' := map_add (S g)
      map_smul' := map_smul (S g)
      invFun := S g⁻¹
      left_inv := fun v => by rw [← hmul, inv_mul_cancel, h1]
      right_inv := fun v => by rw [← hmul, mul_inv_cancel, h1]
      norm_map' := (S g).norm_map }
  map_one' := by ext v; exact h1 v
  map_mul' g h := by ext v; exact hmul g h v

lemma mkRep_apply {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] (S : G → H →ₗᵢ[ℂ] H) (h1 : ∀ v, S 1 v = v)
    (hmul : ∀ g h v, S (g * h) v = S g (S h v)) (g : G) (v : H) : mkRep S h1 hmul g v = S g v := rfl

/-- The Hilbert space `ℂⁿ`. -/
abbrev E (n : ℕ) := EuclideanSpace ℂ (Fin n)

variable (G) in
/-- A continuous irreducible unitary representation of `G` on `ℂⁿ`. -/
structure Irrep where
  /-- the degree -/
  dim : ℕ
  /-- the unitary operators -/
  rep : G →* (E dim ≃ₗᵢ[ℂ] E dim)
  continuous : ∀ v, Continuous fun g => rep g v
  irreducible : Irreducible rep ⊤

/-- Equivalence of representations: a linear isomorphism commuting with the action. -/
def Irrep.Equiv (π σ : Irrep G) : Prop := ∃ T : E π.dim ≃ₗ[ℂ] E σ.dim, ∀ g v, T (π.rep g v) = σ.rep g (T v)

variable (G) in
/-- Equivalence is an equivalence relation. -/
def irrepSetoid : Setoid (Irrep G) where
  r := Irrep.Equiv
  iseqv := ⟨fun π => ⟨LinearEquiv.refl ℂ _, fun _ _ => rfl⟩,
    fun {π σ} ⟨T, hT⟩ => ⟨T.symm, fun g v => by rw [LinearEquiv.symm_apply_eq, hT, LinearEquiv.apply_symm_apply]⟩,
    fun {π σ τ} ⟨T, hT⟩ ⟨T', hT'⟩ => ⟨T.trans T', fun g v => by
      change T' (T _) = τ.rep g (T' (T v)); rw [hT, hT']⟩⟩

variable (G) in
/-- The unitary dual: the set of equivalence classes of irreducible representations. -/
def Dual := Quotient (irrepSetoid G)

/-- A chosen representative of a class in the dual. -/
noncomputable def Dual.out (π : Dual G) : Irrep G := Quotient.out π

/-- The matrix coefficient `g ↦ ⟪v, π(g) w⟫`. -/
noncomputable def Irrep.coeff (π : Irrep G) (v w : E π.dim) : C(G, ℂ) :=
  ⟨fun g => ⟪v, π.rep g w⟫_ℂ, continuous_const.inner (π.continuous w)⟩

variable (G) in
/-- The linear span of the matrix coefficients of the irreducible representations. -/
noncomputable def coeffs : Submodule ℂ C(G, ℂ) := Submodule.span ℂ {f | ∃ (π : Irrep G) (v w : E π.dim), f = π.coeff v w}

section Hilbert

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] {ρ : G →* (H ≃ₗᵢ[ℂ] H)}

/-- An irreducible finite-dimensional subrepresentation is a copy of an irreducible representation on `ℂⁿ`. -/
lemma exists_irrep (hρ : ∀ v, Continuous fun g => ρ g v) {W : Submodule ℂ H} [FiniteDimensional ℂ W] (hW : Irreducible ρ W) :
    ∃ (π : Irrep G) (b : W ≃ₗᵢ[ℂ] E π.dim), ∀ g (w : W), π.rep g (b w) = b ⟨ρ g w, hW.invariant g w w.2⟩ := by
  let n := Module.finrank ℂ W
  let b : W ≃ₗᵢ[ℂ] E n := (stdOrthonormalBasis ℂ W).repr
  let R : G → W →ₗᵢ[ℂ] W := fun g =>
    { toFun := fun w => ⟨ρ g w, hW.invariant g w w.2⟩
      map_add' := fun v w => Subtype.ext (map_add (ρ g) _ _)
      map_smul' := fun c w => Subtype.ext (map_smul (ρ g) _ _)
      norm_map' := fun w => (ρ g).norm_map w }
  let U : G →* (E n ≃ₗᵢ[ℂ] E n) := mkRep (fun g => b.toLinearIsometry.comp ((R g).comp b.symm.toLinearIsometry))
    (fun v => by
      change b (R 1 (b.symm v)) = v
      have : R 1 (b.symm v) = b.symm v := Subtype.ext (by change ρ 1 _ = _; rw [map_one]; rfl)
      rw [this, LinearIsometryEquiv.apply_symm_apply])
    (fun g h v => by
      change b (R (g * h) (b.symm v)) = b (R g (b.symm (b (R h (b.symm v)))))
      rw [LinearIsometryEquiv.symm_apply_apply]
      congr 1
      exact Subtype.ext (mul_apply' g h _))
  have hU : ∀ g w, U g (b w) = b (R g w) := fun g w => by
    change b (R g (b.symm (b w))) = _
    rw [LinearIsometryEquiv.symm_apply_apply]
  refine ⟨⟨n, U, fun v => ?_, ?_, fun _ _ _ => trivial, fun W' _ hi => ?_⟩, b, hU⟩
  · refine b.continuous.comp (Continuous.subtype_mk ?_ _)
    exact hρ _
  · intro h0
    apply hW.ne_bot
    rw [eq_bot_iff]
    intro w hw
    have h1 : b ⟨w, hw⟩ ∈ (⊥ : Submodule ℂ (E n)) := h0 ▸ trivial
    have h2 : (⟨w, hw⟩ : W) = 0 := b.map_eq_zero_iff.1 ((Submodule.mem_bot ℂ).1 h1)
    exact (Submodule.mem_bot ℂ).2 (congrArg Subtype.val h2)
  · let V : Submodule ℂ H := (W'.comap b.toLinearEquiv.toLinearMap).map W.subtype
    have hV : ∀ w : W, (w : H) ∈ V ↔ b w ∈ W' := fun w => by
      constructor
      · rintro ⟨w', hw', h⟩
        rw [← Subtype.ext h]; exact hw'
      · exact fun h => ⟨w, h, rfl⟩
    have hVW : V ≤ W := Submodule.map_subtype_le _ _
    have hVi : Invariant ρ V := fun g v hv => by
      have h1 := (hV ⟨v, hVW hv⟩).1 hv
      refine (hV ⟨ρ g v, hW.invariant g v (hVW hv)⟩).2 ?_
      have h2 := hi g _ h1
      rw [hU] at h2; exact h2
    rcases hW.minimal V hVW hVi with h | h
    · refine .inl (eq_bot_iff.2 fun x hx => ?_)
      have h1 : ((b.symm x : W) : H) ∈ V := (hV _).2 (by rwa [LinearIsometryEquiv.apply_symm_apply])
      rw [h, Submodule.mem_bot] at h1
      have h2 : b.symm x = 0 := Subtype.ext h1
      exact (Submodule.mem_bot ℂ).2 (b.symm.map_eq_zero_iff.1 h2)
    · refine .inr (eq_top_iff.2 fun x _ => ?_)
      have h1 := (hV (b.symm x)).1 (h.ge (b.symm x).2)
      rwa [LinearIsometryEquiv.apply_symm_apply] at h1

/-- Coefficients of a finite-dimensional subrepresentation are combinations of irreducible coefficients. -/
lemma coeff_mem (hρ : ∀ v, Continuous fun g => ρ g v) (n : ℕ) : ∀ (W : Submodule ℂ H), FiniteDimensional ℂ W →
    Invariant ρ W → Module.finrank ℂ W = n → ∀ w ∈ W, ∀ v, ∃ f ∈ coeffs G, ∀ g, f g = ⟪v, ρ g w⟫_ℂ := by
  refine Nat.strong_induction_on n fun n ih => ?_
  · intro W hf hW hn w hw v
    by_cases h0 : W = ⊥
    · rw [h0, Submodule.mem_bot] at hw
      exact ⟨0, Submodule.zero_mem _, fun g => by rw [hw, map_zero, inner_zero_right]; rfl⟩
    obtain ⟨V, hVW, hVf, hV⟩ := exists_irreducible h0 hW
    -- the irreducible part
    have hirr : ∀ u ∈ V, ∃ f ∈ coeffs G, ∀ g, f g = ⟪v, ρ g u⟫_ℂ := by
      intro u hu
      obtain ⟨π, b, hb⟩ := exists_irrep hρ hV
      refine ⟨π.coeff (b (V.orthogonalProjectionOnto v)) (b ⟨u, hu⟩), Submodule.subset_span ⟨π, _, _, rfl⟩, fun g => ?_⟩
      change ⟪b _, π.rep g (b ⟨u, hu⟩)⟫_ℂ = _
      rw [hb, LinearIsometryEquiv.inner_map_map]
      exact Submodule.inner_orthogonalProjectionOnto_eq_of_mem_right (K := V) ⟨ρ g u, _⟩ v
    let W' := Vᗮ ⊓ W
    have hW'i : Invariant ρ W' := fun g u hu => ⟨hV.invariant.orthogonal g u hu.1, hW g u hu.2⟩
    haveI : FiniteDimensional ℂ W' := Submodule.finiteDimensional_of_le inf_le_right
    have hlt : Module.finrank ℂ W' < n := by
      rw [← hn]
      refine Submodule.finrank_lt_finrank_of_lt (lt_of_le_of_ne inf_le_right fun h => hV.ne_bot ?_)
      have h1 : V ≤ Vᗮ := hVW.trans (h ▸ inf_le_left)
      exact Submodule.isOrtho_self.1 h1
    have hp : V.starProjection w ∈ V := Submodule.starProjection_apply_mem _ _
    obtain ⟨f₁, hf₁, h1⟩ := hirr _ hp
    obtain ⟨f₂, hf₂, h2⟩ := ih _ hlt W' inferInstance hW'i rfl (w - V.starProjection w)
      ⟨Submodule.sub_starProjection_mem_orthogonal _, W.sub_mem hw (hVW hp)⟩ v
    refine ⟨f₁ + f₂, Submodule.add_mem _ hf₁ hf₂, fun g => ?_⟩
    change f₁ g + f₂ g = _
    rw [h1, h2, ← inner_add_right, ← map_add, add_sub_cancel]

end Hilbert

section Regular

variable [MeasurableSpace G] [BorelSpace G] (μ : Measure G) [μ.IsHaarMeasure] [IsProbabilityMeasure μ]

/-- Haar measure on a compact group is right invariant. -/
lemma rightInvariant : μ.IsMulRightInvariant := by
  refine ⟨fun g => ?_⟩
  haveI : IsProbabilityMeasure (μ.map (· * g)) := (Measure.isProbabilityMeasure_map_iff (Measurable.aemeasurable (by fun_prop))).2 inferInstance
  haveI : (μ.map (· * g)).IsHaarMeasure := by
    haveI : (μ.map (· * g)).IsMulLeftInvariant := inferInstance
    infer_instance
  exact Measure.isHaarMeasure_eq_of_isProbabilityMeasure _ _

/-- Translations by a multiplicative family of measure-preserving maps act on `L²`. -/
noncomputable def translation (s : G → G → G) (hmp : ∀ g, MeasurePreserving (s g) μ μ) (h1 : ∀ x, s 1 x = x)
    (hmul : ∀ g h x, s (g * h) x = s h (s g x)) : G →* (Lp ℂ 2 μ ≃ₗᵢ[ℂ] Lp ℂ 2 μ) :=
  mkRep (fun g => Lp.compMeasurePreservingₗᵢ ℂ (s g) (hmp g))
    (fun v => by
      refine Lp.ext ((Lp.coeFn_compMeasurePreserving v (hmp 1)).trans (Eventually.of_forall fun x => ?_))
      change v (s 1 x) = v x; rw [h1])
    (fun g h v => by
      have h2 : s (g * h) = s h ∘ s g := funext (hmul g h)
      change Lp.compMeasurePreserving (s (g * h)) (hmp _) v
        = Lp.compMeasurePreserving (s g) (hmp g) (Lp.compMeasurePreserving (s h) (hmp h) v)
      rw [← Lp.compMeasurePreserving_comp_apply]
      congr 2)

lemma translation_continuous {s : G → G → G} {hmp : ∀ g, MeasurePreserving (s g) μ μ} {h1 : ∀ x, s 1 x = x}
    {hmul : ∀ g h x, s (g * h) x = s h (s g x)} (hs : Continuous fun p : G × G => s p.1 p.2) (v : Lp ℂ 2 μ) :
    Continuous fun g => translation μ s hmp h1 hmul g v := by
  let F : C(G, C(G, G)) := ContinuousMap.curry ⟨fun p : G × G => s p.1 p.2, hs⟩
  exact Continuous.compMeasurePreservingLp (f := fun _ : G => v) (g := F) continuous_const F.continuous hmp (by norm_num)

/-- The left regular representation `(L(h) f)(g) = f(h⁻¹ g)`. -/
noncomputable def leftRegular : G →* (Lp ℂ 2 μ ≃ₗᵢ[ℂ] Lp ℂ 2 μ) :=
  translation μ (fun g x => g⁻¹ * x) (fun g => measurePreserving_mul_left μ g⁻¹) (by simp) (by simp [mul_assoc])

/-- The left regular representation is given by left translation. -/
lemma leftRegular_apply (h : G) (f : Lp ℂ 2 μ) : leftRegular μ h f =ᵐ[μ] fun g => f (h⁻¹ * g) :=
  Lp.coeFn_compMeasurePreserving f (measurePreserving_mul_left μ h⁻¹)

/-- The right regular representation `(R(h) f)(g) = f(g h)`. -/
noncomputable def rightRegular : G →* (Lp ℂ 2 μ ≃ₗᵢ[ℂ] Lp ℂ 2 μ) :=
  haveI := rightInvariant μ
  translation μ (fun g x => x * g) (fun g => measurePreserving_mul_right μ g) (by simp) (by simp [mul_assoc])

/-- Right translation of a continuous function. -/
def rt (h : G) : C(G, ℂ) →ₗ[ℂ] C(G, ℂ) where
  toFun f := ⟨fun g => f (g * h), by fun_prop⟩
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

lemma rt_apply (h g : G) (f : C(G, ℂ)) : rt h f g = f (g * h) := rfl

lemma rightRegular_toLp (h : G) (f : C(G, ℂ)) :
    rightRegular μ h (ContinuousMap.toLp 2 μ ℂ f) = ContinuousMap.toLp 2 μ ℂ (rt h f) := by
  haveI := rightInvariant μ
  have hm := measurePreserving_mul_right μ h
  refine Lp.ext ((Lp.coeFn_compMeasurePreserving _ hm).trans ?_)
  have h1 := hm.quasiMeasurePreserving.ae_eq_comp (ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℂ) μ f)
  exact h1.trans (ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℂ) μ (rt h f)).symm

/-! ## Density of the matrix coefficients -/

variable (G) in
/-- Continuous functions whose right translates span a finite-dimensional space. -/
def Finite (f : C(G, ℂ)) : Prop := ∃ s : Set C(G, ℂ), s.Finite ∧ ∀ h, rt h f ∈ Submodule.span ℂ s

omit [T2Space G] [MeasurableSpace G] [BorelSpace G] in
lemma Finite.mul {f f' : C(G, ℂ)} (hf : Finite G f) (hf' : Finite G f') : Finite G (f * f') := by
  obtain ⟨s, hs, h1⟩ := hf
  obtain ⟨t, ht, h2⟩ := hf'
  refine ⟨s * t, hs.mul ht, fun h => ?_⟩
  rw [← Submodule.span_mul_span]
  exact Submodule.mul_mem_mul (h1 h) (h2 h)

omit [T2Space G] [MeasurableSpace G] [BorelSpace G] in
lemma Finite.star {f : C(G, ℂ)} (hf : Finite G f) : Finite G (star f) := by
  obtain ⟨s, hs, h1⟩ := hf
  refine ⟨Star.star '' s, hs.image _, fun h => ?_⟩
  have h2 : ∀ u ∈ Submodule.span ℂ s, Star.star u ∈ Submodule.span ℂ (Star.star '' s) := fun u hu => by
    induction hu using Submodule.span_induction with
    | mem x hx => exact Submodule.subset_span (mem_image_of_mem _ hx)
    | zero => rw [star_zero]; exact Submodule.zero_mem _
    | add x y _ _ hx hy => rw [star_add]; exact Submodule.add_mem _ hx hy
    | smul c x _ hx => rw [star_smul]; exact Submodule.smul_mem _ _ hx
  exact h2 _ (h1 h)

omit [MeasurableSpace G] [BorelSpace G] in
/-- Matrix coefficients have finite-dimensional translates. -/
lemma finite_of_mem {f : C(G, ℂ)} (hf : f ∈ coeffs G) : Finite G f := by
  induction hf using Submodule.span_induction with
  | mem x hx =>
    obtain ⟨π, v, w, rfl⟩ := hx
    refine ⟨range fun i => π.coeff v (EuclideanSpace.basisFun (Fin π.dim) ℂ i), finite_range _, fun h => ?_⟩
    have h1 : rt h (π.coeff v w) = ∑ i, (EuclideanSpace.basisFun (Fin π.dim) ℂ).repr (π.rep h w) i •
        π.coeff v (EuclideanSpace.basisFun (Fin π.dim) ℂ i) := by
      ext g
      rw [ContinuousMap.sum_apply]
      change ⟪v, π.rep (g * h) w⟫_ℂ = ∑ i, (EuclideanSpace.basisFun (Fin π.dim) ℂ).repr (π.rep h w) i • ⟪v, π.rep g (EuclideanSpace.basisFun (Fin π.dim) ℂ i)⟫_ℂ
      rw [mul_apply']
      conv_lhs => rw [← (EuclideanSpace.basisFun (Fin π.dim) ℂ).sum_repr (π.rep h w)]
      rw [map_sum, inner_sum]
      exact Finset.sum_congr rfl fun i _ => by rw [map_smul, inner_smul_right, smul_eq_mul]
    rw [h1]
    exact Submodule.sum_mem _ fun i _ => Submodule.smul_mem _ _ (Submodule.subset_span ⟨i, rfl⟩)
  | zero => exact ⟨∅, finite_empty, fun h => by rw [map_zero]; exact Submodule.zero_mem _⟩
  | add x y _ _ hx hy =>
    obtain ⟨s, hs, h1⟩ := hx
    obtain ⟨t, ht, h2⟩ := hy
    refine ⟨s ∪ t, hs.union ht, fun h => ?_⟩
    rw [map_add]
    exact Submodule.add_mem _ (Submodule.span_mono subset_union_left (h1 h)) (Submodule.span_mono subset_union_right (h2 h))
  | smul c x _ hx =>
    obtain ⟨s, hs, h1⟩ := hx
    exact ⟨s, hs, fun h => by rw [map_smul]; exact Submodule.smul_mem _ _ (h1 h)⟩

include μ in
/-- Functions with finite-dimensional translates are combinations of matrix coefficients. -/
lemma mem_of_finite {f : C(G, ℂ)} (hf : Finite G f) : f ∈ coeffs G := by
  obtain ⟨s, hs, h1⟩ := hf
  let W₀ : Submodule ℂ C(G, ℂ) := Submodule.span ℂ (range fun h => rt h f)
  haveI : FiniteDimensional ℂ (Submodule.span ℂ s) := FiniteDimensional.span_of_finite ℂ hs
  haveI : FiniteDimensional ℂ W₀ := Submodule.finiteDimensional_of_le (Submodule.span_le.2 (by rintro _ ⟨h, rfl⟩; exact h1 h))
  let L : C(G, ℂ) →ₗ[ℂ] Lp ℂ 2 μ := (ContinuousMap.toLp 2 μ ℂ : C(G, ℂ) →L[ℂ] Lp ℂ 2 μ).toLinearMap
  have hL : Function.Injective L := ContinuousMap.toLp_injective μ
  let W := W₀.map L
  have hWi : Invariant (rightRegular μ) W := by
    rintro g _ ⟨u, hu, rfl⟩
    refine ⟨rt g u, ?_, (rightRegular_toLp μ g u).symm⟩
    have h2 : W₀ ≤ W₀.comap (rt g) := Submodule.span_le.2 (by
      rintro _ ⟨h, rfl⟩
      refine Submodule.subset_span ⟨g * h, ?_⟩
      ext x
      change f (x * (g * h)) = f (x * g * h)
      rw [mul_assoc])
    exact h2 hu
  let e : W₀ ≃ₗ[ℂ] W := Submodule.equivMapOfInjective L hL W₀
  -- evaluation at the unit is represented by a vector
  let ev : W →ₗ[ℂ] ℂ := (((ContinuousMap.evalCLM ℂ (1 : G) : C(G, ℂ) →L[ℂ] ℂ).toLinearMap).comp W₀.subtype).comp e.symm.toLinearMap
  let v : W := (InnerProductSpace.toDual ℂ W).symm (LinearMap.toContinuousLinearMap ev)
  have hv : ∀ w : W, ⟪(v : Lp ℂ 2 μ), (w : Lp ℂ 2 μ)⟫_ℂ = ev w := fun w => by
    rw [← Submodule.coe_inner]
    exact InnerProductSpace.toDual_symm_apply
  have hf0 : ∀ g, rt g f ∈ W₀ := fun g => Submodule.subset_span ⟨g, rfl⟩
  have hfW : f ∈ W₀ := by
    have h2 : rt 1 f = f := by ext x; rw [rt_apply, mul_one]
    rw [← h2]; exact hf0 1
  obtain ⟨f', hf', h3⟩ := coeff_mem (ρ := rightRegular μ) (fun v => translation_continuous μ (by fun_prop) v) _ W inferInstance hWi rfl
    (L f) ⟨f, hfW, rfl⟩ (v : Lp ℂ 2 μ)
  have h4 : f' = f := by
    ext g
    rw [h3]
    have h5 : rightRegular μ g (L f) = (e ⟨rt g f, hf0 g⟩ : Lp ℂ 2 μ) := rightRegular_toLp μ g f
    rw [h5, hv]
    change ((e.symm (e ⟨rt g f, hf0 g⟩) : W₀) : C(G, ℂ)) 1 = f g
    rw [LinearEquiv.symm_apply_apply]
    change f (1 * g) = f g
    rw [one_mul]
  exact h4 ▸ hf'

include μ in
/-- Matrix coefficients separate the points of `G`. -/
lemma separates {g h : G} (hgh : g ≠ h) : ∃ f ∈ coeffs G, f g ≠ f h := by
  by_contra! hcon
  have hρ : ∀ v, Continuous fun g => rightRegular μ g v := fun v => translation_continuous μ (by fun_prop) v
  obtain ⟨𝓢, h𝓢, hsum⟩ := decomposition hρ
  have h1 : rightRegular μ g = rightRegular μ h := by
    have h2 : ∀ W ∈ 𝓢, ∀ w ∈ W, rightRegular μ g w = rightRegular μ h w := fun W hW w hw => by
      haveI := (h𝓢 W hW).1
      refine ext_inner_left ℂ fun v => ?_
      obtain ⟨f, hf, h3⟩ := coeff_mem hρ _ W inferInstance (h𝓢 W hW).2.invariant rfl w hw v
      rw [← h3, ← h3, hcon f hf]
    let K : Submodule ℂ (Lp ℂ 2 μ) :=
      LinearMap.eqLocus (rightRegular μ g).toLinearEquiv.toLinearMap (rightRegular μ h).toLinearEquiv.toLinearMap
    have hK : IsClosed (K : Set (Lp ℂ 2 μ)) := isClosed_eq (rightRegular μ g).continuous (rightRegular μ h).continuous
    have h4 : (⨆ W : 𝓢, (W : Submodule ℂ (Lp ℂ 2 μ))).topologicalClosure ≤ K :=
      Submodule.topologicalClosure_minimal _ (iSup_le fun W w hw => h2 W W.2 w hw) hK
    have h5 : (⨆ W : 𝓢, (W : Submodule ℂ (Lp ℂ 2 μ))).topologicalClosure = ⊤ := by
      haveI : ∀ W : 𝓢, CompleteSpace (W : Submodule ℂ (Lp ℂ 2 μ)) := fun W => by
        haveI := (h𝓢 W W.2).1; exact FiniteDimensional.complete ℂ _
      have h6 := hsum.OrthogonalFamily.range_linearIsometry
      have h7 : LinearMap.range hsum.OrthogonalFamily.linearIsometry.toLinearMap = ⊤ :=
        LinearMap.range_eq_top.2 hsum.surjective_isometry
      rw [h7] at h6
      simpa [Submodule.subtypeₗᵢ_toLinearMap, Submodule.range_subtype] using h6.symm
    ext1 v
    exact h4 (h5 ▸ trivial)
  obtain ⟨f, hf0, hf1, -⟩ := exists_continuous_zero_one_of_isClosed (isClosed_singleton (x := g)) (isClosed_singleton (x := h))
    (disjoint_singleton.2 hgh)
  let F : C(G, ℂ) := ⟨fun x => (f x : ℂ), by fun_prop⟩
  have h2 : ContinuousMap.toLp 2 μ ℂ (rt g F) = ContinuousMap.toLp 2 μ ℂ (rt h F) := by
    rw [← rightRegular_toLp, ← rightRegular_toLp, h1]
  have h3 := congrArg (fun u : C(G, ℂ) => u 1) (ContinuousMap.toLp_injective μ h2)
  change ((f (1 * g) : ℝ) : ℂ) = ((f (1 * h) : ℝ) : ℂ) at h3
  rw [one_mul, one_mul, hf0 rfl, hf1 rfl] at h3
  norm_num at h3

include μ in
lemma dense_aux : (coeffs G).topologicalClosure = ⊤ := by
  have hfin : ∀ f : C(G, ℂ), f ∈ coeffs G ↔ Finite G f := fun f => ⟨finite_of_mem, mem_of_finite μ⟩
  let A : StarSubalgebra ℂ C(G, ℂ) :=
    { carrier := coeffs G
      add_mem' := (coeffs G).add_mem
      zero_mem' := (coeffs G).zero_mem
      mul_mem' := fun {a b} ha hb => (hfin _).2 (((hfin _).1 ha).mul ((hfin _).1 hb))
      one_mem' := (hfin _).2 ⟨{1}, finite_singleton _, fun h => Submodule.subset_span rfl⟩
      algebraMap_mem' := fun c => (hfin _).2 ⟨{algebraMap ℂ C(G, ℂ) c}, finite_singleton _, fun h => Submodule.subset_span rfl⟩
      star_mem' := fun {a} ha => (hfin _).2 ((hfin _).1 ha).star }
  have hA := ContinuousMap.starSubalgebra_topologicalClosure_eq_top_of_separatesPoints A fun g h hgh => by
    obtain ⟨f, hf, h1⟩ := separates μ hgh
    exact ⟨f, ⟨f, hf, rfl⟩, h1⟩
  rw [eq_top_iff]
  intro f _
  have h1 : f ∈ A.topologicalClosure := hA ▸ trivial
  exact h1

end Regular

/-- Q1529941, **Peter-Weyl theorem**, first part: the matrix coefficients `g ↦ ⟪v, π(g) w⟫` of the continuous irreducible unitary
representations of a compact Hausdorff group `G` on the spaces `ℂⁿ` span a dense subspace of `C(G)` in the uniform norm. -/
theorem dense_coeffs : (coeffs G).topologicalClosure = ⊤ := by
  borelize G
  haveI : IsProbabilityMeasure (Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts G)) :=
    ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts G))⟩
  exact dense_aux (Measure.haarMeasure (⊤ : TopologicalSpace.PositiveCompacts G))

/-! ## Schur orthogonality -/

/-- Invariant subspaces of an irreducible representation are trivial. -/
lemma Irrep.bot_or_top (π : Irrep G) (W : Submodule ℂ (E π.dim)) (hW : Invariant π.rep W) : W = ⊥ ∨ W = ⊤ :=
  π.irreducible.minimal W le_top hW

/-- **Schur's lemma**, first half: a nonzero intertwiner gives an equivalence. -/
lemma schur_zero {π σ : Irrep G} (B : E σ.dim →ₗ[ℂ] E π.dim) (hB : ∀ h x, B (σ.rep h x) = π.rep h (B x))
    (hne : ¬ σ.Equiv π) : B = 0 := by
  have hk : Invariant σ.rep (LinearMap.ker B) := fun g v hv => by
    rw [LinearMap.mem_ker] at hv ⊢
    rw [hB, hv, map_zero]
  have hr : Invariant π.rep (LinearMap.range B) := by
    rintro g _ ⟨v, rfl⟩; exact ⟨σ.rep g v, hB g v⟩
  rcases σ.bot_or_top _ hk with h | h
  · rcases π.bot_or_top _ hr with h' | h'
    · exact LinearMap.range_eq_bot.1 h'
    · exact absurd ⟨LinearEquiv.ofBijective B ⟨LinearMap.ker_eq_bot.1 h, LinearMap.range_eq_top.1 h'⟩, hB⟩ hne
  · exact LinearMap.ker_eq_top.1 h

lemma Irrep.dim_pos (π : Irrep G) : 0 < π.dim := by
  rcases Nat.eq_zero_or_pos π.dim with h | h
  · haveI : IsEmpty (Fin π.dim) := by rw [h]; infer_instance
    exact absurd (Subsingleton.elim _ _) π.irreducible.ne_bot
  · exact h

/-- **Schur's lemma**, second half: a self-intertwiner is scalar. -/
lemma schur_scalar {π : Irrep G} (B : E π.dim →ₗ[ℂ] E π.dim) (hB : ∀ h x, B (π.rep h x) = π.rep h (B x)) :
    ∃ c : ℂ, ∀ x, B x = c • x := by
  haveI : Nonempty (Fin π.dim) := ⟨⟨0, π.dim_pos⟩⟩
  obtain ⟨c, hc⟩ := Module.End.exists_eigenvalue B
  have h1 : Invariant π.rep (Module.End.eigenspace B c) := fun g v hv => by
    rw [Module.End.mem_eigenspace_iff] at hv ⊢
    rw [hB, hv, map_smul]
  rcases π.bot_or_top _ h1 with h | h
  · exact absurd h hc
  · exact ⟨c, fun x => Module.End.mem_eigenspace_iff.1 (h ▸ trivial)⟩

section Orthogonality

variable [MeasurableSpace G] [BorelSpace G] (μ : Measure G) [μ.IsHaarMeasure] [IsProbabilityMeasure μ]

/-- A continuous function as an element of `L²(G)`. -/
noncomputable abbrev lp (f : C(G, ℂ)) : Lp ℂ 2 μ := ContinuousMap.toLp 2 μ ℂ f

/-- The averaged intertwiner. -/
lemma exists_intertwiner (π σ : Irrep G) (v : E π.dim) (v' : E σ.dim) : ∃ B : E σ.dim →ₗ[ℂ] E π.dim,
    (∀ x x', ⟪x, B x'⟫_ℂ = ⟪lp μ (π.coeff v x), lp μ (σ.coeff v' x')⟫_ℂ) ∧ ∀ h x, B (σ.rep h x) = π.rep h (B x) := by
  haveI := rightInvariant μ
  have hinvrep : ∀ g x, ⟪x, π.rep g⁻¹ v⟫_ℂ = ⟪π.rep g x, v⟫_ℂ := fun g x => by
    rw [← LinearIsometryEquiv.inner_map_map (π.rep g) x, ← mul_apply', mul_inv_cancel, map_one]; rfl
  have hc : ∀ x', Continuous fun g => ⟪v', σ.rep g x'⟫_ℂ • π.rep g⁻¹ v := fun x' =>
    (continuous_const.inner (σ.continuous x')).smul (f := fun g => ⟪v', σ.rep g x'⟫_ℂ) (g := fun g => π.rep g⁻¹ v) ((π.continuous v).comp continuous_inv)
  have hi : ∀ x', Integrable (fun g => ⟪v', σ.rep g x'⟫_ℂ • π.rep g⁻¹ v) μ := fun x' =>
    (hc x').integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  refine ⟨
    { toFun := fun x' => ∫ g, ⟪v', σ.rep g x'⟫_ℂ • π.rep g⁻¹ v ∂μ
      map_add' := fun x y => by
        rw [← integral_add (hi x) (hi y)]
        exact integral_congr_ae (Eventually.of_forall fun g => by
          change ⟪v', σ.rep g (x + y)⟫_ℂ • π.rep g⁻¹ v = ⟪v', σ.rep g x⟫_ℂ • π.rep g⁻¹ v + ⟪v', σ.rep g y⟫_ℂ • π.rep g⁻¹ v
          rw [map_add, inner_add_right, add_smul])
      map_smul' := fun c x => by
        rw [RingHom.id_apply, ← integral_smul]
        exact integral_congr_ae (Eventually.of_forall fun g => by
          change ⟪v', σ.rep g (c • x)⟫_ℂ • π.rep g⁻¹ v = c • ⟪v', σ.rep g x⟫_ℂ • π.rep g⁻¹ v
          rw [map_smul, inner_smul_right, mul_smul]) }, fun x x' => ?_, fun h x => ?_⟩
  · change ⟪x, ∫ g, ⟪v', σ.rep g x'⟫_ℂ • π.rep g⁻¹ v ∂μ⟫_ℂ = _
    rw [← integral_inner (hi x'), ContinuousMap.inner_toLp]
    refine integral_congr_ae (Eventually.of_forall fun g => ?_)
    change ⟪x, ⟪v', σ.rep g x'⟫_ℂ • π.rep g⁻¹ v⟫_ℂ = ⟪v', σ.rep g x'⟫_ℂ * (starRingEnd ℂ) ⟪v, π.rep g x⟫_ℂ
    rw [inner_smul_right, hinvrep, inner_conj_symm]
  · change ∫ g, ⟪v', σ.rep g (σ.rep h x)⟫_ℂ • π.rep g⁻¹ v ∂μ = π.rep h (∫ g, ⟪v', σ.rep g x⟫_ℂ • π.rep g⁻¹ v ∂μ)
    have h1 := (π.rep h).toContinuousLinearEquiv.toContinuousLinearMap.integral_comp_comm (hi x)
    refine Eq.trans ?_ h1
    rw [← integral_mul_right_eq_self (μ := μ) (fun g => (π.rep h).toContinuousLinearEquiv.toContinuousLinearMap (⟪v', σ.rep g x⟫_ℂ • π.rep g⁻¹ v)) h]
    refine integral_congr_ae (Eventually.of_forall fun g => ?_)
    change ⟪v', σ.rep g (σ.rep h x)⟫_ℂ • π.rep g⁻¹ v = π.rep h (⟪v', σ.rep (g * h) x⟫_ℂ • π.rep (g * h)⁻¹ v)
    rw [map_smul, ← mul_apply', ← mul_apply', mul_inv_rev, mul_inv_cancel_left]

/-- Coefficients of inequivalent irreducible representations are orthogonal. -/
lemma orthogonal_of_not_equiv {π σ : Irrep G} (hne : ¬ σ.Equiv π) (v x : E π.dim) (v' x' : E σ.dim) :
    ⟪lp μ (π.coeff v x), lp μ (σ.coeff v' x')⟫_ℂ = 0 := by
  obtain ⟨B, h1, h2⟩ := exists_intertwiner μ π σ v v'
  rw [← h1, schur_zero B h2 hne]; exact inner_zero_right _

/-- Schur orthogonality within one irreducible representation. -/
lemma orthogonality (π : Irrep G) (v x v' x' : E π.dim) :
    (π.dim : ℂ) * ⟪lp μ (π.coeff v x), lp μ (π.coeff v' x')⟫_ℂ = ⟪v', v⟫_ℂ * ⟪x, x'⟫_ℂ := by
  obtain ⟨B, h1, h2⟩ := exists_intertwiner μ π π v v'
  obtain ⟨c, hc⟩ := schur_scalar B h2
  have h3 : ∀ x x', ⟪lp μ (π.coeff v x), lp μ (π.coeff v' x')⟫_ℂ = c * ⟪x, x'⟫_ℂ := fun x x' => by
    rw [← h1, hc, inner_smul_right]
  let b := EuclideanSpace.basisFun (Fin π.dim) ℂ
  have h4 : ∑ i, ⟪lp μ (π.coeff v (b i)), lp μ (π.coeff v' (b i))⟫_ℂ = ⟪v', v⟫_ℂ := by
    have hint : ∀ i ∈ Finset.univ, Integrable (fun g => π.coeff v' (b i) g * (starRingEnd ℂ) (π.coeff v (b i) g)) μ := fun i _ =>
      Continuous.integrable_of_hasCompactSupport (by fun_prop) (HasCompactSupport.of_compactSpace _)
    have h5 : ∀ i, ⟪lp μ (π.coeff v (b i)), lp μ (π.coeff v' (b i))⟫_ℂ
        = ∫ g, π.coeff v' (b i) g * (starRingEnd ℂ) (π.coeff v (b i) g) ∂μ := fun i => ContinuousMap.inner_toLp _ _ _
    rw [Finset.sum_congr rfl fun i _ => h5 i, ← integral_finsetSum _ hint]
    have h6 : ∀ g, ∑ i, π.coeff v' (b i) g * (starRingEnd ℂ) (π.coeff v (b i) g) = ⟪v', v⟫_ℂ := fun g => by
      rw [← (b.map (π.rep g)).sum_inner_mul_inner v' v]
      refine Finset.sum_congr rfl fun i _ => ?_
      change ⟪v', π.rep g (b i)⟫_ℂ * (starRingEnd ℂ) ⟪v, π.rep g (b i)⟫_ℂ = _
      rw [inner_conj_symm, OrthonormalBasis.map_apply]
    rw [integral_congr_ae (Eventually.of_forall h6), integral_const]
    simp
  have h7 : (π.dim : ℂ) * c = ⟪v', v⟫_ℂ := by
    rw [← h4, Finset.sum_congr rfl fun i _ => h3 (b i) (b i)]
    simp
  rw [h3, ← mul_assoc, h7]

/-! ## The regular representation -/

/-- Every matrix coefficient is a matrix coefficient of the chosen representative of its class. -/
lemma exists_coeff_out (π : Irrep G) (v w : E π.dim) : ∃ (σ : Dual G) (v' w' : E σ.out.dim), π.coeff v w = σ.out.coeff v' w' := by
  obtain ⟨T, hT⟩ : π.Equiv (Dual.out (Quotient.mk (irrepSetoid G) π)) := (irrepSetoid G).symm (Quotient.mk_out (s := irrepSetoid G) π)
  refine ⟨Quotient.mk (irrepSetoid G) π, LinearMap.adjoint T.symm.toLinearMap v, T w, ?_⟩
  ext g
  change ⟪v, π.rep g w⟫_ℂ = ⟪LinearMap.adjoint T.symm.toLinearMap v, (Dual.out _).rep g (T w)⟫_ℂ
  rw [LinearMap.adjoint_inner_left, ← hT]
  change _ = ⟪v, T.symm (T _)⟫_ℂ
  rw [LinearEquiv.symm_apply_apply]

lemma Dual.eq_of_equiv {π σ : Dual G} (h : π.out.Equiv σ.out) : π = σ := by
  have h1 : Quotient.mk (irrepSetoid G) π.out = Quotient.mk (irrepSetoid G) σ.out := Quotient.sound h
  have h2 : ∀ τ : Dual G, Quotient.mk (irrepSetoid G) τ.out = τ := fun τ => Quotient.out_eq τ
  rwa [h2, h2] at h1

/-- A subspace of `L²` containing the coefficients is dense. -/
lemma dense_of_coeffs {K : Submodule ℂ (Lp ℂ 2 μ)} (hK : ∀ f ∈ coeffs G, lp μ f ∈ K) : ⊤ ≤ K.topologicalClosure := by
  have h1 : Dense ((coeffs G : Submodule ℂ C(G, ℂ)) : Set C(G, ℂ)) := Submodule.dense_iff_topologicalClosure_eq_top.2 (dense_aux μ)
  have h2 : DenseRange (ContinuousMap.toLp 2 μ ℂ : C(G, ℂ) →L[ℂ] Lp ℂ 2 μ) := ContinuousMap.toLp_denseRange ℂ μ ℂ (by norm_num)
  have h3 := h2.dense_image (ContinuousLinearMap.continuous _) h1
  rw [top_le_iff, ← Submodule.dense_iff_topologicalClosure_eq_top]
  exact h3.mono (by rintro _ ⟨f, hf, rfl⟩; exact hK f hf)

lemma Irrep.coeff_add_left (π : Irrep G) (v v' w : E π.dim) : π.coeff (v + v') w = π.coeff v w + π.coeff v' w := by
  ext g; exact inner_add_left v v' (π.rep g w)

lemma Irrep.coeff_smul_left (π : Irrep G) (c : ℂ) (v w : E π.dim) : π.coeff (c • v) w = (starRingEnd ℂ) c • π.coeff v w := by
  ext g; exact inner_smul_left v (π.rep g w) c

lemma Irrep.coeff_sum_right (π : Irrep G) (v w : E π.dim) :
    π.coeff v w = ∑ j, w j • π.coeff v (EuclideanSpace.basisFun (Fin π.dim) ℂ j) := by
  ext g
  rw [ContinuousMap.sum_apply]
  change ⟪v, π.rep g w⟫_ℂ = ∑ i, w i • ⟪v, π.rep g (EuclideanSpace.basisFun (Fin π.dim) ℂ i)⟫_ℂ
  conv_lhs => rw [← (EuclideanSpace.basisFun (Fin π.dim) ℂ).sum_repr w]
  rw [map_sum, inner_sum]
  exact Finset.sum_congr rfl fun i _ => by rw [map_smul, inner_smul_right, smul_eq_mul]; rfl

lemma Irrep.coeff_sum_left (π : Irrep G) (v w : E π.dim) :
    π.coeff v w = ∑ i, (starRingEnd ℂ) (v i) • π.coeff (EuclideanSpace.basisFun (Fin π.dim) ℂ i) w := by
  ext g
  rw [ContinuousMap.sum_apply]
  change ⟪v, π.rep g w⟫_ℂ = ∑ i, (starRingEnd ℂ) (v i) • ⟪EuclideanSpace.basisFun (Fin π.dim) ℂ i, π.rep g w⟫_ℂ
  conv_lhs => rw [← (EuclideanSpace.basisFun (Fin π.dim) ℂ).sum_repr v]
  rw [sum_inner]
  exact Finset.sum_congr rfl fun i _ => by rw [inner_smul_left, smul_eq_mul]; rfl

lemma inner_star (f f' : C(G, ℂ)) : ⟪lp μ (star f), lp μ (star f')⟫_ℂ = ⟪lp μ f', lp μ f⟫_ℂ := by
  rw [ContinuousMap.inner_toLp, ContinuousMap.inner_toLp]
  refine integral_congr_ae (Eventually.of_forall fun g => ?_)
  change (starRingEnd ℂ) (f' g) * (starRingEnd ℂ) ((starRingEnd ℂ) (f g)) = f g * (starRingEnd ℂ) (f' g)
  rw [RCLike.conj_conj, mul_comm]

lemma sqrt_mul_sqrt (n : ℕ) : ((√n : ℝ) : ℂ) * ((√n : ℝ) : ℂ) = n := by
  rw [← Complex.ofReal_mul, Real.mul_self_sqrt (Nat.cast_nonneg n)]; simp

/-- Q1529941, **Peter-Weyl theorem**, third part, orthonormal basis: let `π` run through the unitary dual of the compact
Hausdorff group `G` (one representative on `ℂⁿ`, `n = dim π`, for each equivalence class of continuous irreducible unitary
representations). Then the functions `g ↦ √(dim π) ⟪eᵢ, π(g) eⱼ⟫`, `i, j < dim π`, form an orthonormal (Hilbert) basis of `L²(G)`
with respect to the normalised Haar measure. -/
theorem orthonormal_basis : ∃ b : HilbertBasis (Σ π : Dual G, Fin π.out.dim × Fin π.out.dim) ℂ (Lp ℂ 2 μ),
    ∀ (π : Dual G) (i j : Fin π.out.dim), b ⟨π, i, j⟩ =ᵐ[μ] fun g =>
      ((√(π.out.dim) : ℝ) : ℂ) * ⟪EuclideanSpace.single i (1 : ℂ), π.out.rep g (EuclideanSpace.single j 1)⟫_ℂ := by
  classical
  let e : ∀ π : Dual G, Fin π.out.dim → E π.out.dim := fun π i => EuclideanSpace.single i 1
  let u : (Σ π : Dual G, Fin π.out.dim × Fin π.out.dim) → Lp ℂ 2 μ := fun p =>
    ((√(p.1.out.dim) : ℝ) : ℂ) • lp μ (p.1.out.coeff (e p.1 p.2.1) (e p.1 p.2.2))
  have hin : ∀ (π : Dual G) i j, ⟪e π i, e π j⟫_ℂ = if i = j then 1 else 0 := fun π i j => by
    simp [e, EuclideanSpace.inner_single_left, Pi.single_apply]
  have hu : Orthonormal ℂ u := by
    rw [orthonormal_iff_ite]
    rintro ⟨π, i, j⟩ ⟨σ, k, l⟩
    change ⟪((√(π.out.dim) : ℝ) : ℂ) • lp μ (π.out.coeff (e π i) (e π j)), ((√(σ.out.dim) : ℝ) : ℂ) • lp μ (σ.out.coeff (e σ k) (e σ l))⟫_ℂ = _
    rw [inner_smul_left, inner_smul_right, Complex.conj_ofReal]
    by_cases h : π = σ
    · subst h
      rw [← mul_assoc, sqrt_mul_sqrt, orthogonality, hin, hin]
      by_cases h1 : i = k <;> by_cases h2 : j = l <;> simp [h1, h2, eq_comm]
    · rw [orthogonal_of_not_equiv μ (fun h' => h (Dual.eq_of_equiv h').symm), mul_zero, mul_zero, if_neg]
      exact fun h' => h (congrArg Sigma.fst h')
  have hmem : ∀ (π : Dual G) v w, lp μ (π.out.coeff v w) ∈ Submodule.span ℂ (range u) := fun π v w => by
    rw [Irrep.coeff_sum_left, lp, map_sum]
    refine Submodule.sum_mem _ fun i _ => ?_
    rw [map_smul, Irrep.coeff_sum_right, map_sum]
    refine Submodule.smul_mem _ _ (Submodule.sum_mem _ fun j _ => ?_)
    rw [map_smul]
    refine Submodule.smul_mem _ _ ?_
    have h0 : ((√(π.out.dim) : ℝ) : ℂ) ≠ 0 := Complex.ofReal_ne_zero.2 (Real.sqrt_ne_zero'.2 (Nat.cast_pos.2 π.out.dim_pos))
    have h1 : u ⟨π, i, j⟩ ∈ Submodule.span ℂ (range u) := Submodule.subset_span ⟨_, rfl⟩
    have h2 := Submodule.smul_mem _ ((√(π.out.dim) : ℝ) : ℂ)⁻¹ h1
    change _ • _ • _ ∈ _ at h2
    rw [inv_smul_smul₀ h0] at h2
    simpa [e] using h2
  have hd : ⊤ ≤ (Submodule.span ℂ (range u)).topologicalClosure := dense_of_coeffs μ fun f hf => by
    have h1 : coeffs G ≤ (Submodule.span ℂ (range u)).comap (ContinuousMap.toLp 2 μ ℂ : C(G, ℂ) →L[ℂ] Lp ℂ 2 μ).toLinearMap :=
      Submodule.span_le.2 (by
        rintro _ ⟨π, v, w, rfl⟩
        obtain ⟨σ, v', w', h⟩ := exists_coeff_out π v w
        rw [h]; exact hmem σ v' w')
    exact h1 hf
  refine ⟨HilbertBasis.mk hu hd, fun π i j => ?_⟩
  rw [HilbertBasis.coe_mk]
  refine (Lp.coeFn_smul _ _).trans ?_
  filter_upwards [ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℂ) μ (π.out.coeff (e π i) (e π j))] with g hg
  rw [Pi.smul_apply, hg]; rfl

/-- Q1529941, **Peter-Weyl theorem**, third part, decomposition: the left regular representation `(L(h) f)(g) = f(h⁻¹ g)` of a
compact Hausdorff group on `L²(G)` is the Hilbert sum of copies of the irreducible unitary representations, in which each class `π`
of the unitary dual occurs exactly `dim π` times: the summands are indexed by the pairs `(π, j)` with `j < dim π`, and the summand
with index `(π, j)` is the image of the space of `π` under an equivariant linear isometry. -/
theorem regular_decomposition : ∃ φ : ∀ p : (Σ π : Dual G, Fin π.out.dim), E p.1.out.dim →ₗᵢ[ℂ] Lp ℂ 2 μ,
    (∀ p h v, φ p (p.1.out.rep h v) = leftRegular μ h (φ p v)) ∧
      IsHilbertSum ℂ (fun p : (Σ π : Dual G, Fin π.out.dim) => E p.1.out.dim) φ := by
  classical
  let e : ∀ π : Dual G, Fin π.out.dim → E π.out.dim := fun π => EuclideanSpace.basisFun (Fin π.out.dim) ℂ
  have hin : ∀ (π : Dual G) i j, ⟪e π i, e π j⟫_ℂ = if i = j then 1 else 0 := fun π =>
    orthonormal_iff_ite.1 (EuclideanSpace.basisFun (Fin π.out.dim) ℂ).orthonormal
  let ψ : ∀ p : (Σ π : Dual G, Fin π.out.dim), E p.1.out.dim → Lp ℂ 2 μ := fun p v =>
    ((√(p.1.out.dim) : ℝ) : ℂ) • lp μ (star (p.1.out.coeff v (e p.1 p.2)))
  have hψ : ∀ π i j v w, ⟪ψ ⟨π, i⟩ v, ψ ⟨π, j⟩ w⟫_ℂ = if i = j then ⟪v, w⟫_ℂ else 0 := fun π i j v w => by
    change ⟪((√(π.out.dim) : ℝ) : ℂ) • lp μ (star (π.out.coeff v (e π i))), ((√(π.out.dim) : ℝ) : ℂ) • lp μ (star (π.out.coeff w (e π j)))⟫_ℂ = _
    rw [inner_smul_left, inner_smul_right, Complex.conj_ofReal, ← mul_assoc, sqrt_mul_sqrt, inner_star, orthogonality, hin]
    by_cases h : i = j <;> simp [h, eq_comm]
  let φ : ∀ p : (Σ π : Dual G, Fin π.out.dim), E p.1.out.dim →ₗᵢ[ℂ] Lp ℂ 2 μ := fun p =>
    LinearMap.isometryOfInner
      { toFun := ψ p
        map_add' := fun v w => by
          change _ • lp μ (star (p.1.out.coeff (v + w) _)) = _
          rw [Irrep.coeff_add_left, star_add, lp, map_add, smul_add]
        map_smul' := fun c v => by
          change _ • lp μ (star (p.1.out.coeff (c • v) _)) = _
          rw [Irrep.coeff_smul_left, star_smul, lp, map_smul, smul_comm]
          congr 1
          exact RCLike.conj_conj c }
      (fun v w => (hψ p.1 p.2 p.2 v w).trans (if_pos rfl))
  refine ⟨φ, fun p h v => ?_, IsHilbertSum.mk ?_ ?_⟩
  · change ψ p _ = leftRegular μ h (ψ p v)
    change _ = leftRegular μ h (((√(p.1.out.dim) : ℝ) : ℂ) • lp μ (star (p.1.out.coeff v (e p.1 p.2))))
    rw [map_smul]
    change _ • _ = _ • _
    congr 1
    refine Lp.ext ((ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℂ) μ _).trans (EventuallyEq.symm ((leftRegular_apply μ h _).trans ?_)))
    have h1 := (measurePreserving_mul_left μ h⁻¹).quasiMeasurePreserving.ae_eq_comp
      (ContinuousMap.coeFn_toLp (p := 2) (𝕜 := ℂ) μ (star (p.1.out.coeff v (e p.1 p.2))))
    refine h1.trans (Eventually.of_forall fun g => ?_)
    change (starRingEnd ℂ) ⟪v, p.1.out.rep (h⁻¹ * g) (e p.1 p.2)⟫_ℂ = (starRingEnd ℂ) ⟪p.1.out.rep h v, p.1.out.rep g (e p.1 p.2)⟫_ℂ
    rw [← LinearIsometryEquiv.inner_map_map (p.1.out.rep h) v, ← mul_apply', mul_inv_cancel_left]
  · rintro ⟨π, i⟩ ⟨σ, j⟩ hne v w
    change ⟪ψ ⟨π, i⟩ v, ψ ⟨σ, j⟩ w⟫_ℂ = 0
    by_cases h : π = σ
    · subst h
      rw [hψ, if_neg fun h => hne (by rw [h])]
    · change ⟪((√(π.out.dim) : ℝ) : ℂ) • lp μ (star (π.out.coeff v (e π i))), ((√(σ.out.dim) : ℝ) : ℂ) • lp μ (star (σ.out.coeff w (e σ j)))⟫_ℂ = _
      rw [inner_smul_left, inner_smul_right, inner_star, orthogonal_of_not_equiv μ (fun h' => h (Dual.eq_of_equiv h')), mul_zero, mul_zero]
  · refine dense_of_coeffs μ fun f hf => ?_
    have hstar : star f ∈ coeffs G := mem_of_finite μ (finite_of_mem hf).star
    suffices H : ∀ u ∈ coeffs G, lp μ (star u) ∈ ⨆ p, LinearMap.range (φ p).toLinearMap by
      have := H _ hstar
      rwa [star_star] at this
    intro u hu
    induction hu using Submodule.span_induction with
    | mem x hx =>
      obtain ⟨π, v, w, rfl⟩ := hx
      obtain ⟨σ, v', w', h⟩ := exists_coeff_out π v w
      rw [h, Irrep.coeff_sum_right, star_sum, lp, map_sum]
      refine Submodule.sum_mem _ fun j _ => ?_
      rw [star_smul, map_smul]
      refine Submodule.smul_mem _ _ (Submodule.mem_iSup_of_mem ⟨σ, j⟩ ⟨(((√(σ.out.dim) : ℝ) : ℂ)⁻¹) • v', ?_⟩)
      have h0 : ((√(σ.out.dim) : ℝ) : ℂ) ≠ 0 := Complex.ofReal_ne_zero.2 (Real.sqrt_ne_zero'.2 (Nat.cast_pos.2 σ.out.dim_pos))
      rw [map_smul]
      change (((√(σ.out.dim) : ℝ) : ℂ)⁻¹) • ((√(σ.out.dim) : ℝ) : ℂ) • lp μ (star (σ.out.coeff v' (e σ j))) = _
      rw [inv_smul_smul₀ h0]
    | zero => rw [star_zero, lp, map_zero]; exact Submodule.zero_mem _
    | add x y _ _ hx hy => rw [star_add, lp, map_add]; exact Submodule.add_mem _ hx hy
    | smul c x _ hx => rw [star_smul, lp, map_smul]; exact Submodule.smul_mem _ _ hx

end Orthogonality

end Thousand.PeterWeyl
