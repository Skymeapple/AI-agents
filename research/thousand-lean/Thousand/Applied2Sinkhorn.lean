import Mathlib.Analysis.Convex.DoublyStochasticMatrix
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Tactic

/-! # Sinkhorn's theorem -/

namespace Thousand.Sinkhorn

open Finset Matrix

variable {n : Type*} [Fintype n] [DecidableEq n]

theorem mulVec_pos {A : Matrix n n ℝ} (hA : ∀ i j, 0 < A i j) {x : n → ℝ} (hx : ∀ j, 0 ≤ x j) (hx1 : ∑ j, x j = 1)
    (i : n) : 0 < ∑ j, A i j * x j := by
  obtain ⟨j, -, hj⟩ : ∃ j ∈ univ, 0 < x j := by
    by_contra h; push Not at h
    have := sum_nonpos h; linarith
  exact sum_pos' (fun j _ => mul_nonneg (hA i j).le (hx j)) ⟨j, mem_univ _, mul_pos (hA i j) hj⟩

/-- A positive vector `x` with `x j * ∑ i, A i j / (A x) i = 1` for all `j`: a maximum point of
`∏ x j / ∏ (A x) i`. -/
theorem exists_critical [Nonempty n] {A : Matrix n n ℝ} (hA : ∀ i j, 0 < A i j) :
    ∃ x : n → ℝ, (∀ j, 0 < x j) ∧ ∀ j, 1 / x j = ∑ i, A i j / ∑ k, A i k * x k := by
  let h : (n → ℝ) → ℝ := fun x => (∏ j, x j) / ∏ i, ∑ j, A i j * x j
  have hcont : ContinuousOn h (stdSimplex ℝ n) := by
    have c1 : Continuous fun x : n → ℝ => ∏ j, x j := by fun_prop
    have c2 : Continuous fun x : n → ℝ => ∏ i, ∑ j, A i j * x j := by fun_prop
    refine c1.continuousOn.div c2.continuousOn fun x hx => ?_
    exact (prod_pos fun i _ => mulVec_pos hA hx.1 hx.2 i).ne'
  have hc0 : (0 : ℝ) < Fintype.card n := by exact_mod_cast Fintype.card_pos
  let e : n → ℝ := fun _ => 1 / Fintype.card n
  have he : e ∈ stdSimplex ℝ n := ⟨fun _ => by positivity, by simp [e]⟩
  obtain ⟨x, hx, hmax⟩ := (isCompact_stdSimplex ℝ n).exists_isMaxOn ⟨e, he⟩ hcont
  have hpos : 0 < h x := lt_of_lt_of_le
    (div_pos (prod_pos fun _ _ => by positivity) (prod_pos fun i _ => mulVec_pos hA he.1 he.2 i)) (hmax he)
  have hAx := fun i => mulVec_pos hA hx.1 hx.2 i
  have hx0 : ∀ j, 0 < x j := by
    intro j
    refine lt_of_le_of_ne (hx.1 j) fun h0 => hpos.ne' ?_
    change (∏ j, x j) / _ = 0
    rw [prod_eq_zero (mem_univ j) h0.symm, zero_div]
  refine ⟨x, hx0, fun j => ?_⟩
  -- `h` is homogeneous of degree 0, so `x` is a maximum point among all positive vectors
  have hglob : ∀ y : n → ℝ, (∀ k, 0 < y k) → h y ≤ h x := by
    intro y hy
    have hs : 0 < ∑ k, y k := sum_pos (fun k _ => hy k) univ_nonempty
    have hy' : (fun k => (∑ k, y k)⁻¹ * y k) ∈ stdSimplex ℝ n :=
      ⟨fun k => by have := hy k; positivity, by rw [← mul_sum, inv_mul_cancel₀ hs.ne']⟩
    have := hmax hy'
    refine le_trans (le_of_eq ?_) this
    change (∏ j, y j) / _ = (∏ j, _ * y j) / ∏ i, ∑ j, A i j * (_ * y j)
    have e1 : ∀ i, ∑ j, A i j * ((∑ k, y k)⁻¹ * y j) = (∑ k, y k)⁻¹ * ∑ j, A i j * y j := by
      intro i; rw [mul_sum]; exact sum_congr rfl fun _ _ => by ring
    simp only [e1, prod_mul_distrib, prod_const]
    rw [mul_div_mul_left _ _ (pow_ne_zero _ (inv_ne_zero hs.ne'))]
  -- logarithmic derivative in the direction `j`
  let φ : ℝ → ℝ := fun t => ∑ k, Real.log (x k + t * (if k = j then 1 else 0)) -
    ∑ i, Real.log ((∑ k, A i k * x k) + t * A i j)
  have hderiv : HasDerivAt φ (∑ k, (if k = j then (1 : ℝ) else 0) / x k - ∑ i, A i j / ∑ k, A i k * x k) 0 := by
    refine HasDerivAt.sub (HasDerivAt.fun_sum fun k _ => ?_) (HasDerivAt.fun_sum fun i _ => ?_)
    · have h1 : HasDerivAt (fun t : ℝ => x k + t * (if k = j then (1 : ℝ) else 0)) (if k = j then 1 else 0) 0 := by
        simpa using ((hasDerivAt_id (0 : ℝ)).mul_const (if k = j then (1 : ℝ) else 0)).const_add (x k)
      have := h1.log (by simpa using (hx0 k).ne')
      simpa using this
    · have h1 : HasDerivAt (fun t : ℝ => (∑ k, A i k * x k) + t * A i j) (A i j) 0 := by
        simpa using ((hasDerivAt_id (0 : ℝ)).mul_const (A i j)).const_add (∑ k, A i k * x k)
      have := h1.log (by simpa using (hAx i).ne')
      simpa using this
  have hloc : IsLocalMax φ 0 := by
    have hnear : ∀ᶠ t : ℝ in nhds 0, 0 < x j + t :=
      (continuous_const.add continuous_id).continuousAt.eventually (lt_mem_nhds (by simpa using hx0 j))
    filter_upwards [hnear, (hnear : ∀ᶠ t : ℝ in nhds 0, 0 < x j + t)] with t ht _
    let y : n → ℝ := fun k => x k + t * (if k = j then 1 else 0)
    have hy : ∀ k, 0 < y k := by
      intro k
      by_cases hk : k = j
      · subst hk; simpa [y] using ht
      · simpa [y, hk] using hx0 k
    have e1 : ∀ i, ∑ k, A i k * y k = (∑ k, A i k * x k) + t * A i j := by
      intro i; simp [y, mul_add, sum_add_distrib, mul_comm t]
    have hAy : ∀ i, 0 < ∑ k, A i k * y k := fun i => sum_pos (fun k _ => mul_pos (hA i k) (hy k)) univ_nonempty
    have hl : ∀ z : n → ℝ, (∀ k, 0 < z k) → (∀ i, 0 < ∑ k, A i k * z k) →
        Real.log (h z) = ∑ k, Real.log (z k) - ∑ i, Real.log (∑ k, A i k * z k) := by
      intro z hz hz'
      change Real.log (_ / _) = _
      rw [Real.log_div (prod_pos fun k _ => hz k).ne' (prod_pos fun i _ => hz' i).ne',
        Real.log_prod fun k _ => (hz k).ne', Real.log_prod fun i _ => (hz' i).ne']
    have hyx := Real.log_le_log (div_pos (prod_pos fun k _ => hy k) (prod_pos fun i _ => hAy i)) (hglob y hy)
    change Real.log (h y) ≤ _ at hyx
    rw [hl y hy hAy, hl x hx0 hAx] at hyx
    simp only [e1] at hyx
    simpa [φ, y] using hyx
  have := hloc.hasDerivAt_eq_zero hderiv
  rw [sub_eq_zero] at this
  rw [← this]; simp [ite_div]

/-- Scaling of a positive doubly stochastic matrix to a doubly stochastic matrix is trivial. -/
theorem scaling_trivial [Nonempty n] {B : Matrix n n ℝ} (hB : ∀ i j, 0 < B i j) (r : ∀ i, ∑ j, B i j = 1)
    (s : ∀ j, ∑ i, B i j = 1) {f g : n → ℝ} (hg : ∀ j, 0 < g j)
    (r' : ∀ i, ∑ j, f i * B i j * g j = 1) (s' : ∀ j, ∑ i, f i * B i j * g j = 1) :
    ∃ c : ℝ, 0 < c ∧ (∀ i, f i = c) ∧ ∀ j, g j = c⁻¹ := by
  obtain ⟨j₀, -, hj₀⟩ := exists_max_image univ g univ_nonempty
  have hG := hg j₀
  set G := g j₀
  have hf : ∀ i, 1 / G ≤ f i := by
    intro i
    have h1 : f i * ∑ j, B i j * g j = 1 := by rw [← r' i, mul_sum]; exact sum_congr rfl fun _ _ => by ring
    have h2 : 0 < ∑ j, B i j * g j := sum_pos (fun j _ => mul_pos (hB i j) (hg j)) univ_nonempty
    have h3 : ∑ j, B i j * g j ≤ G := by
      calc _ ≤ ∑ j, B i j * G := sum_le_sum fun j hj => mul_le_mul_of_nonneg_left (hj₀ j hj) (hB i j).le
        _ = G := by rw [← sum_mul, r, one_mul]
    rw [div_le_iff₀ hG, ← h1]
    have : 0 < f i := by by_contra h; nlinarith
    exact mul_le_mul_of_nonneg_left h3 this.le
  have h1 : ∑ i, B i j₀ * (f i - 1 / G) = 0 := by
    have : (∑ i, B i j₀ * f i) * G = 1 := by rw [← s' j₀, sum_mul]; exact sum_congr rfl fun _ _ => by ring
    simp only [mul_sub, sum_sub_distrib, ← sum_mul, s, one_mul]
    rw [eq_div_of_mul_eq hG.ne' this, sub_self]
  have h2 : ∀ i, f i = 1 / G := by
    intro i
    have := (sum_eq_zero_iff_of_nonneg fun i _ => mul_nonneg (hB i j₀).le (sub_nonneg.2 (hf i))).1 h1 i (mem_univ i)
    linarith [(mul_eq_zero.1 this).resolve_left (hB i j₀).ne']
  refine ⟨1 / G, by positivity, h2, fun j => ?_⟩
  have h3 := s' j
  simp only [h2, mul_right_comm _ _ (g j)] at h3
  rw [← mul_sum, s, mul_one] at h3
  rw [one_div, inv_inv]
  field_simp at h3; exact h3

/-- Q7524563, **Sinkhorn's theorem**: for a square matrix `A` with positive entries there are diagonal matrices
`diagonal d`, `diagonal e` with positive entries on the diagonal such that `diagonal d * A * diagonal e` is doubly
stochastic, and `d`, `e` are unique up to multiplying `d` by a positive number `c` and dividing `e` by it. -/
theorem sinkhorn {A : Matrix n n ℝ} (hA : ∀ i j, 0 < A i j) :
    (∃ d e : n → ℝ, (∀ i, 0 < d i) ∧ (∀ i, 0 < e i) ∧ diagonal d * A * diagonal e ∈ doublyStochastic ℝ n) ∧
      ∀ d e d' e' : n → ℝ, (∀ i, 0 < d i) → (∀ i, 0 < e i) → (∀ i, 0 < d' i) → (∀ i, 0 < e' i) →
        diagonal d * A * diagonal e ∈ doublyStochastic ℝ n → diagonal d' * A * diagonal e' ∈ doublyStochastic ℝ n →
        ∃ c : ℝ, 0 < c ∧ d' = c • d ∧ e' = c⁻¹ • e := by
  have hent : ∀ (d e : n → ℝ) i j, (diagonal d * A * diagonal e) i j = d i * A i j * e j := by
    intro d e i j; rw [mul_diagonal, diagonal_mul]
  rcases isEmpty_or_nonempty n with hn | hn
  · refine ⟨⟨0, 0, isEmptyElim, isEmptyElim, mem_doublyStochastic_iff_sum.2 ⟨isEmptyElim, isEmptyElim, isEmptyElim⟩⟩, ?_⟩
    intros; exact ⟨1, one_pos, Subsingleton.elim _ _, Subsingleton.elim _ _⟩
  constructor
  · obtain ⟨x, hx, hc⟩ := exists_critical hA
    have hAx : ∀ i, 0 < ∑ k, A i k * x k := fun i => sum_pos (fun k _ => mul_pos (hA i k) (hx k)) univ_nonempty
    refine ⟨fun i => (∑ k, A i k * x k)⁻¹, x, fun i => inv_pos.2 (hAx i), hx, mem_doublyStochastic_iff_sum.2 ⟨?_, ?_, ?_⟩⟩
    · intro i j; rw [hent]
      exact mul_nonneg (mul_nonneg (inv_pos.2 (hAx i)).le (hA i j).le) (hx j).le
    · intro i; simp only [hent, mul_assoc]
      rw [← mul_sum, inv_mul_cancel₀ (hAx i).ne']
    · intro j; simp only [hent]
      rw [← sum_mul]
      have : ∑ i, (∑ k, A i k * x k)⁻¹ * A i j = 1 / x j := by
        rw [hc]; exact sum_congr rfl fun i _ => by rw [div_eq_inv_mul]
      rw [this, one_div, inv_mul_cancel₀ (hx j).ne']
  · intro d e d' e' hd he hd' he' h h'
    obtain ⟨-, r, s⟩ := mem_doublyStochastic_iff_sum.1 h
    obtain ⟨-, r', s'⟩ := mem_doublyStochastic_iff_sum.1 h'
    have key : ∀ i j, d' i / d i * (diagonal d * A * diagonal e) i j * (e' j / e j) =
        (diagonal d' * A * diagonal e') i j := by
      intro i j
      have := (hd i).ne'
      have := (he j).ne'
      rw [hent, hent]; field_simp
    obtain ⟨c, hc, h1, h2⟩ := scaling_trivial (B := diagonal d * A * diagonal e) (f := fun i => d' i / d i)
      (g := fun j => e' j / e j)
      (fun i j => by rw [hent]; exact mul_pos (mul_pos (hd i) (hA i j)) (he j)) r s
      (fun j => div_pos (he' j) (he j)) (fun i => by simp only [key]; exact r' i) (fun j => by simp only [key]; exact s' j)
    refine ⟨c, hc, ?_, ?_⟩
    · ext i; rw [Pi.smul_apply, smul_eq_mul, ← h1 i, div_mul_cancel₀ _ (hd i).ne']
    · ext j; rw [Pi.smul_apply, smul_eq_mul, ← h2 j, div_mul_cancel₀ _ (he j).ne']

end Thousand.Sinkhorn
