import Mathlib.Analysis.VonNeumannAlgebra.Basic
import Mathlib.Analysis.InnerProductSpace.Projection.Basic
import Mathlib.Analysis.InnerProductSpace.ProdL2
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.StarOrder
import Mathlib.Algebra.Order.Star.Projection
import Mathlib.Algebra.Star.StarAlgHom
import Mathlib.Tactic.NoncommRing

/-! # Schröder–Bernstein theorems for operator algebras -/

open Set

namespace Thousand.SchroderBernstein

variable {𝕜 H : Type*} [RCLike 𝕜] [NormedAddCommGroup H] [InnerProductSpace 𝕜 H] [CompleteSpace H]

lemma eq_zero_of_star_mul_self {x : H →L[𝕜] H} (h : star x * x = 0) : x = 0 := by
  rw [← norm_eq_zero, ← mul_self_eq_zero, ← CStarRing.norm_star_mul_self, h, norm_zero]

/-- A partial isometry with initial projection `E`: `u E = u`. -/
lemma mul_initial {u E : H →L[𝕜] H} (hE : IsStarProjection E) (h : star u * u = E) : u * E = u := by
  have h1 := hE.isSelfAdjoint.star_eq
  have h2 := hE.isIdempotentElem.eq
  refine sub_eq_zero.1 (eq_zero_of_star_mul_self ?_)
  rw [star_sub, star_mul, h1]
  have e : (E * star u - star u) * (u * E - u) =
      E * (star u * u) * E - E * (star u * u) - (star u * u) * E + star u * u := by noncomm_ring
  rw [e, h, h2, h2]; abel

/-- The solution `P` of `P = e + s P s*`, as the projection onto the closed span of the ranges of `sⁿ e`. -/
lemma exists_fixed {s e E : H →L[𝕜] H} (he : IsStarProjection e) (hs : star s * s = E) (hes : e * s = 0)
    (hsE : s * E = s) (hEs : E * s = s) (hEe : E * e = e) {S : Set (H →L[𝕜] H)} (hS : ∀ x ∈ S, star x ∈ S)
    (hsS : s ∈ centralizer S) (heS : e ∈ centralizer S) :
    ∃ P : H →L[𝕜] H, IsStarProjection P ∧ P = e + s * P * star s ∧ P ∈ centralizer S := by
  set K₀ : Submodule 𝕜 H := ⨆ n : ℕ, LinearMap.range ((s ^ n * e : H →L[𝕜] H) : H →ₗ[𝕜] H) with hK₀
  set K := K₀.topologicalClosure with hK
  haveI : CompleteSpace K := K₀.isClosed_topologicalClosure.completeSpace_coe
  set P : H →L[𝕜] H := K.starProjection with hP
  have hPs : IsStarProjection P := isStarProjection_starProjection
  have hPK : ∀ x ∈ K, P x = x := fun x hx => Submodule.starProjection_eq_self_iff.2 hx
  have hPm : ∀ x, P x ∈ K := fun x => Submodule.starProjection_apply_mem K x
  have hgen : ∀ n x, (s ^ n * e) x ∈ K := fun n x =>
    K₀.le_topologicalClosure (Submodule.mem_iSup_of_mem n ⟨x, rfl⟩)
  -- a bounded operator that maps the generators into a closed subspace maps all of `K` into it
  have hind : ∀ (T : H →L[𝕜] H) (L : Submodule 𝕜 H), IsClosed (L : Set H) → (∀ n x, T ((s ^ n * e) x) ∈ L) →
      ∀ x ∈ K, T x ∈ L := by
    intro T L hL h x hx
    have h1 : K₀ ≤ L.comap (T : H →ₗ[𝕜] H) := iSup_le fun n => by
      rintro _ ⟨y, rfl⟩; exact h n y
    exact Submodule.topologicalClosure_minimal K₀ h1 (hL.preimage T.continuous) hx
  have hKcl : IsClosed (K : Set H) := K₀.isClosed_topologicalClosure
  have hsK : ∀ x ∈ K, s x ∈ K := hind s K hKcl fun n x => by
    have : s ((s ^ n * e) x) = (s ^ (n + 1) * e) x := by rw [pow_succ', mul_assoc]; rfl
    rw [this]; exact hgen _ _
  have hee := he.isIdempotentElem.eq
  have hese := he.isSelfAdjoint.star_eq
  have hPse := hPs.isSelfAdjoint.star_eq
  have hE : ∀ x ∈ K, E x = x := by
    intro x hx
    have := hind (E - 1) ⊥ (by simp) (fun n x => by
      have h1 : E * (s ^ n * e) = s ^ n * e := by
        cases n with
        | zero => rw [pow_zero, one_mul, hEe]
        | succ n => rw [pow_succ', ← mul_assoc, ← mul_assoc, hEs]
      have h2 : E ((s ^ n * e) x) = (s ^ n * e) x := congrArg (fun T : H →L[𝕜] H => T x) h1
      change E ((s ^ n * e) x) - (s ^ n * e) x = 0
      rw [h2, sub_self]) x hx
    exact sub_eq_zero.1 this
  set R := e + s * P * star s with hR
  have hRs : star R = R := by
    rw [hR, star_add, star_mul, star_mul, star_star, hese, hPse, mul_assoc]
  have hses : star s * e = 0 := by rw [← hese, ← star_mul, hes, star_zero]
  have h1 : P * R = R := by
    ext x
    refine hPK _ (K.add_mem ?_ (hsK _ (hPm _)))
    have := hgen 0 x
    rwa [pow_zero, one_mul] at this
  have h2 : R * P = P := by
    ext x
    have h3 := hind (R - 1) ⊥ (by simp) (fun n y => by
      have h4 : R * (s ^ n * e) = s ^ n * e := by
        cases n with
        | zero =>
          rw [pow_zero, one_mul, hR, add_mul, hee, mul_assoc, hses, mul_zero, add_zero]
        | succ n =>
          rw [pow_succ', mul_assoc]
          have h5 : P * (s ^ n * e) = s ^ n * e := by ext z; exact hPK _ (hgen n z)
          have h6 : E * (s ^ n * e) = s ^ n * e := by ext z; exact hE _ (hgen n z)
          calc R * (s * (s ^ n * e)) = (e * s) * (s ^ n * e) + s * (P * ((star s * s) * (s ^ n * e))) := by
                rw [hR]; noncomm_ring
            _ = _ := by rw [hes, hs, h6, h5, zero_mul, zero_add]
      have h5 : R ((s ^ n * e) y) = (s ^ n * e) y := congrArg (fun T : H →L[𝕜] H => T y) h4
      change R ((s ^ n * e) y) - (s ^ n * e) y = 0
      rw [h5, sub_self]) (P x) (hPm x)
    exact sub_eq_zero.1 h3
  refine ⟨P, hPs, ?_, ?_⟩
  · calc P = star (R * P) := by rw [h2, hPse]
      _ = P * R := by rw [star_mul, hRs, hPse]
      _ = R := h1
  · -- invariance under `S` gives commutation
    have hinv : ∀ x ∈ S, P * (x * P) = x * P := by
      intro x hx
      ext y
      refine hPK _ (hind x K hKcl (fun n z => ?_) _ (hPm y))
      have h3 : x * (s ^ n * e) = (s ^ n * e) * x := by
        have c1 : Commute x s := hsS x hx
        have c2 : Commute x e := heS x hx
        exact (c1.pow_right n).mul_right c2
      have h4 : x ((s ^ n * e) z) = (s ^ n * e) (x z) := congrArg (fun T : H →L[𝕜] H => T z) h3
      rw [h4]; exact hgen _ _
    intro x hx
    have h3 := hinv x hx
    have h4 := congrArg star (hinv _ (hS x hx))
    simp only [star_mul, star_star, hPse] at h4
    rw [← h3, ← mul_assoc, h4]

/-- The core: two projections with mutual subequivalences that commute with a self-adjoint set of operators. -/
theorem core {S : Set (H →L[𝕜] H)} (hS : ∀ x ∈ S, star x ∈ S) {E F u v : H →L[𝕜] H} (hE : IsStarProjection E)
    (hF : IsStarProjection F) (hu : star u * u = E) (huF : F * (u * star u) = u * star u) (hv : star v * v = F)
    (hvE : E * (v * star v) = v * star v) (hES : E ∈ centralizer S) (huS : u ∈ centralizer S) (hvS : v ∈ centralizer S) :
    ∃ w ∈ centralizer S, star w * w = E ∧ w * star w = F := by
  have huE := mul_initial hE hu
  have hvF := mul_initial hF hv
  have hFu : F * u = u := by
    calc F * u = F * (u * star u) * u := by rw [mul_assoc, mul_assoc, hu, huE]
      _ = u := by rw [huF, mul_assoc, hu, huE]
  have hEv : E * v = v := by
    calc E * v = E * (v * star v) * v := by rw [mul_assoc, mul_assoc, hv, hvF]
      _ = v := by rw [hvE, mul_assoc, hv, hvF]
  have hEs := hE.isSelfAdjoint.star_eq
  have hFs := hF.isSelfAdjoint.star_eq
  have hE2 := hE.isIdempotentElem.eq
  have hF2 := hF.isIdempotentElem.eq
  have huF' : star u * F = star u := by rw [← hFs, ← star_mul, hFu]
  have hvE' : star v * E = star v := by rw [← hEs, ← star_mul, hEv]
  have hstar : ∀ x ∈ centralizer S, star x ∈ centralizer S := fun x hx y hy => by
    have := congrArg star (hx _ (hS y hy))
    simpa using this.symm
  have hcmul : ∀ x ∈ centralizer S, ∀ y ∈ centralizer S, x * y ∈ centralizer S := fun x hx y hy =>
    Set.mul_mem_centralizer hx hy
  have hcsub : ∀ x ∈ centralizer S, ∀ y ∈ centralizer S, x - y ∈ centralizer S := fun x hx y hy z hz => by
    rw [mul_sub, sub_mul, hx z hz, hy z hz]
  have hcadd : ∀ x ∈ centralizer S, ∀ y ∈ centralizer S, x + y ∈ centralizer S := fun x hx y hy z hz => by
    rw [mul_add, add_mul, hx z hz, hy z hz]
  have he : IsStarProjection (E - v * star v) := by
    refine ⟨?_, ?_⟩
    · change (E - v * star v) * (E - v * star v) = _
      have e : (E - v * star v) * (E - v * star v) = E * E - E * v * star v - v * (star v * E) + v * (star v * v) * star v := by
        noncomm_ring
      rw [e, hE2, hEv, hvE', hv, hvF]; abel
    · change star (E - v * star v) = _
      rw [star_sub, star_mul, star_star, hEs]
  obtain ⟨P, hP, hPe, hPS⟩ := exists_fixed (s := v * u) (e := E - v * star v) (E := E) he
    (by rw [star_mul]; calc star u * star v * (v * u) = star u * ((star v * v) * u) := by noncomm_ring
          _ = E := by rw [hv, hFu, hu])
    (by calc (E - v * star v) * (v * u) = (E * v) * u - v * ((star v * v) * u) := by noncomm_ring
          _ = 0 := by rw [hv, hFu, hEv, sub_self])
    (by rw [mul_assoc, huE]) (by rw [← mul_assoc, hEv])
    (by rw [mul_sub, hE2, ← mul_assoc, hEv]) hS (hcmul _ hvS _ huS) (hcsub _ hES _ (hcmul _ hvS _ (hstar _ hvS)))
  have hPs := hP.isSelfAdjoint.star_eq
  have hP2 := hP.isIdempotentElem.eq
  have hEP : E * P = P := by
    calc E * P = E * (E - v * star v + v * u * P * star (v * u)) := by rw [← hPe]
      _ = E * E - (E * v) * star v + (E * v) * u * P * star (v * u) := by noncomm_ring
      _ = P := by rw [hE2, hEv, ← hPe]
  set Q := F - u * P * star u with hQ
  have hQs : star Q = Q := by rw [hQ, star_sub, star_mul, star_mul, star_star, hFs, hPs, mul_assoc]
  have hQ1 : Q * (u * P) = 0 := by
    calc Q * (u * P) = (F * u) * P - u * (P * ((star u * u) * P)) := by rw [hQ]; noncomm_ring
      _ = 0 := by rw [hFu, hu, hEP, hP2, sub_self]
  have hFQ : F * Q = Q := by
    calc F * Q = F * F - (F * u) * P * star u := by rw [hQ]; noncomm_ring
      _ = Q := by rw [hF2, hFu]
  have hQ2 : Q * Q = Q := by
    calc Q * Q = Q * F - Q * (u * P) * star u := by conv_lhs => rw [hQ]
                                                    rw [hQ]; noncomm_ring
      _ = star (F * Q) := by rw [hQ1, zero_mul, sub_zero, star_mul, hQs, hFs]
      _ = Q := by rw [hFQ, hQs]
  have hvQ : v * Q * star v = E - P := by
    have h1 : v * Q * star v = (v * F) * star v - v * u * P * star (v * u) := by rw [hQ, star_mul]; noncomm_ring
    have h2 : v * u * P * star (v * u) = P - (E - v * star v) := by
      rw [eq_sub_iff_add_eq, add_comm]; exact hPe.symm
    rw [h1, h2, hvF]; abel
  have hPvQ : P * (v * Q) = 0 := by
    have h1 : P = E - v * Q * star v := by rw [hvQ]; abel
    calc P * (v * Q) = (E - v * Q * star v) * (v * Q) := by rw [← h1]
      _ = (E * v) * Q - v * (Q * ((star v * v) * Q)) := by noncomm_ring
      _ = 0 := by rw [hEv, hv, hFQ, hQ2, sub_self]
  have hQvP : Q * star v * P = 0 := by
    have := congrArg star hPvQ
    rw [star_mul, star_mul, hQs, hPs, star_zero] at this; exact this
  have hPuQ : P * star u * Q = 0 := by
    have := congrArg star hQ1
    rw [star_mul, star_mul, hQs, hPs, star_zero] at this; exact this
  have hsw : star (u * P + Q * star v) = P * star u + v * Q := by
    rw [star_add, star_mul, star_mul, star_star, hQs, hPs]
  have hQS : Q ∈ centralizer S := by
    refine hcsub _ ?_ _ (hcmul _ (hcmul _ huS _ hPS) _ (hstar _ huS))
    rw [← hv]; exact hcmul _ (hstar _ hvS) _ hvS
  refine ⟨u * P + Q * star v, hcadd _ (hcmul _ huS _ hPS) _ (hcmul _ hQS _ (hstar _ hvS)), ?_, ?_⟩
  · rw [hsw]
    calc (P * star u + v * Q) * (u * P + Q * star v) =
        P * ((star u * u) * P) + (P * star u * Q) * star v + v * (Q * (u * P)) + v * (Q * Q) * star v := by noncomm_ring
      _ = E := by rw [hu, hEP, hP2, hPuQ, hQ1, hQ2, hvQ]; simp
  · rw [hsw]
    calc (u * P + Q * star v) * (P * star u + v * Q) =
        u * (P * P) * star u + u * (P * (v * Q)) + (Q * star v * P) * star u + Q * ((star v * v) * Q) := by noncomm_ring
      _ = F := by rw [hP2, hPvQ, hQvP, hv, hFQ, hQ2, hQ]; simp

/-- Subequivalence of projections in a von Neumann algebra: `E` is the initial projection of a partial isometry in `M`
whose final projection is at most `F`. -/
def Subequiv {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] (M : VonNeumannAlgebra H)
    (E F : H →L[ℂ] H) : Prop := ∃ u ∈ M, star u * u = E ∧ u * star u ≤ F

/-- Murray–von Neumann equivalence of projections. -/
def MvNEquiv {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] (M : VonNeumannAlgebra H)
    (E F : H →L[ℂ] H) : Prop := ∃ u ∈ M, star u * u = E ∧ u * star u = F

lemma final_projection {u E : H →L[𝕜] H} (hE : IsStarProjection E) (h : star u * u = E) :
    IsStarProjection (u * star u) := by
  refine ⟨?_, ?_⟩
  · change u * star u * (u * star u) = _
    rw [show u * star u * (u * star u) = u * (star u * u) * star u by noncomm_ring, h, mul_initial hE h]
  · change star (u * star u) = _
    rw [star_mul, star_star]

section vn
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Q7432918, **Schröder–Bernstein theorem for von Neumann algebras**: if `E` and `F` are projections in a von Neumann
algebra `M`, `E` is equivalent to a subprojection of `F` and `F` is equivalent to a subprojection of `E`, then `E` and `F`
are (Murray–von Neumann) equivalent in `M`. -/
theorem schroder_bernstein_vonNeumann (M : VonNeumannAlgebra H) {E F : H →L[ℂ] H} (hE : IsStarProjection E)
    (hF : IsStarProjection F) (hEM : E ∈ M) (hEF : Subequiv M E F) (hFE : Subequiv M F E) : MvNEquiv M E F := by
  obtain ⟨u, huM, hu, huF⟩ := hEF
  obtain ⟨v, hvM, hv, hvE⟩ := hFE
  have hc : ∀ x, x ∈ centralizer (M.commutant : Set (H →L[ℂ] H)) ↔ x ∈ M := fun x => by
    rw [VonNeumannAlgebra.coe_commutant, VonNeumannAlgebra.centralizer_centralizer]; rfl
  obtain ⟨w, hw, h1, h2⟩ := core (S := (M.commutant : Set (H →L[ℂ] H))) (fun x hx => star_mem (S := VonNeumannAlgebra H) hx)
    hE hF hu (((final_projection hE hu).le_iff_mul_eq_right hF).1 huF) hv
    (((final_projection hF hv).le_iff_mul_eq_right hE).1 hvE) ((hc _).2 hEM) ((hc _).2 huM) ((hc _).2 hvM)
  exact ⟨w, (hc _).1 hw, h1, h2⟩

end vn

section rep

variable {H₁ H₂ : Type*} [NormedAddCommGroup H₁] [InnerProductSpace ℂ H₁] [CompleteSpace H₁]
  [NormedAddCommGroup H₂] [InnerProductSpace ℂ H₂] [CompleteSpace H₂]

open ContinuousLinearMap

/-- A Hilbert space with two complementary copies of `H₁` and `H₂`. -/
lemma exists_sum (H₁ H₂ : Type*) [NormedAddCommGroup H₁] [InnerProductSpace ℂ H₁] [CompleteSpace H₁]
    [NormedAddCommGroup H₂] [InnerProductSpace ℂ H₂] [CompleteSpace H₂] :
    ∃ (i : H₁ →L[ℂ] WithLp 2 (H₁ × H₂)) (j : H₂ →L[ℂ] WithLp 2 (H₁ × H₂)), (∀ x, adjoint i (i x) = x) ∧
      (∀ y, adjoint j (j y) = y) ∧ (∀ x, adjoint j (i x) = 0) ∧ (∀ y, adjoint i (j y) = 0) ∧
      ∀ z, i (adjoint i z) + j (adjoint j z) = z := by
  let e := (WithLp.prodContinuousLinearEquiv 2 ℂ H₁ H₂).symm
  let i : H₁ →L[ℂ] WithLp 2 (H₁ × H₂) := (e : H₁ × H₂ →L[ℂ] WithLp 2 (H₁ × H₂)) ∘L inl ℂ H₁ H₂
  let j : H₂ →L[ℂ] WithLp 2 (H₁ × H₂) := (e : H₁ × H₂ →L[ℂ] WithLp 2 (H₁ × H₂)) ∘L inr ℂ H₁ H₂
  have h1 : ∀ x, adjoint i (i x) = x := fun x => ext_inner_left ℂ fun y => by
    rw [adjoint_inner_right, WithLp.prod_inner_apply]; simp [i, e]
  have h2 : ∀ x, adjoint j (j x) = x := fun x => ext_inner_left ℂ fun y => by
    rw [adjoint_inner_right, WithLp.prod_inner_apply]; simp [j, e]
  have h3 : ∀ x, adjoint j (i x) = 0 := fun x => ext_inner_left ℂ fun y => by
    rw [adjoint_inner_right, WithLp.prod_inner_apply]; simp [i, j, e]
  have h4 : ∀ x, adjoint i (j x) = 0 := fun x => ext_inner_left ℂ fun y => by
    rw [adjoint_inner_right, WithLp.prod_inner_apply]; simp [i, j, e]
  refine ⟨i, j, h1, h2, h3, h4, fun z => ?_⟩
  have hz : z = i z.fst + j z.snd := by
    apply (WithLp.prodContinuousLinearEquiv 2 ℂ H₁ H₂).injective
    ext <;> simp [i, j, e]
  rw [hz]
  simp only [map_add, h1, h2, h3, h4, add_zero, zero_add]

/-- **Schröder–Bernstein theorem for representations of C*-algebras**: if `ρ` and `σ` are *-representations of a
C*-algebra `A` on Hilbert spaces and each is unitarily equivalent to a subrepresentation of the other (there are isometric
intertwining maps in both directions), then `ρ` and `σ` are unitarily equivalent. -/
theorem schroder_bernstein_representations {A : Type*} [NonUnitalCStarAlgebra A] (ρ : A →⋆ₙₐ[ℂ] (H₁ →L[ℂ] H₁))
    (σ : A →⋆ₙₐ[ℂ] (H₂ →L[ℂ] H₂)) (u : H₁ →ₗᵢ[ℂ] H₂) (hu : ∀ a x, u (ρ a x) = σ a (u x)) (v : H₂ →ₗᵢ[ℂ] H₁)
    (hv : ∀ a x, v (σ a x) = ρ a (v x)) : ∃ w : H₁ ≃ₗᵢ[ℂ] H₂, ∀ a x, w (ρ a x) = σ a (w x) := by
  obtain ⟨i, j, hii, hjj, hji, hij, hsum⟩ := exists_sum H₁ H₂
  let U : H₁ →L[ℂ] H₂ := u.toContinuousLinearMap
  let V : H₂ →L[ℂ] H₁ := v.toContinuousLinearMap
  have hU : ∀ x, adjoint U (U x) = x := fun x => ext_inner_left ℂ fun y => by
    rw [adjoint_inner_right]; exact u.inner_map_map _ _
  have hV : ∀ x, adjoint V (V x) = x := fun x => ext_inner_left ℂ fun y => by
    rw [adjoint_inner_right]; exact v.inner_map_map _ _
  have hUi : ∀ a x, U (ρ a x) = σ a (U x) := hu
  have hVi : ∀ a x, V (σ a x) = ρ a (V x) := hv
  let R : A → (WithLp 2 (H₁ × H₂) →L[ℂ] WithLp 2 (H₁ × H₂)) := fun a =>
    i ∘L ρ a ∘L adjoint i + j ∘L σ a ∘L adjoint j
  have hRi : ∀ a x, R a (i x) = i (ρ a x) := fun a x => by simp [R, hii, hji]
  have hRj : ∀ a x, R a (j x) = j (σ a x) := fun a x => by simp [R, hjj, hij]
  have hiR : ∀ a z, adjoint i (R a z) = ρ a (adjoint i z) := fun a z => by simp [R, hii, hij]
  have hjR : ∀ a z, adjoint j (R a z) = σ a (adjoint j z) := fun a z => by simp [R, hjj, hji]
  have hRs : ∀ a, star (R a) = R (star a) := fun a => by
    simp only [R, star_eq_adjoint, map_add, adjoint_comp, adjoint_adjoint, comp_assoc]
    rw [map_star, map_star, star_eq_adjoint, star_eq_adjoint]
  have hadj : ∀ (T T' : WithLp 2 (H₁ × H₂) →L[ℂ] WithLp 2 (H₁ × H₂)) (hT : T' = adjoint T), star T = T' :=
    fun T T' h => h.symm
  have su : star (j ∘L U ∘L adjoint i) = i ∘L adjoint U ∘L adjoint j := by
    simp only [star_eq_adjoint, adjoint_comp, adjoint_adjoint, comp_assoc]
  have sv : star (i ∘L V ∘L adjoint j) = j ∘L adjoint V ∘L adjoint i := by
    simp only [star_eq_adjoint, adjoint_comp, adjoint_adjoint, comp_assoc]
  have pE : IsStarProjection (i ∘L adjoint i) := ⟨by ext1 z; simp [hii], by
    change star _ = _
    simp only [star_eq_adjoint, adjoint_comp, adjoint_adjoint]⟩
  have pF : IsStarProjection (j ∘L adjoint j) := ⟨by ext1 z; simp [hjj], by
    change star _ = _
    simp only [star_eq_adjoint, adjoint_comp, adjoint_adjoint]⟩
  have hcomm : ∀ T : WithLp 2 (H₁ × H₂) →L[ℂ] WithLp 2 (H₁ × H₂), (∀ a z, R a (T z) = T (R a z)) →
      T ∈ centralizer (range R) := by
    rintro T h _ ⟨a, rfl⟩; ext1 z; exact h a z
  obtain ⟨w, hw, h1, h2⟩ := core (S := range R) (by rintro _ ⟨a, rfl⟩; exact ⟨star a, (hRs a).symm⟩) pE pF
    (u := j ∘L U ∘L adjoint i) (v := i ∘L V ∘L adjoint j)
    (by rw [su]; ext1 z; simp [hjj, hU]) (by rw [su]; ext1 z; simp [hjj])
    (by rw [sv]; ext1 z; simp [hii, hV]) (by rw [sv]; ext1 z; simp [hii])
    (hcomm _ fun a z => by simp [hRi, hiR]) (hcomm _ fun a z => by simp [hRj, hiR, hUi])
    (hcomm _ fun a z => by simp [hRi, hjR, hVi])
  have h1' : ∀ z, adjoint w (w z) = i (adjoint i z) := fun z => congrArg (fun T : _ →L[ℂ] _ => T z) h1
  have h2' : ∀ z, w (adjoint w z) = j (adjoint j z) := fun z => congrArg (fun T : _ →L[ℂ] _ => T z) h2
  have hwR : ∀ a z, R a (w z) = w (R a z) := fun a z => congrArg (fun T : _ →L[ℂ] _ => T z) (hw _ ⟨a, rfl⟩)
  -- `w` maps the first copy onto the second
  have hwi : ∀ x, j (adjoint j (w (i x))) = w (i x) := fun x => by rw [← h2', h1', hii]
  have hwj : ∀ y, i (adjoint i (adjoint w (j y))) = adjoint w (j y) := fun y => by rw [← h1', h2', hjj]
  let W : H₁ →L[ℂ] H₂ := adjoint j ∘L w ∘L i
  have hWinner : ∀ x y, inner ℂ (W x) (W y) = inner ℂ x y := by
    intro x y
    change inner ℂ (adjoint j (w (i x))) (adjoint j (w (i y))) = _
    rw [adjoint_inner_left, hwi, ← adjoint_inner_right, h1', hii, ← adjoint_inner_right, hii]
  let Wi : H₁ →ₗᵢ[ℂ] H₂ := (W : H₁ →ₗ[ℂ] H₂).isometryOfInner hWinner
  have hsurj : Function.Surjective Wi := fun y => ⟨adjoint i (adjoint w (j y)), by
    change adjoint j (w (i (adjoint i (adjoint w (j y))))) = y
    rw [hwj, h2', hjj, hjj]⟩
  refine ⟨LinearIsometryEquiv.ofSurjective Wi hsurj, fun a x => ?_⟩
  change adjoint j (w (i (ρ a x))) = σ a (adjoint j (w (i x)))
  rw [← hRi, ← hwR, hjR]

end rep

end Thousand.SchroderBernstein
