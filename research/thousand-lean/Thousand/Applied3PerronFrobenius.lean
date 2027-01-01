import Discipline.EconomicsBrouwer
import Mathlib.LinearAlgebra.Matrix.Irreducible.Defs
import Mathlib.LinearAlgebra.Eigenspace.Zero
import Mathlib.LinearAlgebra.Matrix.Charpoly.Eigs
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Tactic

/-! # The Perron–Frobenius theorem

The positive eigenvector comes from Brouwer's fixed point theorem on the simplex. -/

namespace Thousand.PerronFrobenius

open Finset Matrix

variable {n : Type*} [Fintype n] [DecidableEq n] {A : Matrix n n ℝ}

theorem pow_mulVec_eigen {R : Type*} [CommRing R] {A : Matrix n n R} {x : n → R} {μ : R} (h : A *ᵥ x = μ • x) (k : ℕ) :
    (A ^ k) *ᵥ x = μ ^ k • x := by
  induction k with
  | zero => simp
  | succ k ih => rw [pow_succ', ← mulVec_mulVec, ih, mulVec_smul, h, smul_smul, pow_succ]

theorem exists_pow (hA : A.IsIrreducible) (i j : n) : ∃ k > 0, 0 < (A ^ k) i j :=
  (isIrreducible_iff_exists_pow_pos hA.nonneg).1 hA i j

theorem pow_nonneg' (hA : ∀ i j, 0 ≤ A i j) (k : ℕ) : ∀ i j, 0 ≤ (A ^ k) i j := by
  induction k with
  | zero => intro i j; rw [pow_zero, Matrix.one_apply]; split_ifs <;> norm_num
  | succ k ih => intro i j; rw [pow_succ, Matrix.mul_apply]; exact sum_nonneg fun l _ => mul_nonneg (ih i l) (hA l j)

/-- A nonnegative eigenvector is positive, and its eigenvalue is positive. -/
theorem pos_of_nonneg (hA : A.IsIrreducible) {x : n → ℝ} {μ : ℝ} (hx : ∀ i, 0 ≤ x i) (hx0 : x ≠ 0) (h : A *ᵥ x = μ • x) :
    0 < μ ∧ ∀ i, 0 < x i := by
  obtain ⟨i, hi⟩ := Function.ne_iff.1 hx0
  have hi : 0 < x i := lt_of_le_of_ne (hx i) (Ne.symm hi)
  have key : ∀ j, ∃ k > 0, 0 < μ ^ k * x j := by
    intro j
    obtain ⟨k, hk, hkj⟩ := exists_pow hA j i
    refine ⟨k, hk, ?_⟩
    have h1 := congrFun (pow_mulVec_eigen h k) j
    rw [Pi.smul_apply, smul_eq_mul] at h1
    rw [← h1]
    exact sum_pos' (fun l _ => mul_nonneg (pow_nonneg' hA.nonneg k j l) (hx l)) ⟨i, mem_univ _, mul_pos hkj hi⟩
  have hμ : 0 ≤ μ := by
    have h1 := congrFun h i
    rw [Pi.smul_apply, smul_eq_mul] at h1
    have h2 : 0 ≤ μ * x i := by rw [← h1]; exact sum_nonneg fun l _ => mul_nonneg (hA.nonneg i l) (hx l)
    exact nonneg_of_mul_nonneg_left h2 hi
  constructor
  · obtain ⟨k, hk, hk'⟩ := key i
    refine lt_of_le_of_ne hμ ?_
    rintro rfl
    rw [zero_pow (by omega), zero_mul] at hk'; exact lt_irrefl _ hk'
  · intro j
    obtain ⟨k, hk, hk'⟩ := key j
    refine lt_of_le_of_ne (hx j) fun h0 => ?_
    rw [← h0, mul_zero] at hk'; exact lt_irrefl _ hk'

/-- Existence of a positive eigenvector. -/
theorem exists_positive [Nonempty n] (hA : A.IsIrreducible) : ∃ ρ : ℝ, 0 < ρ ∧ ∃ x : n → ℝ, (∀ i, 0 < x i) ∧ A *ᵥ x = ρ • x := by
  have hsum : ∀ x ∈ stdSimplex ℝ n, 0 < ∑ i, (A *ᵥ x) i := by
    rintro x ⟨hx, hx1⟩
    obtain ⟨i, -, hi⟩ : ∃ i ∈ univ, 0 < x i := by
      by_contra hc
      push Not at hc
      linarith [sum_nonpos hc]
    obtain ⟨k, hk, hk'⟩ := exists_pow hA i i
    obtain ⟨m, rfl⟩ : ∃ m, k = m + 1 := ⟨k - 1, by omega⟩
    rw [pow_succ, Matrix.mul_apply] at hk'
    obtain ⟨l, -, hl⟩ : ∃ l ∈ univ, 0 < (A ^ m) i l * A l i := by
      by_contra hc
      push Not at hc
      linarith [sum_nonpos hc]
    have hli : 0 < A l i := lt_of_le_of_ne (hA.nonneg l i) fun h => by rw [← h, mul_zero] at hl; exact lt_irrefl _ hl
    have h0 : ∀ j, 0 ≤ (A *ᵥ x) j := fun j => sum_nonneg fun l _ => mul_nonneg (hA.nonneg j l) (hx l)
    refine sum_pos' (fun j _ => h0 j) ⟨l, mem_univ _, ?_⟩
    exact sum_pos' (fun j _ => mul_nonneg (hA.nonneg l j) (hx j)) ⟨i, mem_univ _, mul_pos hli hi⟩
  obtain ⟨x, hx, hfx⟩ := Discipline.Brouwer.brouwer (K := stdSimplex ℝ n) (isCompact_stdSimplex ℝ n) (convex_stdSimplex ℝ n)
    (Set.nonempty_coe_sort.1 inferInstance) (f := fun x => (∑ i, (A *ᵥ x) i)⁻¹ • (A *ᵥ x)) (by
      have hc : Continuous fun x : n → ℝ => A *ᵥ x := by fun_prop
      refine ContinuousOn.smul (ContinuousOn.inv₀ (by fun_prop) fun x hx => (hsum x hx).ne') hc.continuousOn) (by
      intro x hx
      refine ⟨fun i => mul_nonneg (inv_nonneg.2 (hsum x hx).le) (sum_nonneg fun l _ => mul_nonneg (hA.nonneg i l) (hx.1 l)), ?_⟩
      simp only [Pi.smul_apply, smul_eq_mul, ← mul_sum]
      exact inv_mul_cancel₀ (hsum x hx).ne')
  have hs := hsum x hx
  have h : A *ᵥ x = (∑ i, (A *ᵥ x) i) • x := by
    nth_rw 3 [← hfx]
    rw [smul_smul, mul_inv_cancel₀ hs.ne', one_smul]
  have hx0 : x ≠ 0 := by
    rintro rfl
    have := hx.2; simp at this
  exact ⟨_, hs, x, (pos_of_nonneg hA hx.1 hx0 h).2, h⟩

/-- Real eigenvectors for the eigenvalue of a positive eigenvector are multiples of it. -/
theorem unique_direction (hA : A.IsIrreducible) {ρ : ℝ} {x u : n → ℝ} (hx : ∀ i, 0 < x i) (h : A *ᵥ x = ρ • x)
    (hu : A *ᵥ u = ρ • u) : ∃ c : ℝ, u = c • x := by
  rcases isEmpty_or_nonempty n with he | he
  · exact ⟨0, funext fun i => he.elim i⟩
  obtain ⟨i, -, hi⟩ := exists_min_image univ (fun i => u i / x i) univ_nonempty
  refine ⟨u i / x i, ?_⟩
  by_contra hne
  have h1 : A *ᵥ (u - (u i / x i) • x) = ρ • (u - (u i / x i) • x) := by
    rw [mulVec_sub, mulVec_smul, hu, h, smul_sub, smul_comm]
  have h2 := (pos_of_nonneg hA (fun j => ?_) (sub_ne_zero.2 hne) h1).2 i
  · simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul] at h2
    rw [div_mul_cancel₀ _ (hx i).ne', sub_self] at h2; exact lt_irrefl _ h2
  · simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul, sub_nonneg]
    exact (le_div_iff₀ (hx j)).1 (hi j (mem_univ _))

theorem dot_pos {x y : n → ℝ} (hy : ∀ i, 0 < y i) (hx : ∀ i, 0 ≤ x i) (hx0 : x ≠ 0) : 0 < y ⬝ᵥ x := by
  obtain ⟨i, hi⟩ := Function.ne_iff.1 hx0
  exact sum_pos' (fun j _ => mul_nonneg (hy j).le (hx j)) ⟨i, mem_univ _, mul_pos (hy i) (lt_of_le_of_ne (hx i) (Ne.symm hi))⟩

/-- Equality in the triangle inequality: all summands have the same direction. -/
theorem exists_direction {z : n → ℂ} (h : ‖∑ j, z j‖ = ∑ j, ‖z j‖) : ∃ c : ℂ, ∀ j, z j = c * ‖z j‖ := by
  by_cases h0 : ∑ j, z j = 0
  · rw [h0, norm_zero] at h
    have := (sum_eq_zero_iff_of_nonneg fun j _ => norm_nonneg (z j)).1 h.symm
    exact ⟨0, fun j => by rw [zero_mul]; exact norm_eq_zero.1 (this j (mem_univ _))⟩
  · set S := ∑ j, z j with hS
    have hS0 : (‖S‖ : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.2 h0
    set c : ℂ := S / ‖S‖
    have hc : (starRingEnd ℂ) c * c = 1 := by
      rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
      simp only [c, norm_div, Complex.norm_real, norm_norm]
      rw [div_self (norm_ne_zero_iff.2 h0)]; norm_num
    have hc1 : ‖(starRingEnd ℂ) c‖ = 1 := by
      rw [RCLike.norm_conj]; simp only [c, norm_div, Complex.norm_real, norm_norm]; exact div_self (norm_ne_zero_iff.2 h0)
    have hle : ∀ j, ((starRingEnd ℂ) c * z j).re ≤ ‖z j‖ := fun j => by
      refine (Complex.re_le_norm _).trans_eq ?_; rw [norm_mul, hc1, one_mul]
    have hsum : ∑ j, ((starRingEnd ℂ) c * z j).re = ∑ j, ‖z j‖ := by
      rw [← Complex.re_sum, ← mul_sum, ← h]
      have : S = c * ‖S‖ := by rw [div_mul_cancel₀ _ hS0]
      change ((starRingEnd ℂ) c * S).re = _
      nth_rw 1 [this]
      rw [← mul_assoc, hc, one_mul, Complex.ofReal_re]
    have heq := (sum_eq_sum_iff_of_le fun j _ => hle j).1 hsum
    refine ⟨c, fun j => ?_⟩
    have h1 : (starRingEnd ℂ) c * z j = ‖z j‖ := by
      have h2 : ‖(starRingEnd ℂ) c * z j‖ = ((starRingEnd ℂ) c * z j).re := by rw [norm_mul, hc1, one_mul, heq j (mem_univ _)]
      have h3 := Complex.eq_coe_norm_of_nonneg (Complex.re_eq_norm.1 h2.symm)
      rw [h3, norm_mul, hc1, one_mul]
    rw [← h1, ← mul_assoc, mul_comm c, hc, one_mul]

/-- Q1564541, **Perron–Frobenius theorem** for an irreducible matrix `A` with nonnegative real entries (Mathlib's `IsIrreducible`: from every
index every index can be reached by positive entries). There is a number `ρ > 0`, the Perron–Frobenius eigenvalue, such that
* `A` has an eigenvector `x` and `Aᵀ` has an eigenvector `y` for `ρ`, both with positive entries;
* every complex eigenvalue `z` of `A` satisfies `‖z‖ ≤ ρ`;
* `ρ` is a simple root of the characteristic polynomial;
* every eigenvector with nonnegative entries, for any eigenvalue, is a multiple of `x`, with the eigenvalue `ρ`;
* if `A` is primitive (some power has only positive entries; in particular if `A` itself has only positive entries), then every
  complex eigenvalue `z ≠ ρ` satisfies `‖z‖ < ρ`. -/
theorem perron_frobenius [Nonempty n] (hA : A.IsIrreducible) : ∃ ρ : ℝ, 0 < ρ ∧ ∃ x y : n → ℝ,
    ((∀ i, 0 < x i) ∧ A *ᵥ x = ρ • x) ∧ ((∀ i, 0 < y i) ∧ Aᵀ *ᵥ y = ρ • y) ∧
    (∀ (z : ℂ) (v : n → ℂ), v ≠ 0 → A.map (algebraMap ℝ ℂ) *ᵥ v = z • v → ‖z‖ ≤ ρ) ∧
    A.charpoly.rootMultiplicity ρ = 1 ∧
    (∀ (μ : ℝ) (v : n → ℝ), v ≠ 0 → (∀ i, 0 ≤ v i) → A *ᵥ v = μ • v → μ = ρ ∧ ∃ c : ℝ, v = c • x) ∧
    (A.IsPrimitive → ∀ (z : ℂ) (v : n → ℂ), v ≠ 0 → A.map (algebraMap ℝ ℂ) *ᵥ v = z • v → z ≠ ρ → ‖z‖ < ρ) := by
  obtain ⟨ρ, hρ, x, hx, hAx⟩ := exists_positive hA
  obtain ⟨ρ', -, y, hy, hAy⟩ := exists_positive hA.transpose
  have hx0 : x ≠ 0 := by
    obtain ⟨i⟩ := ‹Nonempty n›; exact fun h => (hx i).ne' (congrFun h i)
  have dot : ∀ v : n → ℝ, y ⬝ᵥ (A *ᵥ v) = ρ' * (y ⬝ᵥ v) := by
    intro v
    rw [dotProduct_mulVec, ← mulVec_transpose, hAy, smul_dotProduct, smul_eq_mul]
  have hyx := dot_pos hy (fun i => (hx i).le) hx0
  have hρ' : ρ' = ρ := by
    have := dot x
    rw [hAx, dotProduct_smul, smul_eq_mul] at this
    exact (mul_right_cancel₀ hyx.ne' this).symm
  subst hρ'
  -- absolute values of complex eigenvectors
  have habs : ∀ (z : ℂ) (v : n → ℂ), A.map (algebraMap ℝ ℂ) *ᵥ v = z • v → ∀ i, ‖z‖ * ‖v i‖ ≤ (A *ᵥ fun j => ‖v j‖) i := by
    intro z v h i
    have h1 := congrFun h i
    rw [Pi.smul_apply, smul_eq_mul] at h1
    rw [← norm_mul, ← h1]
    refine (norm_sum_le _ _).trans_eq (sum_congr rfl fun j _ => ?_)
    change ‖((A i j : ℝ) : ℂ) * v j‖ = A i j * ‖v j‖
    rw [norm_mul]
    congr 1
    simpa using abs_of_nonneg (hA.nonneg i j)
  have hnv : ∀ v : n → ℂ, v ≠ 0 → 0 < y ⬝ᵥ (fun j => ‖v j‖) := fun v hv =>
    dot_pos hy (fun j => norm_nonneg _) fun h => hv (funext fun j => norm_eq_zero.1 (congrFun h j))
  have hle : ∀ (z : ℂ) (v : n → ℂ), v ≠ 0 → A.map (algebraMap ℝ ℂ) *ᵥ v = z • v → ‖z‖ ≤ ρ' := by
    intro z v hv h
    have h1 : ∑ i, y i * (‖z‖ * ‖v i‖) ≤ y ⬝ᵥ (A *ᵥ fun j => ‖v j‖) :=
      sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (habs z v h i) (hy i).le
    rw [dot] at h1
    have h2 : ∑ i, y i * (‖z‖ * ‖v i‖) = ‖z‖ * (y ⬝ᵥ fun j => ‖v j‖) := by
      rw [dotProduct, mul_sum]; exact sum_congr rfl fun i _ => by ring
    rw [h2] at h1
    exact le_of_mul_le_mul_right h1 (hnv v hv)
  refine ⟨ρ', hρ, x, y, ⟨hx, hAx⟩, ⟨hy, hAy⟩, hle, ?_, ?_, ?_⟩
  · -- the eigenvalue is simple
    have hg : ∀ k, ∀ w : n → ℝ, ((toLin' A - algebraMap ℝ (Module.End ℝ (n → ℝ)) ρ') ^ k) w = 0 →
        ∃ c : ℝ, w = c • x := by
      intro k
      induction k with
      | zero => intro w hw; exact ⟨0, by rw [zero_smul]; simpa using hw⟩
      | succ k ih =>
        intro w hw
        rw [pow_succ, Module.End.mul_apply] at hw
        obtain ⟨c, hc⟩ := ih _ hw
        have h1 : A *ᵥ w - ρ' • w = c • x := by simpa using hc
        have h2 : c * (y ⬝ᵥ x) = 0 := by
          rw [← smul_eq_mul, ← dotProduct_smul, ← h1, dotProduct_sub, dot, dotProduct_smul, smul_eq_mul, sub_self]
        have h3 : c = 0 := (mul_eq_zero.1 h2).resolve_right hyx.ne'
        rw [h3, zero_smul, sub_eq_zero] at h1
        exact unique_direction hA hx hAx h1
    have hE : Module.End.maxGenEigenspace (toLin' A) ρ' = Submodule.span ℝ {x} := by
      ext w
      rw [Module.End.mem_maxGenEigenspace, Submodule.mem_span_singleton]
      constructor
      · rintro ⟨k, hk⟩
        obtain ⟨c, hc⟩ := hg k w (by simpa [Algebra.algebraMap_eq_smul_one] using hk)
        exact ⟨c, hc.symm⟩
      · rintro ⟨c, rfl⟩
        refine ⟨1, ?_⟩
        rw [pow_one, LinearMap.sub_apply, toLin'_apply, mulVec_smul, hAx]
        rw [LinearMap.smul_apply, Module.End.one_apply, smul_comm, sub_self]
    have h1 := LinearMap.finrank_maxGenEigenspace_eq (toLin' A) ρ'
    rw [hE, finrank_span_singleton hx0, Matrix.charpoly_toLin'] at h1
    exact h1.symm
  · intro μ v hv hv0 h
    have hyv := dot_pos hy hv0 hv
    have h1 := dot v
    rw [h, dotProduct_smul, smul_eq_mul] at h1
    have h2 := mul_right_cancel₀ hyv.ne' h1
    exact ⟨h2, unique_direction hA hx hAx (h2 ▸ h)⟩
  · intro hP z v hv h hne
    refine lt_of_le_of_ne (hle z v hv h) fun heq => hne ?_
    -- the vector of absolute values is an eigenvector
    have h1 : A *ᵥ (fun j => ‖v j‖) = ρ' • fun j => ‖v j‖ := by
      have h2 : ∑ i, y i * (‖z‖ * ‖v i‖) = ∑ i, y i * (A *ᵥ fun j => ‖v j‖) i := by
        have := dot fun j => ‖v j‖
        rw [dotProduct] at this
        rw [this, heq, dotProduct, mul_sum]; exact sum_congr rfl fun i _ => by ring
      have h3 := (sum_eq_sum_iff_of_le fun i _ => mul_le_mul_of_nonneg_left (habs z v h i) (hy i).le).1 h2
      funext i
      have := mul_left_cancel₀ (hy i).ne' (h3 i (mem_univ _))
      rw [← this, heq]; rfl
    obtain ⟨k, hk, hkp⟩ := hP.exists_pos_pow
    obtain ⟨i⟩ := ‹Nonempty n›
    have hp1 := congrFun (pow_mulVec_eigen h k) i
    have hp2 := congrFun (pow_mulVec_eigen h1 k) i
    have hmap : (A.map (algebraMap ℝ ℂ)) ^ k = (A ^ k).map (algebraMap ℝ ℂ) := (Matrix.map_pow A (algebraMap ℝ ℂ) k).symm
    rw [hmap] at hp1
    have hterm : ∀ j, ‖((A ^ k) i j : ℂ) * v j‖ = (A ^ k) i j * ‖v j‖ := fun j => by
      rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (hkp i j).le]
    obtain ⟨c, hc⟩ := exists_direction (z := fun j => ((A ^ k) i j : ℂ) * v j) (by
      simp only [hterm]
      have e1 : ∑ j, ((A ^ k) i j : ℂ) * v j = z ^ k * v i := hp1
      have e2 : ∑ j, (A ^ k) i j * ‖v j‖ = ρ' ^ k * ‖v i‖ := hp2
      rw [e1, e2, norm_mul, norm_pow, heq])
    have hvc : ∀ j, v j = c * ‖v j‖ := by
      intro j
      have h5 := hc j
      simp only [hterm] at h5
      have h6 : ((A ^ k) i j : ℂ) ≠ 0 := by exact_mod_cast (hkp i j).ne'
      refine mul_left_cancel₀ h6 (h5.trans ?_)
      push_cast; ring
    obtain ⟨l, hl⟩ := Function.ne_iff.1 hv
    have h7 : z * v l = ρ' * v l := by
      have h8 := congrFun h l
      have h9 := congrFun h1 l
      rw [Pi.smul_apply, smul_eq_mul] at h8 h9
      rw [← h8]
      have e1 : (A.map (algebraMap ℝ ℂ) *ᵥ v) l = c * ((A *ᵥ fun j => ‖v j‖) l : ℝ) := by
        change ∑ j, ((A l j : ℝ) : ℂ) * v j = c * ((∑ j, A l j * ‖v j‖ : ℝ) : ℂ)
        push_cast
        rw [mul_sum]
        refine sum_congr rfl fun j _ => ?_
        rw [hvc j]; simp only [norm_mul, Complex.norm_real, norm_norm]
        have : (‖c‖ : ℂ) * ‖v j‖ = ‖v j‖ := by
          rw [← Complex.ofReal_mul, ← norm_norm (v j), ← Complex.norm_real, ← norm_mul, Complex.norm_real, norm_norm, ← hvc j]
        push_cast; rw [this]; ring
      rw [e1, h9]; push_cast
      nth_rw 2 [hvc l]; ring
    exact mul_right_cancel₀ hl h7

end Thousand.PerronFrobenius
