import Mathlib

/-! # Compensated demand and the expenditure function (58) -/

namespace Discipline.Demand

open Set Filter Topology

variable {ι : Type*} [Fintype ι]

/-- The bundles (nonnegative vectors) with utility at least `a`. -/
def upper (u : (ι → ℝ) → ℝ) (a : ℝ) : Set (ι → ℝ) := {x | 0 ≤ x ∧ a ≤ u x}

/-- `x` is a compensated (Hicksian) demand at prices `p`: a cheapest bundle with utility at least `a`. -/
def IsHicksian (u : (ι → ℝ) → ℝ) (a : ℝ) (p x : ι → ℝ) : Prop :=
  x ∈ upper u a ∧ ∀ y ∈ upper u a, p ⬝ᵥ x ≤ p ⬝ᵥ y

/-- The expenditure function: the least cost of utility `a` at prices `p`. -/
noncomputable def expenditure (u : (ι → ℝ) → ℝ) (a : ℝ) (p : ι → ℝ) : ℝ :=
  sInf ((fun x => p ⬝ᵥ x) '' upper u a)

variable {u : (ι → ℝ) → ℝ} {a : ℝ}

theorem IsHicksian.expenditure_eq {p x : ι → ℝ} (h : IsHicksian u a p x) :
    expenditure u a p = p ⬝ᵥ x :=
  IsLeast.csInf_eq ⟨⟨x, h.1, rfl⟩, by rintro _ ⟨y, hy, rfl⟩; exact h.2 y hy⟩

/-- Entry 58, **law of compensated demand**: prices and compensated demands at the same utility level move
in opposite directions, `(p' - p) · (x' - x) ≤ 0`. -/
theorem law_of_demand {p p' x x' : ι → ℝ} (h : IsHicksian u a p x) (h' : IsHicksian u a p' x') :
    (p' - p) ⬝ᵥ (x' - x) ≤ 0 := by
  have h1 := h.2 x' h'.1
  have h2 := h'.2 x h.1
  rw [sub_dotProduct, dotProduct_sub, dotProduct_sub]
  linarith

theorem bddBelow {p : ι → ℝ} (hp : 0 ≤ p) : BddBelow ((fun x => p ⬝ᵥ x) '' upper u a) :=
  ⟨0, by rintro _ ⟨x, hx, rfl⟩; exact dotProduct_nonneg_of_nonneg hp hx.1⟩

/-- Entry 58, **the expenditure function is concave** in nonnegative prices, for any utility function. -/
theorem expenditure_concave (hne : (upper u a).Nonempty) :
    ConcaveOn ℝ {p : ι → ℝ | 0 ≤ p} (expenditure u a) := by
  refine ⟨convex_Ici 0, fun p hp q hq s t hs ht hst => ?_⟩
  refine le_csInf (hne.image _) ?_
  rintro _ ⟨x, hx, rfl⟩
  have h1 : expenditure u a p ≤ p ⬝ᵥ x := csInf_le (bddBelow hp) ⟨x, hx, rfl⟩
  have h2 : expenditure u a q ≤ q ⬝ᵥ x := csInf_le (bddBelow hq) ⟨x, hx, rfl⟩
  simp only [add_dotProduct, smul_dotProduct, smul_eq_mul]
  exact add_le_add (mul_le_mul_of_nonneg_left h1 hs) (mul_le_mul_of_nonneg_left h2 ht)

theorem dot_continuous (p : ι → ℝ) : Continuous fun x : ι → ℝ => p ⬝ᵥ x := by
  unfold dotProduct; fun_prop

theorem upper_closed (hu : ContinuousOn u {x | 0 ≤ x}) : IsClosed (upper u a) := by
  have := hu.preimage_isClosed_of_isClosed (isClosed_Ici (a := (0 : ι → ℝ))) (isClosed_Ici (a := a))
  exact this

/-- The part of the upper set that costs at most `c` at prices at least `b` is bounded. -/
theorem le_of_cost {p x : ι → ℝ} {b c : ℝ} (hb : 0 < b) (hp : ∀ i, b ≤ p i) (hx : 0 ≤ x)
    (hc : p ⬝ᵥ x ≤ c) (i : ι) : x i ≤ c / b := by
  rw [le_div_iff₀ hb]
  have h1 : p i * x i ≤ p ⬝ᵥ x := Finset.single_le_sum (f := fun i => p i * x i)
    (fun i _ => mul_nonneg (hb.le.trans (hp i)) (hx i)) (Finset.mem_univ i)
  nlinarith [mul_le_mul_of_nonneg_right (hp i) (hx i)]

/-- For a continuous utility function and positive prices a compensated demand exists. -/
theorem exists_hicksian (hu : ContinuousOn u {x | 0 ≤ x}) (hne : (upper u a).Nonempty)
    {p : ι → ℝ} (hp : ∀ i, 0 < p i) : ∃ x, IsHicksian u a p x := by
  obtain ⟨x₀, hx₀⟩ := hne
  obtain ⟨b, hb, hbp⟩ : ∃ b > 0, ∀ i, b ≤ p i := by
    cases isEmpty_or_nonempty ι
    · exact ⟨1, one_pos, fun i => isEmptyElim i⟩
    · obtain ⟨i, hi⟩ := Finite.exists_min p
      exact ⟨p i, hp i, hi⟩
  have hK : IsCompact (upper u a ∩ Icc 0 fun _ => p ⬝ᵥ x₀ / b) :=
    isCompact_Icc.inter_left (upper_closed hu)
  obtain ⟨x, hx, hmin⟩ := hK.exists_isMinOn
    ⟨x₀, hx₀, hx₀.1, fun i => le_of_cost hb hbp hx₀.1 le_rfl i⟩ (dot_continuous p).continuousOn
  refine ⟨x, hx.1, fun y hy => ?_⟩
  by_cases h : p ⬝ᵥ y ≤ p ⬝ᵥ x₀
  · exact hmin ⟨hy, hy.1, fun i => le_of_cost hb hbp hy.1 h i⟩
  · exact (hmin ⟨hx₀, hx₀.1, fun i => le_of_cost hb hbp hx₀.1 le_rfl i⟩).trans (not_le.1 h).le

/-- If the utility function is also strictly quasi-concave, the compensated demand is unique. -/
theorem hicksian_unique (hu : ContinuousOn u {x | 0 ≤ x}) 
    (hq : ∀ x y : ι → ℝ, 0 ≤ x → 0 ≤ y → x ≠ y → ∀ t : ℝ, 0 < t → t < 1 →
      min (u x) (u y) < u (t • x + (1 - t) • y)) {p : ι → ℝ} (hp : ∀ i, 0 < p i) {x y : ι → ℝ} (hx : IsHicksian u a p x)
    (hy : IsHicksian u a p y) : x = y := by
  by_contra hne
  set z : ι → ℝ := (1 / 2 : ℝ) • x + (1 - 1 / 2 : ℝ) • y with hz
  have hz0 : 0 ≤ z := fun i => by
    have h1 : 0 ≤ x i := hx.1.1 i
    have h2 : 0 ≤ y i := hy.1.1 i
    simp only [hz, Pi.zero_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; linarith
  have huz : a < u z := (le_min hx.1.2 hy.1.2).trans_lt
    (hq x y hx.1.1 hy.1.1 hne (1 / 2) (by norm_num) (by norm_num))
  have hcost : p ⬝ᵥ z = p ⬝ᵥ x := by
    have := le_antisymm (hx.2 y hy.1) (hy.2 x hx.1)
    rw [hz, dotProduct_add, dotProduct_smul, dotProduct_smul, ← this, smul_eq_mul, smul_eq_mul]; ring
  have hzpos : 0 < p ⬝ᵥ z := by
    obtain ⟨i, hi⟩ := Function.ne_iff.1 hne
    have h1 : 0 ≤ x i := hx.1.1 i
    have h2 : 0 ≤ y i := hy.1.1 i
    refine Finset.sum_pos' (fun j _ => mul_nonneg (hp j).le (hz0 j))
      ⟨i, Finset.mem_univ _, mul_pos (hp i) ?_⟩
    simp only [hz, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    rcases h1.eq_or_lt with h | h
    · have : 0 < y i := h2.lt_of_ne fun h' => hi (h.symm.trans h')
      linarith
    · linarith
  -- a slightly smaller bundle is still good enough, and cheaper
  have hcont : Tendsto (fun r : ℝ => u (r • z)) (𝓝[<] 1) (𝓝 (u z)) := by
    have h1 : ContinuousWithinAt u {x | 0 ≤ x} ((1 : ℝ) • z) := by rw [one_smul]; exact hu z hz0
    have h2 : Tendsto (fun r : ℝ => r • z) (𝓝[<] 1) (𝓝[{x | 0 ≤ x}] ((1 : ℝ) • z)) := by
      refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
      · exact ((continuous_id.smul continuous_const).tendsto 1).mono_left nhdsWithin_le_nhds
      · filter_upwards [Ioo_mem_nhdsLT (show (0 : ℝ) < 1 from one_pos)] with r hr
        exact smul_nonneg hr.1.le hz0
    have := h1.tendsto.comp h2
    rwa [one_smul] at this
  obtain ⟨r, hr1, hr2⟩ := ((hcont.eventually_const_lt huz).and
    (Ioo_mem_nhdsLT (show (0 : ℝ) < 1 from one_pos))).exists
  have := hx.2 (r • z) ⟨smul_nonneg hr2.1.le hz0, hr1.le⟩
  rw [← hcost, dotProduct_smul, smul_eq_mul] at this
  nlinarith [hr2.2]

theorem abs_dot_le (x y : ι → ℝ) : |x ⬝ᵥ y| ≤ Fintype.card ι * (‖x‖ * ‖y‖) := by
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  refine (Finset.sum_le_card_nsmul _ _ (‖x‖ * ‖y‖) fun i _ => ?_).trans ?_
  · rw [abs_mul]
    exact mul_le_mul (norm_le_pi_norm x i) (norm_le_pi_norm y i) (abs_nonneg _) (norm_nonneg _)
  · simp

/-- Compensated demand is continuous where it is unique. -/
theorem hicksian_tendsto (hu : ContinuousOn u {x | 0 ≤ x}) {p x : ι → ℝ} (hp : ∀ i, 0 < p i)
    (hx : IsHicksian u a p x) (huniq : ∀ y, IsHicksian u a p y → y = x) {h : (ι → ℝ) → ι → ℝ}
    (hh : ∀ q, (∀ i, 0 < q i) → IsHicksian u a q (h q)) : Tendsto h (𝓝 p) (𝓝 x) := by
  obtain ⟨b, hb, hbp⟩ : ∃ b > 0, ∀ i, 2 * b ≤ p i := by
    cases isEmpty_or_nonempty ι
    · exact ⟨1, one_pos, fun i => isEmptyElim i⟩
    · obtain ⟨i, hi⟩ := Finite.exists_min p
      exact ⟨p i / 2, half_pos (hp i), fun j => by linarith [hi j]⟩
  have hnear : ∀ᶠ q in 𝓝 p, ∀ i, b ≤ q i := by
    refine eventually_all.2 fun i => ?_
    have : Tendsto (fun q : ι → ℝ => q i) (𝓝 p) (𝓝 (p i)) := (continuous_apply i).tendsto p
    exact (this.eventually_const_lt (show b < p i by linarith [hbp i])).mono fun _ h => h.le
  have hcost : ∀ᶠ q in 𝓝 p, q ⬝ᵥ x ≤ p ⬝ᵥ x + 1 := by
    have : Continuous fun q : ι → ℝ => q ⬝ᵥ x := by unfold dotProduct; fun_prop
    exact ((this.tendsto p).eventually_lt_const (lt_add_one _)).mono fun _ h => h.le
  set c := (p ⬝ᵥ x + 1) / b
  have hmem : ∀ᶠ q in 𝓝 p, h q ∈ upper u a ∩ Icc 0 fun _ => c := by
    filter_upwards [hnear, hcost] with q h1 h2
    have h3 := hh q fun i => hb.trans_le (h1 i)
    exact ⟨h3.1, h3.1.1, fun i => le_of_cost hb h1 h3.1.1 ((h3.2 x hx.1).trans h2) i⟩
  -- the cost at the old prices converges to the least cost
  have hlim : Tendsto (fun q => q ⬝ᵥ x + Fintype.card ι * (‖p - q‖ * |c|)) (𝓝 p) (𝓝 (p ⬝ᵥ x)) := by
    have : Continuous fun q : ι → ℝ => q ⬝ᵥ x + Fintype.card ι * (‖p - q‖ * |c|) := by
      unfold dotProduct; fun_prop
    simpa using this.tendsto p
  rw [Metric.tendsto_nhds]
  intro ε hε
  have hK : IsCompact ((upper u a ∩ Icc 0 fun _ => c) ∩ {y | ε ≤ dist y x}) :=
    (isCompact_Icc.inter_left (upper_closed hu)).inter_right
      (isClosed_le continuous_const (by fun_prop))
  rcases ((upper u a ∩ Icc 0 fun _ => c) ∩ {y | ε ≤ dist y x}).eq_empty_or_nonempty with he | hne
  · filter_upwards [hmem] with q hq
    by_contra hc
    exact (he ▸ (⟨hq, not_lt.1 hc⟩ : h q ∈ _ ∩ {y | ε ≤ dist y x}) : h q ∈ (∅ : Set _))
  · obtain ⟨z, hz, hmin⟩ := hK.exists_isMinOn hne (dot_continuous p).continuousOn
    have hlt : p ⬝ᵥ x < p ⬝ᵥ z := by
      by_contra hc
      have : z = x := huniq z ⟨hz.1.1, fun y hy => (not_lt.1 hc).trans (hx.2 y hy)⟩
      have h2 : ε ≤ dist z x := hz.2
      rw [this, dist_self] at h2; linarith
    filter_upwards [hmem, hnear, hlim.eventually_lt_const hlt] with q hq h1 h2
    by_contra hc
    have h3 : p ⬝ᵥ z ≤ p ⬝ᵥ h q := hmin ⟨hq, not_lt.1 hc⟩
    have h4 := (hh q fun i => hb.trans_le (h1 i)).2 x hx.1
    have h5 := (le_abs_self _).trans (abs_dot_le (p - q) (h q))
    have h6 : ‖h q‖ ≤ |c| := (pi_norm_le_iff_of_nonneg (abs_nonneg c)).2 fun i => by
      rw [Real.norm_of_nonneg (hq.2.1 i)]; exact (hq.2.2 i).trans (le_abs_self c)
    have h7 : Fintype.card ι * (‖p - q‖ * ‖h q‖) ≤ Fintype.card ι * (‖p - q‖ * |c|) := by gcongr
    rw [sub_dotProduct] at h5
    linarith

/-- Entry 58, **Shephard's lemma**: let the utility function be continuous, let all prices `p i` be
positive and let `x` be the only compensated demand at `p`. Then the expenditure function is
differentiable at `p` and its gradient is `x`. (By `hicksian_unique`, strict quasi-concavity gives
uniqueness.) -/
theorem shephard (hu : ContinuousOn u {x | 0 ≤ x}) {p x : ι → ℝ} (hp : ∀ i, 0 < p i)
    (hx : IsHicksian u a p x) (huniq : ∀ y, IsHicksian u a p y → y = x) :
    HasFDerivAt (expenditure u a)
      (∑ i, x i • ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : ι => ℝ) i) p := by
  choose! h hh using fun (q : ι → ℝ) (hq : ∀ i, 0 < q i) => exists_hicksian hu ⟨x, hx.1⟩ hq
  have hlim := hicksian_tendsto hu hp hx huniq hh
  have hnear : ∀ᶠ q in 𝓝 p, ∀ i, 0 < q i := eventually_all.2 fun i =>
    ((continuous_apply i).tendsto p).eventually_const_lt (hp i)
  rw [hasFDerivAt_iff_isLittleO, Asymptotics.isLittleO_iff]
  intro c hc
  have hN : (0 : ℝ) < Fintype.card ι + 1 := by positivity
  filter_upwards [hnear, Metric.tendsto_nhds.1 hlim (c / (Fintype.card ι + 1)) (by positivity)]
    with q hq hd
  have hL : (∑ i, x i • ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : ι => ℝ) i) (q - p) =
      (q - p) ⬝ᵥ x := by
    simp [dotProduct, mul_comm]
  rw [hL, (hh q hq).expenditure_eq, hx.expenditure_eq]
  have h1 := (hh q hq).2 x hx.1
  have h2 := hx.2 _ (hh q hq).1
  have h3 := abs_dot_le (q - p) (h q - x)
  have h4 : |q ⬝ᵥ h q - p ⬝ᵥ x - (q - p) ⬝ᵥ x| ≤ |(q - p) ⬝ᵥ (h q - x)| := by
    rw [sub_dotProduct, abs_of_nonpos (by linarith)]
    refine le_trans ?_ (neg_le_abs _)
    simp only [sub_dotProduct, dotProduct_sub]
    linarith
  rw [Real.norm_eq_abs]
  refine h4.trans (h3.trans ?_)
  rw [dist_eq_norm, lt_div_iff₀ hN] at hd
  nlinarith [norm_nonneg (q - p), norm_nonneg (h q - x),
    mul_le_mul_of_nonneg_left hd.le (norm_nonneg (q - p)),
    mul_nonneg (norm_nonneg (q - p)) (norm_nonneg (h q - x))]

/-- Entry 58, Shephard's lemma for partial derivatives: `∂e/∂pᵢ = xᵢ`. -/
theorem shephard_partial [DecidableEq ι] (hu : ContinuousOn u {x | 0 ≤ x}) {p x : ι → ℝ}
    (hp : ∀ i, 0 < p i) (hx : IsHicksian u a p x) (huniq : ∀ y, IsHicksian u a p y → y = x) (i : ι) :
    HasDerivAt (fun t => expenditure u a (Function.update p i t)) (x i) (p i) := by
  have h1 := shephard hu hp hx huniq
  have h2 : HasDerivAt (fun t => Function.update p i t) (Pi.single i 1) (p i) :=
    hasDerivAt_update p i (p i)
  have h3 := HasFDerivAt.comp_hasDerivAt (p i) (by rw [Function.update_eq_self]; exact h1) h2
  refine h3.congr_deriv ?_
  simp [Pi.single_apply]

end Discipline.Demand
