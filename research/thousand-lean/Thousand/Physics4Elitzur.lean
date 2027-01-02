import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Group.Measure
import Mathlib.Analysis.SpecialFunctions.Exp

/-!
# Elitzur's theorem

A lattice gauge theory with a compact gauge group `G` on a finite lattice: the gauge field gives an element of `G` to every edge, the matter field an
element of a space `X` to every vertex. A local gauge symmetry cannot be broken spontaneously: in a symmetry breaking external field of strength `h`, the
expectation of a local observable differs from the expectation of its average over the gauge transformations by at most `M (exp (2 n |h|) - 1)`, where the
number `n` depends on the support of the observable only and not on the size of the lattice. So a local observable whose average over the gauge
transformations is zero has no expectation in the limit `h → 0`, also if the infinite volume limit is taken first.
-/

set_option autoImplicit false

open MeasureTheory Set Function

namespace Thousand.Elitzur

theorem abs_exp_sub_one_le (x : ℝ) : |Real.exp x - 1| ≤ Real.exp |x| - 1 := by
  rcases le_total 0 x with h | h
  · rw [abs_of_nonneg h, abs_of_nonneg (by linarith [Real.add_one_le_exp x])]
  · rw [abs_of_nonpos h, abs_le]
    have h1 := Real.add_one_le_exp (-x)
    have h2 : Real.exp x * Real.exp (-x) = 1 := by rw [← Real.exp_add]; simp
    have h3 := Real.exp_pos x
    constructor
    · nlinarith [sq_nonneg (Real.exp x - Real.exp (-x)), sq_nonneg (Real.exp x - 1)]
    · have h4 : Real.exp x ≤ 1 := Real.exp_le_one_iff.2 h
      linarith

section Abstract

variable {𝒢 Ω : Type*} [MeasurableSpace 𝒢] [MeasurableSpace Ω] (γ : Measure 𝒢) [IsProbabilityMeasure γ] (μ : Measure Ω) [IsProbabilityMeasure μ]

theorem abstract_bound (T : 𝒢 → Ω → Ω) (hT : Measurable (uncurry T)) (hp : ∀ g, MeasurePreserving (T g) μ μ) {f W J : Ω → ℝ} {M C K D : ℝ}
    (hf : Measurable f) (hM : ∀ c, |f c| ≤ M) (hW : Measurable W) (hW0 : ∀ c, 0 ≤ W c) (hWC : ∀ c, W c ≤ C) (hWT : ∀ g c, W (T g c) = W c)
    (hJ : Measurable J) (hJK : ∀ c, |J c| ≤ K) (hD : ∀ g c, |J (T g c) - J c| ≤ D) (h : ℝ) :
    |∫ c, f c * (W c * Real.exp (h * J c)) ∂μ - ∫ c, (∫ g, f (T g c) ∂γ) * (W c * Real.exp (h * J c)) ∂μ| ≤
      M * (Real.exp (|h| * D) - 1) * ∫ c, W c * Real.exp (h * J c) ∂μ := by
  have hE (c : Ω) : Real.exp (h * J c) ≤ Real.exp (|h| * K) := by
    refine Real.exp_le_exp.2 ((le_abs_self _).trans ?_)
    rw [abs_mul]; exact mul_le_mul_of_nonneg_left (hJK c) (abs_nonneg h)
  haveI : Nonempty Ω := nonempty_of_isProbabilityMeasure μ
  have hM0 : 0 ≤ M := (abs_nonneg _).trans (hM (Classical.arbitrary Ω))
  have hC0 : 0 ≤ C := (hW0 _).trans (hWC (Classical.arbitrary Ω))
  have hWE (c d : Ω) : |W c * Real.exp (h * J d)| ≤ C * Real.exp (|h| * K) := by
    rw [abs_of_nonneg (mul_nonneg (hW0 c) (Real.exp_pos _).le)]
    exact mul_le_mul (hWC c) (hE d) (Real.exp_pos _).le hC0
  have mWE : Measurable fun c => W c * Real.exp (h * J c) := hW.mul (hJ.const_mul h).exp
  have iWE : Integrable (fun c => W c * Real.exp (h * J c)) μ := .of_bound mWE.aestronglyMeasurable _ (.of_forall fun c => hWE c c)
  -- the two integrands on the product
  have i1 : Integrable (fun p : 𝒢 × Ω => f (T p.1 p.2) * (W p.2 * Real.exp (h * J (T p.1 p.2)))) (γ.prod μ) := by
    refine .of_bound (((hf.comp hT).mul ((hW.comp measurable_snd).mul ((hJ.comp hT).const_mul h).exp)).aestronglyMeasurable) (M * (C * Real.exp (|h| * K)))
      (.of_forall fun p => ?_)
    rw [Real.norm_eq_abs, abs_mul]; exact mul_le_mul (hM _) (hWE _ _) (abs_nonneg _) hM0
  have i2 : Integrable (fun p : 𝒢 × Ω => f (T p.1 p.2) * (W p.2 * Real.exp (h * J p.2))) (γ.prod μ) := by
    refine .of_bound (((hf.comp hT).mul (mWE.comp measurable_snd)).aestronglyMeasurable) (M * (C * Real.exp (|h| * K)))
      (.of_forall fun p => ?_)
    rw [Real.norm_eq_abs, abs_mul]; exact mul_le_mul (hM _) (hWE _ _) (abs_nonneg _) hM0
  have e1 : ∫ c, f c * (W c * Real.exp (h * J c)) ∂μ = ∫ g, ∫ c, f (T g c) * (W c * Real.exp (h * J (T g c))) ∂μ ∂γ := by
    have h1 (g : 𝒢) : ∫ c, f (T g c) * (W c * Real.exp (h * J (T g c))) ∂μ = ∫ c, f c * (W c * Real.exp (h * J c)) ∂μ := by
      conv_rhs => rw [← (hp g).map_eq]
      have hm : Measurable fun c => f c * (W c * Real.exp (h * J c)) := hf.mul mWE
      rw [integral_map (hp g).aemeasurable hm.aestronglyMeasurable]
      simp only [hWT]
    simp only [h1, integral_const, probReal_univ, one_smul]
  have e2 : ∫ c, (∫ g, f (T g c) ∂γ) * (W c * Real.exp (h * J c)) ∂μ = ∫ g, ∫ c, f (T g c) * (W c * Real.exp (h * J c)) ∂μ ∂γ := by
    rw [integral_integral_swap i2]
    exact integral_congr_ae (.of_forall fun c => (integral_mul_const _ _).symm)
  rw [e1, e2, ← integral_sub i1.integral_prod_left i2.integral_prod_left]
  have h2 (g : 𝒢) : ‖∫ c, f (T g c) * (W c * Real.exp (h * J (T g c))) ∂μ - ∫ c, f (T g c) * (W c * Real.exp (h * J c)) ∂μ‖ ≤
      M * (Real.exp (|h| * D) - 1) * ∫ c, W c * Real.exp (h * J c) ∂μ := by
    have hTg : Measurable (T g) := (hp g).measurable
    have j1 : Integrable (fun c => f (T g c) * (W c * Real.exp (h * J (T g c)))) μ := by
      refine .of_bound (((hf.comp hTg).mul (hW.mul ((hJ.comp hTg).const_mul h).exp)).aestronglyMeasurable) (M * (C * Real.exp (|h| * K)))
        (.of_forall fun p => ?_)
      rw [Real.norm_eq_abs, abs_mul]; exact mul_le_mul (hM _) (hWE _ _) (abs_nonneg _) hM0
    have j2 : Integrable (fun c => f (T g c) * (W c * Real.exp (h * J c))) μ := by
      refine .of_bound (((hf.comp hTg).mul mWE).aestronglyMeasurable) (M * (C * Real.exp (|h| * K))) (.of_forall fun p => ?_)
      rw [Real.norm_eq_abs, abs_mul]; exact mul_le_mul (hM _) (hWE _ _) (abs_nonneg _) hM0
    rw [← integral_sub j1 j2, ← integral_const_mul]
    refine norm_integral_le_of_norm_le (iWE.const_mul _) (.of_forall fun c => ?_)
    have h3 : f (T g c) * (W c * Real.exp (h * J (T g c))) - f (T g c) * (W c * Real.exp (h * J c)) =
        f (T g c) * (Real.exp (h * (J (T g c) - J c)) - 1) * (W c * Real.exp (h * J c)) := by
      have : Real.exp (h * J (T g c)) = Real.exp (h * (J (T g c) - J c)) * Real.exp (h * J c) := by rw [← Real.exp_add]; congr 1; ring
      rw [this]; ring
    rw [h3, Real.norm_eq_abs, abs_mul, abs_mul, abs_of_nonneg (mul_nonneg (hW0 c) (Real.exp_pos _).le)]
    have h4 : |Real.exp (h * (J (T g c) - J c)) - 1| ≤ Real.exp (|h| * D) - 1 := by
      refine (abs_exp_sub_one_le _).trans (sub_le_sub_right (Real.exp_le_exp.2 ?_) _)
      rw [abs_mul]; exact mul_le_mul_of_nonneg_left (hD g c) (abs_nonneg h)
    exact mul_le_mul_of_nonneg_right (mul_le_mul (hM _) h4 (abs_nonneg _) hM0) (mul_nonneg (hW0 c) (Real.exp_pos _).le)
  have h5 := norm_integral_le_of_norm_le_const (μ := γ) (.of_forall h2)
  rwa [probReal_univ, mul_one, Real.norm_eq_abs] at h5

end Abstract

/-- A lattice gauge theory on a finite lattice with vertices `V` and oriented edges `Edge`, gauge group `G` and matter fields with values in `X`. -/
structure Theory (V Edge G X : Type*) [Group G] [MulAction G X] [MeasurableSpace G] [MeasurableSpace X] where
  /-- The first vertex of an edge. -/
  s : Edge → V
  /-- The last vertex of an edge. -/
  t : Edge → V
  /-- The action, a bounded measurable function of the gauge field and of the matter field. -/
  S : (Edge → G) × (V → X) → ℝ
  S_meas : Measurable S
  S_bdd : ∃ C, ∀ c, |S c| ≤ C
  /-- The action is invariant under local gauge transformations. -/
  S_inv : ∀ (g : V → G) c, S (fun e => g (s e) * c.1 e * (g (t e))⁻¹, fun v => g v • c.2 v) = S c
  /-- The coupling of the external field to the gauge field on an edge, and to the matter field at a vertex. -/
  j : Edge → G → ℝ
  j_meas : ∀ e, Measurable (j e)
  j_le : ∀ e x, |j e x| ≤ 1
  k : V → X → ℝ
  k_meas : ∀ v, Measurable (k v)
  k_le : ∀ v x, |k v x| ≤ 1

namespace Theory

variable {V Edge G X : Type*} [Fintype V] [Fintype Edge] [DecidableEq V] [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G]
  [T2Space G] [SecondCountableTopology G] [MeasurableSpace G] [BorelSpace G] [MeasurableSpace X] [MulAction G X] [MeasurableSMul₂ G X]
  (𝓣 : Theory V Edge G X) (ν : Measure X)

/-- The local gauge transformation `U_e ↦ g_x U_e g_y⁻¹` for an edge from `x` to `y`, and `φ_v ↦ g_v φ_v`. -/
def gauge (g : V → G) (c : (Edge → G) × (V → X)) : (Edge → G) × (V → X) := (fun e => g (𝓣.s e) * c.1 e * (g (𝓣.t e))⁻¹, fun v => g v • c.2 v)

/-- The source term: the sum of the couplings to an external field. -/
def J (c : (Edge → G) × (V → X)) : ℝ := ∑ e, 𝓣.j e (c.1 e) + ∑ v, 𝓣.k v (c.2 v)

/-- The Haar probability measure of the gauge group. -/
noncomputable def haarProb (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G] :
    Measure G := Measure.haarMeasure ⊤

instance : IsProbabilityMeasure (haarProb G) := ⟨by
  have := Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts G))
  rwa [TopologicalSpace.PositiveCompacts.coe_top] at this⟩

instance : (haarProb G).IsHaarMeasure := by unfold haarProb; infer_instance

/-- The measure before the interaction: Haar measure for the gauge field on every edge, `ν` for the matter field at every vertex. -/
noncomputable def free : Measure ((Edge → G) × (V → X)) := (Measure.pi fun _ => haarProb G).prod (Measure.pi fun _ => ν)

/-- The expectation of `f` for the weight `exp (-S + h J)`, in an external field of strength `h`. -/
noncomputable def expect (h : ℝ) (f : (Edge → G) × (V → X) → ℝ) : ℝ :=
  (∫ c, f c * (Real.exp (-𝓣.S c) * Real.exp (h * 𝓣.J c)) ∂free ν) / ∫ c, Real.exp (-𝓣.S c) * Real.exp (h * 𝓣.J c) ∂free ν

/-- The gauge transformation which is `g` on the vertices of `A` and trivial elsewhere. -/
def restr (A : Finset V) (g : V → G) : V → G := fun v => if v ∈ A then g v else 1

/-- The average of `f` over the gauge transformations at the vertices of `A`. -/
noncomputable def gaugeAverage (A : Finset V) (f : (Edge → G) × (V → X) → ℝ) (c : (Edge → G) × (V → X)) : ℝ :=
  ∫ g, f (𝓣.gauge (restr A g) c) ∂(Measure.pi fun _ : V => haarProb G)

/-- The number of vertices of `A` and of edges that touch `A`. -/
def touching (A : Finset V) : ℕ := (Finset.univ.filter fun e => 𝓣.s e ∈ A ∨ 𝓣.t e ∈ A).card + A.card

theorem measurePreserving_twoSided (a b : G) : MeasurePreserving (fun x => a * x * b) (haarProb G) (haarProb G) := by
  have h1 : MeasurePreserving (fun x => a * x) (haarProb G) (haarProb G) := measurePreserving_mul_left _ a
  have h2 : MeasurePreserving (fun x => x * b) (haarProb G) (haarProb G) := by
    refine ⟨measurable_mul_const b, ?_⟩
    haveI : IsProbabilityMeasure ((haarProb G).map fun x => x * b) := inferInstance
    haveI : ((haarProb G).map fun x => x * b).IsMulLeftInvariant := ⟨fun c => by
      rw [Measure.map_map (measurable_const_mul c) (measurable_mul_const b)]
      have : (fun x => c * x) ∘ (fun x => x * b) = (fun x => x * b) ∘ fun x => c * x := by funext x; simp [mul_assoc]
      rw [this, ← Measure.map_map (measurable_mul_const b) (measurable_const_mul c), map_mul_left_eq_self]⟩
    haveI : ((haarProb G).map fun x => x * b).IsHaarMeasure :=
      Measure.isHaarMeasure_of_isCompact_nonempty_interior _ univ isCompact_univ (by simp) (by simp) (by simp)
    exact Measure.isHaarMeasure_eq_of_isProbabilityMeasure _ _
  exact h2.comp h1

variable [IsProbabilityMeasure ν]

instance : IsProbabilityMeasure (free (V := V) (Edge := Edge) (G := G) ν) := by unfold free; infer_instance

theorem measurePreserving_gauge (hν : ∀ g : G, MeasurePreserving (fun x : X => g • x) ν ν) (g : V → G) :
    MeasurePreserving (𝓣.gauge g) (free ν) (free ν) :=
  (measurePreserving_pi _ _ fun e => measurePreserving_twoSided (g (𝓣.s e)) (g (𝓣.t e))⁻¹).prod (measurePreserving_pi _ _ fun v => hν (g v))

theorem measurable_gauge (A : Finset V) : Measurable (uncurry fun (g : V → G) c => 𝓣.gauge (restr A g) c) := by
  have h1 (v : V) : Measurable fun p : (V → G) × ((Edge → G) × (V → X)) => restr A p.1 v := by
    unfold restr; split_ifs
    · exact (measurable_pi_apply v).comp measurable_fst
    · exact measurable_const
  refine Measurable.prodMk (measurable_pi_iff.2 fun e => ?_) (measurable_pi_iff.2 fun v => ?_)
  · exact ((h1 _).mul ((measurable_pi_apply e).comp (measurable_fst.comp measurable_snd))).mul (h1 _).inv
  · exact (h1 v).smul ((measurable_pi_apply v).comp (measurable_snd.comp measurable_snd))

theorem J_diff (A : Finset V) (g : V → G) (c : (Edge → G) × (V → X)) : |𝓣.J (𝓣.gauge (restr A g) c) - 𝓣.J c| ≤ 2 * 𝓣.touching A := by
  have e : 𝓣.J (𝓣.gauge (restr A g) c) - 𝓣.J c =
      ∑ e, (𝓣.j e ((𝓣.gauge (restr A g) c).1 e) - 𝓣.j e (c.1 e)) + ∑ v, (𝓣.k v ((𝓣.gauge (restr A g) c).2 v) - 𝓣.k v (c.2 v)) := by
    simp only [J, Finset.sum_sub_distrib]; ring
  have two (x y : ℝ) (hx : |x| ≤ 1) (hy : |y| ≤ 1) : |x - y| ≤ 2 := by rw [abs_le] at *; constructor <;> linarith
  have h1 : |∑ e, (𝓣.j e ((𝓣.gauge (restr A g) c).1 e) - 𝓣.j e (c.1 e))| ≤ (Finset.univ.filter fun e => 𝓣.s e ∈ A ∨ 𝓣.t e ∈ A).card * 2 := by
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    rw [← nsmul_eq_mul, ← Finset.sum_const, Finset.sum_filter]
    refine Finset.sum_le_sum fun e _ => ?_
    split_ifs with he
    · exact two _ _ (𝓣.j_le _ _) (𝓣.j_le _ _)
    · push Not at he
      simp [gauge, restr, he.1, he.2]
  have h2 : |∑ v, (𝓣.k v ((𝓣.gauge (restr A g) c).2 v) - 𝓣.k v (c.2 v))| ≤ A.card * 2 := by
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    have : (A.card : ℝ) * 2 = ∑ v, if v ∈ A then 2 else 0 := by simp
    rw [this]
    refine Finset.sum_le_sum fun v _ => ?_
    split_ifs with hv
    · exact two _ _ (𝓣.k_le _ _) (𝓣.k_le _ _)
    · simp [gauge, restr, hv]
  rw [e]
  refine (abs_add_le _ _).trans ?_
  rw [touching]; push_cast; linarith

/-- Q5362000, **Elitzur's theorem**: consider a lattice gauge theory with compact gauge group on a finite lattice, in an external field of strength `h`
which breaks the gauge symmetry. Let `f` be an observable with `|f| ≤ M`, `A` a finite set of vertices, and `n` the number of vertices of `A` and edges
that touch `A`. The expectation of `f` differs from the expectation of its average over the gauge transformations at the vertices of `A` by at most
`M (exp (2 n |h|) - 1)`. This bound does not depend on the size of the lattice and tends to zero with `h`. In particular: if the average of `f` over the gauge
transformations at the vertices of `A` is zero, then `|⟨f⟩_h| ≤ M (exp (2 n |h|) - 1)`, and `⟨f⟩ = 0` without external field. So local gauge symmetry is not
broken spontaneously. -/
theorem elitzur (hν : ∀ g : G, MeasurePreserving (fun x : X => g • x) ν ν) (A : Finset V) {f : (Edge → G) × (V → X) → ℝ} {M : ℝ}
    (hf : Measurable f) (hM : ∀ c, |f c| ≤ M) (h : ℝ) :
    |𝓣.expect ν h f - 𝓣.expect ν h (𝓣.gaugeAverage A f)| ≤ M * (Real.exp (2 * 𝓣.touching A * |h|) - 1) ∧
    ((∀ c, 𝓣.gaugeAverage A f c = 0) → |𝓣.expect ν h f| ≤ M * (Real.exp (2 * 𝓣.touching A * |h|) - 1) ∧ 𝓣.expect ν 0 f = 0) := by
  obtain ⟨C, hC⟩ := 𝓣.S_bdd
  have mJ : Measurable 𝓣.J :=
    (Finset.measurable_sum _ fun e _ => (𝓣.j_meas e).comp ((measurable_pi_apply e).comp measurable_fst)).add
      (Finset.measurable_sum _ fun v _ => (𝓣.k_meas v).comp ((measurable_pi_apply v).comp measurable_snd))
  have bJ (c : (Edge → G) × (V → X)) : |𝓣.J c| ≤ Fintype.card Edge + Fintype.card V := by
    refine (abs_add_le _ _).trans (add_le_add ?_ ?_)
    · refine (Finset.abs_sum_le_sum_abs _ _).trans ((Finset.sum_le_sum fun e _ => 𝓣.j_le e _).trans ?_); simp
    · refine (Finset.abs_sum_le_sum_abs _ _).trans ((Finset.sum_le_sum fun e _ => 𝓣.k_le e _).trans ?_); simp
  have main (h : ℝ) : |𝓣.expect ν h f - 𝓣.expect ν h (𝓣.gaugeAverage A f)| ≤ M * (Real.exp (2 * 𝓣.touching A * |h|) - 1) := by
    have h1 := abstract_bound (Measure.pi fun _ : V => haarProb G) (free ν) (fun g c => 𝓣.gauge (restr A g) c) (𝓣.measurable_gauge A)
      (fun g => 𝓣.measurePreserving_gauge ν hν (restr A g)) hf hM (W := fun c => Real.exp (-𝓣.S c)) (C := Real.exp C) 𝓣.S_meas.neg.exp
      (fun c => (Real.exp_pos _).le) (fun c => Real.exp_le_exp.2 (by have := abs_le.1 (hC c); linarith))
      (fun g c => by simp only [gauge, 𝓣.S_inv]) mJ bJ (𝓣.J_diff A) h
    have hZ : 0 < ∫ c, Real.exp (-𝓣.S c) * Real.exp (h * 𝓣.J c) ∂free (V := V) (Edge := Edge) (G := G) ν := by
      have e : (fun c => Real.exp (-𝓣.S c) * Real.exp (h * 𝓣.J c)) = fun c => Real.exp (-𝓣.S c + h * 𝓣.J c) := by funext c; rw [Real.exp_add]
      rw [e]
      refine integral_exp_pos (.of_bound (𝓣.S_meas.neg.add (mJ.const_mul h)).exp.aestronglyMeasurable
        (Real.exp (C + |h| * (Fintype.card Edge + Fintype.card V))) (.of_forall fun c => ?_))
      rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _), Real.exp_le_exp]
      have h2 := abs_le.1 (hC c)
      have h3 : h * 𝓣.J c ≤ |h| * (Fintype.card Edge + Fintype.card V) :=
        (le_abs_self _).trans (by rw [abs_mul]; exact mul_le_mul_of_nonneg_left (bJ c) (abs_nonneg h))
      linarith
    rw [expect, expect, ← sub_div, abs_div, abs_of_pos hZ, div_le_iff₀ hZ]
    rw [mul_comm (2 * (𝓣.touching A : ℝ))]
    exact h1
  refine ⟨main h, fun h0 => ?_⟩
  have hz : 𝓣.gaugeAverage A f = 0 := funext h0
  have hz' (h : ℝ) : 𝓣.expect ν h (𝓣.gaugeAverage A f) = 0 := by rw [hz]; simp [expect]
  refine ⟨by simpa [hz'] using main h, ?_⟩
  have := main 0
  rw [hz', sub_zero] at this
  simpa using this

end Theory

end Thousand.Elitzur
