import Mathlib.Analysis.Normed.Module.MultipliableUniformlyOn
import Mathlib.Analysis.SpecialFunctions.Complex.LogBounds
import Mathlib.Analysis.Complex.LocallyUniformLimit
import Mathlib.Analysis.Complex.HasPrimitives
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Data.Set.Card
import Mathlib.Tactic

/-!
# The Weierstrass factorization theorem
-/

open Set Filter Topology Metric

namespace Thousand.Weierstrass

/-- The Weierstrass elementary factor `E p z = (1 - z) exp (z + z² / 2 + … + z ^ p / p)`. -/
noncomputable def E (p : ℕ) (z : ℂ) : ℂ :=
  (1 - z) * Complex.exp (∑ k ∈ Finset.range p, z ^ (k + 1) / ((k : ℂ) + 1))

theorem E_differentiable (p : ℕ) : Differentiable ℂ (E p) := by
  unfold E
  have : Differentiable ℂ fun z : ℂ => ∑ k ∈ Finset.range p, z ^ (k + 1) / ((k : ℂ) + 1) := by
    fun_prop
  fun_prop

theorem E_ne_zero {p : ℕ} {z : ℂ} (h : z ≠ 1) : E p z ≠ 0 :=
  mul_ne_zero (sub_ne_zero.2 h.symm) (Complex.exp_ne_zero _)

theorem norm_E_sub_one_le (p : ℕ) {z : ℂ} (hz : ‖z‖ ≤ 1 / 2) : ‖E p z - 1‖ ≤ 4 * ‖z‖ ^ (p + 1) := by
  have hz1 : ‖-z‖ < 1 := by rw [norm_neg]; linarith
  have h1 : 1 - z ≠ 0 := by
    intro h
    have : z = 1 := (sub_eq_zero.1 h).symm
    rw [this] at hz; norm_num at hz
  have hT : Complex.logTaylor (p + 1) (-z) = -∑ k ∈ Finset.range p, z ^ (k + 1) / ((k : ℂ) + 1) := by
    rw [Complex.logTaylor, Finset.sum_range_succ', ← Finset.sum_neg_distrib]
    simp only [Nat.cast_zero, div_zero, add_zero]
    refine Finset.sum_congr rfl fun k _ => ?_
    have : (-1 : ℂ) ^ (k + 1 + 1) * (-z) ^ (k + 1) = -z ^ (k + 1) := by
      rw [neg_pow z, ← mul_assoc, ← pow_add]
      rw [Odd.neg_one_pow ⟨k + 1, by ring⟩]; ring
    rw [this]; push_cast; ring
  have h2 := Complex.norm_log_sub_logTaylor_le p hz1
  rw [hT, norm_neg, ← sub_eq_add_neg, sub_neg_eq_add] at h2
  set w := Complex.log (1 - z) + ∑ k ∈ Finset.range p, z ^ (k + 1) / ((k : ℂ) + 1)
  have hw : E p z = Complex.exp w := by rw [Complex.exp_add, Complex.exp_log h1, E]
  have h3 : ‖w‖ ≤ 2 * ‖z‖ ^ (p + 1) := by
    refine h2.trans ?_
    have h4 : (1 - ‖z‖)⁻¹ ≤ 2 := by
      rw [inv_le_comm₀ (by linarith) two_pos]; linarith
    calc ‖z‖ ^ (p + 1) * (1 - ‖z‖)⁻¹ / (p + 1) ≤ ‖z‖ ^ (p + 1) * (1 - ‖z‖)⁻¹ :=
          div_le_self (mul_nonneg (by positivity) (inv_nonneg.2 (by linarith)))
            (by linarith [(Nat.cast_nonneg p : (0 : ℝ) ≤ p)])
      _ ≤ ‖z‖ ^ (p + 1) * 2 := by gcongr
      _ = _ := by ring
  have h5 : ‖z‖ ^ (p + 1) ≤ 1 / 2 :=
    (pow_le_of_le_one (norm_nonneg _) (by linarith) (by simp)).trans hz
  rw [hw]
  exact (Complex.norm_exp_sub_one_le (by linarith)).trans (by linarith)

section Product

variable {ι : Type*} {a : ι → ℂ} {p : ι → ℕ}

/-- The condition on the exponents `p i` under which the product of the factors `E (p i) (z / a i)`
converges. -/
def IsAdmissible (a : ι → ℂ) (p : ι → ℕ) : Prop :=
  ∀ r : ℝ, 0 < r → Summable fun i => (r / ‖a i‖) ^ (p i + 1)

theorem countable_of_tendsto (ha : Tendsto a cofinite (cocompact ℂ)) : Countable ι := by
  have h (n : ℕ) : (a ⁻¹' closedBall 0 n).Finite := by
    have := ha.eventually (isCompact_closedBall (0 : ℂ) n).compl_mem_cocompact
    rw [eventually_cofinite] at this
    exact this.subset fun i hi => not_not.2 hi
  have h2 : (⋃ n : ℕ, a ⁻¹' closedBall 0 n) = univ := by
    refine eq_univ_of_forall fun i => mem_iUnion.2 ?_
    obtain ⟨n, hn⟩ := exists_nat_ge ‖a i‖
    exact ⟨n, by simpa using hn⟩
  rw [← countable_univ_iff, ← h2]
  exact countable_iUnion fun n => (h n).countable

theorem eventually_norm_ge (ha : Tendsto a cofinite (cocompact ℂ)) (R : ℝ) :
    ∀ᶠ i in cofinite, R ≤ ‖a i‖ :=
  (tendsto_norm_cocompact_atTop.comp ha).eventually_ge_atTop R

/-- Admissible exponents always exist. -/
theorem exists_isAdmissible (ha : Tendsto a cofinite (cocompact ℂ)) : ∃ p, IsAdmissible a p := by
  have := countable_of_tendsto ha
  obtain ⟨e, he⟩ := exists_injective_nat ι
  refine ⟨e, fun r hr => ?_⟩
  have hs : Summable fun i => (1 / 2 : ℝ) ^ (e i + 1) := by
    have h1 : Summable fun n : ℕ => (1 / 2 : ℝ) ^ (n + 1) :=
      (summable_nat_add_iff 1).2 (summable_geometric_of_lt_one (by norm_num) (by norm_num))
    exact h1.comp_injective he
  refine Summable.of_norm_bounded_eventually hs ?_
  filter_upwards [eventually_norm_ge ha (2 * r)] with i hi
  rw [Real.norm_of_nonneg (by positivity)]
  have h1 : r / ‖a i‖ ≤ 1 / 2 := by rw [div_le_iff₀ (by linarith)]; linarith
  gcongr

variable (ha0 : ∀ i, a i ≠ 0) (ha : Tendsto a cofinite (cocompact ℂ)) (hp : IsAdmissible a p)
include ha hp

theorem hasProd_compact {K : Set ℂ} (hK : IsCompact K) :
    HasProdUniformlyOn (fun i z => E (p i) (z / a i)) (fun z => ∏' i, E (p i) (z / a i)) K := by
  obtain ⟨R, hR0, hR⟩ := hK.isBounded.exists_pos_norm_le
  have h := Summable.hasProdUniformlyOn_one_add (f := fun i z => E (p i) (z / a i) - 1) hK
    ((hp R hR0).mul_left 4) ?_ fun i => ?_
  · simpa using h
  · filter_upwards [eventually_norm_ge ha (2 * R)] with i hi z hz
    have h1 : ‖z / a i‖ ≤ R / ‖a i‖ := by rw [norm_div]; gcongr; exact hR z hz
    have h2 : R / ‖a i‖ ≤ 1 / 2 := by rw [div_le_iff₀ (by linarith)]; linarith
    exact (norm_E_sub_one_le _ (h1.trans h2)).trans (by gcongr)
  · have := (E_differentiable (p i)).continuous
    exact Continuous.continuousOn (by fun_prop)

theorem hasProd : HasProdLocallyUniformlyOn (fun i z => E (p i) (z / a i))
    (fun z => ∏' i, E (p i) (z / a i)) univ :=
  hasProdLocallyUniformlyOn_of_forall_compact isOpen_univ fun _ _ hK => hasProd_compact ha hp hK

theorem differentiable_prod : Differentiable ℂ fun z => ∏' i, E (p i) (z / a i) := by
  rw [← differentiableOn_univ]
  refine (hasProd ha hp).differentiableOn (Eventually.of_forall fun s => ?_) isOpen_univ
  have h : Differentiable ℂ fun z => ∏ i ∈ s, E (p i) (z / a i) := by
    refine Differentiable.fun_finsetProd fun i _ => ?_
    have := E_differentiable (p i)
    fun_prop
  exact h.differentiableOn

theorem multipliable (z : ℂ) : Multipliable fun i => E (p i) (z / a i) :=
  ⟨_, (hasProd ha hp).hasProd (mem_univ z)⟩

theorem prod_ne_zero {z : ℂ} (h : ∀ i, a i ≠ z) (h0 : ∀ i, a i ≠ 0) : ∏' i, E (p i) (z / a i) ≠ 0 := by
  have h1 := tprod_one_add_ne_zero_of_summable (f := fun i => E (p i) (z / a i) - 1)
  simp only [add_sub_cancel] at h1
  refine h1 (fun i => E_ne_zero fun h2 => h i ((div_eq_one_iff_eq (h0 i)).1 h2).symm) ?_
  refine Summable.of_norm_bounded_eventually ((hp (‖z‖ + 1) (by positivity)).mul_left 4) ?_
  filter_upwards [eventually_norm_ge ha (2 * (‖z‖ + 1))] with i hi
  have h1 : ‖z / a i‖ ≤ (‖z‖ + 1) / ‖a i‖ := by rw [norm_div]; gcongr; linarith
  have h2 : (‖z‖ + 1) / ‖a i‖ ≤ 1 / 2 := by
    rw [div_le_iff₀ (by linarith [norm_nonneg z])]; linarith
  rw [norm_norm]
  exact (norm_E_sub_one_le _ (h1.trans h2)).trans (by gcongr)

include ha0

/-- The order of the product at `z` is the number of indices `i` with `a i = z`. -/
theorem order_prod (z : ℂ) :
    analyticOrderAt (fun z => ∏' i, E (p i) (z / a i)) z = (a ⁻¹' {z}).encard := by
  classical
  have hfin : (a ⁻¹' {z}).Finite := by
    have := ha.eventually (isCompact_singleton (x := z)).compl_mem_cocompact
    rw [eventually_cofinite] at this
    exact this.subset fun i hi => not_not.2 hi
  set s := hfin.toFinset with hs
  have hmem {i : ι} : i ∈ s ↔ a i = z := by simp [hs]
  have ha' : Tendsto (fun i : {i // i ∉ s} => a i) cofinite (cocompact ℂ) :=
    ha.comp Subtype.val_injective.tendsto_cofinite
  have hp' : IsAdmissible (fun i : {i // i ∉ s} => a i) (fun i => p i) := fun r hr =>
    (hp r hr).comp_injective Subtype.val_injective
  have e : (fun z => ∏' i, E (p i) (z / a i)) =
      (fun z => ∏ i ∈ s, E (p i) (z / a i)) * fun z => ∏' i : {i // i ∉ s}, E (p i) (z / a i) := by
    ext w
    refine ((Multipliable.tprod_mul_tprod_compl (s := (s : Set ι)) (f := fun i => E (p i) (w / a i))
      ?_ ?_).symm.trans ?_)
    · exact Multipliable.of_finite
    · exact multipliable ha' hp' w
    · rw [Pi.mul_apply]; congr 1
      exact Finset.tprod_subtype' s (fun i => E (p i) (w / a i))
  have han (i : ι) : AnalyticAt ℂ (fun z => E (p i) (z / a i)) z := by
    have := E_differentiable (p i)
    exact Differentiable.analyticAt (by fun_prop) z
  have h1 (i : ι) (hi : a i = z) : analyticOrderAt (fun z => E (p i) (z / a i)) z = 1 := by
    have hz0 : z ≠ 0 := hi ▸ ha0 i
    rw [(han i).analyticOrderAt_eq_one_of_zero_deriv_ne_zero]
    · simp [hi, hz0, E]
    · set u : ℂ → ℂ := fun z => Complex.exp (∑ k ∈ Finset.range (p i), (z / a i) ^ (k + 1) / ((k : ℂ) + 1))
      have hu : DifferentiableAt ℂ u z := by fun_prop
      have h2 : HasDerivAt (fun z => 1 - z / a i) (-(1 / a i)) z := by
        simpa using ((hasDerivAt_id z).div_const (a i)).const_sub 1
      have h3 := (h2.mul hu.hasDerivAt).deriv
      have h4 : (fun z => E (p i) (z / a i)) = (fun z => 1 - z / a i) * u := rfl
      rw [h4, h3, hi, div_self hz0]
      simp [u, hz0]
  have h2 (t : Finset ι) (ht : ∀ i ∈ t, a i = z) :
      analyticOrderAt (fun z => ∏ i ∈ t, E (p i) (z / a i)) z = t.card := by
    induction t using Finset.induction_on with
    | empty => simp [analyticOrderAt_eq_zero]
    | insert i t hi ih =>
      have e2 : (fun z => ∏ i ∈ insert i t, E (p i) (z / a i)) =
          (fun z => E (p i) (z / a i)) * fun z => ∏ i ∈ t, E (p i) (z / a i) := by
        ext w; simp [Finset.prod_insert hi]
      rw [e2, analyticOrderAt_mul (han i) (Finset.analyticAt_fun_prod _ fun j _ => han j),
        h1 i (ht i (by simp)), ih fun j hj => ht j (by simp [hj]), Finset.card_insert_of_notMem hi]
      push_cast; ring
  have h3 : analyticOrderAt (fun z => ∏' i : {i // i ∉ s}, E (p i) (z / a i)) z = 0 := by
    rw [(differentiable_prod ha' hp').analyticAt z |>.analyticOrderAt_eq_zero]
    exact prod_ne_zero ha' hp' (fun i hi => i.2 (hmem.2 hi)) fun i => ha0 i
  rw [e, analyticOrderAt_mul (Finset.analyticAt_fun_prod _ fun j _ => han j)
    ((differentiable_prod ha' hp').analyticAt z), h3, h2 s fun i hi => hmem.1 hi, add_zero,
    hfin.encard_eq_coe_toFinset_card]

end Product

/-- An entire function without zeros is the exponential of an entire function. -/
theorem exists_exp {h : ℂ → ℂ} (hh : Differentiable ℂ h) (h0 : ∀ z, h z ≠ 0) :
    ∃ g : ℂ → ℂ, Differentiable ℂ g ∧ ∀ z, h z = Complex.exp (g z) := by
  have hd : Differentiable ℂ fun z => deriv h z / h z :=
    hh.deriv.div hh h0
  obtain ⟨g, hg0, hg⟩ := hd.isExactOn_univ.with_val_at 0 (Complex.log (h 0))
  have hg' (z : ℂ) := hg z (mem_univ z)
  refine ⟨g, fun z => (hg' z).differentiableAt, fun z => ?_⟩
  have hk (z : ℂ) : HasDerivAt (fun z => h z * Complex.exp (-g z)) 0 z := by
    refine ((hh z).hasDerivAt.mul (hg' z).neg.cexp).congr_deriv ?_
    have := h0 z
    field_simp; ring
  have h1 := is_const_of_deriv_eq_zero (fun z => (hk z).differentiableAt) (fun z => (hk z).deriv) z 0
  simp only [hg0] at h1
  rw [Complex.exp_neg (Complex.log _), Complex.exp_log (h0 0), mul_inv_cancel₀ (h0 0),
    Complex.exp_neg, mul_inv_eq_one₀ (Complex.exp_ne_zero _)] at h1
  exact h1

/-- Two entire functions with the same zeros differ by a factor `exp g`. -/
theorem exists_eq_mul_exp {f Q : ℂ → ℂ} (hf : Differentiable ℂ f) (hQ : Differentiable ℂ Q)
    (h : ∀ z, analyticOrderAt f z = analyticOrderAt Q z) (htop : ∀ z, analyticOrderAt f z ≠ ⊤) :
    ∃ g : ℂ → ℂ, Differentiable ℂ g ∧ ∀ z, f z = Q z * Complex.exp (g z) := by
  have hloc (z₀ : ℂ) : ∃ q : ℂ → ℂ, AnalyticAt ℂ q z₀ ∧ q z₀ ≠ 0 ∧ ∀ᶠ z in 𝓝 z₀, f z = Q z * q z := by
    obtain ⟨F, hF, hF0, hfF⟩ := (hf.analyticAt z₀).analyticOrderAt_ne_top.1 (htop z₀)
    obtain ⟨G, hG, hG0, hQG⟩ := (hQ.analyticAt z₀).analyticOrderAt_ne_top.1 (h z₀ ▸ htop z₀)
    refine ⟨fun z => F z / G z, hF.div hG hG0, div_ne_zero hF0 hG0, ?_⟩
    filter_upwards [hfF, hQG, hG.continuousAt.eventually_ne hG0] with z h1 h2 h3
    have h4 : analyticOrderNatAt f z₀ = analyticOrderNatAt Q z₀ := by simp [analyticOrderNatAt, h]
    rw [h1, h2, h4, smul_eq_mul, smul_eq_mul]
    field_simp
  choose q hq hq0 hqf using hloc
  have hQne (z₀ : ℂ) : ∀ᶠ z in 𝓝[≠] z₀, Q z ≠ 0 :=
    (hQ.analyticAt z₀).eventually_eq_zero_or_eventually_ne_zero.resolve_left fun h1 =>
      htop z₀ (h z₀ ▸ analyticOrderAt_eq_top.2 h1)
  have hE (z₀ : ℂ) : (fun z => q z z) =ᶠ[𝓝 z₀] q z₀ := by
    filter_upwards [hqf z₀, eventually_nhdsWithin_iff.1 (hQne z₀)] with z h1 h2
    rcases eq_or_ne z z₀ with rfl | hne
    · rfl
    · have h3 := (hqf z).self_of_nhds
      rw [h1] at h3
      exact (mul_left_cancel₀ (h2 hne) h3).symm
  obtain ⟨g, hg, hqg⟩ := exists_exp (h := fun z => q z z)
    (fun z => ((hq z).congr (hE z).symm).differentiableAt) fun z => hq0 z
  exact ⟨g, hg, fun z => by rw [← hqg]; exact (hqf z).self_of_nhds⟩

variable {f : ℂ → ℂ}

theorem order_ne_top (hf : Differentiable ℂ f) (hne : ∃ z, f z ≠ 0) (z : ℂ) :
    analyticOrderAt f z ≠ ⊤ := fun h => by
  obtain ⟨w, hw⟩ := hne
  have han : AnalyticOnNhd ℂ f univ := fun z _ => hf.analyticAt z
  exact hw (han.eqOn_zero_of_preconnected_of_eventuallyEq_zero isPreconnected_univ
    (mem_univ z) (analyticOrderAt_eq_top.1 h) (mem_univ w))

/-- The family `a` lists the nonzero zeros of `f`, each repeated according to its multiplicity. -/
def IsZeroList {ι : Type*} (f : ℂ → ℂ) (a : ι → ℂ) : Prop :=
  (∀ i, a i ≠ 0) ∧ ∀ z ≠ 0, (a ⁻¹' {z}).encard = analyticOrderAt f z

theorem IsZeroList.tendsto {ι : Type*} {a : ι → ℂ} (h : IsZeroList f a) (hf : Differentiable ℂ f)
    (hne : ∃ z, f z ≠ 0) : Tendsto a cofinite (cocompact ℂ) := by
  have hz (i : ι) : f (a i) = 0 := by
    have h1 : (a ⁻¹' {a i}).encard ≠ 0 := (encard_pos.2 ⟨i, rfl⟩).ne'
    rw [h.2 _ (h.1 i)] at h1
    exact (hf.analyticAt _).analyticOrderAt_ne_zero.1 h1
  rw [hasBasis_cocompact.tendsto_right_iff]
  intro K hK
  rw [eventually_cofinite]
  have hfin : (K ∩ f ⁻¹' {0}).Finite := by
    by_contra hinf
    obtain ⟨z, -, hz⟩ := Set.Infinite.exists_accPt_of_subset_isCompact hinf hK inter_subset_left
    rw [accPt_iff_frequently_nhdsNE] at hz
    exact order_ne_top hf hne z (analyticOrderAt_eq_top.2
      ((hf.analyticAt z).frequently_zero_iff_eventually_zero.1 (hz.mono fun w hw => hw.2)))
  refine (hfin.biUnion (t := fun z => a ⁻¹' {z} ∩ {i | a i ≠ 0}) fun z _ => ?_).subset fun i hi => ?_
  · by_cases hz0 : z = 0
    · refine finite_empty.subset fun i hi => hi.2 (hi.1.trans hz0)
    · refine Finite.subset (encard_ne_top_iff.1 ?_) inter_subset_left
      rw [h.2 z hz0]; exact order_ne_top hf hne z
  · have hi' : a i ∈ K := not_not.1 hi
    exact mem_biUnion ⟨hi', hz i⟩ ⟨rfl, h.1 i⟩

/-- Every entire function has a list of its nonzero zeros. -/
theorem exists_isZeroList (hf : Differentiable ℂ f) (hne : ∃ z, f z ≠ 0) :
    ∃ (ι : Type) (a : ι → ℂ), IsZeroList f a := by
  refine ⟨Σ z : {z : ℂ // z ≠ 0}, Fin (analyticOrderNatAt f z), fun i => i.1, fun i => i.1.2,
    fun z hz => ?_⟩
  have e : (fun i : Σ z : {z : ℂ // z ≠ 0}, Fin (analyticOrderNatAt f z) => (i.1 : ℂ)) ⁻¹' {z} =
      range (Sigma.mk (β := fun z : {z : ℂ // z ≠ 0} => Fin (analyticOrderNatAt f z)) ⟨z, hz⟩) := by
    ext ⟨⟨w, hw⟩, j⟩
    simp only [mem_preimage, mem_singleton_iff, mem_range]
    constructor
    · rintro rfl; exact ⟨j, rfl⟩
    · rintro ⟨k, hk⟩; exact (congrArg (fun i => (i.1 : ℂ)) hk).symm
  rw [e, ← image_univ, sigma_mk_injective.encard_image, encard_univ]
  simp [Nat.cast_analyticOrderNatAt (order_ne_top hf hne z)]

/-- The factorization with a given list of zeros and given admissible exponents. -/
theorem factorization {ι : Type*} {a : ι → ℂ} {p : ι → ℕ} (hf : Differentiable ℂ f)
    (hne : ∃ z, f z ≠ 0) (ha : IsZeroList f a) (hp : IsAdmissible a p) :
    ∃ g : ℂ → ℂ, Differentiable ℂ g ∧
      HasProdLocallyUniformlyOn (fun i z => E (p i) (z / a i)) (fun z => ∏' i, E (p i) (z / a i)) univ ∧
      ∀ z, f z = z ^ analyticOrderNatAt f 0 * Complex.exp (g z) * ∏' i, E (p i) (z / a i) := by
  have ht := ha.tendsto hf hne
  have hP := differentiable_prod ht hp
  set m := analyticOrderNatAt f 0
  have hm : Differentiable ℂ fun z : ℂ => z ^ m := by fun_prop
  have hord (z : ℂ) : analyticOrderAt f z =
      analyticOrderAt ((fun z => z ^ m) * fun z => ∏' i, E (p i) (z / a i)) z := by
    rw [analyticOrderAt_mul (hm.analyticAt z) (hP.analyticAt z), order_prod ha.1 ht hp]
    have hid : analyticOrderAt (fun z : ℂ => z ^ m) 0 = m := by
      rw [(hm.analyticAt 0).analyticOrderAt_eq_natCast]
      exact ⟨fun _ => 1, analyticAt_const, one_ne_zero, by simp⟩
    rcases eq_or_ne z 0 with rfl | hz
    · have h1 : a ⁻¹' {0} = ∅ := eq_empty_of_forall_notMem fun i hi => ha.1 i hi
      rw [h1, encard_empty, add_zero, hid, Nat.cast_analyticOrderNatAt (order_ne_top hf hne 0)]
    · rw [ha.2 z hz, (hm.analyticAt z).analyticOrderAt_eq_zero.2 (pow_ne_zero _ hz), zero_add]
  obtain ⟨g, hg, hfg⟩ := exists_eq_mul_exp hf (hm.mul hP) hord (order_ne_top hf hne)
  refine ⟨g, hg, hasProd ht hp, fun z => ?_⟩
  rw [hfg, Pi.mul_apply]; ring

/-- Q1330788, **Weierstrass factorization theorem**: let `f` be an entire function that is not identically
zero, with a zero of order `m ≥ 0` at `0`. Then the nonzero zeros of `f` can be listed in a countable
family `a i`, each repeated according to its multiplicity, and there are an entire function `g` and
natural numbers `p i` such that
`f z = z ^ m * exp (g z) * ∏ i, E (p i) (z / a i)` for all `z`, where the product of the elementary factors
`E p z = (1 - z) exp (z + z² / 2 + … + z ^ p / p)` converges locally uniformly on `ℂ`. -/
theorem weierstrass_factorization (hf : Differentiable ℂ f) (hne : ∃ z, f z ≠ 0) :
    ∃ (ι : Type) (_ : Countable ι) (a : ι → ℂ) (p : ι → ℕ) (g : ℂ → ℂ), IsZeroList f a ∧
      Differentiable ℂ g ∧
      HasProdLocallyUniformlyOn (fun i z => E (p i) (z / a i)) (fun z => ∏' i, E (p i) (z / a i)) univ ∧
      ∀ z, f z = z ^ analyticOrderNatAt f 0 * Complex.exp (g z) * ∏' i, E (p i) (z / a i) := by
  obtain ⟨ι, a, ha⟩ := exists_isZeroList hf hne
  have ht := ha.tendsto hf hne
  obtain ⟨p, hp⟩ := exists_isAdmissible ht
  obtain ⟨g, hg⟩ := factorization hf hne ha hp
  exact ⟨ι, countable_of_tendsto ht, a, p, g, ha, hg⟩

/-- Q1330788, existence part (**Weierstrass**): if the points `a i ≠ 0` have no accumulation point in the
plane (each compact set contains `a i` for only finitely many `i`) and `m` is a natural number, there is an
entire function which vanishes exactly at the `a i`, with the multiplicity with which the point occurs in
the family, and to order `m` at `0`. -/
theorem exists_entire_with_zeros {ι : Type*} {a : ι → ℂ} (ha0 : ∀ i, a i ≠ 0)
    (ha : Tendsto a cofinite (cocompact ℂ)) (m : ℕ) :
    ∃ f : ℂ → ℂ, Differentiable ℂ f ∧ analyticOrderAt f 0 = m ∧
      ∀ z ≠ 0, analyticOrderAt f z = (a ⁻¹' {z}).encard := by
  obtain ⟨p, hp⟩ := exists_isAdmissible ha
  have hP := differentiable_prod ha hp
  have hm : Differentiable ℂ fun z : ℂ => z ^ m := by fun_prop
  refine ⟨(fun z => z ^ m) * fun z => ∏' i, E (p i) (z / a i), hm.mul hP, ?_, fun z hz => ?_⟩
  · have hid : analyticOrderAt (fun z : ℂ => z ^ m) 0 = m := by
      rw [(hm.analyticAt 0).analyticOrderAt_eq_natCast]
      exact ⟨fun _ => 1, analyticAt_const, one_ne_zero, by simp⟩
    have h1 : a ⁻¹' {0} = ∅ := eq_empty_of_forall_notMem fun i hi => ha0 i hi
    rw [analyticOrderAt_mul (hm.analyticAt 0) (hP.analyticAt 0), order_prod ha0 ha hp, h1, encard_empty,
      add_zero, hid]
  · rw [analyticOrderAt_mul (hm.analyticAt z) (hP.analyticAt z), order_prod ha0 ha hp,
      (hm.analyticAt z).analyticOrderAt_eq_zero.2 (pow_ne_zero _ hz), zero_add]

end Thousand.Weierstrass
