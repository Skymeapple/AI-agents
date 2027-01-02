import Undergrad.DistributionsExtraDirichlet
import Mathlib.Analysis.InnerProductSpace.Harmonic.Basic

/-! # Earnshaw's theorem -/

open Filter Topology Metric Set Module InnerProductSpace Laplacian
open scoped InnerProductSpace

namespace Thousand.Earnshaw

/-- Physical space. -/
abbrev Space := EuclideanSpace ℝ (Fin 3)

lemma hasFDerivAt_rpow_norm (p : ℝ) (a : Space) {y : Space} (hy : y ≠ a) :
    HasFDerivAt (fun y : Space => (‖y - a‖ ^ 2) ^ p) ((2 * p * (‖y - a‖ ^ 2) ^ (p - 1)) • innerSL ℝ (y - a)) y := by
  have h0 : 0 < ‖y - a‖ ^ 2 := by have := norm_pos_iff.2 (sub_ne_zero.2 hy); positivity
  have h1 : HasFDerivAt (fun y : Space => ‖y - a‖ ^ 2) (2 • innerSL ℝ (y - a)) y := by
    have := (hasStrictFDerivAt_norm_sq (y - a)).hasFDerivAt.comp y ((hasFDerivAt_id y).sub_const a)
    rwa [ContinuousLinearMap.comp_id] at this
  refine ((Real.hasDerivAt_rpow_const (p := p) (Or.inl h0.ne')).comp_hasFDerivAt y h1).congr_fderiv ?_
  ext v; simp; ring

/-- The Coulomb potential `1 / |x - a|` of a point charge satisfies the Laplace equation away from the charge. -/
lemma laplacian_coulomb (a : Space) {x : Space} (hx : x ≠ a) : (Δ fun y : Space => ‖y - a‖⁻¹) x = 0 := by
  have hf : (fun y : Space => ‖y - a‖⁻¹) = fun y => (‖y - a‖ ^ 2) ^ (-(1 / 2) : ℝ) := by
    funext y
    rw [← Real.rpow_natCast, ← Real.rpow_mul (norm_nonneg _), ← Real.rpow_neg_one]; norm_num
  have h0 : 0 < ‖x - a‖ ^ 2 := by have := norm_pos_iff.2 (sub_ne_zero.2 hx); positivity
  have hne : ∀ᶠ y in 𝓝 x, y ≠ a := isOpen_ne.mem_nhds hx
  have hsm : ContDiffAt ℝ 2 (fun y : Space => ‖y - a‖⁻¹) x :=
    ((contDiffAt_id.sub contDiffAt_const).norm ℝ (sub_ne_zero.2 hx)).inv (norm_ne_zero_iff.2 (sub_ne_zero.2 hx))
  have hd : DifferentiableAt ℝ (fderiv ℝ fun y : Space => ‖y - a‖⁻¹) x :=
    (hsm.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  have hsecond : ∀ e : Space, fderiv ℝ (fderiv ℝ fun y : Space => ‖y - a‖⁻¹) x e e =
      3 * (‖x - a‖ ^ 2) ^ (-(5 / 2) : ℝ) * ⟪e, x - a⟫_ℝ ^ 2 - (‖x - a‖ ^ 2) ^ (-(3 / 2) : ℝ) * ‖e‖ ^ 2 := fun e => by
    have h1 : HasFDerivAt (fun y => fderiv ℝ (fun y : Space => ‖y - a‖⁻¹) y e)
        ((ContinuousLinearMap.apply ℝ ℝ e).comp (fderiv ℝ (fderiv ℝ fun y : Space => ‖y - a‖⁻¹) x)) x :=
      (ContinuousLinearMap.apply ℝ ℝ e).hasFDerivAt.comp x hd.hasFDerivAt
    have h2 : (fun y => fderiv ℝ (fun y : Space => ‖y - a‖⁻¹) y e) =ᶠ[𝓝 x]
        fun y => -(‖y - a‖ ^ 2) ^ (-(3 / 2) : ℝ) * ⟪e, y - a⟫_ℝ := by
      filter_upwards [hne] with y hy
      rw [hf, (hasFDerivAt_rpow_norm _ a hy).fderiv]
      change 2 * -(1 / 2 : ℝ) * (‖y - a‖ ^ 2) ^ (-(1 / 2) - 1 : ℝ) * ⟪y - a, e⟫_ℝ = _
      rw [real_inner_comm, show (-(1 / 2) - 1 : ℝ) = -(3 / 2) by norm_num]; ring
    have h3 := (hasFDerivAt_rpow_norm (-(3 / 2)) a hx).neg.mul
      (((innerSL ℝ e).hasFDerivAt.comp x ((hasFDerivAt_id x).sub_const a)))
    have h5 := (h1.congr_of_eventuallyEq h2.symm).unique h3
    have h6 := congrArg (fun A : Space →L[ℝ] ℝ => A e) h5
    change fderiv ℝ (fderiv ℝ fun y : Space => ‖y - a‖⁻¹) x e e = -(‖x - a‖ ^ 2) ^ (-(3 / 2) : ℝ) * ⟪e, e⟫_ℝ +
      ⟪e, x - a⟫_ℝ * -(2 * -(3 / 2 : ℝ) * (‖x - a‖ ^ 2) ^ (-(3 / 2) - 1 : ℝ) * ⟪x - a, e⟫_ℝ) at h6
    rw [h6, real_inner_self_eq_norm_sq, real_inner_comm, show (-(3 / 2) - 1 : ℝ) = -(5 / 2) by norm_num]; ring
  rw [laplacian_eq_iteratedFDeriv_orthonormalBasis _ (stdOrthonormalBasis ℝ Space)]
  have h1 : ∀ i, iteratedFDeriv ℝ 2 (fun y : Space => ‖y - a‖⁻¹) x ![stdOrthonormalBasis ℝ Space i, stdOrthonormalBasis ℝ Space i] =
      3 * (‖x - a‖ ^ 2) ^ (-(5 / 2) : ℝ) * ⟪stdOrthonormalBasis ℝ Space i, x - a⟫_ℝ ^ 2 - (‖x - a‖ ^ 2) ^ (-(3 / 2) : ℝ) := fun i => by
    rw [iteratedFDeriv_two_apply]
    simp only [Matrix.cons_val_zero, Matrix.cons_val_one]
    rw [hsecond, (stdOrthonormalBasis ℝ Space).orthonormal.1 i]; ring
  have h2 : ∑ i, ⟪stdOrthonormalBasis ℝ Space i, x - a⟫_ℝ ^ 2 = ‖x - a‖ ^ 2 := by
    have := (stdOrthonormalBasis ℝ Space).sum_sq_norm_inner_right (x - a)
    simpa using this
  refine (Finset.sum_congr rfl fun i _ => h1 i).trans ?_
  rw [Finset.sum_sub_distrib, ← Finset.mul_sum, h2, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    finrank_euclideanSpace_fin]
  have h3 : (‖x - a‖ ^ 2) ^ (-(3 / 2) : ℝ) = (‖x - a‖ ^ 2) ^ (-(5 / 2) : ℝ) * ‖x - a‖ ^ 2 := by
    rw [← Real.rpow_add_one h0.ne']; norm_num
  rw [h3]; simp; ring

/-- The Coulomb potential is harmonic away from the charge. -/
theorem harmonicAt_coulomb (a : Space) {x : Space} (hx : x ≠ a) : HarmonicAt (fun y : Space => ‖y - a‖⁻¹) x :=
  ⟨((contDiffAt_id.sub contDiffAt_const).norm ℝ (sub_ne_zero.2 hx)).inv (norm_ne_zero_iff.2 (sub_ne_zero.2 hx)), by
    filter_upwards [isOpen_ne.mem_nhds hx] with y hy using laplacian_coulomb a hy⟩

/-- A function that is harmonic at `x` has no strict local minimum at `x`. -/
theorem not_strict_min {w : Space → ℝ} {x : Space} (hw : HarmonicAt w x) : ¬ ∀ᶠ y in 𝓝[≠] x, w x < w y := by
  intro hmin
  rw [eventually_nhdsWithin_iff] at hmin
  obtain ⟨r, hr, hball⟩ := Metric.nhds_basis_closedBall.eventually_iff.1 (hmin.and hw.eventually)
  have hne : (sphere x r).Nonempty := NormedSpace.sphere_nonempty.2 hr.le
  have hc : ContinuousOn w (closedBall x r) := fun y hy => (hball hy).2.1.continuousAt.continuousWithinAt
  obtain ⟨z, hz, hzmin⟩ := (isCompact_sphere x r).exists_isMinOn hne (hc.mono sphere_subset_closedBall)
  have h1 : w x < w z := (hball (sphere_subset_closedBall hz)).1 fun h => by
    rw [mem_sphere, h, dist_self] at hz; exact hr.ne hz
  have h2 := Undergrad.DirichletProblem.maximum_principle (E := Space) (U := ball x r) (w := -w) (M := -w z)
    (by rw [finrank_euclideanSpace_fin]; norm_num) isOpen_ball isBounded_ball
    (by rw [closure_ball x hr.ne']; exact hc.neg)
    (fun y hy => (hball (ball_subset_closedBall hy)).2.1.neg.contDiffWithinAt)
    (fun y hy => by rw [((hball (ball_subset_closedBall hy)).2.neg).2.self_of_nhds]; rfl)
    (fun y hy => by rw [frontier_ball x hr.ne'] at hy; exact neg_le_neg (hzmin hy)) x
    (subset_closure (mem_ball_self hr))
  exact absurd (neg_le_neg_iff.1 h2) (not_le.2 h1)

/-- The electrostatic energy of charges `q i` at the positions `x i`, with the Coulomb constant `k`, in an external potential `φ`:
`∑_{i < j} k q_i q_j / |x_i - x_j| + ∑ q_i φ(x_i)`. -/
noncomputable def energy {N : ℕ} (k : ℝ) (q : Fin N → ℝ) (φ : Space → ℝ) (x : Fin N → Space) : ℝ :=
  ∑ i, ∑ j ∈ Finset.Ioi i, k * q i * q j * ‖x i - x j‖⁻¹ + ∑ i, q i * φ (x i)

/-- Q1064471, **Earnshaw's theorem**: a collection of `N ≥ 1` point charges at distinct positions cannot be in a stable equilibrium under the
electrostatic forces alone. Precisely: let the charges `q i` interact by the Coulomb law and with an external electrostatic potential
`φ` that satisfies the Laplace equation near the positions of the charges (its sources, such as other fixed charges, are elsewhere). Then the
potential energy has no strict local minimum; already the displacements of any single charge `i` contain arbitrarily small ones that do not
increase the energy. -/
theorem earnshaw {N : ℕ} (k : ℝ) (q : Fin N → ℝ) {φ : Space → ℝ} {x : Fin N → Space} (hx : Function.Injective x)
    (hφ : ∀ i, HarmonicAt φ (x i)) :
    (∀ i, ∃ᶠ y in 𝓝[≠] x i, energy k q φ (Function.update x i y) ≤ energy k q φ x) ∧
      (0 < N → ¬ ∀ᶠ x' in 𝓝[≠] x, energy k q φ x < energy k q φ x') := by
  have h1 : ∀ i, ∃ᶠ y in 𝓝[≠] x i, energy k q φ (Function.update x i y) ≤ energy k q φ x := fun i => by
    have hsum : ∀ {ι : Type} (s : Finset ι) (f : ι → Space → ℝ), (∀ j ∈ s, HarmonicAt (f j) (x i)) →
        HarmonicAt (fun y => ∑ j ∈ s, f j y) (x i) := fun {ι} s f h => by
      classical
      induction s using Finset.induction_on with
      | empty => simpa using harmonicAt_const (0 : ℝ)
      | insert j s hj ih =>
        simp only [Finset.sum_insert hj]
        exact (h j (Finset.mem_insert_self _ _)).add (ih fun l hl => h l (Finset.mem_insert_of_mem hl))
    have hH : HarmonicAt (fun y => energy k q φ (Function.update x i y)) (x i) := by
      unfold energy
      refine HarmonicAt.add (hsum _ _ fun a _ => hsum _ _ fun b hb => ?_) (hsum _ _ fun a _ => ?_)
      · have hab : a ≠ b := (Finset.mem_Ioi.1 hb).ne
        by_cases ha : a = i
        · subst ha
          simp only [Function.update_self, Function.update_of_ne hab.symm]
          exact (harmonicAt_coulomb (x b) (hx.ne hab)).const_smul (c := k * q a * q b)
        by_cases hb : b = i
        · subst hb
          simp only [Function.update_self, Function.update_of_ne hab, norm_sub_rev (x a)]
          exact (harmonicAt_coulomb (x a) (hx.ne hab.symm)).const_smul (c := k * q a * q b)
        · simp only [Function.update_of_ne ha, Function.update_of_ne hb]
          exact harmonicAt_const _
      · by_cases ha : a = i
        · subst ha
          simp only [Function.update_self]
          exact (hφ a).const_smul (c := q a)
        · simp only [Function.update_of_ne ha]
          exact harmonicAt_const _
    have h2 := not_strict_min hH
    rw [Function.update_eq_self] at h2
    simpa only [Filter.Frequently, not_le] using h2
  refine ⟨h1, fun hN hmin => ?_⟩
  let i : Fin N := ⟨0, hN⟩
  have h2 : Tendsto (fun y => Function.update x i y) (𝓝[≠] x i) (𝓝[≠] x) := by
    refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
    · have : Continuous fun y => Function.update x i y := continuous_const.update i continuous_id
      simpa using (this.tendsto (x i)).mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with y hy h
      exact hy (by simpa using congrFun h i)
  exact h1 i ((h2.eventually hmin).mono fun y hy => not_le.2 hy)

/-- The potential of finitely many fixed charges is an external potential as in Earnshaw's theorem. -/
theorem harmonicAt_potential {M : ℕ} (k : ℝ) (Q : Fin M → ℝ) (a : Fin M → Space) {x : Space} (hx : ∀ j, x ≠ a j) :
    HarmonicAt (fun y => ∑ j, k * Q j * ‖y - a j‖⁻¹) x := by
  have : ∀ s : Finset (Fin M), HarmonicAt (fun y => ∑ j ∈ s, k * Q j * ‖y - a j‖⁻¹) x := fun s => by
    induction s using Finset.induction_on with
    | empty => simpa using harmonicAt_const (0 : ℝ)
    | insert j s hj ih =>
      simp only [Finset.sum_insert hj]
      exact ((harmonicAt_coulomb (a j) (hx j)).const_smul (c := k * Q j)).add ih
  exact this _

end Thousand.Earnshaw
