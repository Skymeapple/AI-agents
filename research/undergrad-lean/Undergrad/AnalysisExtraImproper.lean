import Mathlib
import Undergrad.AnalysisImproper

/-!
# Improper integrals with finitely many interior singularities (entry 52)
-/

open Filter Topology Set MeasureTheory intervalIntegral

namespace Undergrad.Improper

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {f : ℝ → E} {a b : EReal}
  {L L' : E}

/-- An ordinary integral `∫_c^d f`, `c < d` real, is an improper integral at `d`. -/
theorem hasImproperIntegral_of_intervalIntegrable {c d : ℝ} (hcd : c < d)
    (hf : IntervalIntegrable f volume c d) : HasImproperIntegral f c d (∫ t in c..d, f t) := by
  rw [hasImproperIntegral_coe_iff]
  refine ⟨hcd, fun x hx ↦ hf.mono_set ?_, ?_⟩
  · rw [uIcc_of_le hx.1, uIcc_of_le hcd.le]; exact Icc_subset_Icc_right hx.2.le
  · have h1 := continuousOn_primitive_interval' hf left_mem_uIcc d right_mem_uIcc
    rw [uIcc_of_le hcd.le] at h1
    refine h1.mono_left ?_
    rw [← nhdsWithin_Ico_eq_nhdsLT hcd]
    exact nhdsWithin_mono _ Ico_subset_Icc_self

/-- An ordinary integral `∫_c^d f`, `c < d` real, is an improper integral at `c`. -/
theorem hasImproperIntegralLeft_of_intervalIntegrable {c d : ℝ} (hcd : c < d)
    (hf : IntervalIntegrable f volume c d) : HasImproperIntegralLeft f c d (∫ t in c..d, f t) := by
  rw [hasImproperIntegralLeft_iff_neg]
  have h1 := hasImproperIntegral_of_intervalIntegrable (f := fun t ↦ f (-t)) (neg_lt_neg hcd)
    ((IntervalIntegrable.iff_comp_neg (f := f) (a := c) (b := d)).1 hf).symm
  rw [intervalIntegral.integral_comp_neg, neg_neg, neg_neg] at h1
  simpa using h1

theorem HasImproperIntegral₂.lt (h : HasImproperIntegral₂ f a b L) : a < b := by
  obtain ⟨c, _, _, h1, h2, -⟩ := h
  exact h1.lt.trans h2.lt

/-- Consistency: for a function integrable on `[c, d]`, the improper integral is the integral. -/
theorem hasImproperIntegral₂_of_intervalIntegrable {c d : ℝ} (hcd : c < d)
    (hf : IntervalIntegrable f volume c d) : HasImproperIntegral₂ f c d (∫ t in c..d, f t) := by
  obtain ⟨e, h1, h2⟩ := exists_between hcd
  have i1 : IntervalIntegrable f volume c e := hf.mono_set (by
    rw [uIcc_of_le h1.le, uIcc_of_le hcd.le]; exact Icc_subset_Icc_right h2.le)
  have i2 : IntervalIntegrable f volume e d := hf.mono_set (by
    rw [uIcc_of_le h2.le, uIcc_of_le hcd.le]; exact Icc_subset_Icc_left h1.le)
  exact ⟨e, _, _, hasImproperIntegralLeft_of_intervalIntegrable h1 i1,
    hasImproperIntegral_of_intervalIntegrable h2 i2, (integral_add_adjacent_intervals i1 i2).symm⟩

/-- Chasles relation: a convergent integral may be cut at every point `c ∈ (a, b)`. -/
theorem HasImproperIntegral₂.split (h : HasImproperIntegral₂ f a b L) {c : ℝ} (hac : a < c)
    (hcb : (c : EReal) < b) :
    ∃ L₁ L₂, HasImproperIntegral₂ f a c L₁ ∧ HasImproperIntegral₂ f c b L₂ ∧ L = L₁ + L₂ := by
  obtain ⟨L₁, L₂, h1, h2, rfl⟩ := (hasImproperIntegral₂_iff hac hcb).1 h
  refine ⟨L₁, L₂, ?_, ?_, rfl⟩
  · obtain ⟨d, hd1, hd2⟩ := EReal.lt_iff_exists_real_btwn.1 hac
    have hdc : d < c := by exact_mod_cast hd2
    have hi := h1.locInt d hdc.le hd1
    refine ⟨d, _, _, h1.change_right hd1 hi.symm, hasImproperIntegral_of_intervalIntegrable hdc hi, ?_⟩
    rw [integral_symm c d]; abel
  · obtain ⟨d, hd1, hd2⟩ := EReal.lt_iff_exists_real_btwn.1 hcb
    have hcd : c < d := by exact_mod_cast hd1
    have hi := h2.locInt d hcd.le hd2
    refine ⟨d, _, _, hasImproperIntegralLeft_of_intervalIntegrable hcd hi, h2.change_left hd2 hi.symm, ?_⟩
    rw [integral_symm c d]; abel

/-- Entry 52. The integral `∫_a^b f`, `-∞ ≤ a < b ≤ +∞`, with singularities at `a`, at `b` and at the
points `c₁ < ... < c_n` of `(a, b)` given by a list, converges and has value `L`: the integrals of `f` over
`(a, c₁), (c₁, c₂), ..., (c_n, b)`, improper at both ends, all converge, and `L` is the sum of their values.
(The inequalities `a < c₁ < ... < c_n < b` are part of the convergence, see `HasSingularIntegral.pairwise`
and `HasSingularIntegral.mem_Ioo`.) -/
def HasSingularIntegral (f : ℝ → E) (b : EReal) : EReal → List ℝ → E → Prop
  | a, [], L => HasImproperIntegral₂ f a b L
  | a, c :: l, L => ∃ L₁ L₂, HasImproperIntegral₂ f a c L₁ ∧ HasSingularIntegral f b c l L₂ ∧ L = L₁ + L₂

theorem HasSingularIntegral.mem_Ioo {l : List ℝ} (h : HasSingularIntegral f b a l L) :
    a < b ∧ ∀ c ∈ l, a < (c : EReal) ∧ (c : EReal) < b := by
  induction l generalizing a L with
  | nil => exact ⟨HasImproperIntegral₂.lt h, by simp⟩
  | cons c l ih =>
    obtain ⟨L₁, L₂, h1, h2, -⟩ := h
    obtain ⟨h3, h4⟩ := ih h2
    refine ⟨h1.lt.trans h3, fun d hd ↦ ?_⟩
    rcases List.mem_cons.1 hd with rfl | hd
    · exact ⟨h1.lt, h3⟩
    · exact ⟨h1.lt.trans (h4 d hd).1, (h4 d hd).2⟩

theorem HasSingularIntegral.pairwise {l : List ℝ} (h : HasSingularIntegral f b a l L) :
    l.Pairwise (· < ·) := by
  induction l generalizing a L with
  | nil => exact .nil
  | cons c l ih =>
    obtain ⟨L₁, L₂, -, h2, -⟩ := h
    exact List.pairwise_cons.2 ⟨fun d hd ↦ by exact_mod_cast (h2.mem_Ioo.2 d hd).1, ih h2⟩

theorem HasSingularIntegral.unique_same {l : List ℝ} (h : HasSingularIntegral f b a l L)
    (h' : HasSingularIntegral f b a l L') : L = L' := by
  induction l generalizing a L L' with
  | nil => exact HasImproperIntegral₂.unique h h'
  | cons c l ih =>
    obtain ⟨L₁, L₂, h1, h2, rfl⟩ := h
    obtain ⟨M₁, M₂, h3, h4, rfl⟩ := h'
    rw [h1.unique h3, ih h2 h4]

/-- Entry 52. Points may be added to the subdivision, without changing the convergence or the value. -/
theorem HasSingularIntegral.refine {l l' : List ℝ} (h : HasSingularIntegral f b a l L)
    (hl' : l'.Pairwise (· < ·)) (hm : ∀ c ∈ l', a < (c : EReal) ∧ (c : EReal) < b) (hsub : l ⊆ l') :
    HasSingularIntegral f b a l' L := by
  induction l' generalizing a l L with
  | nil => rwa [List.subset_nil.1 hsub] at h
  | cons d t ih =>
    obtain ⟨hd1, hd2⟩ := List.pairwise_cons.1 hl'
    have hdm := hm d (by simp)
    have hmt : ∀ c ∈ t, (d : EReal) < c ∧ (c : EReal) < b := fun c hc ↦
      ⟨by exact_mod_cast hd1 c hc, (hm c (by simp [hc])).2⟩
    cases l with
    | nil =>
      obtain ⟨L₁, L₂, h1, h2, rfl⟩ := HasImproperIntegral₂.split h hdm.1 hdm.2
      exact ⟨L₁, L₂, h1, ih (l := []) h2 hd2 hmt (by simp), rfl⟩
    | cons c l =>
      have hp := List.pairwise_cons.1 h.pairwise
      obtain ⟨L₁, L₂, h1, h2, rfl⟩ := h
      rcases List.mem_cons.1 (hsub (List.mem_cons_self)) with rfl | hct
      · refine ⟨L₁, L₂, h1, ih h2 hd2 hmt fun e he ↦ ?_, rfl⟩
        exact (List.mem_cons.1 (hsub (List.mem_cons_of_mem _ he))).resolve_left (hp.1 e he).ne'
      · have hdc := hd1 c hct
        obtain ⟨M₁, M₂, h3, h4, rfl⟩ := h1.split hdm.1 (by exact_mod_cast hdc)
        refine ⟨M₁, M₂ + L₂, h3, ih (l := c :: l) ⟨M₂, L₂, h4, h2, rfl⟩ hd2 hmt fun e he ↦ ?_,
          add_assoc _ _ _⟩
        rcases List.mem_cons.1 he with rfl | he'
        · exact hct
        · exact (List.mem_cons.1 (hsub he)).resolve_left (hdc.trans (hp.1 e he')).ne'

/-- Entry 52. **The value of an integral with finitely many singularities does not depend on the
subdivision**: if `f` has a convergent integral over `(a, b)` for two lists of singular points, the two values
are equal. -/
theorem HasSingularIntegral.unique {l l' : List ℝ} (h : HasSingularIntegral f b a l L)
    (h' : HasSingularIntegral f b a l' L') : L = L' := by
  have hm : ∀ c ∈ (l.toFinset ∪ l'.toFinset).sort (· ≤ ·), a < (c : EReal) ∧ (c : EReal) < b := by
    intro c hc
    rw [Finset.mem_sort, Finset.mem_union, List.mem_toFinset, List.mem_toFinset] at hc
    exact hc.elim (h.mem_Ioo.2 c) (h'.mem_Ioo.2 c)
  have hp : ((l.toFinset ∪ l'.toFinset).sort (· ≤ ·)).Pairwise (· < ·) :=
    (Finset.sortedLT_sort _).pairwise
  exact (h.refine hp hm fun c hc ↦ by simp [hc]).unique_same
    (h'.refine hp hm fun c hc ↦ by simp [hc])

end Undergrad.Improper
