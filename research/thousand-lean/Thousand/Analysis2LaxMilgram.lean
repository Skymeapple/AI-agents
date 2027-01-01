import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Analysis.Normed.Module.HahnBanach
import Mathlib.Analysis.Normed.Operator.Banach
import Thousand.Analysis2Tools

/-! # The Lax–Milgram theorems of Babuška and of Lions -/

open scoped InnerProductSpace ComplexConjugate

namespace Thousand.LaxMilgram

variable {𝕜 : Type*} [RCLike 𝕜]

/-- The Riesz representation of the dual of the dual: every functional on `V'` is the evaluation at a vector,
for a Hilbert space `V`. -/
lemma exists_eval {V : Type*} [NormedAddCommGroup V] [InnerProductSpace 𝕜 V] [CompleteSpace V]
    (F : (V →L[𝕜] 𝕜) →L[𝕜] 𝕜) : ∃ v : V, ∀ f : V →L[𝕜] 𝕜, F f = f v := by
  let g : V →ₗ[𝕜] 𝕜 :=
    { toFun := fun w => conj (F (InnerProductSpace.toDual 𝕜 V w))
      map_add' := fun a b => by simp
      map_smul' := fun c a => by
        rw [map_smulₛₗ, map_smul, smul_eq_mul, map_mul, RCLike.conj_conj]; rfl }
  let G : V →L[𝕜] 𝕜 := g.mkContinuous ‖F‖ fun w => by
    change ‖conj (F (InnerProductSpace.toDual 𝕜 V w))‖ ≤ _
    rw [RCLike.norm_conj, ← (InnerProductSpace.toDual 𝕜 V).norm_map w]; exact F.le_opNorm _
  refine ⟨(InnerProductSpace.toDual 𝕜 V).symm G, fun f => ?_⟩
  obtain ⟨w, rfl⟩ := (InnerProductSpace.toDual 𝕜 V).surjective f
  have h1 : ⟪(InnerProductSpace.toDual 𝕜 V).symm G, w⟫_𝕜 = G w := InnerProductSpace.toDual_symm_apply
  have h2 := congrArg conj h1
  rw [inner_conj_symm] at h2
  rw [InnerProductSpace.toDual_apply_apply, h2]
  exact (RCLike.conj_conj _).symm

/-- Q4838119, **Babuška–Lax–Milgram theorem**: let `U`, `V` be (real or complex) Hilbert spaces and `B` a
continuous bilinear form on `U × V` such that, for some `c > 0`, `sup_{‖v‖ ≤ 1} |B(u, v)| ≥ c ‖u‖` for all
`u` (the supremum is the norm of `B u`), and such that for every `v ≠ 0` there is `u` with `B(u, v) ≠ 0`.
Then for every continuous linear functional `f` on `V` there is exactly one `u` with `B(u, v) = f v` for all
`v`, and `‖u‖ ≤ ‖f‖ / c`. -/
theorem babuska {U V : Type*} [NormedAddCommGroup U] [InnerProductSpace 𝕜 U] [CompleteSpace U]
    [NormedAddCommGroup V] [InnerProductSpace 𝕜 V] [CompleteSpace V] (B : U →L[𝕜] V →L[𝕜] 𝕜) {c : ℝ}
    (hc : 0 < c) (h1 : ∀ u, c * ‖u‖ ≤ ‖B u‖) (h2 : ∀ v, v ≠ 0 → ∃ u, B u v ≠ 0) (f : V →L[𝕜] 𝕜) :
    (∃! u, ∀ v, B u v = f v) ∧ ∀ u, (∀ v, B u v = f v) → ‖u‖ ≤ ‖f‖ / c := by
  have hbound : ∀ u, (∀ v, B u v = f v) → ‖u‖ ≤ ‖f‖ / c := fun u hu => by
    have : B u = f := by ext v; exact hu v
    rw [le_div_iff₀ hc, mul_comm, ← this]; exact h1 u
  have hanti : AntilipschitzWith (Real.toNNReal c⁻¹) B := by
    refine B.antilipschitz_of_bound fun u => ?_
    rw [Real.coe_toNNReal _ (inv_pos.2 hc).le, ← div_eq_inv_mul, le_div_iff₀ hc, mul_comm]; exact h1 u
  have hclosed : IsClosed (B.range : Set (V →L[𝕜] 𝕜)) := by
    have := hanti.isClosed_range B.uniformContinuous
    rw [LinearMap.coe_range]; exact this
  have htop : f ∈ B.range := by
    by_contra hf
    obtain ⟨F, hF1, hF2⟩ := Analysis2Tools.exists_separating hclosed hf
    obtain ⟨v, hv⟩ := exists_eval F
    have hv0 : v ≠ 0 := by rintro rfl; exact hF1 (by rw [hv]; simp)
    obtain ⟨u, hu⟩ := h2 v hv0
    exact hu (by rw [← hv]; exact hF2 _ ⟨u, rfl⟩)
  obtain ⟨u, hu⟩ := htop
  refine ⟨⟨u, fun v => by rw [← hu]; rfl, fun w hw => hanti.injective ?_⟩, hbound⟩
  ext v; rw [hw v, ← hu]; rfl

/-- Q1103054, **Lions–Lax–Milgram theorem**: let `H` be a (real or complex) Hilbert space, `V` a normed space
and `B` a continuous bilinear form on `H × V`. The following are equivalent: (coercivity) there is `c > 0`
with `sup_{‖h‖ ≤ 1} |B(h, v)| ≥ c ‖v‖` for all `v` (the supremum is the norm of `B(·, v)`); (solvability) for
every continuous linear functional `f` on `V` there is `h` in `H` with `B(h, v) = f v` for all `v`. -/
theorem lions {H V : Type*} [NormedAddCommGroup H] [InnerProductSpace 𝕜 H] [CompleteSpace H]
    [NormedAddCommGroup V] [NormedSpace 𝕜 V] (B : H →L[𝕜] V →L[𝕜] 𝕜) :
    (∃ c : ℝ, 0 < c ∧ ∀ v, c * ‖v‖ ≤ ‖B.flip v‖) ↔ ∀ f : V →L[𝕜] 𝕜, ∃ h, ∀ v, B h v = f v := by
  constructor
  · rintro ⟨c, hc, hB⟩ f
    have hinj : Function.Injective B.flip := by
      rw [injective_iff_map_eq_zero]
      intro v hv
      have := hB v
      rw [hv, norm_zero] at this
      exact norm_le_zero_iff.1 (nonpos_of_mul_nonpos_right this hc)
    let e := LinearEquiv.ofInjective (B.flip : V →ₗ[𝕜] H →L[𝕜] 𝕜) hinj
    have he : ∀ y, B.flip (e.symm y) = y := fun y => by
      have := e.apply_symm_apply y
      exact congrArg Subtype.val this
    let g₀ : (B.flip : V →ₗ[𝕜] H →L[𝕜] 𝕜).range →ₗ[𝕜] 𝕜 := (f : V →ₗ[𝕜] 𝕜).comp e.symm.toLinearMap
    have hg₀ : ∀ y, ‖g₀ y‖ ≤ ‖f‖ / c * ‖y‖ := fun y => by
      have h1 := hB (e.symm y)
      rw [he] at h1
      change ‖f (e.symm y)‖ ≤ ‖f‖ / c * ‖(y : H →L[𝕜] 𝕜)‖
      calc ‖f (e.symm y)‖ ≤ ‖f‖ * ‖e.symm y‖ := f.le_opNorm _
        _ ≤ ‖f‖ * (‖(y : H →L[𝕜] 𝕜)‖ / c) := by
            gcongr; rw [le_div_iff₀ hc, mul_comm]; exact h1
        _ = _ := by ring
    let g : (B.flip : V →ₗ[𝕜] H →L[𝕜] 𝕜).range →L[𝕜] 𝕜 := ⟨g₀, AddMonoidHomClass.continuous_of_bound g₀ _ hg₀⟩
    obtain ⟨G, hG, -⟩ := exists_extension_norm_eq _ g
    obtain ⟨h, hh⟩ := exists_eval G
    refine ⟨h, fun v => ?_⟩
    have h1 := hG (e v)
    have h2 : ((e v : (B.flip : V →ₗ[𝕜] H →L[𝕜] 𝕜).range) : H →L[𝕜] 𝕜) = B.flip v := rfl
    rw [h2, hh] at h1
    have h3 : g (e v) = f v := by change f (e.symm (e v)) = f v; rw [e.symm_apply_apply]
    rw [← h3, ← h1]; rfl
  · intro hs
    have hsurj : Function.Surjective B := fun f => by
      obtain ⟨h, hh⟩ := hs f; exact ⟨h, by ext v; exact hh v⟩
    obtain ⟨C, hC, hpre⟩ := B.exists_preimage_norm_le hsurj
    refine ⟨C⁻¹, inv_pos.2 hC, fun v => ?_⟩
    obtain ⟨f, hf1, hf2⟩ := exists_dual_vector'' 𝕜 v
    obtain ⟨h, hh, hn⟩ := hpre f
    rw [← div_eq_inv_mul, div_le_iff₀ hC]
    calc ‖v‖ = ‖B h v‖ := by rw [hh, hf2]; simp
      _ = ‖B.flip v h‖ := rfl
      _ ≤ ‖B.flip v‖ * ‖h‖ := ContinuousLinearMap.le_opNorm _ _
      _ ≤ ‖B.flip v‖ * C := by gcongr; exact hn.trans (by nlinarith)

end Thousand.LaxMilgram
