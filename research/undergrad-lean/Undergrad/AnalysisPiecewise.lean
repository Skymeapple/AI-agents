import Mathlib

/-!
# Piecewise `C^k` functions and the integral of piecewise continuous functions (entries 48, 51)
-/

open Filter Topology Set MeasureTheory intervalIntegral
open scoped ContDiff

namespace Undergrad.Piecewise

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- `t` is a subdivision `a = t 0 < t 1 < ... < t n = b` of `[a, b]`. Only the values `t 0, ..., t n`
matter. -/
structure IsSubdivision (t : ℕ → ℝ) (n : ℕ) (a b : ℝ) : Prop where
  zero : t 0 = a
  last : t n = b
  lt_succ : ∀ i < n, t i < t (i + 1)

/-- Entry 48. `f` is piecewise `C^k` on `[a, b]` if there is a subdivision `a = t 0 < ... < t n = b`
such that on every open interval `(t i, t (i + 1))` the function `f` coincides with a function which
is `C^k` on the closed interval `[t i, t (i + 1)]`. For `k = 0` this is a piecewise continuous
function. The values of `f` at the subdivision points are unrestricted. -/
def PiecewiseContDiffOn (k : ℕ∞ω) (f : ℝ → E) (a b : ℝ) : Prop :=
  ∃ (n : ℕ) (t : ℕ → ℝ), IsSubdivision t n a b ∧
    ∀ i < n, ∃ g : ℝ → E, ContDiffOn ℝ k g (Icc (t i) (t (i + 1))) ∧
      EqOn f g (Ioo (t i) (t (i + 1)))

/-- Entry 51. Piecewise continuous functions on `[a, b]`. -/
abbrev PiecewiseContinuousOn (f : ℝ → E) (a b : ℝ) : Prop := PiecewiseContDiffOn 0 f a b

theorem IsSubdivision.le_of_le {t : ℕ → ℝ} {n : ℕ} {a b : ℝ} (h : IsSubdivision t n a b) {i j : ℕ}
    (hij : i ≤ j) (hj : j ≤ n) : t i ≤ t j := by
  induction j, hij using Nat.le_induction with
  | base => exact le_rfl
  | succ j _ ih => exact (ih (by omega)).trans (h.lt_succ j (by omega)).le

theorem IsSubdivision.mem_Icc {t : ℕ → ℝ} {n : ℕ} {a b : ℝ} (h : IsSubdivision t n a b) {i : ℕ}
    (hi : i ≤ n) : t i ∈ Icc a b :=
  ⟨h.zero ▸ h.le_of_le (Nat.zero_le _) hi, h.last ▸ h.le_of_le hi le_rfl⟩

theorem IsSubdivision.le {t : ℕ → ℝ} {n : ℕ} {a b : ℝ} (h : IsSubdivision t n a b) : a ≤ b :=
  (h.mem_Icc le_rfl).1.trans (h.mem_Icc le_rfl).2

theorem IsSubdivision.Icc_subset {t : ℕ → ℝ} {n : ℕ} {a b : ℝ} (h : IsSubdivision t n a b) {i : ℕ}
    (hi : i < n) : Icc (t i) (t (i + 1)) ⊆ Icc a b :=
  Icc_subset_Icc (h.mem_Icc hi.le).1 (h.mem_Icc hi).2

/-- Every point of `[a, b]` which is not a subdivision point lies in one of the open intervals. -/
theorem IsSubdivision.exists_mem_Ioo {t : ℕ → ℝ} {n : ℕ} {a b x : ℝ} (h : IsSubdivision t n a b)
    (hx : x ∈ Icc a b) (hxt : ∀ i ≤ n, x ≠ t i) : ∃ i < n, x ∈ Ioo (t i) (t (i + 1)) := by
  have key : ∀ m ≤ n, x ≤ t m → ∃ i < n, x ∈ Ioo (t i) (t (i + 1)) := by
    intro m
    induction m with
    | zero =>
      intro _ hxm
      exact absurd (le_antisymm hxm (h.zero ▸ hx.1)) (hxt 0 (Nat.zero_le _))
    | succ m ih =>
      intro hm hxm
      rcases le_or_gt x (t m) with h1 | h1
      · exact ih (by omega) h1
      · exact ⟨m, hm, h1, lt_of_le_of_ne hxm (hxt _ hm)⟩
  exact key n le_rfl (h.last ▸ hx.2)

theorem PiecewiseContDiffOn.le {k : ℕ∞ω} {f : ℝ → E} {a b : ℝ}
    (h : PiecewiseContDiffOn k f a b) : a ≤ b := by
  obtain ⟨_, _, ht, _⟩ := h
  exact ht.le

/-- Entry 48. A `C^k` function on `[a, b]` is piecewise `C^k`. -/
theorem _root_.ContDiffOn.piecewiseContDiffOn {k : ℕ∞ω} {f : ℝ → E} {a b : ℝ} (hab : a ≤ b)
    (hf : ContDiffOn ℝ k f (Icc a b)) : PiecewiseContDiffOn k f a b := by
  rcases hab.eq_or_lt with rfl | hab
  · exact ⟨0, fun _ ↦ a, ⟨rfl, rfl, by simp⟩, by simp⟩
  · refine ⟨1, fun i ↦ if i = 0 then a else b, ⟨by simp, by simp, ?_⟩, ?_⟩
    · intro i hi
      obtain rfl : i = 0 := by omega
      simpa using hab
    · intro i hi
      obtain rfl : i = 0 := by omega
      exact ⟨f, by simpa using hf, fun _ _ ↦ rfl⟩

theorem PiecewiseContDiffOn.of_le {k m : ℕ∞ω} {f : ℝ → E} {a b : ℝ}
    (h : PiecewiseContDiffOn k f a b) (hm : m ≤ k) : PiecewiseContDiffOn m f a b := by
  obtain ⟨n, t, ht, hf⟩ := h
  refine ⟨n, t, ht, fun i hi ↦ ?_⟩
  obtain ⟨g, hg, hfg⟩ := hf i hi
  exact ⟨g, hg.of_le hm, hfg⟩

/-- Entry 48. Concatenation: a function which is piecewise `C^k` on `[a, b]` and on `[b, c]` is
piecewise `C^k` on `[a, c]`. -/
theorem PiecewiseContDiffOn.trans {k : ℕ∞ω} {f : ℝ → E} {a b c : ℝ}
    (h₁ : PiecewiseContDiffOn k f a b) (h₂ : PiecewiseContDiffOn k f b c) :
    PiecewiseContDiffOn k f a c := by
  obtain ⟨n, t, ht, hf⟩ := h₁
  obtain ⟨m, s, hs, hg⟩ := h₂
  have e0 : t n = s 0 := by rw [ht.last, hs.zero]
  have key : ∀ i, n ≤ i → (if i < n then t i else s (i - n)) = s (i - n) := fun i hi ↦
    ite_eq_right (by omega)
  have key2 : ∀ i, i ≤ n → (if i < n then t i else s (i - n)) = t i := fun i hi ↦ by
    rcases hi.lt_or_eq with h | rfl
    · simp [h]
    · simp [e0]
  refine ⟨n + m, fun i ↦ if i < n then t i else s (i - n), ⟨?_, ?_, ?_⟩, ?_⟩
  · rw [key2 0 (Nat.zero_le _), ht.zero]
  · rw [key _ (by omega), Nat.add_sub_cancel_left, hs.last]
  · intro i hi
    rcases lt_or_ge i n with h | h
    · simp only [key2 i h.le, key2 (i + 1) h]
      exact ht.lt_succ i h
    · simp only [key i h, key (i + 1) (by omega)]
      rw [show i + 1 - n = i - n + 1 by omega]
      exact hs.lt_succ _ (by omega)
  · intro i hi
    rcases lt_or_ge i n with h | h
    · simp only [key2 i h.le, key2 (i + 1) h]
      exact hf i h
    · simp only [key i h, key (i + 1) (by omega)]
      rw [show i + 1 - n = i - n + 1 by omega]
      exact hg _ (by omega)

/-- Entry 48. Away from a finite set of points, a piecewise `C^k` function is `C^k`. -/
theorem PiecewiseContDiffOn.exists_finset {k : ℕ∞ω} {f : ℝ → E} {a b : ℝ}
    (h : PiecewiseContDiffOn k f a b) :
    ∃ s : Finset ℝ, a ∈ s ∧ b ∈ s ∧ ∀ x ∈ Icc a b, x ∉ s → ContDiffAt ℝ k f x := by
  obtain ⟨n, t, ht, hf⟩ := h
  refine ⟨(Finset.range (n + 1)).image t, ?_, ?_, fun x hx hxs ↦ ?_⟩
  · exact Finset.mem_image.2 ⟨0, by simp, ht.zero⟩
  · exact Finset.mem_image.2 ⟨n, by simp, ht.last⟩
  · obtain ⟨i, hi, hxi⟩ := ht.exists_mem_Ioo hx fun i hi h ↦
      hxs (Finset.mem_image.2 ⟨i, by simp; omega, h.symm⟩)
    obtain ⟨g, hg, hfg⟩ := hf i hi
    exact (hg.contDiffAt (Icc_mem_nhds hxi.1 hxi.2)).congr_of_eventuallyEq
      (hfg.eventuallyEq_of_mem (Ioo_mem_nhds hxi.1 hxi.2))

omit [NormedSpace ℝ E] in
theorem intervalIntegrable_of_eqOn_Ioo {f g : ℝ → E} {c d : ℝ} (hcd : c ≤ d)
    (hg : ContinuousOn g (Icc c d)) (hfg : EqOn f g (Ioo c d)) :
    IntervalIntegrable f volume c d := by
  refine (hg.intervalIntegrable_of_Icc hcd).congr_ae ?_
  rw [uIoc_of_le hcd, ← restrict_Ioo_eq_restrict_Ioc]
  exact (ae_restrict_iff' measurableSet_Ioo).2 (ae_of_all _ fun x hx ↦ (hfg hx).symm)

/-- Entry 51. A piecewise continuous function on `[a, b]` is integrable on `[a, b]`. -/
theorem PiecewiseContinuousOn.intervalIntegrable {f : ℝ → E} {a b : ℝ}
    (h : PiecewiseContinuousOn f a b) : IntervalIntegrable f volume a b := by
  obtain ⟨n, t, ht, hf⟩ := h
  rw [← ht.zero, ← ht.last]
  refine IntervalIntegrable.trans_iterate fun i hi ↦ ?_
  obtain ⟨g, hg, hfg⟩ := hf i hi
  exact intervalIntegrable_of_eqOn_Ioo (ht.lt_succ i hi).le hg.continuousOn hfg

/-- Entry 51. The integral of a piecewise continuous function is computed on any adapted
subdivision: it is the sum over `i` of the integrals of the continuous functions `g i` on
`[t i, t (i + 1)]` which coincide with `f` on `(t i, t (i + 1))`. -/
theorem integral_eq_sum_of_subdivision {f : ℝ → E} {a b : ℝ} {n : ℕ} {t : ℕ → ℝ}
    (ht : IsSubdivision t n a b) {g : ℕ → ℝ → E}
    (hg : ∀ i < n, ContinuousOn (g i) (Icc (t i) (t (i + 1))))
    (hfg : ∀ i < n, EqOn f (g i) (Ioo (t i) (t (i + 1)))) :
    ∫ x in a..b, f x = ∑ i ∈ Finset.range n, ∫ x in t i..t (i + 1), g i x := by
  rw [← ht.zero, ← ht.last, ← sum_integral_adjacent_intervals fun i hi ↦
    intervalIntegrable_of_eqOn_Ioo (ht.lt_succ i hi).le (hg i hi) (hfg i hi)]
  refine Finset.sum_congr rfl fun i hi ↦ ?_
  have hi := Finset.mem_range.1 hi
  have hle := (ht.lt_succ i hi).le
  rw [integral_of_le hle, integral_of_le hle, integral_Ioc_eq_integral_Ioo,
    integral_Ioc_eq_integral_Ioo]
  exact setIntegral_congr_fun measurableSet_Ioo (hfg i hi)

/-- Changing a piecewise continuous function at finitely many points does not change its integral
(entry 51). -/
theorem integral_congr_off_finset {f g : ℝ → E} {a b : ℝ} (s : Finset ℝ)
    (h : ∀ x ∈ uIcc a b, x ∉ s → f x = g x) : ∫ x in a..b, f x = ∫ x in a..b, g x := by
  refine integral_congr_ae ?_
  have : ∀ᵐ x : ℝ, x ∉ (s : Set ℝ) := by
    simpa using (s.countable_toSet.ae_notMem volume)
  filter_upwards [this] with x hx hxab
  exact h x (uIoc_subset_uIcc hxab) hx

/-- On each open piece the derivative of a piecewise `C^1` function extends continuously to the closed
piece. -/
theorem PiecewiseContDiffOn.deriv {k : ℕ∞ω} {f : ℝ → E} {a b : ℝ}
    (h : PiecewiseContDiffOn (k + 1) f a b) : PiecewiseContDiffOn k (deriv f) a b := by
  obtain ⟨n, t, ht, hf⟩ := h
  refine ⟨n, t, ht, fun i hi ↦ ?_⟩
  obtain ⟨g, hg, hfg⟩ := hf i hi
  have hlt := ht.lt_succ i hi
  refine ⟨derivWithin g (Icc (t i) (t (i + 1))), ?_, fun x hx ↦ ?_⟩
  · exact hg.derivWithin (uniqueDiffOn_Icc hlt) le_rfl
  · rw [derivWithin_of_mem_nhds (Icc_mem_nhds hx.1 hx.2)]
    exact (hfg.eventuallyEq_of_mem (Ioo_mem_nhds hx.1 hx.2)).deriv_eq

/-- Entry 48. Fundamental theorem of calculus: if `f` is continuous and piecewise `C^1` on `[a, b]`,
then `∫_a^b f' = f b - f a`. Continuity cannot be dropped, since `f` may otherwise jump. -/
theorem PiecewiseContDiffOn.integral_deriv_eq_sub [CompleteSpace E] {f : ℝ → E} {a b : ℝ}
    (h : PiecewiseContDiffOn 1 f a b) (hc : ContinuousOn f (Icc a b)) :
    ∫ x in a..b, _root_.deriv f x = f b - f a := by
  have hi : IntervalIntegrable (_root_.deriv f) volume a b :=
    PiecewiseContinuousOn.intervalIntegrable (PiecewiseContDiffOn.deriv (k := 0) (by simpa using h))
  obtain ⟨s, -, -, hs⟩ := h.exists_finset
  refine integral_eq_of_hasDerivAt_off_countable_of_le f _ h.le s.countable_toSet hc
    (fun x hx ↦ ?_) hi
  exact ((hs x (Ioo_subset_Icc_self hx.1) hx.2).differentiableAt (by simp)).hasDerivAt

/-- Entry 48. A continuous piecewise `C^1` function whose derivative is bounded by `C` off finitely
many points is `C`-Lipschitz on `[a, b]` (mean value inequality). -/
theorem PiecewiseContDiffOn.norm_sub_le [CompleteSpace E] {f : ℝ → E} {a b C : ℝ}
    (h : PiecewiseContDiffOn 1 f a b) (hc : ContinuousOn f (Icc a b)) (s : Finset ℝ)
    (hC : ∀ x ∈ Icc a b, x ∉ s → ‖_root_.deriv f x‖ ≤ C) : ‖f b - f a‖ ≤ C * (b - a) := by
  rw [← h.integral_deriv_eq_sub hc]
  have := norm_integral_le_of_norm_le_const_ae (a := a) (b := b) (C := C) (f := _root_.deriv f) ?_
  · rwa [abs_of_nonneg (sub_nonneg.2 h.le)] at this
  · have : ∀ᵐ x : ℝ, x ∉ (s : Set ℝ) := by
      simpa using (s.countable_toSet.ae_notMem volume)
    filter_upwards [this] with x hx hxab
    exact hC x (by simpa [uIcc_of_le h.le] using uIoc_subset_uIcc hxab) hx

end Undergrad.Piecewise
