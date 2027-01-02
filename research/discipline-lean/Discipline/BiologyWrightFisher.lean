import Mathlib

/-! # The Wright-Fisher model (27)

A haploid population of constant size `N` (for `M` diploid individuals, `N = 2 M`). In each generation
every individual chooses its parent uniformly and independently among the `N` individuals of the
previous generation, and inherits its allele. The probability space is the product over the
generations `n` of the uniform distributions on the maps `child ↦ parent`. -/

namespace Discipline.WrightFisher

open MeasureTheory ProbabilityTheory Finset Filter Topology

variable {N : ℕ}

/-- Choice of a parent for each individual. -/
abbrev Parents (N : ℕ) := Fin N → Fin N

/-- Uniform distribution on the parent maps: independent uniform choices. -/
noncomputable def choice (N : ℕ) : Measure (Parents N) := uniformOn Set.univ

/-- Sample space: one parent map for each generation. -/
abbrev Sample (N : ℕ) := ℕ → Parents N

/-- The law of the genealogy. -/
noncomputable def law (N : ℕ) : Measure (Sample N) := Measure.infinitePi fun _ => choice N

/-- Who carries allele `A` in generation `n`, starting from `a₀`: `true` if the parent does. -/
def carriers (a₀ : Fin N → Bool) : ℕ → Sample N → Fin N → Bool
  | 0, _ => a₀
  | n + 1, ω => fun i => carriers a₀ n ω (ω n i)

/-- Frequency of `A` in a population. -/
noncomputable def freq (a : Fin N → Bool) : ℝ := #{i | a i = true} / N

/-- Heterozygosity `2 x (1 - x)`: the probability that two random draws differ. -/
noncomputable def heterozygosity (a : Fin N → Bool) : ℝ := 2 * freq a * (1 - freq a)

/-- Information about the first `n` reproduction events, that is generations `0, …, n`. -/
def past (N : ℕ) : Filtration ℕ (inferInstance : MeasurableSpace (Sample N)) where
  seq n := ⨆ k ∈ Set.Iio n, MeasurableSpace.comap (fun ω : Sample N => ω k) inferInstance
  mono' _ _ h := biSup_mono fun _ hk => lt_of_lt_of_le hk h
  le' _ := iSup₂_le fun k _ => (measurable_pi_apply k).comap_le

section

variable [NeZero N]

instance : IsProbabilityMeasure (choice N) := by unfold choice; infer_instance

instance : IsProbabilityMeasure (law N) := by unfold law; infer_instance

/-- Averages over the parent maps. -/
theorem integral_choice (g : Parents N → ℝ) :
    ∫ f, g f ∂(choice N) = (∑ f, g f) / (N : ℝ) ^ N := by
  have h1 : ∀ f : Parents N, (choice N).real {f} = 1 / (N : ℝ) ^ N := fun f => by
    rw [measureReal_def, choice, uniformOn_univ, Measure.count_singleton, ENNReal.toReal_div]
    simp
  rw [integral_fintype (Integrable.of_finite), sum_div]
  exact sum_congr rfl fun f _ => by rw [h1, smul_eq_mul]; ring

theorem N_pos : (0 : ℝ) < N := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne N)

/-- Independence of the choices of different children: the expectation of a product of functions of the
parents is the product of the averages. -/
theorem integral_prod_choice (g : Fin N → Fin N → ℝ) :
    ∫ f, ∏ i, g i (f i) ∂(choice N) = ∏ i, (∑ j, g i j) / N := by
  rw [integral_choice, ← Fintype.piFinset_univ, ← prod_univ_sum, prod_div_distrib, prod_const,
    card_univ, Fintype.card_fin]

/-- Number of carriers, as a real number. -/
theorem freq_eq (a : Fin N → Bool) : freq a = (∑ i, if a i then (1 : ℝ) else 0) / N := by
  rw [freq, sum_boole]

theorem integral_indicator_child (a : Fin N → Bool) (i : Fin N) :
    ∫ f : Parents N, (if a (f i) then (1 : ℝ) else 0) ∂(choice N) = freq a := by
  have h := integral_prod_choice (N := N) fun k j => if k = i then (if a j then 1 else 0) else 1
  have e1 : ∀ f : Parents N, ∏ k, (if k = i then (if a (f k) then (1 : ℝ) else 0) else 1) =
      if a (f i) then 1 else 0 := fun f => by rw [prod_ite_eq' univ i]; simp
  simp only [e1] at h
  rw [h, prod_eq_single i]
  · simp only [if_true]; rw [freq_eq]
  · intro k _ hk
    simp only [hk, if_false, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
    exact div_self N_pos.ne'
  · simp

theorem integral_indicator_two (a : Fin N → Bool) {i j : Fin N} (hij : i ≠ j) :
    ∫ f : Parents N, (if a (f i) then (1 : ℝ) else 0) * (if a (f j) then 1 else 0) ∂(choice N) =
      freq a ^ 2 := by
  let g : Fin N → ℝ := fun l => if a l then 1 else 0
  have h := integral_prod_choice (N := N) fun k l => (if k = i then g l else 1) * (if k = j then g l else 1)
  have e1 : ∀ f : Parents N, ∏ k, ((if k = i then g (f k) else 1) * (if k = j then g (f k) else 1)) =
      g (f i) * g (f j) := fun f => by
    rw [prod_mul_distrib, prod_ite_eq' univ i, prod_ite_eq' univ j]; simp
  simp only [e1] at h
  rw [h, ← mul_prod_erase _ _ (mem_univ i), ← mul_prod_erase _ _ (mem_erase.2 ⟨hij.symm, mem_univ j⟩),
    prod_eq_one]
  · simp only [if_true, hij, hij.symm, if_false, one_mul, mul_one]
    rw [← freq_eq]; ring
  · intro k hk
    rw [mem_erase, mem_erase] at hk
    simp only [hk.1, hk.2.1, if_false, mul_one, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
    exact div_self N_pos.ne'

/-- Mean frequency among the children. -/
theorem integral_freq (a : Fin N → Bool) : ∫ f : Parents N, freq (fun i => a (f i)) ∂(choice N) = freq a := by
  have e : ∀ f : Parents N, freq (fun i => a (f i)) = (∑ i, if a (f i) then (1 : ℝ) else 0) / N :=
    fun f => freq_eq _
  rw [integral_congr_ae (ae_of_all _ e), integral_div, integral_finsetSum _ fun i _ => Integrable.of_finite]
  rw [sum_congr rfl fun i _ => integral_indicator_child a i, sum_const, card_univ, Fintype.card_fin,
    nsmul_eq_mul, mul_div_cancel_left₀ _ N_pos.ne']

/-- Mean heterozygosity among the children. -/
theorem integral_heterozygosity (a : Fin N → Bool) :
    ∫ f : Parents N, heterozygosity (fun i => a (f i)) ∂(choice N) =
      (1 - 1 / N) * heterozygosity a := by
  have hN := (N_pos (N := N)).ne'
  have h2 : ∫ f : Parents N, freq (fun i => a (f i)) ^ 2 ∂(choice N) =
      freq a / N + (1 - 1 / N) * freq a ^ 2 := by
    have e : ∀ f : Parents N, freq (fun i => a (f i)) ^ 2 =
        (∑ i, ∑ j, (if a (f i) then (1 : ℝ) else 0) * (if a (f j) then 1 else 0)) / N ^ 2 := fun f => by
      rw [freq_eq, div_pow, pow_two, sum_mul_sum]
    rw [integral_congr_ae (ae_of_all _ e), integral_div, integral_finsetSum _ fun i _ => Integrable.of_finite]
    have hi : ∀ i : Fin N, ∫ f : Parents N, ∑ j, (if a (f i) then (1 : ℝ) else 0) *
        (if a (f j) then 1 else 0) ∂(choice N) = freq a + (N - 1) * freq a ^ 2 := fun i => by
      rw [integral_finsetSum _ fun j _ => Integrable.of_finite, ← add_sum_erase _ _ (mem_univ i)]
      congr 1
      · rw [← integral_indicator_child a i]
        refine integral_congr_ae (ae_of_all _ fun f => ?_)
        by_cases h : a (f i) <;> simp [h]
      · rw [sum_congr rfl fun j hj => integral_indicator_two a (ne_of_mem_erase hj).symm, sum_const,
          card_erase_of_mem (mem_univ i), card_univ, Fintype.card_fin, nsmul_eq_mul,
          Nat.cast_sub (Nat.one_le_iff_ne_zero.2 (NeZero.ne N)), Nat.cast_one]
    rw [sum_congr rfl fun i _ => hi i, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
    field_simp
  have e : ∀ b : Fin N → Bool, heterozygosity b = 2 * (freq b - freq b ^ 2) := fun b => by
    rw [heterozygosity]; ring
  simp only [e]
  rw [integral_const_mul, integral_sub Integrable.of_finite Integrable.of_finite, integral_freq, h2]
  ring

/-- The number of carriers among the children is binomial with parameters `N` and `freq a`. -/
theorem integral_count (a : Fin N → Bool) (k : ℕ) :
    ∫ f : Parents N, (if #{i | a (f i) = true} = k then (1 : ℝ) else 0) ∂(choice N) =
      N.choose k * freq a ^ k * (1 - freq a) ^ (N - k) := by
  have hN := (N_pos (N := N)).ne'
  have e : ∀ f : Parents N, (if #{i | a (f i) = true} = k then (1 : ℝ) else 0) =
      ∑ S ∈ powersetCard k univ, ∏ i, if (i ∈ S ↔ a (f i) = true) then 1 else 0 := fun f => by
    have h1 : ∀ S : Finset (Fin N), (∏ i, if (i ∈ S ↔ a (f i) = true) then (1 : ℝ) else 0) =
        if S = ({i | a (f i) = true} : Finset (Fin N)) then 1 else 0 := fun S => by
      rw [prod_boole]
      congr 1
      simp [Finset.ext_iff]
    simp only [h1]
    rw [sum_ite_eq']
    simp [mem_powersetCard]
  simp only [e]
  rw [integral_finsetSum _ fun S _ => Integrable.of_finite]
  have hS : ∀ S ∈ powersetCard k (univ : Finset (Fin N)),
      ∫ f : Parents N, ∏ i, (if (i ∈ S ↔ a (f i) = true) then (1 : ℝ) else 0) ∂(choice N) =
        freq a ^ k * (1 - freq a) ^ (N - k) := fun S hS => by
    rw [integral_prod_choice fun i j => if (i ∈ S ↔ a j = true) then (1 : ℝ) else 0]
    have hi : ∀ i : Fin N, (∑ j, if (i ∈ S ↔ a j = true) then (1 : ℝ) else 0) / N =
        if i ∈ S then freq a else 1 - freq a := fun i => by
      by_cases h : i ∈ S
      · simp only [h, true_iff, if_true]; rw [freq_eq]
      · simp only [h, false_iff, if_false]
        rw [freq_eq, eq_sub_iff_add_eq, ← add_div, ← sum_add_distrib]
        rw [sum_congr rfl fun j _ => show _ = (1 : ℝ) by by_cases h : a j = true <;> simp [h]]
        simp [hN]
    rw [prod_congr rfl fun i _ => hi i, prod_ite, prod_const, prod_const, filter_mem_eq_inter,
      univ_inter, (mem_powersetCard.1 hS).2, filter_not, filter_mem_eq_inter, univ_inter,
      ← compl_eq_univ_sdiff, card_compl, (mem_powersetCard.1 hS).2, Fintype.card_fin]
  rw [sum_congr rfl hS, sum_const, card_powersetCard, card_univ, Fintype.card_fin, nsmul_eq_mul]
  ring

/-! ### Conditioning on the past -/

theorem carriers_measurable (a₀ : Fin N → Bool) (n : ℕ) : Measurable[past N n] (carriers a₀ n) := by
  induction n with
  | zero => exact measurable_const
  | succ n ih =>
    have h1 : Measurable[past N (n + 1)] (carriers a₀ n) := ih.mono ((past N).mono n.le_succ) le_rfl
    have h2 : Measurable[past N (n + 1)] fun ω : Sample N => ω n :=
      measurable_iff_comap_le.2 (le_iSup₂_of_le n (Set.mem_Iio.2 n.lt_succ_self) le_rfl)
    exact (Measurable.of_discrete (f := fun p : (Fin N → Bool) × Parents N => fun i => p.1 (p.2 i))).comp
      (h1.prodMk h2)

theorem indicator_bound (p : Prop) [Decidable p] : ‖if p then (1 : ℝ) else 0‖ ≤ 1 := by
  split_ifs <;> simp

/-- The Markov property: given the past, the next reproduction event is averaged out. -/
theorem condExp_step (a₀ : Fin N → Bool) (n : ℕ) (G : (Fin N → Bool) → ℝ) :
    (law N)[fun ω => G (carriers a₀ (n + 1) ω)|past N n] =ᵐ[law N]
      fun ω => ∫ f, G (fun i => carriers a₀ n ω (f i)) ∂(choice N) := by
  have hle := (past N).le n
  -- split according to the state in generation `n`
  have hsplit : (fun ω => G (carriers a₀ (n + 1) ω)) = ∑ a : Fin N → Bool,
      (fun ω => if carriers a₀ n ω = a then (1 : ℝ) else 0) * fun ω => G fun i => a (ω n i) := by
    funext ω
    simp only [Finset.sum_apply, Pi.mul_apply, ite_mul, one_mul, zero_mul, sum_ite_eq, mem_univ, if_true]
    rfl
  have hX : ∀ a : Fin N → Bool, Measurable fun ω : Sample N => G fun i => a (ω n i) := fun a =>
    (Measurable.of_discrete (f := fun f : Parents N => G fun i => a (f i))).comp (measurable_pi_apply n)
  have hXint : ∀ a : Fin N → Bool, Integrable (fun ω : Sample N => G fun i => a (ω n i)) (law N) :=
    fun a => by
      obtain ⟨C, hC⟩ := (Set.finite_range fun f : Parents N => ‖G fun i => a (f i)‖).bddAbove
      exact Integrable.of_bound (hX a).aestronglyMeasurable C (ae_of_all _ fun ω => hC ⟨ω n, rfl⟩)
  have hI : ∀ a : Fin N → Bool, StronglyMeasurable[past N n]
      fun ω => if carriers a₀ n ω = a then (1 : ℝ) else 0 := fun a =>
    (Measurable.ite (carriers_measurable a₀ n (measurableSet_singleton a)) measurable_const
      measurable_const).stronglyMeasurable
  have hprod : ∀ a : Fin N → Bool, Integrable ((fun ω => if carriers a₀ n ω = a then (1 : ℝ) else 0) *
      fun ω => G fun i => a (ω n i)) (law N) := fun a =>
    (hXint a).bdd_mul (c := 1) ((hI a).mono hle).aestronglyMeasurable
      (ae_of_all _ fun ω => indicator_bound (carriers a₀ n ω = a))
  -- the new reproduction event is independent of the past
  have hindep : Indep (MeasurableSpace.comap (fun ω : Sample N => ω n) inferInstance) (past N n) (law N) := by
    have h1 : iIndepFun (fun (k : ℕ) (ω : Sample N) => ω k) (law N) :=
      iIndepFun_infinitePi (X := fun _ f => f) (fun _ => measurable_id)
    have h2 := indep_iSup_of_disjoint (fun k => (measurable_pi_apply k).comap_le) h1
      (S := {n}) (T := Set.Iio n) (by simp)
    rw [_root_.iSup_singleton] at h2
    exact h2
  have hlawn : ∀ a : Fin N → Bool, ∫ ω, G (fun i => a (ω n i)) ∂(law N) =
      ∫ f, G (fun i => a (f i)) ∂(choice N) := fun a => by
    have := (measurePreserving_eval_infinitePi (fun _ : ℕ => choice N) n)
    exact this.hasLaw.integral_comp (f := fun f : Parents N => G fun i => a (f i))
      (Measurable.of_discrete.aestronglyMeasurable)
  rw [hsplit]
  refine (condExp_finsetSum (fun a _ => hprod a) _).trans ?_
  have hterm : ∀ a : Fin N → Bool, (law N)[(fun ω => if carriers a₀ n ω = a then (1 : ℝ) else 0) *
      fun ω => G fun i => a (ω n i)|past N n] =ᵐ[law N]
      fun ω => (if carriers a₀ n ω = a then (1 : ℝ) else 0) * ∫ f, G (fun i => a (f i)) ∂(choice N) :=
    fun a => by
      refine (condExp_mul_of_stronglyMeasurable_left (hI a) (hprod a) (hXint a)).trans ?_
      have h2 : StronglyMeasurable[MeasurableSpace.comap (fun ω : Sample N => ω n) inferInstance]
          fun ω : Sample N => G fun i => a (ω n i) :=
        ((Measurable.of_discrete (f := fun f : Parents N => G fun i => a (f i))).comp
          (comap_measurable _)).stronglyMeasurable
      have h3 := condExp_indep_eq (measurable_pi_apply n).comap_le hle h2 hindep
      filter_upwards [h3] with ω hω
      rw [Pi.mul_apply, hω, hlawn]
  have hall := eventually_all.2 hterm
  filter_upwards [hall] with ω hω
  rw [Finset.sum_apply, sum_congr rfl fun a _ => hω a]
  simp

theorem integrable_state (a₀ : Fin N → Bool) (n : ℕ) (G : (Fin N → Bool) → ℝ) :
    Integrable (fun ω => G (carriers a₀ n ω)) (law N) := by
  have hm : Measurable (carriers a₀ n) := (carriers_measurable a₀ n).mono ((past N).le n) le_rfl
  obtain ⟨C, hC⟩ := (Set.finite_range fun a => ‖G a‖).bddAbove
  exact Integrable.of_bound ((Measurable.of_discrete (f := G)).comp hm).aestronglyMeasurable C
    (ae_of_all _ fun ω => hC ⟨_, rfl⟩)

/-- Entry 27, **Wright-Fisher model, transition law**: given the past, the number of copies of `A` in the
next generation is binomial with parameters `N` and the present frequency. -/
theorem transition_binomial (a₀ : Fin N → Bool) (n k : ℕ) :
    (law N)[fun ω => if #{i | carriers a₀ (n + 1) ω i = true} = k then (1 : ℝ) else 0|past N n]
      =ᵐ[law N] fun ω => N.choose k * freq (carriers a₀ n ω) ^ k *
        (1 - freq (carriers a₀ n ω)) ^ (N - k) := by
  refine (condExp_step a₀ n fun a => if #{i | a i = true} = k then (1 : ℝ) else 0).trans ?_
  exact ae_of_all _ fun ω => integral_count _ k

/-- Entry 27, **Wright-Fisher model, martingale**: the allele frequency is a martingale with respect to
the history of the population. -/
theorem freq_martingale (a₀ : Fin N → Bool) :
    Martingale (fun n ω => freq (carriers a₀ n ω)) (past N) (law N) := by
  refine martingale_nat (fun n => ?_) (fun n => integrable_state a₀ n freq) fun n => ?_
  · exact ((Measurable.of_discrete (f := freq)).comp (carriers_measurable a₀ n)).stronglyMeasurable
  · refine ((condExp_step a₀ n freq).trans ?_).symm
    exact ae_of_all _ fun ω => integral_freq _

/-- Entry 27, **Wright-Fisher model, decay of heterozygosity**: the expected heterozygosity is
multiplied by `1 - 1 / N` in each generation. -/
theorem expected_heterozygosity (a₀ : Fin N → Bool) (n : ℕ) :
    ∫ ω, heterozygosity (carriers a₀ n ω) ∂(law N) = (1 - 1 / N) ^ n * heterozygosity a₀ := by
  induction n with
  | zero => simp [carriers]
  | succ n ih =>
    rw [← integral_condExp ((past N).le n), integral_congr_ae (condExp_step a₀ n heterozygosity)]
    simp only [integral_heterozygosity]
    rw [integral_const_mul, ih, pow_succ]; ring

/-- Entry 27, **Wright-Fisher model, fixation probability**: the probability that allele `A` is
eventually carried by the whole population equals its initial frequency. -/
theorem fixation_probability (a₀ : Fin N → Bool) :
    (law N).real {ω | ∃ n, ∀ i, carriers a₀ n ω i = true} = freq a₀ := by
  have hN := N_pos (N := N)
  let F : ℕ → Set (Sample N) := fun n => {ω | ∀ i, carriers a₀ n ω i = true}
  have hFm : ∀ n, MeasurableSet (F n) := fun n => by
    have hm : Measurable (carriers a₀ n) := (carriers_measurable a₀ n).mono ((past N).le n) le_rfl
    exact hm (MeasurableSet.of_discrete (s := {a : Fin N → Bool | ∀ i, a i = true}))
  have hmono : Monotone F := monotone_nat_of_le_succ fun n ω (hω : ∀ i, _) i => hω (ω n i)
  have hlim : Tendsto (fun n => (law N).real (F n)) atTop (𝓝 ((law N).real (⋃ n, F n))) :=
    (ENNReal.tendsto_toReal (measure_ne_top _ _)).comp (tendsto_measure_iUnion_atTop hmono)
  have hset : {ω | ∃ n, ∀ i, carriers a₀ n ω i = true} = ⋃ n, F n := by ext ω; simp [F]
  rw [hset]
  have hmean : ∀ n, ∫ ω, freq (carriers a₀ n ω) ∂(law N) = freq a₀ := fun n => by
    induction n with
    | zero => simp [carriers]
    | succ n ih =>
      rw [← integral_condExp ((past N).le n), integral_congr_ae (condExp_step a₀ n freq)]
      simp only [integral_freq]
      exact ih
  -- `0 ≤ x - 1{x = 1} ≤ (N / 2) H`
  have hpt : ∀ a : Fin N → Bool, 0 ≤ freq a - (if ∀ i, a i = true then (1 : ℝ) else 0) ∧
      freq a - (if ∀ i, a i = true then (1 : ℝ) else 0) ≤ N / 2 * heterozygosity a := fun a => by
    have hx0 : 0 ≤ freq a := by unfold freq; positivity
    by_cases h : ∀ i, a i = true
    · have : freq a = 1 := by
        rw [freq, filter_true_of_mem fun i _ => h i, card_univ, Fintype.card_fin, div_self hN.ne']
      simp [h, this, heterozygosity]
    · rw [if_neg h, sub_zero, heterozygosity]
      refine ⟨hx0, ?_⟩
      have hlt : #{i | a i = true} < N := by
        push Not at h
        obtain ⟨i, hi⟩ := h
        have := card_lt_card (filter_ssubset.2 ⟨i, mem_univ i, hi⟩ : ({i | a i = true} : Finset (Fin N)) ⊂ univ)
        simpa using this
      have h1 : ((#{i | a i = true} : ℕ) : ℝ) + 1 ≤ N := by exact_mod_cast hlt
      have h2 : 1 ≤ N * (1 - freq a) := by
        rw [freq, mul_sub, mul_div_cancel₀ _ hN.ne']; linarith
      nlinarith [mul_le_mul_of_nonneg_left h2 hx0]
  have hind : ∀ n, ∫ ω, (if ∀ i, carriers a₀ n ω i = true then (1 : ℝ) else 0) ∂(law N) =
      (law N).real (F n) := fun n => by
    rw [← integral_indicator_one (hFm n)]
    refine integral_congr_ae (ae_of_all _ fun ω => ?_)
    simp [Set.indicator_apply, F]
  have hbound : ∀ n, 0 ≤ freq a₀ - (law N).real (F n) ∧
      freq a₀ - (law N).real (F n) ≤ N / 2 * ((1 - 1 / N) ^ n * heterozygosity a₀) := fun n => by
    have i1 := integrable_state a₀ n freq
    have i2 := integrable_state a₀ n fun a => if ∀ i, a i = true then (1 : ℝ) else 0
    have i3 := integrable_state a₀ n heterozygosity
    rw [← hmean n, ← hind n, ← integral_sub i1 i2, ← expected_heterozygosity, ← integral_const_mul]
    exact ⟨integral_nonneg fun ω => (hpt _).1,
      integral_mono (i1.sub i2) (i3.const_mul _) fun ω => (hpt _).2⟩
  have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast Nat.one_le_iff_ne_zero.2 (NeZero.ne N)
  have hpow : Tendsto (fun n => (N : ℝ) / 2 * ((1 - 1 / (N : ℝ)) ^ n * heterozygosity a₀)) atTop (𝓝 0) := by
    have h1 := tendsto_pow_atTop_nhds_zero_of_lt_one (r := 1 - 1 / (N : ℝ))
      (sub_nonneg.2 ((div_le_one hN).2 hN1)) (sub_lt_self _ (by positivity))
    simpa using (h1.mul_const (heterozygosity a₀)).const_mul ((N : ℝ) / 2)
  have hz := squeeze_zero (fun n => (hbound n).1) (fun n => (hbound n).2) hpow
  have := tendsto_nhds_unique hz (tendsto_const_nhds.sub hlim)
  linarith

end

end Discipline.WrightFisher
