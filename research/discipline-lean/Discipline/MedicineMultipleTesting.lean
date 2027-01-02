import Mathlib

/-! # Multiple testing (38)

`m` hypotheses are tested with p-values `p i : Ω → ℝ` on a probability space; `H₀` is the set of true
null hypotheses. A p-value is valid if `P (p i ≤ u) ≤ u` for `u ∈ [0, 1]`. -/

namespace Discipline.MultipleTesting

open MeasureTheory ProbabilityTheory Finset

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} {m : ℕ}

/-- The p-values of the true null hypotheses `H₀` are (super)uniform. -/
def Valid (P : Measure Ω) (p : Fin m → Ω → ℝ) (H₀ : Finset (Fin m)) : Prop :=
  ∀ i ∈ H₀, ∀ u ∈ Set.Icc (0 : ℝ) 1, P {ω | p i ω ≤ u} ≤ ENNReal.ofReal u

/-- Union bound over the true null hypotheses. -/
theorem union_bound {p : Fin m → Ω → ℝ} {H₀ : Finset (Fin m)} (h : Valid P p H₀) {α : ℝ}
    (h0 : 0 ≤ α) (h1 : α ≤ 1) :
    P {ω | ∃ i ∈ H₀, p i ω ≤ α / #H₀} ≤ ENNReal.ofReal α := by
  rcases H₀.eq_empty_or_nonempty with rfl | hne
  · simp
  have hc : (1 : ℝ) ≤ #H₀ := by exact_mod_cast hne.card_pos
  have hu : α / #H₀ ∈ Set.Icc (0 : ℝ) 1 :=
    ⟨by positivity, (div_le_one (by linarith)).2 (h1.trans hc)⟩
  calc P {ω | ∃ i ∈ H₀, p i ω ≤ α / #H₀} = P (⋃ i ∈ H₀, {ω | p i ω ≤ α / #H₀}) := by
        congr 1; ext ω; simp
    _ ≤ ∑ i ∈ H₀, P {ω | p i ω ≤ α / #H₀} := measure_biUnion_finset_le _ _
    _ ≤ ∑ i ∈ H₀, ENNReal.ofReal (α / #H₀) := sum_le_sum fun i hi => h i hi _ hu
    _ = ENNReal.ofReal α := by
      rw [sum_const, nsmul_eq_mul, ← ENNReal.ofReal_natCast, ← ENNReal.ofReal_mul (by positivity),
        mul_div_cancel₀ _ (by linarith : (#H₀ : ℝ) ≠ 0)]

/-- Entry 38, **Bonferroni**: rejecting the hypotheses with `p i ≤ α / m` keeps the family-wise error
rate (the probability of rejecting at least one true null hypothesis) at most `α`, whatever the
dependence between the p-values. -/
theorem bonferroni {p : Fin m → Ω → ℝ} {H₀ : Finset (Fin m)} (h : Valid P p H₀) {α : ℝ}
    (h0 : 0 ≤ α) (h1 : α ≤ 1) : P {ω | ∃ i ∈ H₀, p i ω ≤ α / m} ≤ ENNReal.ofReal α := by
  refine (measure_mono ?_).trans (union_bound h h0 h1)
  rintro ω ⟨i, hi, hp⟩
  refine ⟨i, hi, hp.trans (div_le_div_of_nonneg_left h0 ?_ ?_)⟩
  · exact_mod_cast card_pos.2 ⟨i, hi⟩
  · exact_mod_cast (card_le_univ H₀).trans (by simp)

/-- Holm's step-down procedure: sort the p-values increasingly, and reject the hypothesis in position
`k` (counted from `0`) if `p₍ⱼ₎ ≤ α / (m - j)` for all positions `j ≤ k`. -/
def HolmRejects (α : ℝ) (p : Fin m → ℝ) (i : Fin m) : Prop :=
  ∀ j ≤ (Tuple.sort p).symm i, p (Tuple.sort p j) ≤ α / ((m : ℝ) - (j : ℕ))

/-- Entry 38, **Holm**: the step-down procedure keeps the family-wise error rate at most `α`, whatever
the dependence between the p-values. -/
theorem holm {p : Fin m → Ω → ℝ} {H₀ : Finset (Fin m)} (h : Valid P p H₀) {α : ℝ}
    (h0 : 0 ≤ α) (h1 : α ≤ 1) :
    P {ω | ∃ i ∈ H₀, HolmRejects α (fun i => p i ω) i} ≤ ENNReal.ofReal α := by
  refine (measure_mono ?_).trans (union_bound h h0 h1)
  rintro ω ⟨i, hi, hr⟩
  set q := fun i => p i ω
  set σ := Tuple.sort q
  -- the first position holding a true null hypothesis
  obtain ⟨j, hj, hmin⟩ := (Set.toFinite {j | σ j ∈ H₀}).exists_minimal ⟨σ.symm i, by simpa using hi⟩
  have hlt : ∀ l < j, σ l ∉ H₀ := fun l hl hl' => absurd (hmin hl' hl.le) (not_le.2 hl)
  have hji : j ≤ σ.symm i := not_lt.1 fun hl => hlt _ hl (by simpa using hi)
  refine ⟨σ j, hj, (hr j hji).trans (div_le_div_of_nonneg_left h0 ?_ ?_)⟩
  · exact_mod_cast card_pos.2 ⟨i, hi⟩
  · have hc : #(Iio j) ≤ #(H₀ᶜ) := card_le_card_of_injOn σ
      (fun l hl => by simpa using hlt l (by simpa using hl)) σ.injective.injOn
    rw [Fin.card_Iio, card_compl, Fintype.card_fin] at hc
    have h2 : #H₀ ≤ m := (card_le_univ H₀).trans (by simp)
    have h3 : (j : ℕ) + #H₀ ≤ m := by omega
    have h4 : ((j : ℕ) : ℝ) + #H₀ ≤ m := by exact_mod_cast h3
    linarith

/-! ### Benjamini-Hochberg -/

/-- Number of p-values at most `c`. -/
noncomputable def count (p : Fin m → ℝ) (c : ℝ) : ℕ := #{i | p i ≤ c}

/-- In terms of the sorted p-values: `p₍ₖ₎ ≤ c` (positions counted from `0`) exactly when more than `k`
p-values are at most `c`. -/
theorem sorted_le_iff (p : Fin m → ℝ) (k : Fin m) (c : ℝ) :
    p (Tuple.sort p k) ≤ c ↔ (k : ℕ) + 1 ≤ count p c := by
  have hmono : Monotone (p ∘ Tuple.sort p) := Tuple.monotone_sort p
  have hc : count p c = #{j | p (Tuple.sort p j) ≤ c} := by
    rw [count, ← card_map (s := {j | p (Tuple.sort p j) ≤ c}) (Tuple.sort p).toEmbedding]
    congr 1
    ext i
    simp only [mem_filter, mem_univ, true_and, mem_map, Equiv.coe_toEmbedding]
    constructor
    · intro h
      exact ⟨(Tuple.sort p).symm i, by rwa [Equiv.apply_symm_apply], by simp⟩
    · rintro ⟨j, h, rfl⟩
      exact h
  rw [hc]
  constructor
  · intro h
    rw [← Fin.card_Iic]
    exact card_le_card fun j hj => by
      rw [mem_filter]; exact ⟨mem_univ _, (hmono (mem_Iic.1 hj)).trans h⟩
  · intro h
    by_contra hcon
    have : #{j | p (Tuple.sort p j) ≤ c} ≤ #(Iio k) := card_le_card fun j hj => by
      rw [mem_filter] at hj
      rw [mem_Iio]
      by_contra hjk
      exact hcon ((hmono (not_lt.1 hjk)).trans hj.2)
    rw [Fin.card_Iio] at this
    omega

open Classical in
/-- The Benjamini-Hochberg step-up index: the largest `k ≤ m` such that at least `k` p-values are at
most `k q / m`, that is (`sorted_le_iff`) the largest `k` with `p₍ₖ₎ ≤ k q / m`, or `0`. -/
noncomputable def bhIndex (q : ℝ) (p : Fin m → ℝ) : ℕ :=
  Nat.findGreatest (fun k => k ≤ count p (k * q / m)) m

/-- The hypotheses rejected by Benjamini-Hochberg: the `bhIndex` smallest p-values. -/
noncomputable def bhRejects (q : ℝ) (p : Fin m → ℝ) : Finset (Fin m) := {i | p i ≤ bhIndex q p * q / m}

theorem count_mono (p : Fin m → ℝ) {c d : ℝ} (h : c ≤ d) : count p c ≤ count p d :=
  card_le_card fun i hi => by
    rw [mem_filter] at hi ⊢; exact ⟨hi.1, hi.2.trans h⟩

theorem bhIndex_spec (q : ℝ) (p : Fin m → ℝ) : bhIndex q p ≤ count p (bhIndex q p * q / m) := by
  classical
  exact Nat.findGreatest_spec (P := fun k : ℕ => k ≤ count p (k * q / m)) (Nat.zero_le m)
    (Nat.zero_le _)

theorem bhIndex_le (q : ℝ) (p : Fin m → ℝ) : bhIndex q p ≤ m := by
  classical exact Nat.findGreatest_le _

theorem le_bhIndex {q : ℝ} {p : Fin m → ℝ} {k : ℕ} (hk : k ≤ m) (h : k ≤ count p (k * q / m)) :
    k ≤ bhIndex q p := by
  classical exact Nat.le_findGreatest (P := fun k : ℕ => k ≤ count p (k * q / m)) hk h

/-- Exactly `bhIndex` hypotheses are rejected. -/
theorem card_bhRejects {q : ℝ} (hq : 0 ≤ q) (p : Fin m → ℝ) : #(bhRejects q p) = bhIndex q p := by
  refine le_antisymm ?_ (bhIndex_spec q p)
  have h1 : #(bhRejects q p) ≤ m := (card_le_univ _).trans (by simp)
  by_contra hlt
  push Not at hlt
  have hle : ((bhIndex q p : ℕ) : ℝ) ≤ #(bhRejects q p) := by exact_mod_cast hlt.le
  have := le_bhIndex (q := q) (p := p) h1 (count_mono p (by gcongr))
  omega

/-- Two vectors whose counts agree from the larger of two indices on have the same index. -/
theorem bhIndex_congr {q : ℝ} {p p' : Fin m → ℝ}
    (h : ∀ k : ℕ, bhIndex q p ≤ k → k ≤ m → count p (k * q / m) = count p' (k * q / m)) :
    bhIndex q p = bhIndex q p' := by
  have h1 : bhIndex q p ≤ bhIndex q p' := le_bhIndex (bhIndex_le q p) (by
    rw [← h _ le_rfl (bhIndex_le q p)]; exact bhIndex_spec q p)
  refine le_antisymm h1 (le_bhIndex (bhIndex_le q p') ?_)
  rw [h _ h1 (bhIndex_le q p')]
  exact bhIndex_spec q p'

/-- Leave-one-out: hypothesis `i` is rejected exactly when `p i` passes the threshold given by the
index with `p i` replaced by `0`, and then the two indices agree. -/
theorem leave_one_out {q : ℝ} (hq : 0 ≤ q) (p : Fin m → ℝ) (i : Fin m) :
    (i ∈ bhRejects q p ↔ p i ≤ bhIndex q (Function.update p i 0) * q / m) ∧
    (i ∈ bhRejects q p → bhIndex q p = bhIndex q (Function.update p i 0)) := by
  have hcount : ∀ c, 0 ≤ c → p i ≤ c → count p c = count (Function.update p i 0) c := fun c hc h => by
    unfold count
    congr 1
    ext j
    rw [mem_filter, mem_filter]
    by_cases hj : j = i
    · subst hj; simp [h, hc]
    · simp [hj]
  have hthr : ∀ {k l : ℕ}, k ≤ l → (k : ℝ) * q / m ≤ l * q / m := fun h => by gcongr
  have hnn : ∀ k : ℕ, (0 : ℝ) ≤ k * q / m := fun k => by positivity
  have hmem : i ∈ bhRejects q p ↔ p i ≤ bhIndex q p * q / m := by simp [bhRejects]
  have key : i ∈ bhRejects q p → bhIndex q p = bhIndex q (Function.update p i 0) := fun h =>
    bhIndex_congr fun k hk _ => hcount _ (hnn k) ((hmem.1 h).trans (hthr hk))
  refine ⟨⟨fun h => by rw [← key h]; exact hmem.1 h, fun h => ?_⟩, key⟩
  have := bhIndex_congr (q := q) (p := Function.update p i 0) (p' := p) fun k hk _ =>
    (hcount _ (hnn k) (h.trans (hthr hk))).symm
  rw [hmem, ← this]; exact h

theorem measurable_bhIndex (q : ℝ) : Measurable (bhIndex (m := m) q) := by
  classical
  refine measurable_findGreatest fun k _ => ?_
  have hc : Measurable fun p : Fin m → ℝ => count p (k * q / m) := by
    have : (fun p : Fin m → ℝ => count p (k * q / m)) =
        fun p => ∑ i, if p i ≤ (k * q / m : ℝ) then 1 else 0 := by
      funext p; rw [count, card_filter]
    rw [this]
    exact Finset.measurable_sum _ fun i _ =>
      Measurable.ite (measurableSet_le (measurable_pi_apply i) measurable_const) measurable_const
        measurable_const
  exact hc (measurableSet_Ici (a := k))

/-- The false discovery proportion: the share of true null hypotheses among the rejected ones (`0` if
nothing is rejected). -/
noncomputable def fdp (q : ℝ) (H₀ : Finset (Fin m)) (p : Fin m → ℝ) : ℝ :=
  #(bhRejects q p ∩ H₀) / #(bhRejects q p)

/-- Entry 38, **Benjamini-Hochberg**: if the p-values are independent and those of the true null
hypotheses are valid, the false discovery rate `E[#false rejections / #rejections]` of the step-up
procedure at level `q` is at most `(m₀ / m) q`, hence at most `q`. -/
theorem benjamini_hochberg [IsProbabilityMeasure P] {p : Fin m → Ω → ℝ} {H₀ : Finset (Fin m)}
    (hmeas : ∀ i, Measurable (p i)) (hind : iIndepFun p P) (h : Valid P p H₀) {q : ℝ} (h0 : 0 ≤ q)
    (h1 : q ≤ 1) :
    ∫ ω, fdp q H₀ (fun i => p i ω) ∂P ≤ #H₀ / m * q ∧ (#H₀ : ℝ) / m * q ≤ q := by
  classical
  have hcard : #H₀ ≤ m := (card_le_univ H₀).trans (by simp)
  refine ⟨?_, ?_⟩
  swap
  · refine mul_le_of_le_one_left h0 (div_le_one_of_le₀ (by exact_mod_cast hcard) (Nat.cast_nonneg _))
  rcases Nat.eq_zero_or_pos m with rfl | hm
  · have : ∀ x : Fin 0 → ℝ, bhRejects q x = ∅ := fun _ => eq_empty_of_isEmpty _
    simp [fdp, this]
  have hm' : (0 : ℝ) < m := by exact_mod_cast hm
  -- leave-one-out index
  let K : Fin m → Ω → ℕ := fun i ω => bhIndex q (Function.update (fun j => p j ω) i 0)
  have hpm : Measurable fun ω => fun j => p j ω := measurable_pi_lambda hmeas
  have hK : ∀ i, Measurable (K i) := fun i => (measurable_bhIndex q).comp (by fun_prop)
  let A : Fin m → ℕ → Set Ω := fun i k => {ω | p i ω ≤ k * q / m}
  let B : Fin m → ℕ → Set Ω := fun i k => {ω | K i ω = k}
  have hA : ∀ i k, MeasurableSet (A i k) := fun i k => measurableSet_le (hmeas i) measurable_const
  have hB : ∀ i k, MeasurableSet (B i k) := fun i k => hK i (measurableSet_singleton k)
  -- pointwise expansion
  have hpt : ∀ ω, fdp q H₀ (fun i => p i ω) =
      ∑ i ∈ H₀, ∑ k ∈ Icc 1 m, (1 / (k : ℝ)) * (A i k ∩ B i k).indicator 1 ω := fun ω => by
    set x := fun i => p i ω
    have e1 : fdp q H₀ x = ∑ i ∈ H₀, if i ∈ bhRejects q x then 1 / (bhIndex q x : ℝ) else 0 := by
      rw [fdp, card_bhRejects h0, ← sum_filter, sum_const, nsmul_eq_mul, mul_one_div, inter_comm,
        ← filter_mem_eq_inter]
    rw [e1]
    refine sum_congr rfl fun i _ => ?_
    obtain ⟨l1, l2⟩ := leave_one_out h0 x i
    by_cases hi : i ∈ bhRejects q x
    · have hKi : K i ω = bhIndex q x := (l2 hi).symm
      have hpos : 1 ≤ bhIndex q x := by rw [← card_bhRejects h0]; exact card_pos.2 ⟨i, hi⟩
      rw [if_pos hi, sum_eq_single (bhIndex q x)]
      · have : ω ∈ A i (bhIndex q x) ∩ B i (bhIndex q x) := ⟨by
          have := l1.1 hi; rw [← l2 hi] at this; exact this, hKi⟩
        simp [Set.indicator_of_mem this]
      · intro k _ hk
        rw [Set.indicator_of_notMem, mul_zero]
        exact fun hmem => hk (hmem.2.symm.trans hKi)
      · intro hn
        exact absurd (mem_Icc.2 ⟨hpos, bhIndex_le q x⟩) hn
    · rw [if_neg hi, sum_eq_zero]
      intro k _
      rw [Set.indicator_of_notMem, mul_zero]
      rintro ⟨ha, hb⟩
      have hb : K i ω = k := hb
      have ha : x i ≤ k * q / m := ha
      rw [← hb] at ha
      exact hi (l1.2 ha)
  have hint : ∀ (i : Fin m) (k : ℕ), Integrable (fun ω => (1 / (k : ℝ)) * (A i k ∩ B i k).indicator 1 ω) P :=
    fun i k => ((integrable_const (1 : ℝ)).indicator ((hA i k).inter (hB i k))).const_mul _
  rw [integral_congr_ae (ae_of_all _ hpt), integral_finsetSum _ fun i _ =>
    integrable_finsetSum _ fun k _ => hint i k]
  -- independence of `p i` and the leave-one-out index
  have hindep : ∀ i k, P.real (A i k ∩ B i k) = P.real (A i k) * P.real (B i k) := fun i k => by
    have h2 := hind.indepFun_finset {i} (univ.erase i) (by simp) hmeas
    let f : (({i} : Finset (Fin m)) → ℝ) → ℝ := fun v => v ⟨i, by simp⟩
    let g : (↥(univ.erase i) → ℝ) → ℕ := fun v =>
      bhIndex q fun j => if hj : j ∈ univ.erase i then v ⟨j, hj⟩ else 0
    have hf : Measurable f := measurable_pi_apply _
    have hg : Measurable g := (measurable_bhIndex q).comp (measurable_pi_lambda fun j => by
      by_cases hj : j ∈ univ.erase i
      · simp only [hj, dif_pos]; exact measurable_pi_apply _
      · simp only [hj, dif_neg, not_false_eq_true]; exact measurable_const)
    have h3 := h2.comp hf hg
    have e2 : g ∘ (fun ω (j : (univ.erase i : Finset (Fin m))) => p j ω) = K i := by
      funext ω
      simp only [g, K, Function.comp]
      congr 1
      funext j
      by_cases hj : j = i
      · subst hj; simp
      · simp [hj]
    rw [e2] at h3
    have := h3.measure_inter_preimage_eq_mul (Set.Iic (k * q / m : ℝ)) {k} measurableSet_Iic
      (measurableSet_singleton k)
    rw [measureReal_def, measureReal_def, measureReal_def, ← ENNReal.toReal_mul]
    exact congrArg _ this
  have hterm : ∀ i ∈ H₀, ∫ ω, ∑ k ∈ Icc 1 m, (1 / (k : ℝ)) * (A i k ∩ B i k).indicator 1 ω ∂P ≤
      q / m := fun i hi => by
    rw [integral_finsetSum _ fun k _ => hint i k]
    calc ∑ k ∈ Icc 1 m, ∫ ω, (1 / (k : ℝ)) * (A i k ∩ B i k).indicator 1 ω ∂P
        ≤ ∑ k ∈ Icc 1 m, q / m * P.real (B i k) := by
          refine sum_le_sum fun k hk => ?_
          rw [mem_Icc] at hk
          have hk0 : (0 : ℝ) < k := by exact_mod_cast hk.1
          have hkm : (k : ℝ) ≤ m := by exact_mod_cast hk.2
          rw [integral_const_mul, integral_indicator_one ((hA i k).inter (hB i k)), hindep]
          have hu : (k : ℝ) * q / m ∈ Set.Icc (0 : ℝ) 1 := ⟨by positivity, by
            rw [div_le_one hm']; nlinarith⟩
          have h5 : P.real (A i k) ≤ k * q / m := by
            rw [measureReal_def]
            exact ENNReal.toReal_le_of_le_ofReal hu.1 (h i hi _ hu)
          calc 1 / (k : ℝ) * (P.real (A i k) * P.real (B i k))
              ≤ 1 / (k : ℝ) * (k * q / m * P.real (B i k)) := by gcongr
            _ = q / m * P.real (B i k) := by field_simp
      _ = q / m * ∑ k ∈ Icc 1 m, P.real (B i k) := by rw [mul_sum]
      _ ≤ q / m * 1 := by
          refine mul_le_mul_of_nonneg_left ?_ (by positivity)
          rw [← measureReal_biUnion_finset (fun k _ l _ hkl => Set.disjoint_left.2 fun ω (h1 : K i ω = k)
            (h2 : K i ω = l) => hkl (h1.symm.trans h2)) fun k _ => hB i k]
          exact measureReal_le_one
      _ = q / m := mul_one _
  calc _ ≤ ∑ i ∈ H₀, q / m := sum_le_sum hterm
    _ = #H₀ / m * q := by rw [sum_const, nsmul_eq_mul]; ring

end Discipline.MultipleTesting
