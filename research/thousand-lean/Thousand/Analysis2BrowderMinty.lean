import Discipline.EconomicsBrouwer
import Mathlib.Analysis.Normed.Module.DoubleDual
import Mathlib.Analysis.Normed.Module.WeakDual
import Mathlib.Analysis.InnerProductSpace.Dual

/-! # The Browder–Minty theorem -/

open Filter Topology Set Metric

namespace Thousand.BrowderMinty

/-- A consequence of Brouwer's theorem: a continuous vector field on a Euclidean space pointing outwards on a
sphere has a zero in the ball. -/
lemma exists_zero {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] {P : V → V}
    (hP : Continuous P) {ρ : ℝ} (hρ : 0 < ρ) (h : ∀ x, ‖x‖ = ρ → 0 < inner ℝ (P x) x) : ∃ x, P x = 0 := by
  have : ProperSpace V := FiniteDimensional.proper ℝ V
  by_contra hne
  push Not at hne
  have hn : ∀ x, 0 < ‖P x‖ := fun x => norm_pos_iff.2 (hne x)
  obtain ⟨x, -, hx⟩ := Discipline.Brouwer.brouwer (K := closedBall (0 : V) ρ) (f := fun x => -(ρ / ‖P x‖) • P x)
    (isCompact_closedBall _ _) (convex_closedBall _ _) ⟨0, mem_closedBall_self hρ.le⟩
    ((continuous_const.div hP.norm fun x => (hn x).ne').neg.smul hP).continuousOn (fun x _ => by
      rw [mem_closedBall_zero_iff, norm_smul, norm_neg, Real.norm_of_nonneg (by have := hn x; positivity),
        div_mul_cancel₀ _ (hn x).ne'])
  have hx1 : ‖x‖ = ρ := by
    conv_lhs => rw [← hx]
    rw [norm_smul, norm_neg, Real.norm_of_nonneg (by have := hn x; positivity), div_mul_cancel₀ _ (hn x).ne']
  have h1 := h x hx1
  have h2 : inner ℝ (P x) x = -(ρ / ‖P x‖) * ‖P x‖ ^ 2 := by
    have key : ∀ y, -(ρ / ‖P x‖) • P x = y → inner ℝ (P x) y = -(ρ / ‖P x‖) * ‖P x‖ ^ 2 := by
      rintro _ rfl; rw [inner_smul_right, real_inner_self_eq_norm_sq]
    exact key x hx
  have h3 := hn x
  rw [h2] at h1
  have : 0 < ρ / ‖P x‖ * ‖P x‖ ^ 2 := by positivity
  linarith

/-- The finite-dimensional case: a continuous map from a finite-dimensional space to its dual, positive far
from the origin, has a zero. -/
lemma exists_zero_dual {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F]
    {S : F → F →L[ℝ] ℝ} (hS : Continuous S) {R : ℝ} (h : ∀ u, R ≤ ‖u‖ → 0 < S u u) : ∃ u, S u = 0 ∧ ‖u‖ < R := by
  let e : F ≃L[ℝ] EuclideanSpace ℝ (Fin (Module.finrank ℝ F)) := toEuclidean
  let D := InnerProductSpace.toDual ℝ (EuclideanSpace ℝ (Fin (Module.finrank ℝ F)))
  let P : EuclideanSpace ℝ (Fin (Module.finrank ℝ F)) → EuclideanSpace ℝ (Fin (Module.finrank ℝ F)) :=
    fun x => D.symm ((S (e.symm x)).comp (e.symm : EuclideanSpace ℝ (Fin (Module.finrank ℝ F)) →L[ℝ] F))
  have hP : Continuous P := D.symm.continuous.comp ((hS.comp e.symm.continuous).clm_comp continuous_const)
  have hPi : ∀ x y, inner ℝ (P x) y = S (e.symm x) (e.symm y) := fun x y => InnerProductSpace.toDual_symm_apply
  let R' := max R 1
  have hR' : 0 < R' := lt_max_of_lt_right one_pos
  obtain ⟨x, hx⟩ := exists_zero hP (ρ := (‖e.toContinuousLinearMap‖ + 1) * R') (by positivity) fun x hx => by
    rw [hPi]
    refine h _ ((le_max_left R 1).trans ?_)
    by_contra hlt
    push Not at hlt
    have h1 : ‖x‖ ≤ ‖e.toContinuousLinearMap‖ * ‖e.symm x‖ := by
      have := e.toContinuousLinearMap.le_opNorm (e.symm x)
      change ‖e (e.symm x)‖ ≤ _ at this
      rwa [e.apply_symm_apply] at this
    have h2 : ‖e.toContinuousLinearMap‖ * ‖e.symm x‖ ≤ ‖e.toContinuousLinearMap‖ * R' := by gcongr
    rw [hx] at h1
    linarith
  have hz : S (e.symm x) = 0 := by
    ext v
    have := hPi x (e v)
    rw [hx, inner_zero_left, e.symm_apply_apply] at this
    exact this.symm
  refine ⟨e.symm x, hz, ?_⟩
  by_contra hge
  have := h _ (not_lt.1 hge)
  rw [hz] at this
  exact lt_irrefl _ this

variable {X : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X]

/-- `T : X → X*` is monotone. -/
def Monotone (T : X → X →L[ℝ] ℝ) : Prop := ∀ u v, 0 ≤ (T u - T v) (u - v)

/-- `T : X → X*` is coercive: `⟨T u, u⟩ / ‖u‖ → ∞` as `‖u‖ → ∞`. -/
def Coercive (T : X → X →L[ℝ] ℝ) : Prop := Tendsto (fun u => T u u / ‖u‖) (Bornology.cobounded X) atTop

/-- Q25303622, **Browder–Minty theorem**: a continuous, monotone and coercive map `T` from a real reflexive
Banach space `X` to its dual is surjective: for every `g` in the dual there is `u` with `T u = g`. (Reflexive
means that the canonical map to the bidual is surjective; neither separability of `X` nor boundedness of `T`
is needed.) -/
theorem browder_minty (hX : Function.Surjective (NormedSpace.inclusionInDoubleDual ℝ X)) {T : X → X →L[ℝ] ℝ}
    (hT : Continuous T) (hm : Monotone T) (hc : Coercive T) : Function.Surjective T := by
  intro g
  -- positivity far away
  obtain ⟨R, hR⟩ : ∃ R : ℝ, ∀ u, R ≤ ‖u‖ → 0 < (T u - g) u := by
    have h1 := (hc.eventually_ge_atTop (‖g‖ + 1)).and (eventually_cobounded_le_norm 1)
    rw [← comap_norm_atTop, eventually_comap] at h1
    obtain ⟨R, hR⟩ := eventually_atTop.1 h1
    refine ⟨R, fun u hu => ?_⟩
    obtain ⟨h2, h3⟩ := hR _ hu u rfl
    have h4 : 0 < ‖u‖ := by linarith
    rw [le_div_iff₀ h4] at h2
    have h5 := (le_abs_self _).trans (g.le_opNorm u)
    change 0 < T u u - g u
    nlinarith
  -- the approximate solutions in finite-dimensional subspaces
  let B : Set (WeakDual ℝ (X →L[ℝ] ℝ)) := WeakDual.toStrongDual ⁻¹' closedBall (0 : StrongDual ℝ (X →L[ℝ] ℝ)) R
  have hB : IsCompact B := WeakDual.isCompact_closedBall _ _
  let K : X → Set (WeakDual ℝ (X →L[ℝ] ℝ)) := fun v => {Φ | 0 ≤ (T v - g) v - Φ (T v - g)}
  have hK : ∀ v, IsClosed (K v) := fun v =>
    isClosed_le continuous_const (continuous_const.sub (WeakDual.eval_continuous _))
  obtain ⟨Φ, hΦB, hΦ⟩ : (B ∩ ⋂ v, K v).Nonempty := by
    refine hB.inter_iInter_nonempty K hK fun s => ?_
    let F : Submodule ℝ X := Submodule.span ℝ (s : Set X)
    have hF : FiniteDimensional ℝ F := FiniteDimensional.span_finset ℝ s
    let S : F → F →L[ℝ] ℝ := fun u => (T u - g).comp F.subtypeL
    have hS : Continuous S := ((hT.comp continuous_subtypeVal).sub continuous_const).clm_comp continuous_const
    obtain ⟨u, hu, hun⟩ := exists_zero_dual hS (R := R) fun u hu => hR u hu
    refine ⟨StrongDual.toWeakDual (NormedSpace.inclusionInDoubleDual ℝ X u), ?_, mem_iInter₂.2 fun v hv => ?_⟩
    · change NormedSpace.inclusionInDoubleDual ℝ X u ∈ closedBall (0 : StrongDual ℝ (X →L[ℝ] ℝ)) R
      exact (mem_closedBall_zero_iff (E := StrongDual ℝ (X →L[ℝ] ℝ))).2
        ((NormedSpace.double_dual_bound ℝ X u).trans hun.le)
    · change 0 ≤ (T v - g) v - (T v - g) u
      have hvF : v ∈ F := Submodule.subset_span hv
      have h1 : (T u - g) (v - u) = 0 := congrArg (fun L : F →L[ℝ] ℝ => L (⟨v, hvF⟩ - u)) hu
      have h2 := hm v u
      have h3 : (T v - g) v - (T v - g) u = (T v - T u) (v - u) + (T u - g) (v - u) := by
        change (T v v - g v) - (T v u - g u) = (T v (v - u) - T u (v - u)) + (T u (v - u) - g (v - u))
        rw [map_sub (T v), map_sub g]; ring
      rw [h3, h1, add_zero]; exact h2
  obtain ⟨u, hu⟩ := hX (WeakDual.toStrongDual Φ)
  have hmin : ∀ v, 0 ≤ (T v - g) (v - u) := fun v => by
    have h1 : 0 ≤ (T v - g) v - Φ (T v - g) := mem_iInter.1 hΦ v
    have h2 : Φ (T v - g) = (T v - g) u := (congrArg (fun L : StrongDual ℝ (X →L[ℝ] ℝ) => L (T v - g)) hu).symm
    rw [h2] at h1
    rw [map_sub]; exact h1
  -- Minty's argument
  have hpos : ∀ w, 0 ≤ (T u - g) w := fun w => by
    have h1 : Tendsto (fun t : ℝ => (T (u + t • w) - g) w) (𝓝[>] 0) (𝓝 ((T u - g) w)) := by
      have h2 : Continuous fun t : ℝ => (T (u + t • w) - g) w := by fun_prop
      have h3 := h2.tendsto 0
      rw [zero_smul, add_zero] at h3
      exact h3.mono_left nhdsWithin_le_nhds
    refine ge_of_tendsto h1 ?_
    filter_upwards [self_mem_nhdsWithin] with t ht
    have h2 := hmin (u + t • w)
    rw [add_sub_cancel_left, map_smul, smul_eq_mul] at h2
    exact nonneg_of_mul_nonneg_right h2 ht
  refine ⟨u, sub_eq_zero.1 ?_⟩
  ext w
  have h1 := hpos w
  have h2 := hpos (-w)
  rw [map_neg] at h2
  change (T u - g) w = 0
  linarith

end Thousand.BrowderMinty
