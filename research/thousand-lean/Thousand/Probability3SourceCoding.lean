import Discipline.ComputingHuffman
import Mathlib.Probability.StrongLaw
import Mathlib.MeasureTheory.Function.ConvergenceInMeasure

/-!
# Shannon's source coding theorem

The version for symbol codes (the expected word length of the best code) and the version for blocks of independent,
identically distributed symbols (compression with a negligible probability of an error).
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology InformationTheory

namespace Thousand.SourceCoding

variable {α : Type*} [Fintype α]

/-- The entropy in bits of a probability distribution on a finite set. -/
noncomputable def entropy (p : α → ℝ) : ℝ := ∑ a, p a * -Real.logb 2 (p a)

/-! ### Symbol codes -/

/-- The source coding theorem for symbol codes: if `p` is a probability distribution with positive probabilities and the
code alphabet `β` has `D ≥ 2` letters, then the expected word length of every uniquely decodable code is at least
`H(p) / log₂ D`, and there is a prefix-free code whose expected word length is less than `H(p) / log₂ D + 1`. -/
theorem symbol_codes {β : Type*} [Fintype β] [Nontrivial β] {p : α → ℝ} (hp : ∀ a, 0 < p a) (hp1 : ∑ a, p a = 1) :
    (∀ c : α → List β, Function.Injective c → IsUniquelyDecodable (Set.range c) →
      entropy p / Real.logb 2 (Fintype.card β) ≤ ∑ a, p a * (c a).length) ∧
    ∃ c : α → List β, Function.Injective c ∧ IsPrefixFree (Set.range c) ∧
      ∑ a, p a * (c a).length < entropy p / Real.logb 2 (Fintype.card β) + 1 := by
  set D : ℝ := (Fintype.card β : ℝ) with hD
  have hD1 : 1 < D := by rw [hD]; exact_mod_cast Fintype.one_lt_card
  have hD0 : 0 < D := one_pos.trans hD1
  have hlog : 0 < Real.log D := Real.log_pos hD1
  have hH : entropy p / Real.logb 2 D = ∑ a, p a * -Real.logb D (p a) := by
    rw [entropy, Finset.sum_div]
    refine Finset.sum_congr rfl fun a _ => ?_
    have h2 : Real.log 2 ≠ 0 := (Real.log_pos one_lt_two).ne'
    have := hlog.ne'
    simp only [Real.logb]; field_simp
  rw [hH]
  constructor
  · intro c hc hu
    have hk := Discipline.Huffman.kraft_mcmillan hc (.inr hu)
    rw [← hD] at hk
    have h1 (a : α) : p a * -Real.logb D (p a) - p a * (c a).length ≤ ((1 / D) ^ (c a).length - p a) / Real.log D := by
      have hq : 0 < (1 / D) ^ (c a).length := by positivity
      have h2 := Real.log_le_sub_one_of_pos (div_pos hq (hp a))
      rw [Real.log_div hq.ne' (hp a).ne', Real.log_pow, one_div, Real.log_inv] at h2
      rw [le_div_iff₀ hlog, Real.logb]
      have h3 := mul_le_mul_of_nonneg_left h2 (hp a).le
      have h4 : p a * ((D⁻¹) ^ (c a).length / p a - 1) = D⁻¹ ^ (c a).length - p a := by
        have := (hp a).ne'; field_simp
      rw [h4] at h3
      rw [one_div]
      calc _ = p a * (((c a).length : ℝ) * -Real.log D - Real.log (p a)) := by field_simp; ring
        _ ≤ _ := h3
    have h2 := Finset.sum_le_sum fun a (_ : a ∈ Finset.univ) => h1 a
    rw [Finset.sum_sub_distrib, ← Finset.sum_div, Finset.sum_sub_distrib, hp1] at h2
    have h3 : (∑ a, (1 / D) ^ (c a).length - 1) / Real.log D ≤ 0 :=
      div_nonpos_of_nonpos_of_nonneg (by linarith) hlog.le
    linarith
  · have hle (a : α) : p a ≤ 1 := by
      rw [← hp1]; exact Finset.single_le_sum (fun b _ => (hp b).le) (Finset.mem_univ a)
    have hl0 (a : α) : 0 ≤ -Real.logb D (p a) := neg_nonneg.2 (Real.logb_nonpos hD1 (hp a).le (hle a))
    obtain ⟨c, hc, hpre, hlen⟩ := Discipline.Huffman.kraft_converse (α := β) (fun a => ⌈-Real.logb D (p a)⌉₊) (by
      refine le_of_le_of_eq (Finset.sum_le_sum fun a _ => ?_) hp1
      rw [← hD, one_div, ← Real.rpow_natCast, Real.inv_rpow hD0.le, ← Real.rpow_neg hD0.le]
      calc D ^ (-(⌈-Real.logb D (p a)⌉₊ : ℝ)) ≤ D ^ Real.logb D (p a) :=
            Real.rpow_le_rpow_of_exponent_le hD1.le (by linarith [Nat.le_ceil (-Real.logb D (p a))])
        _ = p a := Real.rpow_logb hD0 hD1.ne' (hp a))
    refine ⟨c, hc, hpre, ?_⟩
    have hne : (Finset.univ : Finset α).Nonempty := by
      rw [Finset.nonempty_iff_ne_empty]; intro h; rw [h, Finset.sum_empty] at hp1; exact zero_ne_one hp1
    calc ∑ a, p a * ((c a).length : ℝ) < ∑ a, (p a * -Real.logb D (p a) + p a) := by
          refine Finset.sum_lt_sum_of_nonempty hne fun a _ => ?_
          rw [hlen, ← mul_add_one]
          exact mul_lt_mul_of_pos_left (Nat.ceil_lt_add_one (hl0 a)) (hp a)
      _ = _ := by rw [Finset.sum_add_distrib, hp1]

/-! ### Block codes -/

variable [MeasurableSpace α] [MeasurableSingletonClass α] {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
  [IsProbabilityMeasure μ] {X : ℕ → Ω → α} {p : α → ℝ}

/-- The first `n` symbols of the source. -/
def block (X : ℕ → Ω → α) (n : ℕ) (ω : Ω) : Fin n → α := fun i => X i ω

theorem measure_block (hX : ∀ i, Measurable (X i)) (hind : iIndepFun X μ) (hp : ∀ i a, μ.real {ω | X i ω = a} = p a)
    (n : ℕ) (x : Fin n → α) : μ.real {ω | block X n ω = x} = ∏ i, p (x i) := by
  have h1 : {ω | block X n ω = x} = ⋂ i ∈ (Finset.univ : Finset (Fin n)), (X i) ⁻¹' {x i} := by
    ext ω; simp [block, funext_iff]
  have h2 := (hind.precomp Fin.val_injective).measure_inter_preimage_eq_mul (Finset.univ : Finset (Fin n))
    (sets := fun i => {x i}) fun i _ => measurableSet_singleton _
  rw [h1, measureReal_def]
  change μ (⋂ i ∈ Finset.univ, (X ∘ Fin.val) i ⁻¹' {x i}) = _ at h2
  change (μ (⋂ i ∈ Finset.univ, (X ∘ Fin.val) i ⁻¹' {x i})).toReal = _
  rw [h2, ENNReal.toReal_prod]
  exact Finset.prod_congr rfl fun i _ => hp i (x i)

/-- The typical blocks: the probability is `2 ^ (-n (H ± δ))`. -/
noncomputable def typical (p : α → ℝ) (n : ℕ) (δ : ℝ) : Finset (Fin n → α) := by
  classical
  exact Finset.univ.filter fun x => (∀ i, 0 < p (x i)) ∧
    |(∑ i, -Real.logb 2 (p (x i))) / n - entropy p| < δ

theorem mem_typical {n : ℕ} {δ : ℝ} {x : Fin n → α} :
    x ∈ typical p n δ ↔ (∀ i, 0 < p (x i)) ∧ |(∑ i, -Real.logb 2 (p (x i))) / n - entropy p| < δ := by
  simp [typical]

theorem prod_bounds {n : ℕ} (hn : 0 < n) {δ : ℝ} {x : Fin n → α} (hx : x ∈ typical p n δ) :
    (2 : ℝ) ^ (-(n * (entropy p + δ))) ≤ ∏ i, p (x i) ∧ ∏ i, p (x i) ≤ (2 : ℝ) ^ (-(n * (entropy p - δ))) := by
  obtain ⟨h1, h2⟩ := mem_typical.1 hx
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  have h3 : ∏ i, p (x i) = (2 : ℝ) ^ (-∑ i, -Real.logb 2 (p (x i))) := by
    rw [Finset.sum_neg_distrib, neg_neg, Real.rpow_sum_of_pos two_pos]
    exact Finset.prod_congr rfl fun i _ => (Real.rpow_logb two_pos (by norm_num) (h1 i)).symm
  rw [abs_lt] at h2
  have h4 : (∑ i, -Real.logb 2 (p (x i))) = n * ((∑ i, -Real.logb 2 (p (x i))) / n) := by field_simp
  have h5 := mul_lt_mul_of_pos_left h2.1 hn'
  have h6 := mul_lt_mul_of_pos_left h2.2 hn'
  rw [h3, h4]
  constructor <;> refine Real.rpow_le_rpow_of_exponent_le one_le_two (neg_le_neg ?_) <;> nlinarith

/-- The asymptotic equipartition property: the probability that the block is not typical tends to `0`. -/
theorem tendsto_typical (hX : ∀ i, Measurable (X i)) (hind : iIndepFun X μ)
    (hp : ∀ i a, μ.real {ω | X i ω = a} = p a) {δ : ℝ} (hδ : 0 < δ) :
    Tendsto (fun n => μ.real {ω | block X n ω ∉ typical p n δ}) atTop (𝓝 0) := by
  set f : α → ℝ := fun a => -Real.logb 2 (p a) with hf
  have hfm : Measurable f := measurable_of_finite f
  have hmap (i : ℕ) : μ.map (X i) = μ.map (X 0) := by
    refine Measure.ext_of_singleton fun a => ?_
    rw [Measure.map_apply (hX i) (measurableSet_singleton a), Measure.map_apply (hX 0) (measurableSet_singleton a)]
    have h := (hp i a).trans (hp 0 a).symm
    rw [measureReal_def, measureReal_def, ENNReal.toReal_eq_toReal_iff' (measure_ne_top _ _) (measure_ne_top _ _)] at h
    exact h
  have hid (i : ℕ) : IdentDistrib (X i) (X 0) μ μ := ⟨(hX i).aemeasurable, (hX 0).aemeasurable, hmap i⟩
  have hprob : IsProbabilityMeasure (μ.map (X 0)) := by
    constructor; rw [Measure.map_apply (hX 0) MeasurableSet.univ]; simp
  have hint : Integrable f (μ.map (X 0)) := Integrable.of_finite
  have hmean : ∫ ω, f (X 0 ω) ∂μ = entropy p := by
    rw [← integral_map (hX 0).aemeasurable hint.aestronglyMeasurable, integral_fintype hint, entropy]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [map_measureReal_apply (hX 0) (measurableSet_singleton a), smul_eq_mul]
    congr 1; exact hp 0 a
  have hlln := strong_law_ae_real (μ := μ) (fun i ω => f (X i ω)) (hint.comp_measurable (hX 0))
    (fun i j hij => (hind.indepFun hij).comp hfm hfm) fun i => (hid i).comp hfm
  rw [hmean] at hlln
  have hm := tendstoInMeasure_of_tendsto_ae (μ := μ)
    (f := fun (n : ℕ) ω => (∑ i ∈ Finset.range n, f (X i ω)) / n) (fun n =>
      ((Finset.measurable_sum _ fun i _ => hfm.comp (hX i)).div_const _).aestronglyMeasurable) hlln
  rw [tendstoInMeasure_iff_dist] at hm
  have h1 := (ENNReal.tendsto_toReal ENNReal.zero_ne_top).comp (hm δ hδ)
  simp only [ENNReal.toReal_zero] at h1
  refine squeeze_zero (fun n => measureReal_nonneg) (fun n => ?_) h1
  have hnull : μ {ω | ∃ i : Fin n, p (X i ω) = 0} = 0 := by
    have : {ω | ∃ i : Fin n, p (X i ω) = 0} = ⋃ i : Fin n, ⋃ a ∈ {a | p a = 0}, {ω | X i ω = a} := by
      ext ω; simp
    rw [this, measure_iUnion_null_iff]
    intro i
    rw [measure_biUnion_null_iff (Set.to_countable _)]
    intro a ha
    have h2 := hp i a
    rw [show p a = 0 from ha, measureReal_eq_zero_iff] at h2
    exact h2
  have hp0 (a : α) : 0 ≤ p a := by rw [← hp 0 a]; exact measureReal_nonneg
  refine ENNReal.toReal_mono (measure_ne_top _ _) ?_
  calc μ {ω | block X n ω ∉ typical p n δ}
      ≤ μ ({ω | δ ≤ dist ((∑ i ∈ Finset.range n, f (X i ω)) / n) (entropy p)} ∪ {ω | ∃ i : Fin n, p (X i ω) = 0}) := by
        refine measure_mono fun ω hω => ?_
        by_contra hcon
        rw [Set.mem_union, not_or] at hcon
        refine hω (mem_typical.2 ⟨fun i => ?_, ?_⟩)
        · exact lt_of_le_of_ne (hp0 _) fun h => hcon.2 ⟨i, h.symm⟩
        · have h3 : dist ((∑ i ∈ Finset.range n, f (X i ω)) / n) (entropy p) < δ := not_le.1 hcon.1
          rw [Real.dist_eq, ← Fin.sum_univ_eq_sum_range (fun i => f (X i ω))] at h3
          exact h3
    _ ≤ _ := (measure_union_le _ _).trans (by rw [hnull, add_zero])

theorem measure_block_mem (hX : ∀ i, Measurable (X i)) (hind : iIndepFun X μ)
    (hp : ∀ i a, μ.real {ω | X i ω = a} = p a) (n : ℕ) (S : Finset (Fin n → α)) :
    μ.real {ω | block X n ω ∈ S} = ∑ x ∈ S, ∏ i, p (x i) := by
  have hm : Measurable (block X n) := measurable_pi_iff.2 fun i => hX i
  have h1 : {ω | block X n ω ∈ S} = ⋃ x ∈ S, {ω | block X n ω = x} := by ext ω; simp
  rw [h1, measureReal_biUnion_finset]
  · exact Finset.sum_congr rfl fun x _ => measure_block hX hind hp n x
  · intro x _ y _ hxy
    exact Set.disjoint_left.2 fun ω h h' => hxy (h.symm.trans h')
  · intro x _; exact hm (measurableSet_singleton x)

/-- Q2411312, **Shannon's source coding theorem**: let `X 0, X 1, …` be independent random symbols from a finite set with the
same distribution `p`, whose entropy is `H` bits. Let `δ, ε > 0`. For all large `n`: if `k ≥ n (H + δ)`, then the blocks
of `n` symbols can be encoded with `k` bits and decoded with a probability of an error of at most `ε`; but if
`k ≤ n (H - δ)`, then for every encoding with `k` bits and every decoding the probability of an error is at least
`1 - ε`. -/
theorem source_coding (hX : ∀ i, Measurable (X i)) (hind : iIndepFun X μ) (hp : ∀ i a, μ.real {ω | X i ω = a} = p a)
    {δ ε : ℝ} (hδ : 0 < δ) (hε : 0 < ε) :
    ∀ᶠ n : ℕ in atTop,
      (∀ k : ℕ, n * (entropy p + δ) ≤ k → ∃ (enc : (Fin n → α) → (Fin k → Bool)) (dec : (Fin k → Bool) → (Fin n → α)),
        μ.real {ω | dec (enc (block X n ω)) ≠ block X n ω} ≤ ε) ∧
      (∀ k : ℕ, k ≤ n * (entropy p - δ) → ∀ (enc : (Fin n → α) → (Fin k → Bool)) (dec : (Fin k → Bool) → (Fin n → α)),
        1 - ε ≤ μ.real {ω | dec (enc (block X n ω)) ≠ block X n ω}) := by
  classical
  have hp0 (a : α) : 0 ≤ p a := by rw [← hp 0 a]; exact measureReal_nonneg
  have h1 := (tendsto_typical hX hind hp hδ).eventually (ge_mem_nhds hε)
  have h2 := (tendsto_typical hX hind hp (half_pos hδ)).eventually (ge_mem_nhds (half_pos hε))
  have h3 : Tendsto (fun n : ℕ => (2 : ℝ) ^ (-(n * (δ / 2)))) atTop (𝓝 0) := by
    have h4 := tendsto_rpow_atTop_of_base_lt_one (2⁻¹ : ℝ) (by norm_num) (by norm_num)
    have h5 : Tendsto (fun n : ℕ => (n : ℝ) * (δ / 2)) atTop atTop :=
      tendsto_natCast_atTop_atTop.atTop_mul_const (half_pos hδ)
    refine (h4.comp h5).congr fun n => ?_
    simp only [Function.comp_apply]
    rw [Real.inv_rpow two_pos.le, Real.rpow_neg two_pos.le]
  filter_upwards [h1, h2, h3.eventually (ge_mem_nhds (half_pos hε)), eventually_gt_atTop 0] with n h1 h2 h3 hn
  obtain ⟨ω₀⟩ : Nonempty Ω := by
    by_contra h; rw [not_nonempty_iff] at h
    have := measure_univ (μ := μ); rw [Set.univ_eq_empty_iff.2 h, measure_empty] at this; exact zero_ne_one this
  constructor
  · intro k hk
    -- the typical blocks can be encoded with `k` bits
    have hcard : (typical p n δ).card ≤ Fintype.card (Fin k → Bool) := by
      have h4 : ∑ x ∈ typical p n δ, ∏ i, p (x i) ≤ 1 := by
        rw [← measure_block_mem hX hind hp]; exact measureReal_le_one
      have h5 : (typical p n δ).card * (2 : ℝ) ^ (-(n * (entropy p + δ))) ≤ 1 := by
        rw [← nsmul_eq_mul]
        exact (Finset.card_nsmul_le_sum _ _ _ fun x hx => (prod_bounds hn hx).1).trans h4
      have h6 : ((typical p n δ).card : ℝ) ≤ 2 ^ (k : ℝ) := by
        rw [Real.rpow_neg two_pos.le, ← div_eq_mul_inv, div_le_one (by positivity)] at h5
        exact h5.trans (Real.rpow_le_rpow_of_exponent_le one_le_two hk)
      rw [Real.rpow_natCast] at h6
      simp only [Fintype.card_fun, Fintype.card_bool, Fintype.card_fin]
      exact_mod_cast h6
    obtain ⟨φ⟩ : Nonempty ({x // x ∈ typical p n δ} ↪ (Fin k → Bool)) :=
      Function.Embedding.nonempty_of_card_le (by rwa [Fintype.card_coe])
    let enc : (Fin n → α) → (Fin k → Bool) := fun x => if h : x ∈ typical p n δ then φ ⟨x, h⟩ else fun _ => false
    let dec : (Fin k → Bool) → (Fin n → α) := fun y =>
      if h : ∃ x : {x // x ∈ typical p n δ}, φ x = y then h.choose else block X n ω₀
    refine ⟨enc, dec, le_trans (measureReal_mono fun ω hω => ?_) h1⟩
    intro hmem
    refine hω ?_
    have h4 : enc (block X n ω) = φ ⟨_, hmem⟩ := dif_pos hmem
    have h5 : ∃ x : {x // x ∈ typical p n δ}, φ x = φ ⟨_, hmem⟩ := ⟨_, rfl⟩
    rw [h4]
    change (if h : ∃ x : {x // x ∈ typical p n δ}, φ x = φ ⟨_, hmem⟩ then (h.choose : Fin n → α) else _) = _
    rw [dif_pos h5, φ.injective h5.choose_spec]
  · intro k hk enc dec
    have hm : Measurable (block X n) := measurable_pi_iff.2 fun i => hX i
    set C : Finset (Fin n → α) := Finset.univ.filter fun x => dec (enc x) = x with hC
    have hCcard : C.card ≤ 2 ^ k := by
      have : C.card ≤ (Finset.univ : Finset (Fin k → Bool)).card :=
        Finset.card_le_card_of_injOn enc (fun _ _ => Finset.mem_univ _) fun x hx y hy hxy => by
          have hx' := (Finset.mem_filter.1 hx).2
          have hy' := (Finset.mem_filter.1 hy).2
          rw [← hx', ← hy', hxy]
      simpa using this
    have hcompl : μ.real {ω | dec (enc (block X n ω)) ≠ block X n ω} = 1 - μ.real {ω | block X n ω ∈ C} := by
      have h := probReal_compl_eq_one_sub (μ := μ) (hm (Finset.measurableSet C))
      refine Eq.trans ?_ h
      congr 1; ext ω; simp [hC]
    have h4 : μ.real {ω | block X n ω ∈ C} ≤ μ.real {ω | block X n ω ∉ typical p n (δ / 2)} +
        μ.real {ω | block X n ω ∈ C ∩ typical p n (δ / 2)} := by
      refine le_trans (measureReal_mono fun ω hω => ?_) (measureReal_union_le _ _)
      by_cases h : block X n ω ∈ typical p n (δ / 2)
      · exact .inr (Finset.mem_inter.2 ⟨hω, h⟩)
      · exact .inl h
    have h5 : μ.real {ω | block X n ω ∈ C ∩ typical p n (δ / 2)} ≤ (2 : ℝ) ^ (-(n * (δ / 2))) := by
      rw [measure_block_mem hX hind hp]
      calc ∑ x ∈ C ∩ typical p n (δ / 2), ∏ i, p (x i)
          ≤ (C ∩ typical p n (δ / 2)).card • (2 : ℝ) ^ (-(n * (entropy p - δ / 2))) :=
            Finset.sum_le_card_nsmul _ _ _ fun x hx => (prod_bounds hn (Finset.mem_inter.1 hx).2).2
        _ ≤ (2 : ℝ) ^ (k : ℝ) * (2 : ℝ) ^ (-(n * (entropy p - δ / 2))) := by
            rw [nsmul_eq_mul, Real.rpow_natCast]
            gcongr
            exact_mod_cast (Finset.card_le_card Finset.inter_subset_left).trans hCcard
        _ ≤ _ := by
            rw [← Real.rpow_add two_pos]
            exact Real.rpow_le_rpow_of_exponent_le one_le_two (by linarith)
    rw [hcompl]; linarith

end Thousand.SourceCoding
