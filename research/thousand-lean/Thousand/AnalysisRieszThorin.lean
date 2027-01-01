import Mathlib.Analysis.Complex.Hadamard
import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv
import Mathlib.MeasureTheory.Function.SimpleFuncDenseLp
import Mathlib.MeasureTheory.Function.ConvergenceInMeasure
import Mathlib.MeasureTheory.Function.LpSpace.Complete
import Mathlib.MeasureTheory.Integral.DominatedConvergence

/-! # The Riesz–Thorin interpolation theorem

The proof is Thorin's: analytic families of functions, the three lines theorem of Hadamard, and the
duality of `L^q` and `L^q'`. -/

open MeasureTheory Filter Topology Set Complex
open scoped ENNReal NNReal

namespace Thousand.RieszThorin

variable {α β : Type*} [MeasurableSpace α] [MeasurableSpace β] {μ : Measure α} {ν : Measure β}

/-- The reciprocal `1 / p` as a real number, with `1 / ∞ = 0`. -/
noncomputable def rec (p : ℝ≥0∞) : ℝ := (p⁻¹).toReal

lemma rec_nonneg (p : ℝ≥0∞) : 0 ≤ rec p := ENNReal.toReal_nonneg

lemma rec_eq {p : ℝ≥0∞} : rec p = (p.toReal)⁻¹ := ENNReal.toReal_inv p

lemma memLp_of {F : Type*} [NormedAddCommGroup F] {f : α → F} {p : ℝ≥0∞} (hp : 1 ≤ p)
    (h : eLpNorm f p μ < ∞) : MemLp f p μ := by
  have h1 := aestronglyMeasurable_of_eLpNorm_lt_top h
  have h2 : p ≠ 0 := (zero_lt_one.trans_le hp).ne'
  rw [MemLp, inhmgELpNorm]
  simp only [h1, if_true, h2, if_false, not_lt.2 hp]
  exact h

lemma enorm_coe (r : ℝ≥0) : ‖(r : ℝ)‖ₑ = r := by simp

lemma lintegral_le_one {F : Type*} [NormedAddCommGroup F] {f : α → F} {p : ℝ≥0∞} (hp0 : p ≠ 0)
    (hp : p ≠ ∞) (h : eLpNorm f p μ ≤ 1) : ∫⁻ x, ‖f x‖ₑ ^ p.toReal ∂μ ≤ 1 := by
  have h1 := aestronglyMeasurable_of_eLpNorm_lt_top (h.trans_lt ENNReal.one_lt_top)
  have hpos := ENNReal.toReal_pos hp0 hp
  rw [eLpNorm_eq_lintegral_rpow_eNorm_toReal hp0 hp h1] at h
  have := ENNReal.rpow_le_rpow h hpos.le
  rwa [← ENNReal.rpow_mul, one_div, inv_mul_cancel₀ hpos.ne', ENNReal.rpow_one, ENNReal.one_rpow] at this

/-- If `|g| ≤ |f| ^ ((1/r) / (1/p))` on the support of `f` and `g = 0` off it, then `‖f‖_p ≤ 1` gives
`‖g‖_r ≤ 1`. -/
lemma eLpNorm_le_one {F G : Type*} [NormedAddCommGroup F] [NormedAddCommGroup G] {f : α → F} {g : α → G}
    {p r : ℝ≥0∞} (hp0 : p ≠ 0) (hp : p ≠ ∞) (hr0 : r ≠ 0) (hg : AEStronglyMeasurable g μ)
    (h0 : ∀ x, f x = 0 → g x = 0) (h : ∀ x, f x ≠ 0 → ‖g x‖ₑ ≤ ‖f x‖ₑ ^ (rec r / rec p))
    (hf : eLpNorm f p μ ≤ 1) : eLpNorm g r μ ≤ 1 := by
  by_cases hr : r = ∞
  · subst hr
    have hbd : ∀ x, ‖g x‖ₑ ≤ 1 := fun x => by
      by_cases hx : f x = 0
      · rw [h0 x hx]; simp
      · simpa [rec] using h x hx
    refine (eLpNorm_le_of_ae_eNorm_bound hg (Eventually.of_forall hbd)).trans ?_
    simp
  have hrpos := ENNReal.toReal_pos hr0 hr
  rw [eLpNorm_eq_lintegral_rpow_eNorm_toReal hr0 hr hg]
  refine ENNReal.rpow_le_one ((lintegral_mono fun x => ?_).trans (lintegral_le_one hp0 hp hf))
    (by positivity)
  by_cases hx : f x = 0
  · rw [h0 x hx]; simp [hrpos]
  · refine (ENNReal.rpow_le_rpow (h x hx) hrpos.le).trans_eq ?_
    rw [← ENNReal.rpow_mul, rec_eq, rec_eq]
    congr 1
    field_simp

/-! ## Duality -/

/-- Reduction to nonnegative simple functions. -/
lemma dual_nonneg {h : β → ℂ} (hh : StronglyMeasurable h) {q : ℝ≥0∞} {C : ℝ}
    (hint : ∀ S, MeasurableSet S → ν S < ∞ → IntegrableOn h S ν)
    (H : ∀ g : SimpleFunc β ℂ, ν (Function.support g) < ∞ → eLpNorm g q ν ≤ 1 → ‖∫ x, h x * g x ∂ν‖ ≤ C)
    (w : SimpleFunc β ℝ≥0) (hw : ν (Function.support w) < ∞)
    (hw1 : eLpNorm (fun x => (w x : ℝ)) q ν ≤ 1) : ∫⁻ x, ‖h x‖ₑ * w x ∂ν ≤ ENNReal.ofReal C := by
  let σ : β → ℂ := fun x => (starRingEnd ℂ) (h x) / ‖h x‖
  have hσ : StronglyMeasurable σ := by
    have h1 : Measurable h := hh.measurable
    have : Measurable σ := by
      change Measurable fun x => (starRingEnd ℂ) (h x) / (‖h x‖ : ℂ)
      fun_prop
    exact this.stronglyMeasurable
  have hσ1 : ∀ x, ‖σ x‖ ≤ 1 := fun x => by
    simp only [σ, norm_div, RCLike.norm_conj, Complex.norm_real, norm_norm]
    exact div_self_le_one _
  have hhσ : ∀ x, h x * σ x = ‖h x‖ := fun x => by
    by_cases hx : h x = 0
    · simp [hx]
    · have : (‖h x‖ : ℂ) ≠ 0 := by simpa using hx
      simp only [σ]
      rw [← mul_div_assoc, Complex.mul_conj, Complex.normSq_eq_norm_sq]
      push_cast; field_simp
  let wc : SimpleFunc β ℂ := w.map fun a : ℝ≥0 => ((a : ℝ) : ℂ)
  let g : ℕ → SimpleFunc β ℂ := fun n => hσ.approxBounded 1 n * wc
  have hg : ∀ n x, g n x = hσ.approxBounded 1 n x * (w x : ℝ) := fun n x => rfl
  have hgn : ∀ n x, ‖g n x‖ ≤ ‖(w x : ℝ)‖ := fun n x => by
    rw [hg, norm_mul, Complex.norm_real]
    exact mul_le_of_le_one_left (norm_nonneg _) (hσ.norm_approxBounded_le zero_le_one n x)
  have hbd : ∀ n, ‖∫ x, h x * g n x ∂ν‖ ≤ C := fun n => by
    refine H (g n) ((measure_mono fun x hx => ?_).trans_lt hw) ?_
    · intro hx0
      have := hgn n x
      rw [show w x = 0 from hx0] at this
      exact hx (by simpa using this)
    · exact (eLpNorm_mono (g n).aestronglyMeasurable (hgn n)).trans hw1
  have hwint : Integrable (fun x => ‖h x‖ * (w x : ℝ)) ν := by
    have hS : MeasurableSet (Function.support w) := w.measurableSet_support
    obtain ⟨B, hB⟩ := (w.map fun a : ℝ≥0 => (a : ℝ)).exists_forall_norm_le
    have h1 : IntegrableOn (fun x => ‖h x‖ * (w x : ℝ)) (Function.support w) ν := by
      refine (hint _ hS hw).norm.mul_bdd (c := B) ?_ (Eventually.of_forall fun x => ?_)
      · exact (w.map fun a : ℝ≥0 => (a : ℝ)).aestronglyMeasurable
      · simpa using hB x
    refine (integrableOn_iff_integrable_of_support_subset fun x hx => ?_).1 h1
    intro hx0
    exact hx (by simp [show w x = 0 from hx0])
  have hlim : Tendsto (fun n => ∫ x, h x * g n x ∂ν) atTop (𝓝 (∫ x, ((‖h x‖ * (w x : ℝ) : ℝ) : ℂ) ∂ν)) := by
    refine tendsto_integral_of_dominated_convergence (fun x => ‖h x‖ * (w x : ℝ))
      (fun n => (hh.mul (g n).stronglyMeasurable).aestronglyMeasurable) hwint
      (fun n => Eventually.of_forall fun x => ?_) (Eventually.of_forall fun x => ?_)
    · rw [norm_mul]
      refine mul_le_mul_of_nonneg_left ((hgn n x).trans_eq ?_) (norm_nonneg _)
      simp
    · have h1 := (hσ.tendsto_approxBounded_of_norm_le (hσ1 x)).mul_const ((w x : ℝ) : ℂ)
      have h2 := h1.const_mul (h x)
      rw [← mul_assoc, hhσ] at h2
      simpa [hg] using h2
  have h1 := le_of_tendsto hlim.norm (Eventually.of_forall hbd)
  rw [show ∫ x, ((‖h x‖ * (w x : ℝ) : ℝ) : ℂ) ∂ν = ((∫ x, ‖h x‖ * (w x : ℝ) ∂ν : ℝ) : ℂ) from integral_ofReal,
    Complex.norm_real, Real.norm_of_nonneg (integral_nonneg fun x => by positivity)] at h1
  calc ∫⁻ x, ‖h x‖ₑ * w x ∂ν = ∫⁻ x, ENNReal.ofReal (‖h x‖ * (w x : ℝ)) ∂ν := by
        refine lintegral_congr fun x => ?_
        rw [ENNReal.ofReal_mul (norm_nonneg _), ofReal_norm, ENNReal.ofReal_coe_nnreal]
    _ = ENNReal.ofReal (∫ x, ‖h x‖ * (w x : ℝ) ∂ν) :=
        (ofReal_integral_eq_lintegral_ofReal hwint (Eventually.of_forall fun x => by positivity)).symm
    _ ≤ _ := ENNReal.ofReal_le_ofReal h1

/-- The converse of the Hölder inequality. -/
lemma dual_bound [SigmaFinite ν] {h : β → ℂ} (hh : StronglyMeasurable h) {q q' : ℝ≥0∞} (hq1 : 1 ≤ q)
    (hq' : q' ≠ 0) (hqq : rec q' = 1 - rec q) {C : ℝ≥0∞}
    (H : ∀ w : SimpleFunc β ℝ≥0, ν (Function.support w) < ∞ → eLpNorm (fun x => (w x : ℝ)) q' ν ≤ 1 →
      ∫⁻ x, ‖h x‖ₑ * w x ∂ν ≤ C) : eLpNorm h q ν ≤ C := by
  have hq0 : q ≠ 0 := (zero_lt_one.trans_le hq1).ne'
  by_cases hq : q = ∞
  · subst hq
    have hq1' : q' = 1 := by
      have : rec q' = 1 := by rw [hqq]; simp [rec]
      have h2 := (ENNReal.toReal_eq_one_iff _).1 this
      simpa using h2
    subst hq1'
    rw [eLpNorm_exponent_top hh.aestronglyMeasurable]
    by_contra hlt
    rw [not_le] at hlt
    obtain ⟨c, hc, hc'⟩ := exists_between hlt
    have hpos : 0 < ν {x | c < ‖h x‖ₑ} := by
      rw [pos_iff_ne_zero]; intro h0
      refine absurd (essSup_le_of_ae_le c ?_) (not_le.2 hc')
      rw [Filter.EventuallyLE, ae_iff]; simpa using h0
    obtain ⟨S, hS, hSs, hS0, hSt⟩ := Measure.exists_subset_measure_lt_top
      (measurableSet_lt measurable_const hh.enorm) hpos
    have hv0 : (ν S).toNNReal ≠ 0 := by
      rw [Ne, ENNReal.toNNReal_eq_zero_iff]; exact not_or.2 ⟨hS0.ne', hSt.ne⟩
    have hv : ((ν S).toNNReal : ℝ≥0∞) = ν S := ENNReal.coe_toNNReal hSt.ne
    let w : SimpleFunc β ℝ≥0 := SimpleFunc.piecewise S hS (SimpleFunc.const β ((ν S).toNNReal)⁻¹) 0
    have hwx : ∀ x, w x = S.indicator (fun _ => ((ν S).toNNReal)⁻¹) x := fun x => by
      simp [w, SimpleFunc.coe_piecewise, Set.indicator, Set.piecewise]
    have hwe : ∀ x, (w x : ℝ≥0∞) = S.indicator (fun _ => (ν S)⁻¹) x := fun x => by
      rw [hwx]; by_cases hx : x ∈ S
      · rw [indicator_of_mem hx, indicator_of_mem hx, ENNReal.coe_inv hv0, hv]
      · rw [indicator_of_notMem hx, indicator_of_notMem hx, ENNReal.coe_zero]
    have h1 := H w ((measure_mono fun x hx => ?_).trans_lt hSt) ?_
    · refine absurd (hc.trans_le ?_) (not_lt.2 h1)
      calc c = ∫⁻ x in S, c * (ν S)⁻¹ ∂ν := by
            rw [lintegral_const, Measure.restrict_apply MeasurableSet.univ, univ_inter, mul_assoc,
              ENNReal.inv_mul_cancel hS0.ne' hSt.ne, mul_one]
        _ ≤ ∫⁻ x in S, ‖h x‖ₑ * (ν S)⁻¹ ∂ν := setLIntegral_mono' hS fun x hx => by
            gcongr; exact (hSs hx).le
        _ = ∫⁻ x, ‖h x‖ₑ * w x ∂ν := by
            rw [← lintegral_indicator hS]
            refine lintegral_congr fun x => ?_
            rw [hwe]; by_cases hx : x ∈ S <;> simp [hx]
    · by_contra hxS
      exact hx (by change w x = 0; rw [hwx, indicator_of_notMem hxS])
    · rw [eLpNorm_one_eq_lintegral_eNorm (f := fun x => (w x : ℝ)) (w.map fun a : ℝ≥0 => (a : ℝ)).aestronglyMeasurable]
      have : ∀ x, ‖(w x : ℝ)‖ₑ = S.indicator (fun _ => (ν S)⁻¹) x := fun x => by
        rw [← hwe]; simp
      simp_rw [this]
      rw [lintegral_indicator hS, lintegral_const, Measure.restrict_apply MeasurableSet.univ, univ_inter,
        ENNReal.inv_mul_cancel hS0.ne' hSt.ne]
  · have hqpos := ENNReal.toReal_pos hq0 hq
    have hqr : 1 ≤ q.toReal := by
      rw [← ENNReal.toReal_one]; exact (ENNReal.toReal_le_toReal ENNReal.one_ne_top hq).2 hq1
    rw [eLpNorm_eq_lintegral_rpow_eNorm_toReal hq0 hq hh.aestronglyMeasurable, one_div,
      ENNReal.rpow_inv_le_iff hqpos]
    refine le_of_forall_lt fun L hL => ?_
    have h1 : ∀ x, ‖h x‖ₑ ^ q.toReal = ((‖h x‖₊ ^ q.toReal : ℝ≥0) : ℝ≥0∞) := fun x => by
      rw [enorm_eq_nnnorm, ENNReal.coe_rpow_of_nonneg _ hqpos.le]
    simp_rw [h1] at hL
    obtain ⟨φ, hφ, hφt, hLφ⟩ := exists_lt_lintegral_simpleFunc_of_lt_lintegral hL
    refine hLφ.trans_le ?_
    set N := ∫⁻ x, (φ x : ℝ≥0∞) ∂ν with hN
    by_cases hN0 : N = 0
    · rw [hN0]; exact zero_le
    have hNt : N ≠ ∞ := hφt.ne
    let n := N.toNNReal
    have hn : (n : ℝ≥0∞) = N := ENNReal.coe_toNNReal hNt
    have hn0 : n ≠ 0 := by
      intro h0; rw [h0] at hn; exact hN0 (by simpa using hn.symm)
    -- the normalised function and the dual weight
    let ψ : SimpleFunc β ℝ≥0 := φ.map fun a => (n⁻¹ * a) ^ (q.toReal)⁻¹
    let w : SimpleFunc β ℝ≥0 := φ.map fun a => if a = 0 then 0 else (n⁻¹ * a) ^ (1 - (q.toReal)⁻¹)
    have hsupp : ν (Function.support w) < ∞ := by
      have h2 : ν (Function.support φ) < ∞ := by
        have := (SimpleFunc.memLp_iff_finMeasSupp (p := 1) (f := φ.map fun a : ℝ≥0 => (a : ℝ)) (μ := ν)
          ENNReal.one_ne_top).1 (memLp_of le_rfl (by
            rw [eLpNorm_one_eq_lintegral_eNorm (φ.map fun a : ℝ≥0 => (a : ℝ)).aestronglyMeasurable]
            simpa using hφt))
        rw [SimpleFunc.finMeasSupp_iff_support] at this
        refine (measure_mono fun x hx => ?_).trans_lt this
        simpa using hx
      refine (measure_mono fun x hx => ?_).trans_lt h2
      intro h0
      exact hx (by simp [w, show φ x = 0 from h0])
    have hψ1 : ∫⁻ x, ((ψ x ^ q.toReal : ℝ≥0) : ℝ≥0∞) ∂ν = 1 := by
      have : ∀ x, ((ψ x ^ q.toReal : ℝ≥0) : ℝ≥0∞) = N⁻¹ * φ x := fun x => by
        change ((((n⁻¹ * φ x) ^ (q.toReal)⁻¹) ^ q.toReal : ℝ≥0) : ℝ≥0∞) = _
        rw [← NNReal.rpow_mul, inv_mul_cancel₀ hqpos.ne', NNReal.rpow_one, ENNReal.coe_mul,
          ENNReal.coe_inv hn0, hn]
      simp_rw [this]
      rw [lintegral_const_mul' _ _ (ENNReal.inv_ne_top.2 hN0), ENNReal.inv_mul_cancel hN0 hNt]
    have hψ0 : ∀ x, ψ x = 0 ↔ φ x = 0 := fun x => by
      change (n⁻¹ * φ x) ^ (q.toReal)⁻¹ = 0 ↔ _
      rw [NNReal.rpow_eq_zero (by positivity)]
      simp [hn0]
    have hψn : eLpNorm (fun x => (ψ x : ℝ)) q ν ≤ 1 := by
      rw [eLpNorm_eq_lintegral_rpow_eNorm_toReal (f := fun x => (ψ x : ℝ)) hq0 hq (ψ.map fun a : ℝ≥0 => (a : ℝ)).aestronglyMeasurable]
      refine ENNReal.rpow_le_one (le_of_eq ?_) (by positivity)
      rw [← hψ1]
      refine lintegral_congr fun x => ?_
      rw [ENNReal.coe_rpow_of_nonneg _ hqpos.le]; simp
    have hw1 : eLpNorm (fun x => (w x : ℝ)) q' ν ≤ 1 := by
      refine eLpNorm_le_one hq0 hq hq' (w.map fun a : ℝ≥0 => (a : ℝ)).aestronglyMeasurable (fun x hx => ?_)
        (fun x hx => ?_) hψn
      · have : φ x = 0 := (hψ0 x).1 (by exact_mod_cast hx)
        simp [w, this]
      · have : φ x ≠ 0 := fun h0 => hx (by exact_mod_cast (hψ0 x).2 h0)
        have h3 : w x = ψ x ^ (rec q' / rec q) := by
          change (if φ x = 0 then 0 else _) = ((n⁻¹ * φ x) ^ (q.toReal)⁻¹) ^ (rec q' / rec q)
          rw [if_neg this, ← NNReal.rpow_mul, hqq, rec_eq]
          congr 1; field_simp
        have h4 : 0 ≤ rec q' / rec q := div_nonneg (rec_nonneg _) (rec_nonneg _)
        rw [h3, enorm_coe, enorm_coe, ← ENNReal.coe_rpow_of_nonneg _ h4]
    have h2 := H w hsupp hw1
    have h3 : N ^ (q.toReal)⁻¹ ≤ C := by
      refine le_trans ?_ h2
      have h4 : ∀ x, N ^ (q.toReal)⁻¹ * ((ψ x ^ q.toReal : ℝ≥0) : ℝ≥0∞) ≤ ‖h x‖ₑ * w x := fun x => by
        have hqi : 0 ≤ (q.toReal)⁻¹ := by positivity
        by_cases h0 : φ x = 0
        · rw [(hψ0 x).2 h0]; simp [hqpos.ne']
        · have h5 : n ^ (q.toReal)⁻¹ * ψ x ≤ ‖h x‖₊ := by
            change n ^ (q.toReal)⁻¹ * (n⁻¹ * φ x) ^ (q.toReal)⁻¹ ≤ _
            rw [← NNReal.mul_rpow, mul_inv_cancel_left₀ hn0]
            refine (NNReal.rpow_le_rpow (hφ x) hqi).trans_eq ?_
            rw [← NNReal.rpow_mul, mul_inv_cancel₀ hqpos.ne', NNReal.rpow_one]
          have h6 : ψ x ^ q.toReal = ψ x * w x := by
            change ((n⁻¹ * φ x) ^ (q.toReal)⁻¹) ^ q.toReal = (n⁻¹ * φ x) ^ (q.toReal)⁻¹ *
              (if φ x = 0 then 0 else (n⁻¹ * φ x) ^ (1 - (q.toReal)⁻¹))
            have h7 : n⁻¹ * φ x ≠ 0 := mul_ne_zero (inv_ne_zero hn0) h0
            rw [if_neg h0, ← NNReal.rpow_add h7, ← NNReal.rpow_mul, inv_mul_cancel₀ hqpos.ne',
              add_sub_cancel]
          rw [← hn, ← ENNReal.coe_rpow_of_nonneg _ hqi, h6, enorm_eq_nnnorm, ← ENNReal.coe_mul,
            ← ENNReal.coe_mul, ENNReal.coe_le_coe, ← mul_assoc]
          gcongr
      calc N ^ (q.toReal)⁻¹ = ∫⁻ x, N ^ (q.toReal)⁻¹ * ((ψ x ^ q.toReal : ℝ≥0) : ℝ≥0∞) ∂ν := by
            rw [lintegral_const_mul' _ _ (ENNReal.rpow_ne_top_of_nonneg (by positivity) hNt), hψ1, mul_one]
        _ ≤ _ := lintegral_mono h4
    exact (ENNReal.rpow_inv_le_iff hqpos).1 h3

/-! ## Analytic families -/

/-- `f` is the value at `θ` of an analytic family of functions whose norms are at most one in `L^p₀` on the
line `re z = 0` and in `L^p₁` on the line `re z = 1`. -/
def Fam (μ : Measure α) (p₀ p₁ : ℝ≥0∞) (θ : ℝ) (f : α → ℂ) : Prop :=
  ∃ (J : Finset ℂ) (c : ℂ → ℂ → ℂ) (φ : ℂ → α → ℂ), (∀ j ∈ J, MemLp (φ j) p₀ μ ∧ MemLp (φ j) p₁ μ) ∧
    (∀ j, Differentiable ℂ (c j)) ∧ (∀ j, ∃ B, ∀ z : ℂ, 0 ≤ z.re → z.re ≤ 1 → ‖c j z‖ ≤ B) ∧
    f = ∑ j ∈ J, c j θ • φ j ∧
    (∀ z : ℂ, z.re = 0 → eLpNorm (∑ j ∈ J, c j z • φ j) p₀ μ ≤ 1) ∧
    ∀ z : ℂ, z.re = 1 → eLpNorm (∑ j ∈ J, c j z • φ j) p₁ μ ≤ 1

lemma fam_const {p₀ p₁ : ℝ≥0∞} (h₀ : 1 ≤ p₀) (h₁ : 1 ≤ p₁) (θ : ℝ) {f : α → ℂ}
    (hf₀ : eLpNorm f p₀ μ ≤ 1) (hf₁ : eLpNorm f p₁ μ ≤ 1) : Fam μ p₀ p₁ θ f :=
  ⟨{0}, fun _ _ => 1, fun _ => f,
    fun _ _ => ⟨memLp_of h₀ (hf₀.trans_lt ENNReal.one_lt_top), memLp_of h₁ (hf₁.trans_lt ENNReal.one_lt_top)⟩,
    fun _ => differentiable_const _, fun _ => ⟨1, fun _ _ _ => by simp⟩, by simp, by simpa using fun _ _ => hf₀,
    by simpa using fun _ _ => hf₁⟩

/-- Thorin's family `|f|^(p((1-z)/p₀ + z/p₁)) sgn f` for a simple function `f`. -/
lemma fam_simple {p p₀ p₁ : ℝ≥0∞} (hp0 : p ≠ 0) (hp : p ≠ ∞) (h₀ : 1 ≤ p₀) (h₁ : 1 ≤ p₁) {θ : ℝ}
    (hθ : rec p = (1 - θ) * rec p₀ + θ * rec p₁) (f : SimpleFunc α ℂ) (hfm : MemLp f p μ)
    (hf : eLpNorm f p μ ≤ 1) : Fam μ p₀ p₁ θ f := by
  have hrp : 0 < rec p := by
    rw [rec_eq]; exact inv_pos.2 (ENNReal.toReal_pos hp0 hp)
  let e : ℂ → ℂ := fun z => (rec p₀ * (1 - z) + rec p₁ * z) / rec p
  let c : ℂ → ℂ → ℂ := fun v z => v / ‖v‖ * Complex.exp (Real.log ‖v‖ * e z)
  let φ : ℂ → α → ℂ := fun v => (f ⁻¹' {v}).indicator 1
  let J := f.range.filter fun v => v ≠ 0
  have hsum : ∀ z x, (∑ v ∈ J, c v z • φ v) x = if f x = 0 then 0 else c (f x) z := by
    intro z x
    rw [Finset.sum_apply]
    have h1 : ∀ v, (c v z • φ v) x = if f x = v then c v z else 0 := fun v => by
      simp [φ, Set.indicator, eq_comm]
    simp_rw [h1, Finset.sum_ite_eq]
    by_cases hx : f x = 0
    · simp [J, hx]
    · rw [if_pos (Finset.mem_filter.2 ⟨f.mem_range_self x, hx⟩), if_neg hx]
  have hnorm : ∀ v z, v ≠ 0 → ‖c v z‖ = ‖v‖ ^ ((rec p₀ * (1 - z.re) + rec p₁ * z.re) / rec p) := by
    intro v z hv
    have hv' : 0 < ‖v‖ := norm_pos_iff.2 hv
    have h1 : ((Real.log ‖v‖ : ℂ) * e z).re =
        Real.log ‖v‖ * ((rec p₀ * (1 - z.re) + rec p₁ * z.re) / rec p) := by
      rw [Complex.re_ofReal_mul]
      congr 1
      change ((_ : ℂ) / (rec p : ℂ)).re = _
      rw [Complex.div_ofReal_re]
      simp
    simp only [c]
    rw [norm_mul, norm_div, Complex.norm_real, norm_norm, div_self hv'.ne', one_mul, Complex.norm_exp, h1,
      Real.rpow_def_of_pos hv']
  have hφm : ∀ v, MeasurableSet (f ⁻¹' {v}) := fun v => f.measurableSet_preimage _
  have hedge : ∀ r : ℝ≥0∞, r ≠ 0 → ∀ z : ℂ, rec p₀ * (1 - z.re) + rec p₁ * z.re = rec r →
      eLpNorm (∑ j ∈ J, c j z • φ j) r μ ≤ 1 := by
    intro r hr z hz
    refine eLpNorm_le_one hp0 hp hr ?_ (fun x hx => ?_) (fun x hx => ?_) hf
    · refine Finset.aestronglyMeasurable_sum _ fun v _ => ?_
      exact ((stronglyMeasurable_one.indicator (hφm v)).const_smul _).aestronglyMeasurable
    · rw [hsum, if_pos hx]
    · rw [hsum, if_neg hx, ← ofReal_norm, hnorm _ _ hx, hz,
        ← ENNReal.ofReal_rpow_of_pos (norm_pos_iff.2 hx), ofReal_norm]
  have hφmem : ∀ v ∈ J, ∀ r : ℝ≥0∞, MemLp (φ v) r μ := fun v hv r =>
    memLp_indicator_const r (hφm v).nullMeasurableSet (1 : ℂ)
      (Or.inr (SimpleFunc.measure_preimage_lt_top_of_memLp hp f hfm v (Finset.mem_filter.1 hv).2).ne)
  refine ⟨J, c, φ, fun v hv => ⟨hφmem v hv _, hφmem v hv _⟩, fun v => ?_, fun v => ?_, ?_, fun z hz => ?_,
    fun z hz => ?_⟩
  · simp only [c, e]; fun_prop
  · by_cases hv : v = 0
    · exact ⟨0, fun z _ _ => by simp [c, hv]⟩
    · refine ⟨Real.exp (|Real.log ‖v‖| * ((rec p₀ + rec p₁) / rec p)), fun z h0 h1 => ?_⟩
      rw [hnorm v z hv, Real.rpow_def_of_pos (norm_pos_iff.2 hv)]
      have a0 := rec_nonneg p₀
      have a1 := rec_nonneg p₁
      have h2 : 0 ≤ (rec p₀ * (1 - z.re) + rec p₁ * z.re) / rec p :=
        div_nonneg (add_nonneg (mul_nonneg a0 (by linarith)) (mul_nonneg a1 h0)) hrp.le
      refine Real.exp_le_exp.2 ((mul_le_mul_of_nonneg_right (le_abs_self _) h2).trans
        (mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)))
      gcongr
      · nlinarith
      · nlinarith
  · ext x
    rw [hsum]
    by_cases hx : f x = 0
    · rw [if_pos hx, hx]
    · have he : e θ = 1 := by
        simp only [e]
        rw [div_eq_one_iff_eq (by exact_mod_cast hrp.ne'), hθ]
        push_cast; ring
      have hx' : (‖f x‖ : ℂ) ≠ 0 := by simpa using hx
      simp only [c]
      rw [if_neg hx, he, mul_one, ← Complex.ofReal_exp, Real.exp_log (norm_pos_iff.2 hx),
        div_mul_cancel₀ _ hx']
  · exact hedge p₀ (zero_lt_one.trans_le h₀).ne' z (by rw [hz]; ring)
  · exact hedge p₁ (zero_lt_one.trans_le h₁).ne' z (by rw [hz]; ring)

/-! ## The operator -/

/-- `f` belongs to `L^p₀(μ) + L^p₁(μ)`. -/
def InSum (μ : Measure α) (p₀ p₁ : ℝ≥0∞) (f : α → ℂ) : Prop :=
  ∃ f₀ f₁, MemLp f₀ p₀ μ ∧ MemLp f₁ p₁ μ ∧ f = f₀ + f₁

/-- `T` is a linear operator defined on `L^p₀(μ) + L^p₁(μ)`, acting on functions, where the values are
determined up to null sets, and it maps `L^p₀(μ)` to `L^q₀(ν)` with norm at most `M₀` and `L^p₁(μ)` to
`L^q₁(ν)` with norm at most `M₁`. That `T f` is measurable is not a separate field: `eLpNorm` is `∞` for functions
which are not almost everywhere strongly measurable, so it follows from the bounds. -/
structure IsBoundedPair (μ : Measure α) (ν : Measure β) (p₀ p₁ q₀ q₁ : ℝ≥0∞) (M₀ M₁ : ℝ≥0)
    (T : (α → ℂ) → β → ℂ) : Prop where
  add : ∀ f g, InSum μ p₀ p₁ f → InSum μ p₀ p₁ g → T (f + g) =ᵐ[ν] T f + T g
  smul : ∀ (c : ℂ) f, InSum μ p₀ p₁ f → T (c • f) =ᵐ[ν] c • T f
  bound₀ : ∀ f, MemLp f p₀ μ → eLpNorm (T f) q₀ ν ≤ M₀ * eLpNorm f p₀ μ
  bound₁ : ∀ f, MemLp f p₁ μ → eLpNorm (T f) q₁ ν ≤ M₁ * eLpNorm f p₁ μ

section Operator

variable {p₀ p₁ q₀ q₁ : ℝ≥0∞} {M₀ M₁ : ℝ≥0} {T : (α → ℂ) → β → ℂ}

lemma InSum.of₀ {f : α → ℂ} (h : MemLp f p₀ μ) : InSum μ p₀ p₁ f := ⟨f, 0, h, MemLp.zero, by simp⟩

lemma InSum.of₁ {f : α → ℂ} (h : MemLp f p₁ μ) : InSum μ p₀ p₁ f := ⟨0, f, MemLp.zero, h, by simp⟩

lemma map_zero' (hT : IsBoundedPair μ ν p₀ p₁ q₀ q₁ M₀ M₁ T) : T 0 =ᵐ[ν] 0 := by
  have := hT.smul 0 0 (InSum.of₀ MemLp.zero)
  rw [zero_smul] at this
  simpa using this

lemma map_sum (hT : IsBoundedPair μ ν p₀ p₁ q₀ q₁ M₀ M₁ T) (J : Finset ℂ) (c : ℂ → ℂ) (φ : ℂ → α → ℂ)
    (h : ∀ j ∈ J, MemLp (φ j) p₀ μ) : T (∑ j ∈ J, c j • φ j) =ᵐ[ν] ∑ j ∈ J, c j • T (φ j) := by
  classical
  induction J using Finset.induction_on with
  | empty => simpa using map_zero' hT
  | insert a J ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha]
    have h1 := h a (Finset.mem_insert_self _ _)
    have h2 : ∀ j ∈ J, MemLp (φ j) p₀ μ := fun j hj => h j (Finset.mem_insert_of_mem hj)
    have h3 : MemLp (∑ j ∈ J, c j • φ j) p₀ μ := memLp_finsetSum' _ fun j hj => (h2 j hj).const_smul _
    filter_upwards [hT.add _ _ (InSum.of₀ (h1.const_smul (c a))) (InSum.of₀ h3),
      hT.smul (c a) _ (InSum.of₀ h1), ih h2] with x a1 a2 a3
    rw [a1, Pi.add_apply, Pi.add_apply, a2, a3]

lemma holder_integral {q q' : ℝ≥0∞} [q.HolderConjugate q'] {u v : β → ℂ}
    (hu : AEStronglyMeasurable u ν) (hv : AEStronglyMeasurable v ν) :
    ‖∫ x, u x * v x ∂ν‖ₑ ≤ eLpNorm u q ν * eLpNorm v q' ν := by
  have h1 := eLpNorm_smul_le_mul_eLpNorm (p := q) (q := q') (r := 1) hu hv
  rw [eLpNorm_one_eq_lintegral_eNorm (hu.smul hv)] at h1
  exact (eNorm_integral_le_lintegral_eNorm _).trans h1

/-- The bilinear estimate, by the three lines theorem. -/
lemma bilinear {q₀' q₁' : ℝ≥0∞} [q₀.HolderConjugate q₀'] [q₁.HolderConjugate q₁'] (hq₀ : 1 ≤ q₀)
    (hq₁ : 1 ≤ q₁) (hT : IsBoundedPair μ ν p₀ p₁ q₀ q₁ M₀ M₁ T) {θ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1)
    {f : α → ℂ} {g : β → ℂ} (hf : Fam μ p₀ p₁ θ f) (hg : Fam ν q₀' q₁' θ g) :
    ‖∫ x, T f x * g x ∂ν‖ ≤ (M₀ : ℝ) ^ (1 - θ) * (M₁ : ℝ) ^ θ := by
  obtain ⟨J, c, φ, hφ, hc, hcb, rfl, hf₀, hf₁⟩ := hf
  obtain ⟨K, d, ψ, hψ, hd, hdb, rfl, hg₀, hg₁⟩ := hg
  have hTφ₀ : ∀ j ∈ J, MemLp (T (φ j)) q₀ ν := fun j hj => memLp_of hq₀
    ((hT.bound₀ _ (hφ j hj).1).trans_lt (ENNReal.mul_lt_top ENNReal.coe_lt_top (hφ j hj).1.eLpNorm_lt_top))
  let F : ℂ → ℂ := fun z => ∑ j ∈ J, ∑ k ∈ K, c j z * d k z * ∫ x, T (φ j) x * ψ k x ∂ν
  have hF : ∀ z, ∫ x, T (∑ j ∈ J, c j z • φ j) x * (∑ k ∈ K, d k z • ψ k) x ∂ν = F z := by
    intro z
    have h1 : (fun x => T (∑ j ∈ J, c j z • φ j) x * (∑ k ∈ K, d k z • ψ k) x) =ᵐ[ν]
        fun x => ∑ j ∈ J, ∑ k ∈ K, c j z * d k z * (T (φ j) x * ψ k x) := by
      filter_upwards [map_sum hT J (fun j => c j z) φ fun j hj => (hφ j hj).1] with x hx
      rw [hx, Finset.sum_apply, Finset.sum_apply, Finset.sum_mul_sum]
      refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun k _ => ?_
      simp only [Pi.smul_apply, smul_eq_mul]; ring
    have h2 : ∀ j ∈ J, ∀ k ∈ K, Integrable (fun x => c j z * d k z * (T (φ j) x * ψ k x)) ν :=
      fun j hj k hk => (MemLp.integrable_mul (hTφ₀ j hj) (hψ k hk).1).const_mul _
    rw [integral_congr_ae h1, integral_finsetSum _ fun j hj => integrable_finsetSum _ (h2 j hj)]
    refine Finset.sum_congr rfl fun j hj => ?_
    rw [integral_finsetSum _ (h2 j hj)]
    exact Finset.sum_congr rfl fun k _ => integral_const_mul _ _
  have hedge : ∀ {p q q' : ℝ≥0∞} [q.HolderConjugate q'] {M : ℝ≥0} {u : α → ℂ} {v : β → ℂ},
      eLpNorm (T u) q ν ≤ M * eLpNorm u p μ → eLpNorm u p μ ≤ 1 → eLpNorm v q' ν ≤ 1 →
      ‖∫ x, T u x * v x ∂ν‖ ≤ M := by
    intro p q q' _ M u v h1 h2 h3
    have h4 : eLpNorm (T u) q ν ≤ M := h1.trans ((mul_le_mul_right h2 _).trans_eq (mul_one _))
    have h5 := holder_integral (q := q) (q' := q')
      (aestronglyMeasurable_of_eLpNorm_lt_top (h4.trans_lt ENNReal.coe_lt_top))
      (aestronglyMeasurable_of_eLpNorm_lt_top (h3.trans_lt ENNReal.one_lt_top))
    have h6 : ‖∫ x, T u x * v x ∂ν‖ₑ ≤ M := h5.trans ((mul_le_mul' h4 h3).trans_eq (mul_one _))
    rw [enorm_eq_nnnorm, ENNReal.coe_le_coe] at h6
    exact_mod_cast h6
  have hmem : ∀ z, MemLp (∑ j ∈ J, c j z • φ j) p₀ μ ∧ MemLp (∑ j ∈ J, c j z • φ j) p₁ μ := fun z =>
    ⟨memLp_finsetSum' _ fun j hj => (hφ j hj).1.const_smul _,
      memLp_finsetSum' _ fun j hj => (hφ j hj).2.const_smul _⟩
  have hFd : Differentiable ℂ F := by
    refine Differentiable.fun_sum fun j _ => Differentiable.fun_sum fun k _ => ?_
    exact ((hc j).mul (hd k)).mul_const _
  have h := HadamardThreeLines.norm_le_interp_of_mem_verticalClosedStrip₀₁' F (z := (θ : ℂ))
    (a := M₀) (b := M₁) ?_ hFd.diffContOnCl ?_ ?_ ?_
  · rw [hF]; simpa using h
  · simp [HadamardThreeLines.verticalClosedStrip, hθ0.le, hθ1.le]
  · choose B hB using hcb
    choose D hD using hdb
    refine ⟨∑ j ∈ J, ∑ k ∈ K, B j * D k * ‖∫ x, T (φ j) x * ψ k x ∂ν‖, ?_⟩
    rintro _ ⟨z, hz, rfl⟩
    have hz : 0 ≤ z.re ∧ z.re ≤ 1 := hz
    refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun j _ => (norm_sum_le _ _).trans
      (Finset.sum_le_sum fun k _ => ?_))
    rw [norm_mul, norm_mul]
    have h1 := hB j z hz.1 hz.2
    have h2 := hD k z hz.1 hz.2
    have h3 := (norm_nonneg _).trans h1
    gcongr
  · intro z hz
    rw [← hF]; exact hedge (hT.bound₀ _ (hmem z).1) (hf₀ z hz) (hg₀ z hz)
  · intro z hz
    rw [← hF]; exact hedge (hT.bound₁ _ (hmem z).2) (hf₁ z hz) (hg₁ z hz)

lemma Fam.inSum {θ : ℝ} {f : α → ℂ} (hf : Fam μ p₀ p₁ θ f) : MemLp f p₀ μ := by
  obtain ⟨J, c, φ, hφ, -, -, rfl, -⟩ := hf
  exact memLp_finsetSum' _ fun j hj => (hφ j hj).1.const_smul _

lemma rec_conj {q q' : ℝ≥0∞} [h : q.HolderConjugate q'] : rec q' = 1 - rec q := by
  have h1 := ENNReal.HolderTriple.inv_add_inv_eq_inv q q' 1
  have hq : q⁻¹ ≠ ∞ := ne_top_of_le_ne_top ENNReal.one_ne_top (by rw [← inv_one, ← h1]; exact le_self_add)
  have hq' : q'⁻¹ ≠ ∞ := ne_top_of_le_ne_top ENNReal.one_ne_top (by rw [← inv_one, ← h1]; exact le_add_self)
  have h2 := congrArg ENNReal.toReal h1
  rw [ENNReal.toReal_add hq hq'] at h2
  simp only [inv_one, ENNReal.toReal_one] at h2
  simp only [rec]; linarith

lemma one_le_conj {q q' : ℝ≥0∞} [h : q.HolderConjugate q'] : 1 ≤ q' := by
  have h1 := ENNReal.HolderTriple.inv_add_inv_eq_inv q q' 1
  rw [← ENNReal.inv_le_inv, ← h1]; exact le_add_self

lemma rec_eq_zero {p : ℝ≥0∞} (hp : 1 ≤ p) : rec p = 0 ↔ p = ∞ := by
  rw [rec, ENNReal.toReal_eq_zero_iff, ENNReal.inv_eq_zero, ENNReal.inv_eq_top]
  exact or_iff_left (zero_lt_one.trans_le hp).ne'

/-- The estimate for functions in an analytic family. -/
lemma bound_fam [SigmaFinite ν] (hq₀ : 1 ≤ q₀) (hq₁ : 1 ≤ q₁)
    (hT : IsBoundedPair μ ν p₀ p₁ q₀ q₁ M₀ M₁ T) {θ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) {q : ℝ≥0∞}
    (hq : 1 ≤ q) (hqθ : rec q = (1 - θ) * rec q₀ + θ * rec q₁) {f : α → ℂ} (hf : Fam μ p₀ p₁ θ f) :
    eLpNorm (T f) q ν ≤ ENNReal.ofReal ((M₀ : ℝ) ^ (1 - θ) * (M₁ : ℝ) ^ θ) := by
  haveI := ENNReal.HolderConjugate.conjExponent hq
  haveI := ENNReal.HolderConjugate.conjExponent hq₀
  haveI := ENNReal.HolderConjugate.conjExponent hq₁
  set q' := q.conjExponent
  have hq'1 : 1 ≤ q' := one_le_conj (q := q)
  have h₀' : 1 ≤ q₀.conjExponent := one_le_conj (q := q₀)
  have h₁' : 1 ≤ q₁.conjExponent := one_le_conj (q := q₁)
  have hrec : rec q' = (1 - θ) * rec q₀.conjExponent + θ * rec q₁.conjExponent := by
    rw [rec_conj (q := q) (q' := q'), rec_conj (q := q₀) (q' := q₀.conjExponent),
      rec_conj (q := q₁) (q' := q₁.conjExponent), hqθ]; ring
  have hTf : MemLp (T f) q₀ ν := memLp_of hq₀
    ((hT.bound₀ _ hf.inSum).trans_lt (ENNReal.mul_lt_top ENNReal.coe_lt_top hf.inSum.eLpNorm_lt_top))
  obtain ⟨h, hh, hTh⟩ := hTf.aestronglyMeasurable
  rw [eLpNorm_congr_ae hTh]
  have hhm : MemLp h q₀ ν := (memLp_congr_ae hTh).1 hTf
  refine dual_bound hh hq (zero_lt_one.trans_le hq'1).ne' (rec_conj (q := q)) fun w hw hw1 => ?_
  refine dual_nonneg hh (fun S hS hSt => ?_) (fun g hgs hg1 => ?_) w hw hw1
  · haveI : IsFiniteMeasure (ν.restrict S) := ⟨by simpa using hSt⟩
    exact (hhm.restrict S).integrable hq₀
  · have hgm : Fam ν q₀.conjExponent q₁.conjExponent θ g := by
      by_cases hqt : q' = ∞
      · have h1 : rec q' = 0 := (rec_eq_zero hq'1).2 hqt
        have a0 := rec_nonneg q₀.conjExponent
        have a1 := rec_nonneg q₁.conjExponent
        have h2 : rec q₀.conjExponent = 0 := by
          by_contra hne
          have : 0 < rec q₀.conjExponent := lt_of_le_of_ne a0 (Ne.symm hne)
          nlinarith [mul_pos (sub_pos.2 hθ1) this, mul_nonneg hθ0.le a1]
        have h3 : rec q₁.conjExponent = 0 := by
          by_contra hne
          have : 0 < rec q₁.conjExponent := lt_of_le_of_ne a1 (Ne.symm hne)
          nlinarith [mul_pos hθ0 this, mul_nonneg (sub_pos.2 hθ1).le a0]
        rw [hqt] at hg1
        refine fam_const h₀' h₁' θ ?_ ?_
        · rwa [(rec_eq_zero h₀').1 h2]
        · rwa [(rec_eq_zero h₁').1 h3]
      · exact fam_simple (zero_lt_one.trans_le hq'1).ne' hqt h₀' h₁' hrec g
          (memLp_of hq'1 (hg1.trans_lt ENNReal.one_lt_top)) hg1
    have h1 := bilinear hq₀ hq₁ hT hθ0 hθ1 hf hgm
    rwa [integral_congr_ae (g := fun x => h x * g x) (by filter_upwards [hTh] with x hx; rw [hx])] at h1

/-- Splitting of a normalised element of `L^p` at height one, when `p₀ ≤ p ≤ p₁`. -/
lemma split_one {p r s : ℝ≥0∞} (hp : 1 ≤ p) (hpt : p ≠ ∞) (hr : 1 ≤ r) (hs : 1 ≤ s)
    (hrp : rec p ≤ rec r) (hsp : rec s ≤ rec p) {g : α → ℂ} (hgm : StronglyMeasurable g)
    (hg : eLpNorm g p μ ≤ 1) :
    ∃ S : Set α, eLpNorm (S.indicator g) r μ ≤ 1 ∧ eLpNorm (Sᶜ.indicator g) s μ ≤ 1 := by
  have hp0 : p ≠ 0 := (zero_lt_one.trans_le hp).ne'
  have hrpos : 0 < rec p := by rw [rec_eq]; exact inv_pos.2 (ENNReal.toReal_pos hp0 hpt)
  have hS : MeasurableSet {x | 1 < ‖g x‖ₑ} := measurableSet_lt measurable_const hgm.enorm
  refine ⟨{x | 1 < ‖g x‖ₑ}, ?_, ?_⟩
  · refine eLpNorm_le_one hp0 hpt (zero_lt_one.trans_le hr).ne' (hgm.indicator hS).aestronglyMeasurable
      (fun x hx => Set.indicator_apply_eq_zero.2 fun _ => hx) (fun x hx => ?_) hg
    by_cases hxS : 1 < ‖g x‖ₑ
    · rw [indicator_of_mem (show x ∈ {x | 1 < ‖g x‖ₑ} from hxS)]
      calc ‖g x‖ₑ = ‖g x‖ₑ ^ (1 : ℝ) := (ENNReal.rpow_one _).symm
        _ ≤ _ := ENNReal.rpow_le_rpow_of_exponent_le hxS.le ((one_le_div hrpos).2 hrp)
    · rw [indicator_of_notMem (show x ∉ {x | 1 < ‖g x‖ₑ} from hxS), enorm_zero]; exact zero_le
  · refine eLpNorm_le_one hp0 hpt (zero_lt_one.trans_le hs).ne'
      (hgm.indicator hS.compl).aestronglyMeasurable
      (fun x hx => Set.indicator_apply_eq_zero.2 fun _ => hx) (fun x hx => ?_) hg
    by_cases hxS : 1 < ‖g x‖ₑ
    · rw [indicator_of_notMem (show x ∉ {x | 1 < ‖g x‖ₑ}ᶜ from fun h => h hxS), enorm_zero]
      exact zero_le
    · rw [indicator_of_mem (show x ∈ {x | 1 < ‖g x‖ₑ}ᶜ from hxS)]
      calc ‖g x‖ₑ = ‖g x‖ₑ ^ (1 : ℝ) := (ENNReal.rpow_one _).symm
        _ ≤ _ := ENNReal.rpow_le_rpow_of_exponent_ge (not_lt.1 hxS) ((div_le_one hrpos).2 hsp)

/-- Splitting of an element of `L^p` at the height `‖f‖_p`, when `p₀ ≤ p ≤ p₁`. -/
lemma split {p r s : ℝ≥0∞} (hp : 1 ≤ p) (hpt : p ≠ ∞) (hr : 1 ≤ r) (hs : 1 ≤ s) (hrp : rec p ≤ rec r)
    (hsp : rec s ≤ rec p) {f : α → ℂ} (hf : MemLp f p μ) :
    ∃ u v : α → ℂ, f = u + v ∧ eLpNorm u r μ ≤ eLpNorm f p μ ∧ eLpNorm v s μ ≤ eLpNorm f p μ := by
  have hp0 : p ≠ 0 := (zero_lt_one.trans_le hp).ne'
  by_cases hδ : eLpNorm f p μ = 0
  · have hf0 : f =ᵐ[μ] 0 := (eLpNorm_eq_zero_iff hp0).1 hδ
    exact ⟨f, 0, by simp, by rw [eLpNorm_congr_ae hf0]; simp, by simp⟩
  obtain ⟨δ, hδe⟩ : ∃ δ : ℝ≥0, (δ : ℝ≥0∞) = eLpNorm f p μ :=
    ⟨_, ENNReal.coe_toNNReal hf.eLpNorm_lt_top.ne⟩
  rw [← hδe]
  have hδ0 : δ ≠ 0 := by rintro rfl; exact hδ (by simpa using hδe.symm)
  obtain ⟨d, hd⟩ : ∃ d : ℂ, d = ((δ : ℝ) : ℂ) := ⟨_, rfl⟩
  have hδc : d ≠ 0 := by rw [hd]; exact_mod_cast hδ0
  have hδn : ‖d‖ₑ = (δ : ℝ≥0∞) := by rw [hd]; simp [enorm_eq_nnnorm]
  obtain ⟨f', hf'm, hff'⟩ := hf.aestronglyMeasurable
  have hg' : eLpNorm (d⁻¹ • f') p μ ≤ 1 := by
    rw [eLpNorm_const_smul, ← eLpNorm_congr_ae hff', ← hδe, enorm_inv hδc, hδn,
      ENNReal.inv_mul_cancel (by exact_mod_cast hδ0) ENNReal.coe_ne_top]
  obtain ⟨S, h1, h2⟩ := split_one hp hpt hr hs hrp hsp (hf'm.const_smul d⁻¹) hg'
  have hback : ∀ (U : Set α) (t : ℝ≥0∞), eLpNorm (U.indicator (d⁻¹ • f')) t μ ≤ 1 →
      eLpNorm (d • U.indicator (d⁻¹ • f)) t μ ≤ δ := by
    intro U t h
    have h3 : U.indicator (d⁻¹ • f) =ᵐ[μ] U.indicator (d⁻¹ • f') := by
      filter_upwards [hff'] with x hx
      classical
      rw [Set.indicator_apply, Set.indicator_apply, Pi.smul_apply, Pi.smul_apply, hx]
    rw [eLpNorm_const_smul, eLpNorm_congr_ae h3, hδn]
    exact (mul_le_mul_right h _).trans_eq (mul_one _)
  refine ⟨d • S.indicator (d⁻¹ • f), d • Sᶜ.indicator (d⁻¹ • f), ?_, hback _ _ h1, hback _ _ h2⟩
  rw [← smul_add, Set.indicator_self_add_compl, smul_smul, mul_inv_cancel₀ hδc, one_smul]

/-- `L^p` is contained in `L^p₀ + L^p₁` when `1/p` lies between `1/p₀` and `1/p₁`. -/
lemma split_mid {p : ℝ≥0∞} (hp₀ : 1 ≤ p₀) (hp₁ : 1 ≤ p₁) (hp1 : 1 ≤ p) {θ : ℝ} (hθ0 : 0 < θ)
    (hθ1 : θ < 1) (hθ : rec p = (1 - θ) * rec p₀ + θ * rec p₁) {f : α → ℂ} (hf : MemLp f p μ) :
    ∃ u v : α → ℂ, f = u + v ∧ eLpNorm u p₀ μ ≤ eLpNorm f p μ ∧ eLpNorm v p₁ μ ≤ eLpNorm f p μ := by
  have a0 := rec_nonneg p₀
  have a1 := rec_nonneg p₁
  by_cases hpt : p = ∞
  · have h0 : rec p = 0 := (rec_eq_zero hp1).2 hpt
    have h2 : rec p₀ = 0 := by
      by_contra hne
      have : 0 < rec p₀ := lt_of_le_of_ne a0 (Ne.symm hne)
      nlinarith [mul_pos (sub_pos.2 hθ1) this, mul_nonneg hθ0.le a1]
    exact ⟨f, 0, by simp, by rw [(rec_eq_zero hp₀).1 h2, hpt], by simp⟩
  rcases le_total (rec p₁) (rec p₀) with h | h
  · exact split hp1 hpt hp₀ hp₁ (by rw [hθ]; nlinarith) (by rw [hθ]; nlinarith) hf
  · obtain ⟨u, v, h1, h2, h3⟩ := split (μ := μ) (r := p₁) (s := p₀) hp1 hpt hp₁ hp₀ (by rw [hθ]; nlinarith)
      (by rw [hθ]; nlinarith) hf
    exact ⟨v, u, by rw [h1, add_comm], h3, h2⟩

/-- Removal of the normalisation `‖f‖_p = 1`. -/
lemma bound_scaled (hq₀ : 1 ≤ q₀) (hT : IsBoundedPair μ ν p₀ p₁ q₀ q₁ M₀ M₁ T) {p q C : ℝ≥0∞} (hp1 : 1 ≤ p)
    (hp₀ : 1 ≤ p₀) {f : α → ℂ} (hf : MemLp f p μ) (hf₀ : MemLp f p₀ μ)
    (H : ∀ c : ℂ, eLpNorm (c • f) p μ ≤ 1 → eLpNorm (T (c • f)) q ν ≤ C) :
    eLpNorm (T f) q ν ≤ C * eLpNorm f p μ := by
  have hp0 : p ≠ 0 := (zero_lt_one.trans_le hp1).ne'
  by_cases hδ : eLpNorm f p μ = 0
  · have hf0 : f =ᵐ[μ] 0 := (eLpNorm_eq_zero_iff hp0).1 hδ
    have h1 := hT.bound₀ f hf₀
    rw [(eLpNorm_eq_zero_iff (zero_lt_one.trans_le hp₀).ne').2 hf0, mul_zero, nonpos_iff_eq_zero,
      eLpNorm_eq_zero_iff (zero_lt_one.trans_le hq₀).ne'] at h1
    rw [eLpNorm_congr_ae h1]; simp
  set δ := (eLpNorm f p μ).toNNReal with hδdef
  have hδe : (δ : ℝ≥0∞) = eLpNorm f p μ := ENNReal.coe_toNNReal hf.eLpNorm_lt_top.ne
  have hδ0 : δ ≠ 0 := by intro h; rw [h] at hδe; exact hδ (by simpa using hδe.symm)
  have hδc : ((δ : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hδ0
  have hδn : ‖((δ : ℝ) : ℂ)‖ₑ = (δ : ℝ≥0∞) := by simp [enorm_eq_nnnorm]
  have h1 := H (((δ : ℝ) : ℂ)⁻¹) (by
    rw [eLpNorm_const_smul, enorm_inv hδc, hδn, ← hδe,
      ENNReal.inv_mul_cancel (by exact_mod_cast hδ0) ENNReal.coe_ne_top])
  have h2 := hT.smul ((δ : ℝ) : ℂ) (((δ : ℝ) : ℂ)⁻¹ • f) (InSum.of₀ (hf₀.const_smul _))
  rw [smul_smul, mul_inv_cancel₀ hδc, one_smul] at h2
  rw [eLpNorm_congr_ae h2, eLpNorm_const_smul, hδn, hδe, mul_comm]
  gcongr

end Operator

/-- Q245902, **Riesz–Thorin theorem**: let `1 ≤ p₀, p₁, q₀, q₁ ≤ ∞`, let `(α, μ)` be a measure space and
`(β, ν)` a σ-finite one, and let `T` be a linear operator on complex functions, defined on
`L^p₀(μ) + L^p₁(μ)`, that maps `L^p₀(μ)` to `L^q₀(ν)` with norm at most `M₀` and `L^p₁(μ)` to `L^q₁(ν)` with
norm at most `M₁`. Let `0 < θ < 1`, `1/p = (1-θ)/p₀ + θ/p₁` and `1/q = (1-θ)/q₀ + θ/q₁`. Then `L^p(μ)` is
contained in `L^p₀(μ) + L^p₁(μ)`, and `T` maps `L^p(μ)` to `L^q(ν)` with norm at most
`M₀^(1-θ) * M₁^θ`. -/
theorem riesz_thorin [SigmaFinite ν] {p₀ p₁ q₀ q₁ p q : ℝ≥0∞} (hp₀ : 1 ≤ p₀) (hp₁ : 1 ≤ p₁)
    (hq₀ : 1 ≤ q₀) (hq₁ : 1 ≤ q₁) {M₀ M₁ : ℝ≥0} {T : (α → ℂ) → β → ℂ}
    (hT : IsBoundedPair μ ν p₀ p₁ q₀ q₁ M₀ M₁ T) {θ : ℝ≥0} (hθ0 : 0 < θ) (hθ1 : θ < 1)
    (hp : p⁻¹ = (1 - θ : ℝ≥0) * p₀⁻¹ + θ * p₁⁻¹) (hq : q⁻¹ = (1 - θ : ℝ≥0) * q₀⁻¹ + θ * q₁⁻¹)
    {f : α → ℂ} (hf : MemLp f p μ) :
    InSum μ p₀ p₁ f ∧ MemLp (T f) q ν ∧
      eLpNorm (T f) q ν ≤ (M₀ ^ (1 - θ : ℝ) * M₁ ^ (θ : ℝ) : ℝ≥0) * eLpNorm f p μ := by
  have hθ0' : (0 : ℝ) < θ := by exact_mod_cast hθ0
  have hθ1' : (θ : ℝ) < 1 := by exact_mod_cast hθ1
  have hsub : ((1 - θ : ℝ≥0) : ℝ) = 1 - θ := by rw [NNReal.coe_sub hθ1.le, NNReal.coe_one]
  have hrec : ∀ {r r₀ r₁ : ℝ≥0∞}, 1 ≤ r₀ → 1 ≤ r₁ → r⁻¹ = (1 - θ : ℝ≥0) * r₀⁻¹ + θ * r₁⁻¹ →
      1 ≤ r ∧ rec r = (1 - θ) * rec r₀ + θ * rec r₁ := by
    intro r r₀ r₁ h₀ h₁ h
    have i₀ : r₀⁻¹ ≤ 1 := ENNReal.inv_le_one.2 h₀
    have i₁ : r₁⁻¹ ≤ 1 := ENNReal.inv_le_one.2 h₁
    constructor
    · rw [← ENNReal.inv_le_one, h]
      calc ((1 - θ : ℝ≥0) : ℝ≥0∞) * r₀⁻¹ + θ * r₁⁻¹ ≤ ((1 - θ : ℝ≥0) : ℝ≥0∞) * 1 + θ * 1 := by gcongr
        _ = 1 := by rw [mul_one, mul_one, ← ENNReal.coe_add, tsub_add_cancel_of_le hθ1.le, ENNReal.coe_one]
    · have n₀ := ne_top_of_le_ne_top ENNReal.one_ne_top i₀
      have n₁ := ne_top_of_le_ne_top ENNReal.one_ne_top i₁
      rw [rec, h, ENNReal.toReal_add (ENNReal.mul_ne_top ENNReal.coe_ne_top n₀)
        (ENNReal.mul_ne_top ENNReal.coe_ne_top n₁), ENNReal.toReal_mul, ENNReal.toReal_mul,
        ENNReal.coe_toReal, ENNReal.coe_toReal, hsub]
      rfl
  obtain ⟨hp1, hpθ⟩ := hrec hp₀ hp₁ hp
  obtain ⟨hq1, hqθ⟩ := hrec hq₀ hq₁ hq
  have hC : ENNReal.ofReal ((M₀ : ℝ) ^ (1 - θ : ℝ) * (M₁ : ℝ) ^ (θ : ℝ)) =
      (M₀ ^ (1 - θ : ℝ) * M₁ ^ (θ : ℝ) : ℝ≥0) := by
    rw [← ENNReal.ofReal_coe_nnreal]; push_cast; rfl
  set C : ℝ≥0 := M₀ ^ (1 - θ : ℝ) * M₁ ^ (θ : ℝ)
  have hfam : ∀ {g : α → ℂ}, Fam μ p₀ p₁ θ g → eLpNorm (T g) q ν ≤ C := fun hg => by
    rw [← hC]; exact bound_fam hq₀ hq₁ hT hθ0' hθ1' hq1 hqθ hg
  have hsplit : ∀ {g : α → ℂ}, MemLp g p μ → ∃ u v : α → ℂ, g = u + v ∧ MemLp u p₀ μ ∧ MemLp v p₁ μ ∧
      eLpNorm u p₀ μ ≤ eLpNorm g p μ ∧ eLpNorm v p₁ μ ≤ eLpNorm g p μ := by
    intro g hg
    obtain ⟨u, v, h1, h2, h3⟩ := split_mid hp₀ hp₁ hp1 hθ0' hθ1' hpθ hg
    exact ⟨u, v, h1, memLp_of hp₀ (h2.trans_lt hg.eLpNorm_lt_top),
      memLp_of hp₁ (h3.trans_lt hg.eLpNorm_lt_top), h2, h3⟩
  have hin : ∀ {g : α → ℂ}, MemLp g p μ → InSum μ p₀ p₁ g := fun hg => by
    obtain ⟨u, v, h1, h2, h3, -⟩ := hsplit hg
    exact ⟨u, v, h2, h3, h1⟩
  suffices hmain : eLpNorm (T f) q ν ≤ C * eLpNorm f p μ from
    ⟨hin hf, memLp_of hq1 (hmain.trans_lt (ENNReal.mul_lt_top ENNReal.coe_lt_top hf.eLpNorm_lt_top)), hmain⟩
  by_cases hpt : p = ∞
  · -- both exponents are infinite, and the constant family does it
    have h0 : rec p = 0 := (rec_eq_zero hp1).2 hpt
    have a0 := rec_nonneg p₀
    have a1 := rec_nonneg p₁
    have h2 : p₀ = ∞ := (rec_eq_zero hp₀).1 (by
      by_contra hne
      have : 0 < rec p₀ := lt_of_le_of_ne a0 (Ne.symm hne)
      nlinarith [mul_pos (sub_pos.2 hθ1') this, mul_nonneg hθ0'.le a1])
    have h3 : p₁ = ∞ := (rec_eq_zero hp₁).1 (by
      by_contra hne
      have : 0 < rec p₁ := lt_of_le_of_ne a1 (Ne.symm hne)
      nlinarith [mul_pos hθ0' this, mul_nonneg (sub_pos.2 hθ1').le a0])
    refine bound_scaled hq₀ hT hp1 hp₀ hf (by rw [h2, ← hpt]; exact hf) fun c hc => hfam ?_
    exact fam_const hp₀ hp₁ _ (by rw [h2, ← hpt]; exact hc) (by rw [h3, ← hpt]; exact hc)
  have hp0 : p ≠ 0 := (zero_lt_one.trans_le hp1).ne'
  -- simple functions
  have hsimple : ∀ g : SimpleFunc α ℂ, MemLp g p μ → eLpNorm (T g) q ν ≤ C * eLpNorm g p μ := by
    intro g hg
    refine bound_scaled hq₀ hT hp1 hp₀ hg ?_ fun c hc => hfam ?_
    · exact SimpleFunc.memLp_of_finite_measure_preimage _ fun y hy =>
        SimpleFunc.measure_preimage_lt_top_of_memLp hpt g hg y hy
    · have h1 : (c • (g : α → ℂ)) = ((c • g : SimpleFunc α ℂ) : α → ℂ) := (SimpleFunc.coe_smul c g).symm
      rw [h1] at hc ⊢
      exact fam_simple hp0 hpt hp₀ hp₁ hpθ _ (memLp_of hp1 (hc.trans_lt ENNReal.one_lt_top)) hc
  -- approximation
  choose g hg hgm using fun n : ℕ => hf.exists_simpleFunc_eLpNorm_sub_lt hpt
    (ε := ((n : ℝ≥0∞) + 1)⁻¹) (ENNReal.inv_ne_zero.2 (by finiteness))
  have hε : Tendsto (fun n : ℕ => ((n : ℝ≥0∞) + 1)⁻¹) atTop (𝓝 0) := by
    have := (tendsto_add_atTop_iff_nat 1).2 ENNReal.tendsto_inv_nat_nhds_zero
    simpa using this
  have he : Tendsto (fun n => eLpNorm (f - ⇑(g n)) p μ) atTop (𝓝 0) :=
    tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds hε (fun _ => zero_le) fun n => (hg n).le
  have hem : ∀ n, MemLp (f - ⇑(g n)) p μ := fun n => hf.sub (hgm n)
  choose u v huv hu hv hu' hv' using fun n => hsplit (hem n)
  have hTu : Tendsto (fun n => eLpNorm (T (u n) - 0) q₀ ν) atTop (𝓝 0) := by
    have h1 := ENNReal.Tendsto.const_mul (a := (M₀ : ℝ≥0∞)) he (Or.inr ENNReal.coe_ne_top)
    rw [mul_zero] at h1
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds h1 (fun _ => zero_le) fun n => ?_
    simp only [sub_zero]
    exact (hT.bound₀ _ (hu n)).trans (by gcongr; exact hu' n)
  have hTv : Tendsto (fun n => eLpNorm (T (v n) - 0) q₁ ν) atTop (𝓝 0) := by
    have h1 := ENNReal.Tendsto.const_mul (a := (M₁ : ℝ≥0∞)) he (Or.inr ENNReal.coe_ne_top)
    rw [mul_zero] at h1
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds h1 (fun _ => zero_le) fun n => ?_
    simp only [sub_zero]
    exact (hT.bound₁ _ (hv n)).trans (by gcongr; exact hv' n)
  obtain ⟨ns, hns, hnsu⟩ := (tendstoInMeasure_of_tendsto_eLpNorm (zero_lt_one.trans_le hq₀).ne'
    hTu).exists_seq_tendsto_ae
  obtain ⟨ms, hms, hmsv⟩ := (tendstoInMeasure_of_tendsto_eLpNorm (zero_lt_one.trans_le hq₁).ne'
    (hTv.comp hns.tendsto_atTop)).exists_seq_tendsto_ae
  let k : ℕ → ℕ := fun n => ns (ms n)
  have hk : Tendsto k atTop atTop := hns.tendsto_atTop.comp hms.tendsto_atTop
  have hTf : ∀ n, T f =ᵐ[ν] T (g n) + (T (u n) + T (v n)) := fun n => by
    have h1 := hT.add (g n) (f - ⇑(g n)) (hin (hgm n)) (hin (hem n))
    have h2 := hT.add (u n) (v n) (InSum.of₀ (hu n)) (InSum.of₁ (hv n))
    rw [add_sub_cancel] at h1
    rw [← huv n] at h2
    filter_upwards [h1, h2] with x h1 h2
    rw [h1, Pi.add_apply, Pi.add_apply, h2]
  have hlim : ∀ᵐ x ∂ν, Tendsto (fun n => T (g (k n)) x) atTop (𝓝 (T f x)) := by
    filter_upwards [ae_all_iff.2 hTf, hnsu, hmsv] with x h1 h2 h3
    have h4 := (h2.comp hms.tendsto_atTop).add h3
    have h5 := h4.const_sub (T f x)
    simp only [Pi.zero_apply, add_zero, sub_zero] at h5
    refine h5.congr fun n => ?_
    have h6 := h1 (k n)
    simp only [Pi.add_apply] at h6
    simp only [Function.comp]
    rw [h6]; exact add_sub_cancel_right _ _
  have hTgm : ∀ n, AEStronglyMeasurable (T (g n)) ν := fun n =>
    aestronglyMeasurable_of_eLpNorm_lt_top ((hsimple (g n) (hgm n)).trans_lt
      (ENNReal.mul_lt_top ENNReal.coe_lt_top (hgm n).eLpNorm_lt_top))
  have hTfm : AEStronglyMeasurable (T f) ν :=
    aestronglyMeasurable_of_tendsto_ae atTop (fun n => hTgm (k n)) hlim
  refine (Lp.eLpNorm_lim_le_liminf_eLpNorm (fun n => hTgm (k n)) (T f) hTfm hlim).trans ?_
  have h1 : Tendsto (fun n => (C : ℝ≥0∞) * (eLpNorm f p μ + eLpNorm (f - ⇑(g (k n))) p μ)) atTop
      (𝓝 (C * (eLpNorm f p μ + 0))) :=
    ENNReal.Tendsto.const_mul (tendsto_const_nhds.add (he.comp hk)) (Or.inr ENNReal.coe_ne_top)
  rw [add_zero] at h1
  rw [← h1.liminf_eq]
  refine liminf_le_liminf (Eventually.of_forall fun n => (hsimple _ (hgm _)).trans ?_)
  gcongr
  calc eLpNorm (g (k n)) p μ = eLpNorm (f - (f - ⇑(g (k n)))) p μ := by rw [sub_sub_cancel]
    _ ≤ _ := eLpNorm_sub_le hp1

end Thousand.RieszThorin
