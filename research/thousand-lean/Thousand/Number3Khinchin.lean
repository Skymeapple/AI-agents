import Mathlib.NumberTheory.WellApproximable
import Mathlib.MeasureTheory.Group.AddCircle
import Mathlib.MeasureTheory.OuterMeasure.BorelCantelli
import Mathlib.Tactic

/-! # Khinchin's theorem on Diophantine approximation -/

open MeasureTheory Filter Topology Metric

namespace Thousand.Number3Khinchin

local notation "𝕊" => UnitAddCircle

/-! ### Torsion points on the circle -/

theorem real_ball (x : 𝕊) {r : ℝ} (hr : 0 ≤ r) : (volume : Measure 𝕊).real (ball x r) = min 1 (2 * r) := by
  rw [measureReal_def, ← measure_congr AddCircle.closedBall_ae_eq_ball, AddCircle.volume_closedBall,
    ENNReal.toReal_ofReal (le_min zero_le_one (by linarith))]

theorem sep {L : ℕ} (hL : 0 < L) {d : 𝕊} (h : L • d = 0) (hd : d ≠ 0) : 1 / (L : ℝ) ≤ ‖d‖ := by
  have h1 : IsOfFinAddOrder d := isOfFinAddOrder_iff_nsmul_eq_zero.2 ⟨L, hL, h⟩
  have h2 := AddCircle.le_add_order_smul_norm_of_isOfFinAddOrder h1 hd
  have h3 : (addOrderOf d : ℝ) ≤ L := by exact_mod_cast Nat.le_of_dvd hL (addOrderOf_dvd_of_nsmul_eq_zero h)
  have hL' : (0 : ℝ) < L := by exact_mod_cast hL
  rw [div_le_iff₀ hL']
  rw [nsmul_eq_mul] at h2
  nlinarith [norm_nonneg d]

theorem disj {L : ℕ} (hL : 0 < L) (s : Finset 𝕊) (h : ∀ d ∈ s, L • d = 0) {r : ℝ} (hr : r ≤ 1 / (2 * L)) :
    (s : Set 𝕊).PairwiseDisjoint fun d => ball d r := by
  intro d hd d' hd' hne
  refine ball_disjoint_ball ?_
  rw [dist_eq_norm]
  refine le_trans ?_ (sep hL (by rw [smul_sub, h d hd, h d' hd', sub_zero]) (sub_ne_zero.2 hne))
  have hL' : (0 : ℝ) < L := by exact_mod_cast hL
  have : 1 / (2 * (L : ℝ)) + 1 / (2 * L) = 1 / L := by field_simp; norm_num
  linarith

theorem real_union {L : ℕ} (hL : 0 < L) (s : Finset 𝕊) (h : ∀ d ∈ s, L • d = 0) {r : ℝ} (h0 : 0 ≤ r)
    (hr : r ≤ 1 / (2 * L)) : (volume : Measure 𝕊).real (⋃ d ∈ s, ball d r) = s.card * (2 * r) := by
  rw [measureReal_biUnion_finset (disj hL s h hr) fun _ _ => measurableSet_ball]
  rw [Finset.sum_congr rfl fun d _ => real_ball d h0, Finset.sum_const, nsmul_eq_mul, min_eq_right]
  have hL' : (1 : ℝ) ≤ L := by exact_mod_cast hL
  have : 1 / (2 * (L : ℝ)) ≤ 1 / 2 := by
    apply one_div_le_one_div_of_le <;> linarith
  linarith

theorem card_le {L : ℕ} (hL : 0 < L) (s : Finset 𝕊) (h : ∀ d ∈ s, L • d = 0) : s.card ≤ L := by
  have hL' : (0 : ℝ) < L := by exact_mod_cast hL
  have h1 := real_union hL s h (r := 1 / (2 * L)) (by positivity) le_rfl
  have h2 : (volume : Measure 𝕊).real (⋃ d ∈ s, ball d (1 / (2 * (L : ℝ)))) ≤ 1 := by
    rw [measureReal_def]
    refine ENNReal.toReal_le_of_le_ofReal zero_le_one ((measure_mono (Set.subset_univ _)).trans ?_)
    rw [UnitAddCircle.measure_univ, ENNReal.ofReal_one]
  rw [h1, show 2 * (1 / (2 * (L : ℝ))) = 1 / L by field_simp, mul_one_div, div_le_one hL'] at h2
  exact_mod_cast h2

theorem card_le_norm {L : ℕ} (hL : 0 < L) (s : Finset 𝕊) (h : ∀ d ∈ s, L • d = 0) (h0 : ∀ d ∈ s, d ≠ 0)
    {R : ℝ} (hR : 0 ≤ R) (hn : ∀ d ∈ s, ‖d‖ < R) : (s.card : ℝ) ≤ 2 * R * L := by
  classical
  have hL' : (0 : ℝ) < L := by exact_mod_cast hL
  rcases s.eq_empty_or_nonempty with rfl | ⟨d, hd⟩
  · simp; positivity
  have hRpos : 0 < R := (norm_nonneg d).trans_lt (hn d hd)
  set r : ℝ := 1 / (2 * L) with hr
  have hr0 : 0 < r := by positivity
  have h1 := real_union hL (insert 0 s) (by simpa using h) (r := r) hr0.le le_rfl
  have h2 : (volume : Measure 𝕊).real (⋃ d ∈ insert 0 s, ball d r) ≤ 2 * (R + r) := by
    refine (measureReal_mono (?_ : _ ⊆ ball (0 : 𝕊) (R + r)) (measure_ne_top _ _)).trans ?_
    · refine Set.iUnion₂_subset fun d hd => ball_subset_ball' ?_
      rw [dist_zero_right]
      rcases Finset.mem_insert.1 hd with rfl | hd
      · rw [norm_zero]; linarith
      · linarith [hn d hd]
    · rw [real_ball _ (by positivity)]; exact min_le_right _ _
  rw [h1, Finset.card_insert_of_notMem fun h => h0 0 h rfl] at h2
  push_cast at h2
  have h3 : (s.card : ℝ) * r ≤ R := by linarith
  have h4 : r * (2 * L) = 1 := by rw [hr]; field_simp
  calc (s.card : ℝ) = s.card * r * (2 * L) := by rw [mul_assoc, h4, mul_one]
    _ ≤ R * (2 * L) := by gcongr
    _ = 2 * R * L := by ring

/-- The points of order `q`. -/
noncomputable def X (q : ℕ) : Finset 𝕊 :=
  if hq : 0 < q then (AddCircle.finite_setOfPred_addOrderOf_eq (1 : ℝ) hq).toFinset else ∅

theorem mem_X {q : ℕ} (hq : 0 < q) {b : 𝕊} : b ∈ X q ↔ addOrderOf b = q := by
  rw [X, dif_pos hq]; simp

theorem card_X {q : ℕ} : (X q).card = q.totient := by
  rcases Nat.eq_zero_or_pos q with rfl | hq
  · simp [X]
  · have h1 := AddCircle.card_addOrderOf_eq_totient (𝕜 := ℝ) (p := 1) (n := q)
    have h2 : (X q).card = {u : 𝕊 | addOrderOf u = q}.ncard := by
      rw [X, dif_pos hq, ← Set.ncard_eq_toFinset_card _ (AddCircle.finite_setOfPred_addOrderOf_eq (1 : ℝ) hq)]
    rw [h2, ← h1]; rfl

theorem smul_X {q : ℕ} (hq : 0 < q) {b : 𝕊} (hb : b ∈ X q) : q • b = 0 := by
  rw [← (mem_X hq).1 hb]; exact addOrderOf_nsmul_eq_zero b

/-- The set of points close to a point of order `q`. -/
noncomputable def E (q : ℕ) (r : ℝ) : Set 𝕊 := ⋃ b ∈ X q, ball b r

theorem E_eq {q : ℕ} (hq : 0 < q) (r : ℝ) : E q r = approxAddOrderOf 𝕊 q r := by
  ext x
  simp [E, mem_approx_add_orderOf_iff, mem_X hq]

theorem measurable_E (q : ℕ) (r : ℝ) : MeasurableSet (E q r) :=
  Finset.measurableSet_biUnion _ fun _ _ => measurableSet_ball

theorem real_E {q : ℕ} {r : ℝ} (h0 : 0 ≤ r) (hr : r ≤ 1 / (2 * q)) :
    (volume : Measure 𝕊).real (E q r) = q.totient * (2 * r) := by
  rcases Nat.eq_zero_or_pos q with rfl | hq
  · simp [E, X]
  · rw [E, real_union hq _ (fun d hd => smul_X hq hd) h0 hr, card_X]

theorem real_E_le (q : ℕ) {r : ℝ} (h0 : 0 ≤ r) : (volume : Measure 𝕊).real (E q r) ≤ q.totient * (2 * r) := by
  refine (measureReal_biUnion_finset_le _ _).trans ?_
  refine (Finset.sum_le_sum fun d _ => (real_ball d h0).trans_le (min_le_right _ _)).trans_eq ?_
  rw [Finset.sum_const, nsmul_eq_mul, card_X]

theorem real_inter_le {q r : ℕ} (hq : 0 < q) (hr : 0 < r) (hqr : q ≠ r) {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) :
    (volume : Measure 𝕊).real (E q a ∩ E r b) ≤ 8 * (q * a) * (r * b) := by
  classical
  set P := (X q ×ˢ X r).filter fun x => ‖x.1 - x.2‖ < a + b with hP
  have hq' : (0 : ℝ) < q := by exact_mod_cast hq
  have hr' : (0 : ℝ) < r := by exact_mod_cast hr
  have h1 : E q a ∩ E r b ⊆ ⋃ x ∈ P, ball x.1 a ∩ ball x.2 b := by
    rintro y ⟨h1, h2⟩
    obtain ⟨c, hc, hyc⟩ := Set.mem_iUnion₂.1 h1
    obtain ⟨d, hd, hyd⟩ := Set.mem_iUnion₂.1 h2
    refine Set.mem_iUnion₂.2 ⟨(c, d), Finset.mem_filter.2 ⟨Finset.mem_product.2 ⟨hc, hd⟩, ?_⟩, hyc, hyd⟩
    rw [← dist_eq_norm]
    rw [mem_ball] at hyc hyd
    rw [dist_comm] at hyc
    exact (dist_triangle c y d).trans_lt (add_lt_add hyc hyd)
  have h2 : (volume : Measure 𝕊).real (E q a ∩ E r b) ≤ P.card * (2 * min a b) := by
    refine (measureReal_mono h1 (measure_ne_top _ _)).trans ((measureReal_biUnion_finset_le _ _).trans ?_)
    rw [← nsmul_eq_mul]
    refine Finset.sum_le_card_nsmul _ _ _ fun x _ => ?_
    have e1 := (measureReal_mono (Set.inter_subset_left : ball x.1 a ∩ ball x.2 b ⊆ _) (measure_ne_top _ _)).trans
      ((real_ball x.1 ha).trans_le (min_le_right _ _))
    have e2 := (measureReal_mono (Set.inter_subset_right : ball x.1 a ∩ ball x.2 b ⊆ _) (measure_ne_top _ _)).trans
      ((real_ball x.2 hb).trans_le (min_le_right _ _))
    rcases le_total a b with h | h
    · rwa [min_eq_left h]
    · rwa [min_eq_right h]
  have hg : 0 < Nat.gcd q r := Nat.gcd_pos_of_pos_left _ hq
  have hl : 0 < Nat.lcm q r := Nat.lcm_pos hq hr
  have h3 : P.card ≤ Nat.gcd q r * (P.image fun x => x.1 - x.2).card := by
    refine Finset.card_le_mul_card_image _ _ fun d _ => ?_
    rcases (P.filter fun x => x.1 - x.2 = d).eq_empty_or_nonempty with h | ⟨x₀, hx₀⟩
    · rw [h]; simp
    · rw [← Finset.card_image_of_injOn (f := fun x : 𝕊 × 𝕊 => x.1 - x₀.1)]
      · refine card_le hg _ fun y hy => ?_
        obtain ⟨x, hx, rfl⟩ := Finset.mem_image.1 hy
        rw [Finset.mem_filter] at hx hx₀
        have e1 := Finset.mem_product.1 (Finset.mem_filter.1 hx.1).1
        have e2 := Finset.mem_product.1 (Finset.mem_filter.1 hx₀.1).1
        have e3 : x.1 - x₀.1 = x.2 - x₀.2 := by
          have := hx.2.trans hx₀.2.symm
          rw [sub_eq_sub_iff_add_eq_add] at this ⊢
          rw [this, add_comm]
        refine addOrderOf_dvd_iff_nsmul_eq_zero.1 (Nat.dvd_gcd (addOrderOf_dvd_of_nsmul_eq_zero ?_)
          (addOrderOf_dvd_of_nsmul_eq_zero ?_))
        · rw [smul_sub, smul_X hq e1.1, smul_X hq e2.1, sub_zero]
        · rw [e3, smul_sub, smul_X hr e1.2, smul_X hr e2.2, sub_zero]
      · intro x hx y hy hxy
        have hx := (Finset.mem_filter.1 hx).2
        have hy := (Finset.mem_filter.1 hy).2
        have h4 : x.1 = y.1 := sub_left_injective hxy
        refine Prod.ext h4 ?_
        rw [← hy, h4] at hx
        exact sub_right_injective hx
  have h4 : ((P.image fun x => x.1 - x.2).card : ℝ) ≤ 2 * (a + b) * Nat.lcm q r := by
    refine card_le_norm hl _ (fun d hd => ?_) (fun d hd => ?_) (by positivity) fun d hd => ?_ <;>
    obtain ⟨x, hx, rfl⟩ := Finset.mem_image.1 hd <;>
    have e1 := Finset.mem_product.1 (Finset.mem_filter.1 hx).1
    · obtain ⟨k, hk⟩ := Nat.dvd_lcm_left q r
      obtain ⟨l, hl⟩ := Nat.dvd_lcm_right q r
      rw [smul_sub]
      nth_rw 1 [hk]
      rw [hl, mul_comm q, mul_comm r, mul_smul, mul_smul, smul_X hq e1.1, smul_X hr e1.2]
      simp
    · intro h
      rw [sub_eq_zero] at h
      exact hqr (((mem_X hq).1 e1.1).symm.trans ((congrArg addOrderOf h).trans ((mem_X hr).1 e1.2)))
    · exact (Finset.mem_filter.1 hx).2
  have h5 : (P.card : ℝ) ≤ 2 * (a + b) * (q * r) := by
    have e1 : (P.card : ℝ) ≤ Nat.gcd q r * (P.image fun x => x.1 - x.2).card := by exact_mod_cast h3
    have e2 : (Nat.gcd q r : ℝ) * Nat.lcm q r = q * r := by exact_mod_cast Nat.gcd_mul_lcm q r
    calc (P.card : ℝ) ≤ _ := e1
      _ ≤ Nat.gcd q r * (2 * (a + b) * Nat.lcm q r) := by gcongr
      _ = 2 * (a + b) * (Nat.gcd q r * Nat.lcm q r) := by ring
      _ = _ := by rw [e2]
  have h6 : (a + b) * min a b ≤ 2 * a * b := by
    rcases le_total a b with h | h
    · rw [min_eq_left h]; nlinarith
    · rw [min_eq_right h]; nlinarith
  refine h2.trans ?_
  calc (P.card : ℝ) * (2 * min a b) ≤ 2 * (a + b) * (q * r) * (2 * min a b) :=
        mul_le_mul_of_nonneg_right h5 (by have := le_min ha hb; linarith)
    _ = 4 * (q * r) * ((a + b) * min a b) := by ring
    _ ≤ 4 * (q * r) * (2 * a * b) := by gcongr
    _ = _ := by ring

/-! ### The average of `φ(q) / q` -/

theorem one_sub_sum_le (s : Finset ℕ) (f : ℕ → ℝ) (h0 : ∀ i ∈ s, 0 ≤ f i) (h1 : ∀ i ∈ s, f i ≤ 1) :
    1 - ∑ i ∈ s, f i ≤ ∏ i ∈ s, (1 - f i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | insert a s ha ih =>
    rw [Finset.sum_insert ha, Finset.prod_insert ha]
    have h2 := ih (fun i hi => h0 i (Finset.mem_insert_of_mem hi)) fun i hi => h1 i (Finset.mem_insert_of_mem hi)
    have h3 := h0 a (Finset.mem_insert_self _ _)
    have h4 := h1 a (Finset.mem_insert_self _ _)
    have h5 : 0 ≤ ∑ i ∈ s, f i := Finset.sum_nonneg fun i hi => h0 i (Finset.mem_insert_of_mem hi)
    nlinarith [mul_le_mul_of_nonneg_left h2 (sub_nonneg.2 h4), mul_nonneg h3 h5]

theorem sum_prime_sq (k : ℕ) :
    ∑ p ∈ (Finset.range (2 * k + 3)).filter Nat.Prime, 1 / (p : ℝ) ^ 2 ≤
      1 / 2 - 1 / (4 * ((k : ℝ) + 1)) := by
  induction k with
  | zero =>
    have : (Finset.range (2 * 0 + 3)).filter Nat.Prime = {2} := by decide
    rw [this]; norm_num
  | succ k ih =>
    have h1 : (Finset.range (2 * (k + 1) + 3)).filter Nat.Prime ⊆
        insert (2 * k + 3) ((Finset.range (2 * k + 3)).filter Nat.Prime) := by
      intro p hp
      rw [Finset.mem_filter, Finset.mem_range] at hp
      rw [Finset.mem_insert, Finset.mem_filter, Finset.mem_range]
      by_cases h : p = 2 * k + 3
      · exact Or.inl h
      · refine Or.inr ⟨?_, hp.2⟩
        rcases hp.2.eq_two_or_odd with h2 | h2 <;> omega
    refine (Finset.sum_le_sum_of_subset_of_nonneg h1 fun _ _ _ => by positivity).trans ?_
    rw [Finset.sum_insert (by simp)]
    have h2 : 1 / (((2 * k + 3 : ℕ) : ℝ)) ^ 2 ≤ 1 / (4 * ((k : ℝ) + 1)) - 1 / (4 * ((k : ℝ) + 1 + 1)) := by
      push_cast
      rw [div_sub_div _ _ (by positivity) (by positivity), div_le_div_iff₀ (by positivity) (by positivity)]
      nlinarith [(Nat.cast_nonneg k : (0 : ℝ) ≤ k)]
    push_cast at h2 ⊢
    linarith

theorem sum_totient (Q : ℕ) : (Q : ℝ) / 2 ≤ ∑ i ∈ Finset.range Q, ((i + 1).totient : ℝ) / (i + 1 : ℕ) := by
  classical
  have h1 (i : ℕ) : 1 - ∑ p ∈ (i + 1).primeFactors, 1 / (p : ℝ) ≤ ((i + 1).totient : ℝ) / (i + 1 : ℕ) := by
    refine (one_sub_sum_le _ (fun p => 1 / (p : ℝ)) (fun p _ => by positivity) fun p hp => ?_).trans_eq ?_
    · have : (1 : ℝ) ≤ p := by exact_mod_cast (Nat.prime_of_mem_primeFactors hp).one_lt.le
      rw [div_le_one (by linarith)]; exact this
    · have h2 := Nat.totient_eq_mul_prod_factors (i + 1)
      have h3 : ((i + 1).totient : ℝ) = ((i + 1 : ℕ) : ℝ) * ∏ p ∈ (i + 1).primeFactors, (1 - (p : ℝ)⁻¹) := by
        have h4 := congrArg (fun x : ℚ => (x : ℝ)) h2
        push_cast at h4 ⊢
        exact h4
      rw [h3, mul_div_cancel_left₀ _ (by positivity)]
      simp only [one_div]
  have h4 : ∑ i ∈ Finset.range Q, ∑ p ∈ (i + 1).primeFactors, 1 / (p : ℝ) ≤ Q / 2 := by
    have e1 (i : ℕ) (hi : i ∈ Finset.range Q) : ∑ p ∈ (i + 1).primeFactors, 1 / (p : ℝ) =
        ∑ p ∈ (Finset.range (2 * Q + 3)).filter Nat.Prime, if p ∣ i + 1 then 1 / (p : ℝ) else 0 := by
      rw [← Finset.sum_filter]
      refine Finset.sum_congr (Finset.ext fun p => ?_) fun _ _ => rfl
      rw [Nat.mem_primeFactors, Finset.mem_filter, Finset.mem_filter, Finset.mem_range]
      constructor
      · rintro ⟨h1, h2, h3⟩
        have := Nat.le_of_dvd (Nat.succ_pos i) h2
        have := Finset.mem_range.1 hi
        exact ⟨⟨by omega, h1⟩, h2⟩
      · rintro ⟨⟨-, h1⟩, h2⟩
        exact ⟨h1, h2, Nat.succ_ne_zero i⟩
    rw [Finset.sum_congr rfl e1, Finset.sum_comm]
    have e2 (p : ℕ) (hp : p ∈ (Finset.range (2 * Q + 3)).filter Nat.Prime) :
        (∑ i ∈ Finset.range Q, if p ∣ i + 1 then 1 / (p : ℝ) else 0) ≤ Q * (1 / (p : ℝ) ^ 2) := by
      have hp0 : (0 : ℝ) < p := by exact_mod_cast (Finset.mem_filter.1 hp).2.pos
      rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul]
      have e3 : ((Finset.range Q).filter fun i => p ∣ i + 1).card = Q / p := by
        rw [Nat.card_multiples]
      rw [e3]
      calc ((Q / p : ℕ) : ℝ) * (1 / p) ≤ (Q / p : ℝ) * (1 / p) :=
            mul_le_mul_of_nonneg_right Nat.cast_div_le (by positivity)
        _ = _ := by field_simp
    refine (Finset.sum_le_sum e2).trans ?_
    rw [← Finset.mul_sum, div_eq_mul_one_div]
    refine mul_le_mul_of_nonneg_left ((sum_prime_sq Q).trans ?_) (Nat.cast_nonneg _)
    have : 0 ≤ 1 / (4 * ((Q : ℝ) + 1)) := by positivity
    linarith
  have h5 := Finset.sum_le_sum fun i (_ : i ∈ Finset.range Q) => h1 i
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_range, nsmul_eq_mul, mul_one] at h5
  linarith

theorem abel (ψ a : ℕ → ℝ) (hψ : Antitone ψ) (h0 : ∀ n, 0 ≤ ψ n) (ha : ∀ n, 0 ≤ ∑ i ∈ Finset.range n, a i) (n : ℕ) :
    0 ≤ ∑ i ∈ Finset.range n, ψ i * a i := by
  rcases n with - | n
  · simp
  suffices h : ψ n * ∑ i ∈ Finset.range (n + 1), a i ≤ ∑ i ∈ Finset.range (n + 1), ψ i * a i from
    (mul_nonneg (h0 n) (ha _)).trans h
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_range_succ _ (n + 1), Finset.sum_range_succ _ (n + 1), mul_add]
    have := mul_le_mul_of_nonneg_right (hψ (Nat.le_succ n)) (ha (n + 1))
    exact add_le_add_left (this.trans ih) _

theorem sum_psi (ψ : ℕ → ℝ) (hψ : Antitone ψ) (h0 : ∀ n, 0 ≤ ψ n) (n : ℕ) :
    ∑ i ∈ Finset.range n, ψ i ≤ ∑ i ∈ Finset.range n, 2 * ψ i * (((i + 1).totient : ℝ) / (i + 1 : ℕ)) := by
  have := abel ψ (fun i => ((i + 1).totient : ℝ) / (i + 1 : ℕ) - 1 / 2) hψ h0 (fun n => by
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    linarith [sum_totient n]) n
  have h2 : ∑ i ∈ Finset.range n, 2 * ψ i * (((i + 1).totient : ℝ) / (i + 1 : ℕ)) - ∑ i ∈ Finset.range n, ψ i =
      2 * ∑ i ∈ Finset.range n, ψ i * (((i + 1).totient : ℝ) / (i + 1 : ℕ) - 1 / 2) := by
    rw [← Finset.sum_sub_distrib, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by ring
  linarith

/-! ### The second moment method -/

theorem second_moment {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω) [IsFiniteMeasure μ] (s : Finset ℕ)
    (A : ℕ → Set Ω) (hA : ∀ i, MeasurableSet (A i)) (t : ℝ) :
    2 * t * ∑ i ∈ s, μ.real (A i) - t ^ 2 * ∑ i ∈ s, ∑ j ∈ s, μ.real (A i ∩ A j) ≤ μ.real (⋃ i ∈ s, A i) := by
  classical
  let g : Set Ω → Ω → ℝ := fun B => B.indicator 1
  have hint (B : Set Ω) (hB : MeasurableSet B) : Integrable (g B) μ := (integrable_const 1).indicator hB
  have hval (B : Set Ω) (hB : MeasurableSet B) : ∫ x, g B x ∂μ = μ.real B := integral_indicator_one hB
  have hU : MeasurableSet (⋃ i ∈ s, A i) := Finset.measurableSet_biUnion _ fun i _ => hA i
  rw [← hval _ hU]
  have h1 : ∑ i ∈ s, μ.real (A i) = ∫ x, ∑ i ∈ s, g (A i) x ∂μ := by
    rw [integral_finsetSum _ fun i _ => hint _ (hA i)]
    exact Finset.sum_congr rfl fun i _ => (hval _ (hA i)).symm
  have h2 : ∑ i ∈ s, ∑ j ∈ s, μ.real (A i ∩ A j) = ∫ x, ∑ i ∈ s, ∑ j ∈ s, g (A i ∩ A j) x ∂μ := by
    rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => hint _ ((hA i).inter (hA j))]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [integral_finsetSum _ fun j _ => hint _ ((hA i).inter (hA j))]
    exact Finset.sum_congr rfl fun j _ => (hval _ ((hA i).inter (hA j))).symm
  have i1 : Integrable (fun x => ∑ i ∈ s, g (A i) x) μ := integrable_finsetSum _ fun i _ => hint _ (hA i)
  have i2 : Integrable (fun x => ∑ i ∈ s, ∑ j ∈ s, g (A i ∩ A j) x) μ :=
    integrable_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => hint _ ((hA i).inter (hA j))
  rw [h1, h2, ← integral_const_mul, ← integral_const_mul, ← integral_sub (i1.const_mul _) (i2.const_mul _)]
  refine integral_mono ((i1.const_mul _).sub (i2.const_mul _)) (hint _ hU) fun x => ?_
  have h3 : ∑ i ∈ s, ∑ j ∈ s, g (A i ∩ A j) x = (∑ i ∈ s, g (A i) x) ^ 2 := by
    rw [sq, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    simp only [g, Set.indicator_apply, Set.mem_inter_iff, Pi.one_apply]
    split_ifs <;> simp_all
  change 2 * t * ∑ i ∈ s, g (A i) x - t ^ 2 * ∑ i ∈ s, ∑ j ∈ s, g (A i ∩ A j) x ≤ g (⋃ i ∈ s, A i) x
  rw [h3]
  by_cases hx : x ∈ ⋃ i ∈ s, A i
  · have : g (⋃ i ∈ s, A i) x = 1 := Set.indicator_of_mem hx _
    rw [this]
    nlinarith [sq_nonneg (t * ∑ i ∈ s, g (A i) x - 1)]
  · have h4 : ∑ i ∈ s, g (A i) x = 0 := Finset.sum_eq_zero fun i hi =>
      Set.indicator_of_notMem (fun h => hx (Set.mem_iUnion₂.2 ⟨i, hi, h⟩)) _
    have : g (⋃ i ∈ s, A i) x = 0 := Set.indicator_of_notMem hx _
    rw [h4, this]; simp

theorem union_ge (ψ : ℕ → ℝ) (hψ : Antitone ψ) (h0 : ∀ n, 0 ≤ ψ n) (h1 : ∀ n, ψ n ≤ 1 / 4)
    (hdiv : Tendsto (fun n => ∑ i ∈ Finset.range n, ψ i) atTop atTop) (M : ℕ) :
    1 / 40 ≤ (volume : Measure 𝕊).real (⋃ i ≥ M, E (i + 1) (ψ i / (i + 1 : ℕ))) := by
  classical
  set μ := (volume : Measure 𝕊)
  set B : ℕ → Set 𝕊 := fun i => E (i + 1) (ψ i / (i + 1 : ℕ)) with hB
  have hBm (i) : MeasurableSet (B i) := measurable_E _ _
  have hpos (i : ℕ) : (0 : ℝ) < (i + 1 : ℕ) := by positivity
  have hv (i : ℕ) : μ.real (B i) = 2 * ψ i * (((i + 1).totient : ℝ) / (i + 1 : ℕ)) := by
    rw [hB]
    dsimp only
    rw [real_E (div_nonneg (h0 i) (hpos i).le)]
    · ring
    · rw [div_le_div_iff₀ (hpos i) (by have := hpos i; positivity)]
      have := hpos i
      nlinarith [h1 i]
  have hv' (i : ℕ) : μ.real (B i) ≤ 2 * ψ i := by
    rw [hv]
    refine mul_le_of_le_one_right (by linarith [h0 i]) ?_
    rw [div_le_one (hpos i)]
    exact_mod_cast Nat.totient_le _
  set A : ℕ → ℝ := fun n => ∑ i ∈ Finset.range n, ψ i
  obtain ⟨Q, hQ1, hQ2, hQ3⟩ : ∃ Q, M ≤ Q ∧ 1 ≤ A Q ∧ 4 * A M ≤ A Q :=
    ((eventually_ge_atTop M).and ((hdiv.eventually_ge_atTop 1).and (hdiv.eventually_ge_atTop (4 * A M)))).exists
  set s := Finset.Ico M Q
  have e1 : A Q / 2 ≤ ∑ i ∈ s, μ.real (B i) := by
    have a1 : ∑ i ∈ Finset.range Q, μ.real (B i) = ∑ i ∈ Finset.range M, μ.real (B i) + ∑ i ∈ s, μ.real (B i) :=
      (Finset.sum_range_add_sum_Ico _ hQ1).symm
    have a2 : A Q ≤ ∑ i ∈ Finset.range Q, μ.real (B i) := by
      rw [Finset.sum_congr rfl fun i _ => hv i]; exact sum_psi ψ hψ h0 Q
    have a3 : ∑ i ∈ Finset.range M, μ.real (B i) ≤ 2 * A M := by
      rw [Finset.mul_sum]; exact Finset.sum_le_sum fun i _ => hv' i
    linarith
  have e2 : ∑ i ∈ s, ∑ j ∈ s, μ.real (B i ∩ B j) ≤ 10 * A Q ^ 2 := by
    have a1 (i j : ℕ) : μ.real (B i ∩ B j) ≤ 8 * (ψ i * ψ j) + if i = j then 2 * ψ i else 0 := by
      split_ifs with h
      · subst h
        rw [Set.inter_self]
        nlinarith [hv' i, mul_nonneg (h0 i) (h0 i)]
      · refine (real_inter_le (Nat.succ_pos i) (Nat.succ_pos j) (by omega) (div_nonneg (h0 i) (hpos i).le)
          (div_nonneg (h0 j) (hpos j).le)).trans_eq ?_
        rw [mul_div_cancel₀ _ (hpos i).ne', mul_div_cancel₀ _ (hpos j).ne']; ring
    have a2 : ∑ i ∈ s, ψ i ≤ A Q := by
      refine Finset.sum_le_sum_of_subset_of_nonneg (fun i hi => ?_) fun i _ _ => h0 i
      exact Finset.mem_range.2 (Finset.mem_Ico.1 hi).2
    have a3 : 0 ≤ ∑ i ∈ s, ψ i := Finset.sum_nonneg fun i _ => h0 i
    calc _ ≤ ∑ i ∈ s, ∑ j ∈ s, (8 * (ψ i * ψ j) + if i = j then 2 * ψ i else 0) :=
          Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => a1 i j
      _ = 8 * ((∑ i ∈ s, ψ i) * ∑ i ∈ s, ψ i) + 2 * ∑ i ∈ s, ψ i := by
          simp only [Finset.sum_add_distrib, ← Finset.mul_sum, Finset.sum_ite_eq, Finset.sum_mul_sum]
          congr 1
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl fun i hi => if_pos hi
      _ ≤ 8 * (A Q * A Q) + 2 * A Q := by gcongr
      _ ≤ _ := by nlinarith
  have e3 := second_moment μ s B hBm (1 / (20 * A Q))
  have hA : 0 < A Q := by linarith
  have e4 : 1 / 20 ≤ 2 * (1 / (20 * A Q)) * ∑ i ∈ s, μ.real (B i) := by
    refine le_trans (le_of_eq ?_) (mul_le_mul_of_nonneg_left e1 (by positivity))
    field_simp
  have e5 : (1 / (20 * A Q)) ^ 2 * ∑ i ∈ s, ∑ j ∈ s, μ.real (B i ∩ B j) ≤ 1 / 40 := by
    refine (mul_le_mul_of_nonneg_left e2 (by positivity)).trans (le_of_eq ?_)
    field_simp; norm_num
  have e6 : μ.real (⋃ i ∈ s, B i) ≤ μ.real (⋃ i ≥ M, B i) :=
    measureReal_mono (Set.iUnion₂_subset fun i hi => Set.subset_iUnion₂_of_subset i (Finset.mem_Ico.1 hi).1 subset_rfl)
      (measure_ne_top _ _)
  linarith

/-! ### From the circle to the line -/

theorem ae_real {P : 𝕊 → Prop} (h : ∀ᵐ y : 𝕊, P y) : ∀ᵐ x : ℝ, P (x : 𝕊) := by
  have h1 (t : ℤ) : ∀ᵐ x : ℝ, x ∈ Set.Ioc (t : ℝ) (t + 1) → P (x : 𝕊) := by
    have h2 := (UnitAddCircle.measurePreserving_mk (t : ℝ)).quasiMeasurePreserving.ae h
    exact (ae_restrict_iff' measurableSet_Ioc).1 h2
  filter_upwards [ae_all_iff.2 h1] with x hx
  refine hx (⌈x⌉ - 1) ⟨?_, ?_⟩
  · push_cast; linarith [Int.ceil_lt_add_one x]
  · push_cast; linarith [Int.le_ceil x]

theorem norm_coe_le (y : ℝ) : ‖(y : 𝕊)‖ ≤ |y| := by
  rw [UnitAddCircle.norm_eq]
  simpa using round_le y 0

theorem mem_E_of_rat {x : ℝ} {r : ℚ} {δ : ℝ} (h : |x - r| < δ) : (x : 𝕊) ∈ E r.den δ := by
  refine Set.mem_iUnion₂.2 ⟨((r : ℝ) : 𝕊), (mem_X r.pos).2 ?_, ?_⟩
  · have := AddCircle.addOrderOf_coe_rat (𝕜 := ℝ) (p := 1) (q := r)
    rwa [mul_one] at this
  · rw [mem_ball, dist_eq_norm, ← AddCircle.coe_sub]
    exact (norm_coe_le _).trans_lt h

theorem rat_of_mem_E {x : ℝ} {q : ℕ} (hq : 0 < q) {δ : ℝ} (h : (x : 𝕊) ∈ E q δ) :
    ∃ r : ℚ, r.den = q ∧ |x - r| < δ := by
  rw [E_eq hq, UnitAddCircle.mem_approxAddOrderOf_iff hq] at h
  obtain ⟨m, -, hm, h⟩ := h
  rw [← AddCircle.coe_sub, UnitAddCircle.norm_eq] at h
  set k := round (x - (m : ℝ) / q)
  refine ⟨((m + k * q : ℤ) : ℚ) / ((q : ℤ) : ℚ), ?_, ?_⟩
  · have h1 : ((m + k * q : ℤ)).natAbs.Coprime (q : ℤ).natAbs := by
      have : IsCoprime (m : ℤ) q := Nat.isCoprime_iff_coprime.2 hm
      exact Int.isCoprime_iff_gcd_eq_one.1 (IsCoprime.add_mul_right_left this k)
    have := Rat.den_div_eq_of_coprime (a := (m + k * q : ℤ)) (b := (q : ℤ)) (by exact_mod_cast hq) h1
    exact_mod_cast this
  · have hq' : (q : ℝ) ≠ 0 := by positivity
    convert h using 2
    push_cast
    field_simp
    ring

/-- `x` is `ψ`-approximable: infinitely many rational numbers `p / q`, in lowest terms with `q > 0`, satisfy
`|x - p / q| < ψ q / q`. -/
def Approximable (ψ : ℕ → ℝ) (x : ℝ) : Prop := {r : ℚ | |x - r| < ψ r.den / r.den}.Infinite

theorem convergent (ψ : ℕ → ℝ) (h0 : ∀ q, 0 < q → 0 ≤ ψ q) (hψ : ∀ q r, 0 < q → q ≤ r → ψ r ≤ ψ q)
    (hs : Summable ψ) : ∀ᵐ x : ℝ, ¬ Approximable ψ x := by
  have hpos (i : ℕ) : (0 : ℝ) < (i + 1 : ℕ) := by positivity
  have h1 (i : ℕ) : (volume : Measure 𝕊) (E (i + 1) (ψ (i + 1) / (i + 1 : ℕ))) ≤ ENNReal.ofReal (2 * ψ (i + 1)) := by
    rw [← ENNReal.ofReal_toReal (measure_ne_top (volume : Measure 𝕊) (E (i + 1) (ψ (i + 1) / (i + 1 : ℕ))))]
    refine ENNReal.ofReal_le_ofReal ((real_E_le _ (div_nonneg (h0 _ i.succ_pos) (hpos i).le)).trans ?_)
    have h2 : ((i + 1).totient : ℝ) ≤ (i + 1 : ℕ) := by exact_mod_cast Nat.totient_le _
    calc ((i + 1).totient : ℝ) * (2 * (ψ (i + 1) / (i + 1 : ℕ))) ≤ (i + 1 : ℕ) * (2 * (ψ (i + 1) / (i + 1 : ℕ))) :=
          mul_le_mul_of_nonneg_right h2 (mul_nonneg two_pos.le (div_nonneg (h0 _ i.succ_pos) (hpos i).le))
      _ = _ := by field_simp
  have h2 : ∑' i, (volume : Measure 𝕊) (E (i + 1) (ψ (i + 1) / (i + 1 : ℕ))) ≠ ⊤ :=
    ne_top_of_le_ne_top (((summable_nat_add_iff 1).2 hs).mul_left 2).tsum_ofReal_ne_top (ENNReal.tsum_le_tsum h1)
  filter_upwards [ae_real (ae_eventually_notMem h2)] with x hx
  rw [Approximable, Set.not_infinite]
  obtain ⟨N, hN⟩ := eventually_atTop.1 hx
  obtain ⟨K, hK⟩ := exists_nat_ge ((|x| + ψ 1) * (N + 1))
  refine ((Finset.Icc (-(K : ℤ)) K ×ˢ Finset.range (N + 1)).finite_toSet.image
    fun a : ℤ × ℕ => (a.1 : ℚ) / a.2).subset fun r hr => ?_
  have hr' : |x - r| < ψ r.den / r.den := hr
  have hd : (1 : ℝ) ≤ r.den := by exact_mod_cast r.pos
  have h3 : r.den < N + 1 := by
    by_contra h
    obtain ⟨i, hi⟩ := Nat.exists_eq_succ_of_ne_zero r.den_ne_zero
    have h4 := mem_E_of_rat hr'
    rw [hi] at h4
    exact hN i (by omega) h4
  have h5 : |(r : ℝ)| ≤ |x| + ψ 1 := by
    have e1 : ψ r.den / r.den ≤ ψ 1 := (div_le_self (h0 _ r.pos) hd).trans (hψ 1 _ one_pos r.pos)
    have e2 : |(r : ℝ)| ≤ |x| + |x - r| := by
      have := abs_sub x (x - r); rwa [sub_sub_cancel] at this
    linarith
  have h6 : (r : ℝ) * r.den = r.num := by exact_mod_cast Rat.mul_den_eq_num r
  have h7 : |(r.num : ℝ)| ≤ K := by
    rw [← h6, abs_mul, Nat.abs_cast]
    refine le_trans (mul_le_mul h5 ?_ (by positivity) (add_nonneg (abs_nonneg _) (h0 1 one_pos))) hK
    exact_mod_cast h3.le
  refine ⟨(r.num, r.den), ?_, Rat.num_div_den r⟩
  rw [Finset.mem_coe, Finset.mem_product, Finset.mem_Icc, Finset.mem_range]
  have h8 := abs_le.1 h7
  exact ⟨⟨by exact_mod_cast h8.1, by exact_mod_cast h8.2⟩, h3⟩

theorem divergent (ψ : ℕ → ℝ) (h0 : ∀ q, 0 < q → 0 ≤ ψ q) (hψ : ∀ q r, 0 < q → q ≤ r → ψ r ≤ ψ q)
    (hs : ¬ Summable ψ) : ∀ᵐ x : ℝ, Approximable ψ x := by
  let Ψ : ℕ → ℝ := fun i => min (ψ (i + 1)) (1 / 4)
  have hΨa : Antitone Ψ := fun i j hij => min_le_min_right _ (hψ _ _ i.succ_pos (by omega))
  have hΨ0 (n) : 0 ≤ Ψ n := le_min (h0 _ n.succ_pos) (by norm_num)
  have hΨ1 (n) : Ψ n ≤ 1 / 4 := min_le_right _ _
  have hΨs : ¬ Summable Ψ := by
    intro h
    apply hs
    rw [← summable_nat_add_iff 1]
    have h1 := h.tendsto_atTop_zero.eventually (gt_mem_nhds (show (0 : ℝ) < 1 / 4 by norm_num))
    refine h.congr_atTop ?_
    filter_upwards [h1] with i hi
    exact min_eq_left (le_of_lt (by by_contra h2; rw [not_lt] at h2; exact hi.ne (min_eq_right h2)))
  have hdiv := (not_summable_iff_tendsto_nat_atTop_of_nonneg hΨ0).1 hΨs
  let δ : ℕ → ℝ := fun q => min (ψ q) (1 / 4) / q
  have hδ : Tendsto δ atTop (𝓝 0) := by
    refine squeeze_zero' ?_ ?_ (tendsto_const_div_atTop_nhds_zero_nat (1 / 4 : ℝ))
    · filter_upwards [eventually_gt_atTop 0] with q hq
      exact div_nonneg (le_min (h0 q hq) (by norm_num)) (Nat.cast_nonneg _)
    · exact Eventually.of_forall fun q => div_le_div_of_nonneg_right (min_le_right _ _) (Nat.cast_nonneg _)
  have hW (y : 𝕊) : y ∈ addWellApproximable 𝕊 δ ↔ {n : ℕ | 0 < n ∧ y ∈ approxAddOrderOf 𝕊 n (δ n)}.Infinite := by
    simp only [mem_add_wellApproximable_iff, ← Nat.cofinite_eq_atTop, cofinite.blimsup_set_eq, Set.mem_ofPred_eq]
  let B : ℕ → Set 𝕊 := fun i => E (i + 1) (δ (i + 1))
  rcases AddCircle.addWellApproximable_ae_empty_or_univ (T := 1) δ hδ with h | h
  · exfalso
    let U : ℕ → Set 𝕊 := fun M => ⋃ i ≥ M, B i
    have hU : Antitone U := fun M N hMN => Set.iUnion₂_subset fun i hi =>
      Set.subset_iUnion₂_of_subset i (le_trans hMN hi) subset_rfl
    have hm (M) : MeasurableSet (U M) := MeasurableSet.iUnion fun i => MeasurableSet.iUnion fun _ => measurable_E _ _
    have h1 := tendsto_measure_iInter_atTop (μ := (volume : Measure 𝕊)) (fun M => (hm M).nullMeasurableSet) hU
      ⟨0, measure_ne_top _ _⟩
    have h2 : (volume : Measure 𝕊) (⋂ M, U M) = 0 := by
      refine measure_mono_null (fun y hy => ?_) (ae_iff.1 h)
      rw [Set.mem_ofPred_eq, not_not, hW]
      refine Set.infinite_of_not_bddAbove ?_
      rintro ⟨M, hM⟩
      obtain ⟨i, hi, hyi⟩ := Set.mem_iUnion₂.1 (Set.mem_iInter.1 hy M)
      have := hM (a := i + 1) ⟨i.succ_pos, by rw [← E_eq i.succ_pos]; exact hyi⟩
      have hi' : M ≤ i := hi
      omega
    rw [h2] at h1
    have h3 : ENNReal.ofReal (1 / 40) ≤ 0 := by
      refine ge_of_tendsto h1 (Eventually.of_forall fun M => ?_)
      exact ENNReal.ofReal_le_of_le_toReal (union_ge Ψ hΨa hΨ0 hΨ1 hdiv M)
    rw [nonpos_iff_eq_zero, ENNReal.ofReal_eq_zero] at h3
    norm_num at h3
  · filter_upwards [ae_real h] with x hx
    rw [hW] at hx
    refine Set.Infinite.of_image (fun r : ℚ => r.den) (hx.mono ?_)
    rintro q ⟨hq, hxq⟩
    rw [← E_eq hq] at hxq
    obtain ⟨r, rfl, hr⟩ := rat_of_mem_E hq hxq
    exact ⟨r, hr.trans_le (div_le_div_of_nonneg_right (min_le_left _ _) (Nat.cast_nonneg _)), rfl⟩

/-- Q1227061, **Khinchin's theorem on Diophantine approximations**: let `ψ` be a non-increasing function from the
positive integers to the non-negative real numbers. Call a real number `x` `ψ`-approximable if there are infinitely many
rational numbers `p / q` with `|x - p / q| < ψ q / q`. If the series `∑ ψ q` converges, then almost no real number (in
the sense of Lebesgue measure) is `ψ`-approximable; if it diverges, then almost every real number is. -/
theorem khinchin (ψ : ℕ → ℝ) (h0 : ∀ q, 0 < q → 0 ≤ ψ q) (hψ : ∀ q r, 0 < q → q ≤ r → ψ r ≤ ψ q) :
    (Summable ψ → ∀ᵐ x : ℝ, ¬ Approximable ψ x) ∧ (¬ Summable ψ → ∀ᵐ x : ℝ, Approximable ψ x) :=
  ⟨convergent ψ h0 hψ, divergent ψ h0 hψ⟩

end Thousand.Number3Khinchin
