import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Combinatorics.Hall.Basic
import Mathlib.MeasureTheory.Integral.Pi
import Mathlib.Analysis.SpecialFunctions.Complex.Circle

/-! # De Bruijn's theorem on packing boxes with harmonic bricks -/

open MeasureTheory Set

namespace Thousand.DeBruijn

variable {n : ℕ}

/-- The half-open box with corner `p` and side lengths `s`. Half-open boxes partition a half-open box exactly if the closed boxes
fill the closed box and have disjoint interiors. -/
def box (p s : Fin n → ℝ) : Set (Fin n → ℝ) := univ.pi fun i => Ico (p i) (p i + s i)

/-- The box `[0, A 0) × ... × [0, A (n-1))` can be **packed** with bricks of sides `a`: it is the disjoint union of finitely many translated
bricks, placed parallel to the axes in any of the orientations given by a permutation of the sides. -/
def Packs (a A : Fin n → ℝ) : Prop :=
  ∃ (ι : Type) (_ : Fintype ι) (p : ι → Fin n → ℝ) (σ : ι → Equiv.Perm (Fin n)),
    Pairwise (fun k l => Disjoint (box (p k) (a ∘ σ k)) (box (p l) (a ∘ σ l))) ∧ ⋃ k, box (p k) (a ∘ σ k) = box 0 A

/-- The box `A` is a **multiple** of the brick `a`: after a permutation its sides are integer multiples of the sides of the brick. -/
def IsMultiple (a A : Fin n → ℝ) : Prop := ∃ σ : Equiv.Perm (Fin n), ∀ i, ∃ m : ℕ, A (σ i) = m * a i

/-- A brick with integer sides is **harmonic** if of any two sides one divides the other, that is, if the sides in
increasing order are `a, ab, abc, ...`. -/
def Harmonic (a : Fin n → ℕ) : Prop := ∀ i j, a i ∣ a j ∨ a j ∣ a i

/-- A multiple of a brick can be packed with bricks in parallel position. -/
theorem packs_of_isMultiple {a A : Fin n → ℝ} (ha : ∀ i, 0 < a i) (h : IsMultiple a A) : Packs a A := by
  obtain ⟨σ, hσ⟩ := h
  choose m hm using hσ
  have key : ∀ (x : Fin n → ℝ) (f : ∀ i, Fin (m i)), x ∈ box (fun j => (f (σ.symm j) : ℝ) * a (σ.symm j)) (a ∘ σ.symm) ↔
      ∀ i, (f i : ℝ) * a i ≤ x (σ i) ∧ x (σ i) < (f i : ℝ) * a i + a i := fun x f => by
    simp only [box, mem_univ_pi, mem_Ico, Function.comp_apply]
    exact ⟨fun h i => by have := h (σ i); rwa [Equiv.symm_apply_apply] at this,
      fun h j => by have := h (σ.symm j); rwa [Equiv.apply_symm_apply] at this⟩
  refine ⟨∀ i, Fin (m i), inferInstance, fun f j => (f (σ.symm j) : ℝ) * a (σ.symm j), fun _ => σ.symm, fun f g hfg => ?_, ?_⟩
  · change Disjoint _ _
    rw [Set.disjoint_left]
    intro x hx hx'
    rw [key] at hx hx'
    refine hfg (funext fun i => Fin.ext ?_)
    obtain ⟨h1, h2⟩ := hx i
    obtain ⟨h3, h4⟩ := hx' i
    have h5 : ((f i : ℕ) : ℝ) < (g i : ℕ) + 1 := by
      by_contra hcon; push Not at hcon; nlinarith [ha i]
    have h6 : ((g i : ℕ) : ℝ) < (f i : ℕ) + 1 := by
      by_contra hcon; push Not at hcon; nlinarith [ha i]
    have h7 : (f i : ℕ) < (g i : ℕ) + 1 := by exact_mod_cast h5
    have h8 : (g i : ℕ) < (f i : ℕ) + 1 := by exact_mod_cast h6
    omega
  · ext x
    simp only [mem_iUnion, key]
    have h0 : x ∈ box 0 A ↔ ∀ i, 0 ≤ x (σ i) ∧ x (σ i) < m i * a i := by
      simp only [box, mem_univ_pi, mem_Ico, Pi.zero_apply, zero_add]
      exact ⟨fun h i => by simpa [hm] using h (σ i), fun h j => by simpa [← hm] using h (σ.symm j)⟩
    rw [h0]
    constructor
    · rintro ⟨f, hf⟩ i
      have h1 : ((f i : ℕ) : ℝ) + 1 ≤ m i := by exact_mod_cast (f i).2
      have h2 : (0 : ℝ) ≤ (f i : ℕ) := Nat.cast_nonneg _
      exact ⟨by nlinarith [(hf i).1, ha i], by nlinarith [(hf i).2, ha i]⟩
    · intro h
      have h1 : ∀ i, 0 ≤ x (σ i) / a i := fun i => div_nonneg (h i).1 (ha i).le
      refine ⟨fun i => ⟨⌊x (σ i) / a i⌋₊, (Nat.floor_lt (h1 i)).2 ((div_lt_iff₀ (ha i)).2 (h i).2)⟩, fun i => ⟨?_, ?_⟩⟩
      · exact (le_div_iff₀ (ha i)).1 (Nat.floor_le (h1 i))
      · have := (div_lt_iff₀ (ha i)).1 (Nat.lt_floor_add_one (x (σ i) / a i))
        linarith

/-- The exponential function of period `d`. -/
noncomputable def wave (d : ℕ) (x : ℝ) : ℂ := Complex.exp (2 * Real.pi * Complex.I / d * x)

lemma integral_wave {d : ℕ} (hd : 0 < d) (p s : ℝ) :
    ∫ x in p..p + s, wave d x = wave d p * (wave d s - 1) / (2 * Real.pi * Complex.I / d) := by
  have hc : (2 * Real.pi * Complex.I / d : ℂ) ≠ 0 := by
    have : (d : ℂ) ≠ 0 := by exact_mod_cast hd.ne'
    have h2 : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    simp [this, h2]
  simp only [wave]
  rw [integral_exp_mul_complex hc, mul_sub, mul_one, ← Complex.exp_add]
  congr 3; push_cast; ring

lemma wave_eq_one {d : ℕ} (hd : 0 < d) (s : ℝ) : wave d s = 1 ↔ ∃ m : ℤ, s = m * d := by
  have hd' : (d : ℂ) ≠ 0 := by exact_mod_cast hd.ne'
  have h2 : (2 * Real.pi * Complex.I : ℂ) ≠ 0 := Complex.two_pi_I_ne_zero
  rw [wave, Complex.exp_eq_one_iff]
  refine exists_congr fun m => ?_
  rw [div_mul_eq_mul_div, div_eq_iff hd', mul_comm (m : ℂ), mul_assoc _ (m : ℂ), mul_right_inj' h2]
  exact_mod_cast Iff.rfl

/-- The main step: among the sides of a box packed with integer bricks there are at least as many multiples of `d` as among the sides of
the brick. -/
lemma card_le {a : Fin n → ℕ} (ha : ∀ i, 0 < a i) {A : Fin n → ℝ} (hA : ∀ i, 0 < A i) (h : Packs (fun i => (a i : ℝ)) A) {d : ℕ}
    (hd : 0 < d) [DecidablePred fun j => ∃ m : ℕ, A j = m * d] :
    (Finset.univ.filter fun j => d ∣ a j).card ≤ (Finset.univ.filter fun j => ∃ m : ℕ, A j = m * d).card := by
  by_contra hcon
  push Not at hcon
  obtain ⟨ι, _, p, σ, hdisj, hU⟩ := h
  let g : Fin n → ℝ → ℂ := fun j => if ∃ m : ℕ, A j = m * d then fun _ => 1 else wave d
  have hgc : ∀ j, Continuous (g j) := fun j => by
    simp only [g]; split_ifs
    · exact continuous_const
    · unfold wave; fun_prop
  have hint : ∀ (p s : Fin n → ℝ), (∀ i, 0 ≤ s i) → ∫ x in box p s, ∏ j, g j (x j) = ∏ j, ∫ x in p j..p j + s j, g j x := fun p s hs => by
    rw [box, volume_pi, Measure.restrict_pi_pi, integral_fintype_prod_eq_prod]
    refine Finset.prod_congr rfl fun j _ => ?_
    rw [intervalIntegral.integral_of_le (by linarith [hs j]), integral_Ico_eq_integral_Ioc]
  have hmeas : ∀ p s : Fin n → ℝ, MeasurableSet (box p s) := fun p s => MeasurableSet.univ_pi fun _ => measurableSet_Ico
  have hcont : Continuous fun x : Fin n → ℝ => ∏ j, g j (x j) := continuous_finsetProd _ fun j _ => (hgc j).comp (continuous_apply j)
  have hi : ∀ p s : Fin n → ℝ, IntegrableOn (fun x : Fin n → ℝ => ∏ j, g j (x j)) (box p s) := fun p s =>
    (hcont.continuousOn.integrableOn_compact (isCompact_univ_pi fun i => isCompact_Icc (a := p i) (b := p i + s i))).mono_set
      (pi_mono fun _ _ => Ico_subset_Icc_self)
  -- the integral over every brick vanishes
  have hbrick : ∀ k, ∫ x in box (p k) ((fun i => (a i : ℝ)) ∘ σ k), ∏ j, g j (x j) = 0 := fun k => by
    rw [hint _ _ fun i => by simp]
    obtain ⟨j, hj1, hj2⟩ : ∃ j, (¬ ∃ m : ℕ, A j = m * d) ∧ d ∣ a (σ k j) := by
      by_contra hno
      push Not at hno
      refine absurd (Finset.card_le_card_of_injOn (fun i => (σ k).symm i) (fun i hi => ?_) ((σ k).symm.injective.injOn)) (not_le.2 hcon)
      simp only [Finset.coe_filter, Finset.mem_univ, true_and, mem_ofPred_eq] at hi ⊢
      by_contra h1
      exact hno _ (by simpa using h1) (by simpa using hi)
    refine Finset.prod_eq_zero (Finset.mem_univ j) ?_
    simp only [g, hj1, if_false]
    obtain ⟨m, hm⟩ := hj2
    have h3 : wave d (((fun i => (a i : ℝ)) ∘ σ k) j) = 1 := (wave_eq_one hd _).2 ⟨m, by simp [hm, mul_comm]⟩
    rw [integral_wave hd, h3, sub_self, mul_zero, zero_div]
  have hbox : ∫ x in box 0 A, ∏ j, g j (x j) ≠ 0 := by
    rw [hint _ _ fun i => (hA i).le, Finset.prod_ne_zero_iff]
    intro j _
    by_cases h1 : ∃ m : ℕ, A j = m * d
    · simp only [g, h1, if_true]
      simpa using (hA j).ne'
    · simp only [g, h1, if_false]
      rw [integral_wave hd]
      have h2 : wave d (A j) ≠ 1 := fun h => by
        obtain ⟨m, hm⟩ := (wave_eq_one hd _).1 h
        have hm0 : 0 < (m : ℝ) := by
          have := hA j; rw [hm] at this
          exact pos_of_mul_pos_left this (Nat.cast_nonneg _)
        lift m to ℕ using by exact_mod_cast hm0.le
        exact h1 ⟨m, by simpa using hm⟩
      have hd' : (d : ℂ) ≠ 0 := by exact_mod_cast hd.ne'
      have h3 : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
      refine div_ne_zero (mul_ne_zero (Complex.exp_ne_zero _) (sub_ne_zero.2 h2)) (div_ne_zero Complex.two_pi_I_ne_zero hd')
  rw [← hU, integral_iUnion_fintype (fun k => hmeas _ _) hdisj fun k => hi _ _] at hbox
  exact hbox (Finset.sum_eq_zero fun k _ => hbrick k)

/-- Q5244285, **de Bruijn's theorem**: let `a` be a harmonic brick (integer sides, of any two of which one divides the other). Then a box with
positive sides `A` can be packed with copies of the brick `a`, placed parallel to the axes, if and only if the box is a multiple of
the brick. -/
theorem de_bruijn {a : Fin n → ℕ} (ha : ∀ i, 0 < a i) (hh : Harmonic a) {A : Fin n → ℝ} (hA : ∀ i, 0 < A i) :
    Packs (fun i => (a i : ℝ)) A ↔ IsMultiple (fun i => (a i : ℝ)) A := by
  classical
  refine ⟨fun h => ?_, packs_of_isMultiple fun i => by exact_mod_cast ha i⟩
  let t : Fin n → Finset (Fin n) := fun i => Finset.univ.filter fun j => ∃ m : ℕ, A j = m * a i
  obtain ⟨f, hf, hft⟩ := (Finset.all_card_le_biUnion_card_iff_exists_injective t).1 fun S => by
    rcases S.eq_empty_or_nonempty with rfl | hS
    · simp
    obtain ⟨i, hi, hmin⟩ := S.exists_min_image a hS
    have h1 : S ⊆ Finset.univ.filter fun j => a i ∣ a j := fun j hj => by
      refine Finset.mem_filter.2 ⟨Finset.mem_univ _, (hh i j).elim id fun h2 => ?_⟩
      rw [le_antisymm (Nat.le_of_dvd (ha i) h2) (hmin j hj)]
    exact (Finset.card_le_card h1).trans ((card_le ha hA h (ha i)).trans (Finset.card_le_card (Finset.subset_biUnion_of_mem t hi)))
  refine ⟨Equiv.ofBijective f (Finite.injective_iff_bijective.1 hf), fun i => ?_⟩
  exact (Finset.mem_filter.1 (hft i)).2

/-- The second part of **de Bruijn's theorem** (Q5244285): for a brick that is not harmonic there is a box with positive integer sides that can
be packed with the brick but is not a multiple of it. -/
theorem exists_not_multiple {a : Fin n → ℕ} (ha : ∀ i, 0 < a i) (hh : ¬ Harmonic a) :
    ∃ A : Fin n → ℕ, (∀ i, 0 < A i) ∧ Packs (fun i => (a i : ℝ)) (fun i => (A i : ℝ)) ∧
      ¬ IsMultiple (fun i => (a i : ℝ)) fun i => (A i : ℝ) := by
  classical
  simp only [Harmonic, not_forall, not_or] at hh
  obtain ⟨i, j, h1, h2⟩ := hh
  have hij : i ≠ j := fun h => h1 (h ▸ dvd_rfl)
  let A : Fin n → ℕ := fun k => if k = i then a i * a j else if k = j then a j + a i else a k
  have hAi : A i = a i * a j := by simp [A]
  have hAj : A j = a j + a i := by simp [A, hij.symm]
  have hAk : ∀ k, k ≠ i → k ≠ j → A k = a k := fun k h3 h4 => by simp [A, h3, h4]
  have hai : (0 : ℝ) < a i := by exact_mod_cast ha i
  have haj : (0 : ℝ) < a j := by exact_mod_cast ha j
  refine ⟨A, fun k => ?_, ?_, ?_⟩
  · simp only [A]; split_ifs
    exacts [Nat.mul_pos (ha i) (ha j), Nat.add_pos_left (ha j) _, ha k]
  · let P : Fin (a j) ⊕ Fin (a i) → Fin n → ℝ := Sum.elim (fun t k => if k = i then t * a i else 0)
      fun t k => if k = i then t * a j else if k = j then a j else 0
    let σ : Fin (a j) ⊕ Fin (a i) → Equiv.Perm (Fin n) := Sum.elim (fun _ => 1) fun _ => Equiv.swap i j
    have m1 : ∀ t x, x ∈ box (P (.inl t)) ((fun i => (a i : ℝ)) ∘ σ (.inl t)) ↔
        ((t : ℝ) * a i ≤ x i ∧ x i < t * a i + a i) ∧ (0 ≤ x j ∧ x j < a j) ∧ ∀ k, k ≠ i → k ≠ j → 0 ≤ x k ∧ x k < a k := fun t x => by
      simp only [box, mem_univ_pi, mem_Ico]
      constructor
      · intro h
        refine ⟨by simpa [P, σ] using h i, by simpa [P, σ, hij.symm] using h j, fun k h3 h4 => by simpa [P, σ, h3] using h k⟩
      · rintro ⟨h3, h4, h5⟩ k
        by_cases h6 : k = i
        · subst h6; simpa [P, σ] using h3
        by_cases h7 : k = j
        · subst h7; simpa [P, σ, h6] using h4
        · simpa [P, σ, h6] using h5 k h6 h7
    have m2 : ∀ t x, x ∈ box (P (.inr t)) ((fun i => (a i : ℝ)) ∘ σ (.inr t)) ↔
        ((t : ℝ) * a j ≤ x i ∧ x i < t * a j + a j) ∧ (a j ≤ x j ∧ x j < a j + a i) ∧ ∀ k, k ≠ i → k ≠ j → 0 ≤ x k ∧ x k < a k := fun t x => by
      simp only [box, mem_univ_pi, mem_Ico]
      constructor
      · intro h
        refine ⟨by simpa [P, σ] using h i, by simpa [P, σ, hij.symm] using h j,
          fun k h3 h4 => by simpa [P, σ, h3, h4, Equiv.swap_apply_of_ne_of_ne h3 h4] using h k⟩
      · rintro ⟨h3, h4, h5⟩ k
        by_cases h6 : k = i
        · subst h6; simpa [P, σ] using h3
        by_cases h7 : k = j
        · subst h7; simpa [P, σ, h6] using h4
        · simpa [P, σ, h6, h7, Equiv.swap_apply_of_ne_of_ne h6 h7] using h5 k h6 h7
    have uniq : ∀ {s t : ℕ} {c y : ℝ}, 0 < c → (s : ℝ) * c ≤ y ∧ y < s * c + c → (t : ℝ) * c ≤ y ∧ y < t * c + c → s = t :=
      fun {s t c y} hc hs ht => by
        have h5 : (s : ℝ) < t + 1 := by by_contra hcon; push Not at hcon; nlinarith
        have h6 : (t : ℝ) < s + 1 := by by_contra hcon; push Not at hcon; nlinarith
        have h7 : s < t + 1 := by exact_mod_cast h5
        have h8 : t < s + 1 := by exact_mod_cast h6
        omega
    have ex : ∀ {N : ℕ} {c y : ℝ}, 0 < c → 0 ≤ y → y < N * c → ∃ t : Fin N, ((t : ℕ) : ℝ) * c ≤ y ∧ y < (t : ℕ) * c + c :=
      fun {N c y} hc h0 hy => by
        refine ⟨⟨⌊y / c⌋₊, (Nat.floor_lt (div_nonneg h0 hc.le)).2 ((div_lt_iff₀ hc).2 hy)⟩, ?_, ?_⟩
        · exact (le_div_iff₀ hc).1 (Nat.floor_le (div_nonneg h0 hc.le))
        · have := (div_lt_iff₀ hc).1 (Nat.lt_floor_add_one (y / c)); simp only; linarith
    refine ⟨Fin (a j) ⊕ Fin (a i), inferInstance, P, σ, ?_, ?_⟩
    · rintro (s | s) (t | t) hst <;> rw [Set.disjoint_left] <;> intro x hx hx'
      · rw [m1] at hx hx'; exact hst (congrArg Sum.inl (Fin.ext (uniq hai hx.1 hx'.1)))
      · rw [m1] at hx; rw [m2] at hx'; linarith [hx.2.1.2, hx'.2.1.1]
      · rw [m2] at hx; rw [m1] at hx'; linarith [hx.2.1.1, hx'.2.1.2]
      · rw [m2] at hx hx'; exact hst (congrArg Sum.inr (Fin.ext (uniq haj hx.1 hx'.1)))
    · ext x
      have m3 : x ∈ box 0 (fun k => (A k : ℝ)) ↔ (0 ≤ x i ∧ x i < a i * a j) ∧ (0 ≤ x j ∧ x j < a j + a i) ∧
          ∀ k, k ≠ i → k ≠ j → 0 ≤ x k ∧ x k < a k := by
        simp only [box, mem_univ_pi, mem_Ico, Pi.zero_apply, zero_add]
        constructor
        · intro h
          refine ⟨by simpa [hAi] using h i, by simpa [hAj] using h j, fun k h3 h4 => by simpa [hAk k h3 h4] using h k⟩
        · rintro ⟨h3, h4, h5⟩ k
          by_cases h6 : k = i
          · subst h6; simpa [hAi] using h3
          by_cases h7 : k = j
          · subst h7; simpa [hAj] using h4
          · simpa [hAk k h6 h7] using h5 k h6 h7
      have hb : ∀ {N : ℕ} (t : Fin N) {c : ℝ}, 0 < c → ((t : ℕ) : ℝ) * c + c ≤ N * c ∧ 0 ≤ ((t : ℕ) : ℝ) * c := fun {N} t {c} hc => by
        have h5 : ((t : ℕ) : ℝ) + 1 ≤ N := by exact_mod_cast t.2
        exact ⟨by nlinarith, by positivity⟩
      simp only [mem_iUnion, Sum.exists, m1, m2, m3]
      constructor
      · rintro (⟨t, h3, h4, h5⟩ | ⟨t, h3, h4, h5⟩)
        · have := hb t hai
          exact ⟨⟨by linarith, by nlinarith⟩, ⟨h4.1, by linarith⟩, h5⟩
        · have := hb t haj
          exact ⟨⟨by linarith, by nlinarith⟩, ⟨by linarith, h4.2⟩, h5⟩
      · rintro ⟨h3, h4, h5⟩
        rcases lt_or_ge (x j) (a j) with h6 | h6
        · obtain ⟨t, ht⟩ := ex hai h3.1 (by linarith : x i < (a j : ℕ) * (a i : ℝ))
          exact .inl ⟨t, ht, ⟨h4.1, h6⟩, h5⟩
        · obtain ⟨t, ht⟩ := ex haj h3.1 h3.2
          exact .inr ⟨t, ht, ⟨h6, h4.2⟩, h5⟩
  · rintro ⟨σ, hσ⟩
    have hdvd : ∀ k, a k ∣ A (σ k) := fun k => by
      obtain ⟨m, hm⟩ := hσ k
      exact ⟨m, by rw [mul_comm]; simp only at hm; exact_mod_cast hm⟩
    -- count the sides that divide `a i + a j`
    let D := Finset.univ.filter fun k => a k ∣ a j + a i
    let S := Finset.univ.filter fun k => A k ∣ a j + a i
    have hiD : i ∉ D := fun h => h1 ((Nat.dvd_add_left dvd_rfl).1 (Finset.mem_filter.1 h).2)
    have hjD : j ∉ D := fun h => h2 ((Nat.dvd_add_right dvd_rfl).1 (Finset.mem_filter.1 h).2)
    have h3 : insert j D ⊆ S := fun k hk => by
      refine Finset.mem_filter.2 ⟨Finset.mem_univ _, ?_⟩
      rcases Finset.mem_insert.1 hk with rfl | hk
      · rw [hAj]
      · rw [hAk k (fun h => hiD (h ▸ hk)) fun h => hjD (h ▸ hk)]; exact (Finset.mem_filter.1 hk).2
    have h4 : S.card ≤ D.card := by
      refine Finset.card_le_card_of_injOn σ.symm (fun k hk => ?_) σ.symm.injective.injOn
      have h5 := hdvd (σ.symm k)
      rw [Equiv.apply_symm_apply] at h5
      exact Finset.mem_coe.2 (Finset.mem_filter.2 ⟨Finset.mem_univ _, h5.trans (Finset.mem_filter.1 (Finset.mem_coe.1 hk)).2⟩)
    have h5 := Finset.card_le_card h3
    rw [Finset.card_insert_of_notMem hjD] at h5
    omega

end Thousand.DeBruijn
