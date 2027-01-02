import Mathlib.Analysis.Fourier.AddCircleMulti
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.Topology.UrysohnsLemma
import Mathlib.Tactic

/-! # Kronecker's theorem on simultaneous approximation -/

open MeasureTheory UnitAddTorus Topology

namespace Thousand.Number3Kronecker

variable {n : ℕ}

theorem mFourier_add (r : Fin n → ℤ) (x y : UnitAddTorus (Fin n)) :
    mFourier r (x + y) = mFourier r x * mFourier r y := by
  simp only [mFourier, ContinuousMap.coe_mk, Pi.add_apply, ← Finset.prod_mul_distrib]
  refine Finset.prod_congr rfl fun j _ => ?_
  simp [fourier_apply, smul_add, AddCircle.toCircle_add]

theorem mFourier_coe (r : Fin n → ℤ) (x : Fin n → ℝ) :
    mFourier r (fun j => (x j : UnitAddCircle)) = Complex.exp (2 * Real.pi * Complex.I * (∑ j, x j * r j : ℝ)) := by
  simp only [mFourier, ContinuousMap.coe_mk]
  rw [Complex.ofReal_sum, Finset.mul_sum, Complex.exp_sum]
  refine Finset.prod_congr rfl fun j _ => ?_
  rw [fourier_coe_apply]
  congr 1
  push_cast
  ring

theorem mFourier_coe_eq_one (r : Fin n → ℤ) (x : Fin n → ℝ) :
    mFourier r (fun j => (x j : UnitAddCircle)) = 1 ↔ ∃ k : ℤ, ∑ j, x j * r j = k := by
  rw [mFourier_coe, Complex.exp_eq_one_iff]
  refine exists_congr fun k => ?_
  have h : (2 * Real.pi * Complex.I : ℂ) ≠ 0 := Complex.two_pi_I_ne_zero
  rw [mul_comm (k : ℂ), mul_right_inj' h]
  norm_cast

/-- A closed subgroup of the torus contains every point at which all characters vanish that are trivial on the
subgroup. -/
theorem mem_of_characters (H : AddSubgroup (UnitAddTorus (Fin n))) (hH : IsClosed (H : Set (UnitAddTorus (Fin n))))
    (b : UnitAddTorus (Fin n)) (hb : ∀ r, (∀ h ∈ H, mFourier r h = 1) → mFourier r b = 1) : b ∈ H := by
  by_contra hbH
  haveI : CompactSpace H := isCompact_iff_compactSpace.1 hH.isCompact
  let μ : Measure H := Measure.addHaar
  let Λ : C(UnitAddTorus (Fin n), ℂ) → ℂ := fun f => ∫ h : H, (f (b + h) - f h) ∂μ
  have hint (f : C(UnitAddTorus (Fin n), ℂ)) : Integrable (fun h : H => f (b + h) - f h) μ :=
    Continuous.integrable_of_hasCompactSupport (by fun_prop) (HasCompactSupport.of_compactSpace _)
  have h1 (r : Fin n → ℤ) : Λ (mFourier r) = 0 := by
    change ∫ h : H, (mFourier r (b + h) - mFourier r h) ∂μ = 0
    have h2 (h : H) : mFourier r (b + h) - mFourier r h = (mFourier r b - 1) * mFourier r h := by
      rw [mFourier_add]; ring
    rw [integral_congr_ae (.of_forall h2), integral_const_mul]
    by_cases h3 : ∀ h ∈ H, mFourier r h = 1
    · rw [hb r h3, sub_self, zero_mul]
    · push Not at h3
      obtain ⟨g, hg, hg1⟩ := h3
      have h4 : ∫ h : H, mFourier r h ∂μ = mFourier r g * ∫ h : H, mFourier r h ∂μ := by
        conv_lhs => rw [← integral_add_left_eq_self (fun h : H => mFourier r (h : UnitAddTorus (Fin n))) ⟨g, hg⟩]
        rw [← integral_const_mul]
        exact integral_congr_ae (.of_forall fun h => mFourier_add r g h)
      have h5 : (mFourier r g - 1) * ∫ h : H, mFourier r h ∂μ = 0 := by linear_combination -h4
      rw [(mul_eq_zero.1 h5).resolve_left (sub_ne_zero.2 hg1), mul_zero]
  have hlin : ∀ f ∈ Submodule.span ℂ (Set.range (mFourier (d := Fin n))), Λ f = 0 := by
    intro f hf
    induction hf using Submodule.span_induction with
    | mem f hf => obtain ⟨r, rfl⟩ := hf; exact h1 r
    | zero => simp [Λ]
    | add f g _ _ hf hg =>
      change ∫ h : H, (f (b + h) + g (b + h) - (f h + g h)) ∂μ = 0
      have : ∀ h : H, f (b + h) + g (b + h) - (f h + g h) = (f (b + h) - f h) + (g (b + h) - g h) :=
        fun h => by ring
      rw [integral_congr_ae (.of_forall this), integral_add (hint f) (hint g)]
      change Λ f + Λ g = 0
      rw [hf, hg, add_zero]
    | smul c f _ hf =>
      change ∫ h : H, (c * f (b + h) - c * f h) ∂μ = 0
      have : ∀ h : H, c * f (b + h) - c * f h = c * (f (b + h) - f h) := fun h => by ring
      rw [integral_congr_ae (.of_forall this), integral_const_mul]
      change c * Λ f = 0
      rw [hf, mul_zero]
  have hall (f : C(UnitAddTorus (Fin n), ℂ)) : Λ f = 0 := by
    have hcl : f ∈ (Submodule.span ℂ (Set.range (mFourier (d := Fin n)))).topologicalClosure := by
      rw [span_mFourier_closure_eq_top]; trivial
    have hcont : Continuous Λ := by
      refine (LipschitzWith.of_dist_le_mul (K := (2 * μ.real Set.univ).toNNReal) fun f g => ?_).continuous
      rw [dist_eq_norm, dist_eq_norm, Real.coe_toNNReal _ (by positivity)]
      have h2 : Λ f - Λ g = ∫ h : H, ((f - g) (b + h) - (f - g) h) ∂μ := by
        change (∫ h : H, _ ∂μ) - (∫ h : H, _ ∂μ) = _
        rw [← integral_sub (hint f) (hint g)]
        refine integral_congr_ae (.of_forall fun h => ?_)
        simp only [ContinuousMap.sub_apply]; ring
      rw [h2]
      refine (norm_integral_le_of_norm_le_const (C := 2 * ‖f - g‖) (.of_forall fun h => ?_)).trans (le_of_eq (by ring))
      refine (norm_sub_le _ _).trans ?_
      have h3 := (f - g).norm_coe_le_norm (b + h)
      have h4 := (f - g).norm_coe_le_norm h
      linarith
    have : IsClosed {f | Λ f = 0} := isClosed_singleton.preimage hcont
    exact closure_minimal (t := {f | Λ f = 0}) hlin this hcl
  -- a function that separates the two cosets
  have hdis : Disjoint (H : Set (UnitAddTorus (Fin n))) ((fun h => b + h) '' (H : Set (UnitAddTorus (Fin n)))) := by
    rw [Set.disjoint_left]
    rintro _ hx ⟨h, hh, rfl⟩
    exact hbH (by simpa using H.sub_mem hx hh)
  obtain ⟨f, hf0, hf1, -⟩ := exists_continuous_zero_one_of_isClosed hH
    (hH.isCompact.image (by fun_prop : Continuous fun h => b + h)).isClosed hdis
  have h6 := hall ⟨fun x => (f x : ℂ), by fun_prop⟩
  have h7 (h : H) : ((f (b + h) : ℝ) : ℂ) - ((f h : ℝ) : ℂ) = 1 := by
    rw [hf1 ⟨h, h.2, rfl⟩, hf0 h.2]; simp
  change ∫ h : H, (((f (b + h) : ℝ) : ℂ) - ((f h : ℝ) : ℂ)) ∂μ = 0 at h6
  rw [integral_congr_ae (.of_forall h7), integral_const] at h6
  have h8 : μ.real Set.univ ≠ 0 := by
    rw [Measure.real, Ne, ENNReal.toReal_eq_zero_iff]
    push Not
    exact ⟨(isOpen_univ.measure_pos μ Set.univ_nonempty).ne', measure_ne_top _ _⟩
  exact h8 (by simpa using h6)

theorem norm_lt_iff (x ε : ℝ) : ‖(x : UnitAddCircle)‖ < ε ↔ ∃ p : ℤ, |x - p| < ε := by
  rw [UnitAddCircle.norm_eq]
  exact ⟨fun h => ⟨_, h⟩, fun ⟨p, hp⟩ => (round_le x p).trans_lt hp⟩

/-- Q848810, **Kronecker's theorem** on simultaneous diophantine approximation: let `α` be a real matrix with
`m` rows and `n` columns and let `β` be a real vector with `n` entries. The vector `β` can be approximated
arbitrarily well, modulo integers, by integral linear combinations `∑ q i * α i j` of the rows of `α` if and
only if every integral vector `r` whose products with all rows of `α` are integers also has an integral product
with `β`. -/
theorem kronecker {m n : ℕ} (α : Fin m → Fin n → ℝ) (β : Fin n → ℝ) :
    (∀ ε > 0, ∃ (q : Fin m → ℤ) (p : Fin n → ℤ), ∀ j, |∑ i, q i * α i j - p j - β j| < ε) ↔
      ∀ r : Fin n → ℤ, (∀ i, ∃ k : ℤ, ∑ j, α i j * r j = k) → ∃ k : ℤ, ∑ j, β j * r j = k := by
  let g : Fin m → UnitAddTorus (Fin n) := fun i j => (α i j : UnitAddCircle)
  let b : UnitAddTorus (Fin n) := fun j => (β j : UnitAddCircle)
  let H := (AddSubgroup.closure (Set.range g)).topologicalClosure
  have hq (q : Fin m → ℤ) (j) : (∑ i, q i • g i) j = ((∑ i, q i * α i j : ℝ) : UnitAddCircle) := by
    rw [Finset.sum_apply]
    have : ((∑ i, q i * α i j : ℝ) : UnitAddCircle) = ∑ i, ((q i * α i j : ℝ) : UnitAddCircle) :=
      map_sum (QuotientAddGroup.mk' (AddSubgroup.zmultiples (1 : ℝ))) _ _
    rw [this]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Pi.smul_apply, ← zsmul_eq_mul]; rfl
  have happ : (∀ ε > 0, ∃ (q : Fin m → ℤ) (p : Fin n → ℤ), ∀ j, |∑ i, q i * α i j - p j - β j| < ε) ↔ b ∈ H := by
    change _ ↔ b ∈ closure _
    rw [Metric.mem_closure_iff]
    refine forall₂_congr fun ε hε => ?_
    constructor
    · rintro ⟨q, p, h⟩
      refine ⟨∑ i, q i • g i, sum_mem fun i _ =>
        zsmul_mem (AddSubgroup.subset_closure (Set.mem_range_self i)) _, ?_⟩
      rw [dist_comm, dist_eq_norm, pi_norm_lt_iff hε]
      intro j
      rw [Pi.sub_apply, hq, ← AddCircle.coe_sub, norm_lt_iff]
      exact ⟨p j, by have := h j; rwa [sub_right_comm] at this⟩
    · rintro ⟨x, hx, h⟩
      obtain ⟨q, rfl⟩ : ∃ q : Fin m → ℤ, ∑ i, q i • g i = x := by
        obtain ⟨q, hq⟩ := AddSubgroup.mem_closure_range_iff_of_fintype.1 hx
        exact ⟨q, hq.symm⟩
      rw [dist_comm, dist_eq_norm, pi_norm_lt_iff hε] at h
      have h1 : ∀ j, ∃ p : ℤ, |∑ i, q i * α i j - β j - p| < ε := fun j => by
        have := h j
        rwa [Pi.sub_apply, hq, ← AddCircle.coe_sub, norm_lt_iff] at this
      choose p hp using h1
      exact ⟨q, p, fun j => by rw [sub_right_comm]; exact hp j⟩
  rw [happ]
  have hchar (r : Fin n → ℤ) : (∀ i, ∃ k : ℤ, ∑ j, α i j * r j = k) ↔ ∀ h ∈ H, mFourier r h = 1 := by
    constructor
    · intro hr
      have hcl : IsClosed {x | mFourier r x = 1} := isClosed_singleton.preimage (mFourier r).continuous
      refine fun h hh => closure_minimal ?_ hcl hh
      intro x hx
      induction hx using AddSubgroup.closure_induction with
      | mem x hx => obtain ⟨i, rfl⟩ := hx; exact (mFourier_coe_eq_one r (α i)).2 (hr i)
      | zero => exact (mFourier_coe_eq_one r 0).2 ⟨0, by simp⟩
      | add x y _ _ hx hy =>
        change mFourier r (x + y) = 1
        rw [mFourier_add, hx, hy, one_mul]
      | neg x _ hx =>
        change mFourier r (-x) = 1
        have h0 : mFourier r (0 : UnitAddTorus (Fin n)) = 1 := (mFourier_coe_eq_one r 0).2 ⟨0, by simp⟩
        have := mFourier_add r x (-x)
        rw [add_neg_cancel, h0, show mFourier r x = 1 from hx, one_mul] at this
        exact this.symm
    · intro hr i
      exact (mFourier_coe_eq_one r (α i)).1 (hr _ (subset_closure (AddSubgroup.subset_closure ⟨i, rfl⟩)))
  constructor
  · intro hbH r hr
    exact (mFourier_coe_eq_one r β).1 ((hchar r).1 hr b hbH)
  · intro h
    refine mem_of_characters H (AddSubgroup.isClosed_topologicalClosure _) b fun r hr => ?_
    exact (mFourier_coe_eq_one r β).2 (h r ((hchar r).2 hr))

/-- The best known case: if `1, a 1, …, a n` are linearly independent over the rational numbers, the multiples
of the vector `a` are dense modulo the integers. -/
theorem kronecker_linearIndependent {n : ℕ} (a : Fin n → ℝ)
    (ha : LinearIndependent ℚ (Option.elim · (1 : ℝ) a)) (β : Fin n → ℝ) {ε : ℝ} (hε : 0 < ε) :
    ∃ (q : ℤ) (p : Fin n → ℤ), ∀ j, |q * a j - p j - β j| < ε := by
  have h := (kronecker (m := 1) (fun _ => a) β).2 (fun r hr => by
    obtain ⟨k, hk⟩ := hr 0
    have h1 := Fintype.linearIndependent_iff.1 ha (fun o => o.elim (-(k : ℚ)) fun j => (r j : ℚ)) (by
      rw [Fintype.sum_option]
      simp only [Option.elim_none, Option.elim_some, Rat.smul_def]
      push_cast
      rw [← hk, mul_one, neg_add_eq_zero]
      exact Finset.sum_congr rfl fun j _ => mul_comm _ _)
    refine ⟨0, ?_⟩
    have h2 (j) : r j = 0 := by
      have h3 : (r j : ℚ) = 0 := h1 (some j)
      exact_mod_cast h3
    simp [h2]) ε hε
  obtain ⟨q, p, h⟩ := h
  exact ⟨q 0, p, fun j => by simpa using h j⟩

end Thousand.Number3Kronecker
