import Mathlib

/-! # Reduction of quadratic equations in Euclidean affine spaces, conics and quadrics
(entry 42, and the classification of conics used in entry 40) -/

open Module Module.End
open scoped InnerProductSpace

namespace Undergrad.Quadrics

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P]
  [NormedAddTorsor V P]

/-- The `i`-th coordinate of `p` in the orthonormal frame `(O, b)`. -/
noncomputable def coord {n : ℕ} (O : P) (b : OrthonormalBasis (Fin n) ℝ V) (p : P) (i : Fin n) : ℝ :=
  b.repr (p -ᵥ O) i

/-- `f` is a polynomial function of degree two on `P`: a nonzero quadratic form plus a linear form plus a
constant, after the choice of an origin. -/
def IsQuadratic (f : P → ℝ) : Prop :=
  ∃ (O : P) (Q : QuadraticForm ℝ V) (L : V →ₗ[ℝ] ℝ) (c : ℝ), Q ≠ 0 ∧
    ∀ p, f p = Q (p -ᵥ O) + L (p -ᵥ O) + c

variable [FiniteDimensional ℝ V]

theorem exists_symmetric (Q : QuadraticForm ℝ V) :
    ∃ A : V →ₗ[ℝ] V, A.IsSymmetric ∧ ∀ x, Q x = ⟪A x, x⟫_ℝ := by
  let B := QuadraticMap.associated (R := ℝ) Q
  have hB : ∀ x, B x x = Q x := fun x => QuadraticMap.associated_eq_self_apply ℝ Q x
  have hs : ∀ x y, B x y = B y x := fun x y => QuadraticMap.associated_isSymm ℝ Q x y
  let T : V →ₗ[ℝ] V := ((InnerProductSpace.toDual ℝ V).symm.toLinearEquiv.toLinearMap ∘ₗ
    LinearMap.toContinuousLinearMap.toLinearMap) ∘ₗ B
  have hT : ∀ x y, ⟪T x, y⟫_ℝ = B x y := fun x y => InnerProductSpace.toDual_symm_apply
  exact ⟨T, fun x y => by rw [hT, real_inner_comm, hT, hs], fun x => by rw [hT, hB]⟩

/-- An orthonormal basis of eigenvectors of `A` can be chosen to contain a multiple of a given nonzero
vector of the kernel. -/
theorem exists_adapted_basis {n : ℕ} (hn : finrank ℝ V = n) {A : V →ₗ[ℝ] V} (hA : A.IsSymmetric)
    {w : V} (hw : w ≠ 0) (hAw : A w = 0) :
    ∃ (b : OrthonormalBasis (Fin n) ℝ V) (l : Fin n → ℝ) (k : Fin n) (μ : ℝ),
      (∀ i, A (b i) = l i • b i) ∧ l k = 0 ∧ μ ≠ 0 ∧ w = μ • b k := by
  obtain ⟨t, ht⟩ := (Module.End.finite_hasEigenvalue A).exists_notMem
  have ht : ¬ HasEigenvalue A t := ht
  have hW : ‖w‖ ^ 2 ≠ 0 := pow_ne_zero _ (norm_ne_zero_iff.2 hw)
  let A' : V →ₗ[ℝ] V := A + (t / ‖w‖ ^ 2) • (LinearMap.toSpanSingleton ℝ V w ∘ₗ innerₛₗ ℝ w)
  have hA' : ∀ x, A' x = A x + ((t / ‖w‖ ^ 2) * ⟪w, x⟫_ℝ) • w := fun x => by
    simp [A', mul_smul]
  have hsym : A'.IsSymmetric := fun x y => by
    rw [hA', hA', inner_add_left, inner_add_right, hA, inner_smul_left, inner_smul_right,
      real_inner_comm x w]
    simp only [conj_trivial]; ring
  have hA'w : A' w = t • w := by
    rw [hA', hAw, zero_add, real_inner_self_eq_norm_sq, div_mul_cancel₀ _ hW]
  let b := hsym.eigenvectorBasis hn
  let l' := hsym.eigenvalues hn
  have hb : ∀ i, A' (b i) = l' i • b i := fun i => hsym.apply_eigenvectorBasis hn i
  have hk : ∃ k, ⟪w, b k⟫_ℝ ≠ 0 := by
    by_contra h
    push Not at h
    refine hw ((inner_self_eq_zero (𝕜 := ℝ)).1 ?_)
    rw [← b.sum_inner_mul_inner w w]
    exact Finset.sum_eq_zero fun i _ => by rw [h i, zero_mul]
  obtain ⟨k, hk⟩ := hk
  have hlk : l' k = t := by
    have h1 := hsym (b k) w
    rw [hb, hA'w, inner_smul_left, inner_smul_right, real_inner_comm] at h1
    exact mul_right_cancel₀ hk h1
  have hbk : b k = (⟪w, b k⟫_ℝ / ‖w‖ ^ 2) • w := by
    by_contra hne
    refine ht (hasEigenvalue_of_hasEigenvector (x := b k - (⟪w, b k⟫_ℝ / ‖w‖ ^ 2) • w)
      ⟨mem_eigenspace_iff.2 ?_, sub_ne_zero.2 hne⟩)
    have h1 := hb k
    rw [hA', hlk] at h1
    rw [map_sub, map_smul, hAw, smul_zero, sub_zero, eq_sub_of_add_eq h1, smul_sub, smul_smul]
    congr 2; ring
  have hr : ⟪w, b k⟫_ℝ / ‖w‖ ^ 2 ≠ 0 := div_ne_zero hk hW
  have hwk : w = (⟪w, b k⟫_ℝ / ‖w‖ ^ 2)⁻¹ • b k := by
    generalize ⟪w, b k⟫_ℝ / ‖w‖ ^ 2 = r at hbk hr
    rw [hbk, smul_smul, inv_mul_cancel₀ hr, one_smul]
  refine ⟨b, Function.update l' k 0, k, _, fun i => ?_, by simp, inv_ne_zero hr, hwk⟩
  by_cases hi : i = k
  · subst hi
    rw [Function.update_self, zero_smul, hbk, map_smul, hAw, smul_zero]
  · rw [Function.update_of_ne hi, ← hb, hA']
    have h1 : ⟪w, b i⟫_ℝ = 0 := by
      rw [hwk, inner_smul_left, b.inner_eq_zero (Ne.symm hi), mul_zero]
    rw [h1, mul_zero, zero_smul, add_zero]

/-- **Reduction of a quadratic equation.** Let `f` be a polynomial function of degree two on a Euclidean
affine space of dimension `n`. In a suitable orthonormal frame, either `f = ∑ lᵢ xᵢ² + γ`, or
`f = ∑ lᵢ xᵢ² + 2 μ xₖ` with `lₖ = 0` and `μ ≠ 0`; the coefficients `lᵢ` are not all zero. -/
theorem reduction {n : ℕ} (hn : finrank ℝ V = n) {f : P → ℝ} (hf : IsQuadratic f) :
    ∃ (O : P) (b : OrthonormalBasis (Fin n) ℝ V) (l : Fin n → ℝ), l ≠ 0 ∧
      ((∃ γ, ∀ p, f p = ∑ i, l i * coord O b p i ^ 2 + γ) ∨
       (∃ k μ, l k = 0 ∧ μ ≠ 0 ∧ ∀ p, f p = ∑ i, l i * coord O b p i ^ 2 + 2 * μ * coord O b p k)) := by
  obtain ⟨O₀, Q, L, c, hQ, hf⟩ := hf
  obtain ⟨A, hA, hQA⟩ := exists_symmetric Q
  have hA0 : A ≠ 0 := by
    rintro rfl
    exact hQ (QuadraticMap.ext fun x => by rw [hQA]; simp)
  let v : V := (1 / 2 : ℝ) • (InnerProductSpace.toDual ℝ V).symm (LinearMap.toContinuousLinearMap L)
  have hv : ∀ x, L x = 2 * ⟪v, x⟫_ℝ := fun x => by
    rw [inner_smul_left, InnerProductSpace.toDual_symm_apply]; simp
  have hsum : ∀ (b : OrthonormalBasis (Fin n) ℝ V) (l : Fin n → ℝ), (∀ i, A (b i) = l i • b i) →
      ∀ x, ⟪A x, x⟫_ℝ = ∑ i, l i * b.repr x i ^ 2 := by
    intro b l hb x
    rw [← b.sum_inner_mul_inner]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [b.repr_apply_apply, hA, hb, inner_smul_right, real_inner_comm x]; ring
  have hl : ∀ (b : OrthonormalBasis (Fin n) ℝ V) (l : Fin n → ℝ), (∀ i, A (b i) = l i • b i) →
      l ≠ 0 := by
    rintro b l hb rfl
    exact hA0 (b.toBasis.ext fun i => by simp [hb])
  -- write `v = A u' + w` with `A w = 0`
  obtain ⟨y, ⟨u', rfl⟩, w, hw, hvw⟩ := (LinearMap.range A).exists_add_mem_mem_orthogonal v
  have hAw : A w = 0 := by
    refine ext_inner_right ℝ fun x => ?_
    rw [hA, real_inner_comm, hw _ ⟨x, rfl⟩, inner_zero_left]
  have hexp : ∀ (s : V) (p : P), A s = -A u' → f p = ⟪A (p -ᵥ (s +ᵥ O₀)), p -ᵥ (s +ᵥ O₀)⟫_ℝ +
      2 * ⟪w, p -ᵥ (s +ᵥ O₀)⟫_ℝ + f (s +ᵥ O₀) := by
    intro s p hs
    have h1 : p -ᵥ O₀ = (p -ᵥ (s +ᵥ O₀)) + s := by rw [vsub_vadd_eq_vsub_sub, sub_add_cancel]
    generalize p -ᵥ (s +ᵥ O₀) = x at h1
    rw [hf, hf, h1, vadd_vsub, hv, hv, hQA, hQA, hvw]
    have h2 : ⟪A x, s⟫_ℝ = -⟪A u', x⟫_ℝ := by
      rw [hA, hs, inner_neg_right, real_inner_comm]
    have h3 : ⟪A s, x⟫_ℝ = -⟪A u', x⟫_ℝ := by rw [hs, inner_neg_left]
    simp only [map_add, inner_add_left, inner_add_right, h2, h3]
    ring
  by_cases hw0 : w = 0
  · let b := hA.eigenvectorBasis hn
    have hb : ∀ i, A (b i) = hA.eigenvalues hn i • b i := fun i => hA.apply_eigenvectorBasis hn i
    refine ⟨-u' +ᵥ O₀, b, hA.eigenvalues hn, hl b _ hb, .inl ⟨f (-u' +ᵥ O₀), fun p => ?_⟩⟩
    rw [hexp (-u') p (map_neg _ _), hw0, inner_zero_left, mul_zero, add_zero, hsum b _ hb]
    rfl
  · obtain ⟨b, l, k, μ, hb, hlk, hμ, hwk⟩ := exists_adapted_basis hn hA hw0 hAw
    have hW : ‖w‖ ^ 2 ≠ 0 := pow_ne_zero _ (norm_ne_zero_iff.2 hw0)
    let s : V := -u' - (f (-u' +ᵥ O₀) / (2 * ‖w‖ ^ 2)) • w
    have hs : A s = -A u' := by simp [s, hAw]
    have h0 : f (s +ᵥ O₀) = 0 := by
      have h1 := hexp (-u') (s +ᵥ O₀) (map_neg _ _)
      rw [vadd_vsub_vadd_cancel_right, show s - -u' = -((f (-u' +ᵥ O₀) / (2 * ‖w‖ ^ 2)) • w) by
        simp only [s]; abel, map_neg, map_smul, hAw, smul_zero, neg_zero, inner_zero_left,
        inner_neg_right, inner_smul_right, real_inner_self_eq_norm_sq] at h1
      rw [h1]; field_simp; ring
    refine ⟨s +ᵥ O₀, b, l, hl b l hb, .inr ⟨k, μ, hlk, hμ, fun p => ?_⟩⟩
    rw [hexp s p hs, h0, add_zero, hsum b l hb, coord, b.repr_apply_apply]
    have h2 : ⟪w, p -ᵥ (s +ᵥ O₀)⟫_ℝ = μ * ⟪b k, p -ᵥ (s +ᵥ O₀)⟫_ℝ := by
      conv_lhs => rw [hwk, inner_smul_left]
      simp
    rw [h2, mul_assoc]
    rfl

/-! ## Reduced equations -/

theorem coord_reindex {n : ℕ} (O : P) (b : OrthonormalBasis (Fin n) ℝ V) (σ : Equiv.Perm (Fin n))
    (p : P) (i : Fin n) : coord O (b.reindex σ) p i = coord O b p (σ.symm i) := by
  simp [coord]

/-- The direction of one basis vector may be reversed. -/
theorem exists_flip {n : ℕ} (O : P) (b : OrthonormalBasis (Fin n) ℝ V) (k : Fin n) :
    ∃ b' : OrthonormalBasis (Fin n) ℝ V, ∀ p, coord O b' p k = -coord O b p k ∧
      ∀ i ≠ k, coord O b' p i = coord O b p i := by
  let v : Fin n → V := fun i => if i = k then -b i else b i
  have hv : Orthonormal ℝ v := by
    rw [orthonormal_iff_ite]
    intro i j
    have h := b.inner_eq_ite i j
    by_cases hi : i = k <;> by_cases hj : j = k
    · simp only [v, hi, hj, if_true]; rw [inner_neg_neg, b.inner_eq_ite]; simp
    · simp only [v, ite_eq_left hi, ite_eq_right hj]
      rw [inner_neg_left, h, ite_eq_right (fun h' => hj (h'.symm.trans hi)), neg_zero]
    · simp only [v, ite_eq_right hi, ite_eq_left hj]
      rw [inner_neg_right, h, ite_eq_right (fun h' => hi (h'.trans hj)), neg_zero]
    · simp only [v, ite_eq_right hi, ite_eq_right hj]; exact h
  have hsp : ⊤ ≤ Submodule.span ℝ (Set.range v) :=
    (hv.linearIndependent.span_eq_top_of_card_eq_finrank' (finrank_eq_card_basis b.toBasis).symm).ge
  refine ⟨OrthonormalBasis.mk hv hsp, fun p => ⟨?_, fun i hi => ?_⟩⟩
  · simp [coord, OrthonormalBasis.repr_apply_apply, v]
  · simp [coord, OrthonormalBasis.repr_apply_apply, v, hi]

/-- A positive number has the form `1 / a ^ 2`. -/
theorem exists_sq {m : ℝ} (hm : 0 < m) : ∃ a, 0 < a ∧ m = 1 / a ^ 2 :=
  ⟨1 / √m, by positivity, by rw [div_pow, one_pow, Real.sq_sqrt hm.le, one_div_one_div]⟩

/-- The reduced equations of conics, in coordinates `x, y`. The proper conics are `ellipse`, `hyperbola`
and `parabola`. -/
inductive ReducedConic : (ℝ → ℝ → Prop) → Prop
  | ellipse (a b : ℝ) (hb : 0 < b) (hab : b ≤ a) : ReducedConic fun x y => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 = 1
  | hyperbola (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
      ReducedConic fun x y => x ^ 2 / a ^ 2 - y ^ 2 / b ^ 2 = 1
  | parabola (p : ℝ) (hp : 0 < p) : ReducedConic fun x y => y ^ 2 = 2 * p * x
  | point : ReducedConic fun x y => x = 0 ∧ y = 0
  | crossingLines (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
      ReducedConic fun x y => x ^ 2 / a ^ 2 - y ^ 2 / b ^ 2 = 0
  | parallelLines (a : ℝ) (ha : 0 < a) : ReducedConic fun x _ => x ^ 2 = a ^ 2
  | doubleLine : ReducedConic fun x _ => x = 0
  | empty : ReducedConic fun _ _ => False

/-- The reduced equations of quadric surfaces, in coordinates `x, y, z`. -/
inductive ReducedQuadric : (ℝ → ℝ → ℝ → Prop) → Prop
  | ellipsoid (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
      ReducedQuadric fun x y z => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 + z ^ 2 / c ^ 2 = 1
  | hyperboloidOneSheet (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
      ReducedQuadric fun x y z => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 - z ^ 2 / c ^ 2 = 1
  | hyperboloidTwoSheets (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
      ReducedQuadric fun x y z => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 - z ^ 2 / c ^ 2 = -1
  | cone (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
      ReducedQuadric fun x y z => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 - z ^ 2 / c ^ 2 = 0
  | ellipticParaboloid (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
      ReducedQuadric fun x y z => z = x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2
  | hyperbolicParaboloid (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
      ReducedQuadric fun x y z => z = x ^ 2 / a ^ 2 - y ^ 2 / b ^ 2
  | ellipticCylinder (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
      ReducedQuadric fun x y _ => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 = 1
  | hyperbolicCylinder (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
      ReducedQuadric fun x y _ => x ^ 2 / a ^ 2 - y ^ 2 / b ^ 2 = 1
  | parabolicCylinder (p : ℝ) (hp : 0 < p) : ReducedQuadric fun x _ z => x ^ 2 = 2 * p * z
  | point : ReducedQuadric fun x y z => x = 0 ∧ y = 0 ∧ z = 0
  | line : ReducedQuadric fun x y _ => x = 0 ∧ y = 0
  | crossingPlanes (a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
      ReducedQuadric fun x y _ => x ^ 2 / a ^ 2 - y ^ 2 / b ^ 2 = 0
  | parallelPlanes (a : ℝ) (ha : 0 < a) : ReducedQuadric fun x _ _ => x ^ 2 = a ^ 2
  | doublePlane : ReducedQuadric fun x _ _ => x = 0
  | empty : ReducedQuadric fun _ _ _ => False

/-- In dimension two, signs of the coefficients can be arranged by permuting the axes. -/
theorem sort_two (l : Fin 2 → ℝ) (hl : l ≠ 0) : ∃ (σ : Equiv.Perm (Fin 2)) (s : ℝ), s ≠ 0 ∧
    0 < s * l (σ 0) ∧ (0 < s * l (σ 1) ∨ s * l (σ 1) < 0 ∨ l (σ 1) = 0) := by
  have h : l 0 ≠ 0 ∨ l 1 ≠ 0 := by
    by_contra h; push Not at h
    exact hl (funext fun i => by fin_cases i; exacts [h.1, h.2])
  have key : ∀ σ : Equiv.Perm (Fin 2), l (σ 0) ≠ 0 → ∃ (σ : Equiv.Perm (Fin 2)) (s : ℝ), s ≠ 0 ∧
      0 < s * l (σ 0) ∧ (0 < s * l (σ 1) ∨ s * l (σ 1) < 0 ∨ l (σ 1) = 0) := by
    intro σ h0
    refine ⟨σ, l (σ 0), h0, mul_self_pos.2 h0, ?_⟩
    rcases lt_trichotomy (l (σ 0) * l (σ 1)) 0 with h1 | h1 | h1
    · exact .inr (.inl h1)
    · exact .inr (.inr ((mul_eq_zero.1 h1).resolve_left h0))
    · exact .inl h1
  rcases h with h | h
  · exact key 1 h
  · exact key (Equiv.swap 0 1) (by simpa using h)

set_option maxHeartbeats 1600000 in
/-- In dimension three, permuting the axes and changing the global sign brings the signs of the
coefficients to one of five patterns. -/
theorem sort_three (l : Fin 3 → ℝ) (hl : l ≠ 0) : ∃ (σ : Equiv.Perm (Fin 3)) (s : ℝ), s ≠ 0 ∧
    0 < s * l (σ 0) ∧
    ((0 < s * l (σ 1) ∧ (0 < s * l (σ 2) ∨ s * l (σ 2) < 0 ∨ l (σ 2) = 0)) ∨
      (s * l (σ 1) < 0 ∧ l (σ 2) = 0) ∨ (l (σ 1) = 0 ∧ l (σ 2) = 0)) := by
  have h : ¬ (l 0 = 0 ∧ l 1 = 0 ∧ l 2 = 0) := fun h =>
    hl (funext fun i => by fin_cases i; exacts [h.1, h.2.1, h.2.2])
  obtain ⟨c, c0, c1, c2⟩ : ∃ c : Equiv.Perm (Fin 3), c 0 = 1 ∧ c 1 = 2 ∧ c 2 = 0 :=
    ⟨finRotate 3, by decide⟩
  obtain ⟨d, d0, d1, d2⟩ : ∃ c : Equiv.Perm (Fin 3), c 0 = 2 ∧ c 1 = 0 ∧ c 2 = 1 :=
    ⟨(finRotate 3)⁻¹, by decide⟩
  obtain ⟨e, e0, e1, e2⟩ : ∃ c : Equiv.Perm (Fin 3), c 0 = 1 ∧ c 1 = 0 ∧ c 2 = 2 :=
    ⟨Equiv.swap 0 1, by decide⟩
  obtain ⟨f, f0, f1, f2⟩ : ∃ c : Equiv.Perm (Fin 3), c 0 = 0 ∧ c 1 = 2 ∧ c 2 = 1 :=
    ⟨Equiv.swap 1 2, by decide⟩
  obtain ⟨i, i0, i1, i2⟩ : ∃ c : Equiv.Perm (Fin 3), c 0 = 0 ∧ c 1 = 1 ∧ c 2 = 2 :=
    ⟨1, by decide⟩
  rcases lt_trichotomy (l 0) 0 with h0 | h0 | h0 <;> rcases lt_trichotomy (l 1) 0 with h1 | h1 | h1 <;>
    rcases lt_trichotomy (l 2) 0 with h2 | h2 | h2 <;> first
    | (refine ⟨i, 1, one_ne_zero, ?_⟩; simp only [i0, i1, i2]; grind)
    | (refine ⟨i, -1, neg_ne_zero.2 one_ne_zero, ?_⟩; simp only [i0, i1, i2]; grind)
    | (refine ⟨c, 1, one_ne_zero, ?_⟩; simp only [c0, c1, c2]; grind)
    | (refine ⟨c, -1, neg_ne_zero.2 one_ne_zero, ?_⟩; simp only [c0, c1, c2]; grind)
    | (refine ⟨d, 1, one_ne_zero, ?_⟩; simp only [d0, d1, d2]; grind)
    | (refine ⟨d, -1, neg_ne_zero.2 one_ne_zero, ?_⟩; simp only [d0, d1, d2]; grind)
    | (refine ⟨e, 1, one_ne_zero, ?_⟩; simp only [e0, e1, e2]; grind)
    | (refine ⟨e, -1, neg_ne_zero.2 one_ne_zero, ?_⟩; simp only [e0, e1, e2]; grind)
    | (refine ⟨f, 1, one_ne_zero, ?_⟩; simp only [f0, f1, f2]; grind)
    | (refine ⟨f, -1, neg_ne_zero.2 one_ne_zero, ?_⟩; simp only [f0, f1, f2]; grind)
    | grind

theorem frame_eq {n : ℕ} {O : P} {b : OrthonormalBasis (Fin n) ℝ V} (σ : Equiv.Perm (Fin n)) (p : P)
    (i : Fin n) : coord O (b.reindex σ.symm) p i = coord O b p (σ i) := by
  rw [coord_reindex, Equiv.symm_symm]

theorem zero_iff {s A : ℝ} (hs : s ≠ 0) : A = 0 ↔ s * A = 0 := by simp [hs]

/-- **Classification of conics** (used in entries 40 and 41). The zero set of a polynomial function of
degree two on a Euclidean plane has, in a suitable orthonormal frame, one of the reduced equations of
`ReducedConic`. -/
theorem classification_conics (hV : finrank ℝ V = 2) {f : P → ℝ} (hf : IsQuadratic f) :
    ∃ (O : P) (b : OrthonormalBasis (Fin 2) ℝ V) (F : ℝ → ℝ → Prop), ReducedConic F ∧
      ∀ p, f p = 0 ↔ F (coord O b p 0) (coord O b p 1) := by
  obtain ⟨O, b, l, hl, ⟨γ, h⟩ | ⟨k, μ, hk, hμ, h⟩⟩ := reduction hV hf
  · obtain ⟨σ, s, hs, h0, h1⟩ := sort_two l hl
    have key : ∀ p, f p = 0 ↔ (s * l (σ 0)) * coord O b p (σ 0) ^ 2 +
        (s * l (σ 1)) * coord O b p (σ 1) ^ 2 + s * γ = 0 := fun p => by
      rw [h, ← Equiv.sum_comp σ, Fin.sum_univ_two, zero_iff hs]
      constructor <;> intro h' <;> linear_combination h'
    have hs0 : s * l (σ 1) = 0 ↔ l (σ 1) = 0 := by simp [hs]
    rw [← hs0] at h1
    generalize s * l (σ 0) = m₀ at *
    generalize s * l (σ 1) = m₁ at *
    generalize s * γ = δ at *
    have sw : ∀ i, (σ * Equiv.swap 0 1 : Equiv.Perm (Fin 2)) i = σ (Equiv.swap 0 1 i) := fun _ => rfl
    rcases h1 with h1 | h1 | h1
    · rcases lt_trichotomy δ 0 with hδ | hδ | hδ
      · obtain ⟨a, ha, ea⟩ := exists_sq (div_pos h0 (neg_pos.2 hδ))
        obtain ⟨c, hc, ec⟩ := exists_sq (div_pos h1 (neg_pos.2 hδ))
        have e : ∀ x y : ℝ, m₀ * x ^ 2 + m₁ * y ^ 2 + δ = 0 ↔ x ^ 2 / a ^ 2 + y ^ 2 / c ^ 2 = 1 := by
          intro x y
          have hd : -δ ≠ 0 := (neg_pos.2 hδ).ne'
          rw [show x ^ 2 / a ^ 2 + y ^ 2 / c ^ 2 = (m₀ * x ^ 2 + m₁ * y ^ 2) / -δ by
            rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), ← ea, ← ec]; ring,
            div_eq_one_iff_eq hd]
          constructor <;> intro h' <;> linarith
        rcases le_total c a with hca | hca
        · exact ⟨O, b.reindex σ.symm, _, .ellipse a c hc hca, fun p => by
            rw [key, frame_eq, frame_eq, e]⟩
        · exact ⟨O, b.reindex (σ * Equiv.swap 0 1).symm, _, .ellipse c a ha hca, fun p => by
            rw [key, frame_eq, frame_eq, e, sw, sw, Equiv.swap_apply_left, Equiv.swap_apply_right,
              add_comm]⟩
      · refine ⟨O, b.reindex σ.symm, _, .point, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, hδ, add_zero,
          add_eq_zero_iff_of_nonneg (by positivity) (by positivity)]
        simp [h0.ne', h1.ne']
      · refine ⟨O, b, _, .empty, fun p => ?_⟩
        rw [key]
        exact iff_of_false (by positivity) id
    · have h1' := neg_pos.2 h1
      rcases lt_trichotomy δ 0 with hδ | hδ | hδ
      · obtain ⟨a, ha, ea⟩ := exists_sq (div_pos h0 (neg_pos.2 hδ))
        obtain ⟨c, hc, ec⟩ := exists_sq (div_pos h1' (neg_pos.2 hδ))
        refine ⟨O, b.reindex σ.symm, _, .hyperbola a c ha hc, fun p => ?_⟩
        rw [key, frame_eq, frame_eq]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        rw [show x ^ 2 / a ^ 2 - y ^ 2 / c ^ 2 = (m₀ * x ^ 2 + m₁ * y ^ 2) / -δ by
          rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), ← ea, ← ec]; ring,
          div_eq_one_iff_eq (neg_pos.2 hδ).ne']
        constructor <;> intro h' <;> linarith
      · obtain ⟨a, ha, ea⟩ := exists_sq h0
        obtain ⟨c, hc, ec⟩ := exists_sq h1'
        refine ⟨O, b.reindex σ.symm, _, .crossingLines a c ha hc, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, hδ, div_eq_mul_one_div (_ ^ 2), ← ea, div_eq_mul_one_div, ← ec]
        constructor <;> intro h' <;> linear_combination h'
      · obtain ⟨a, ha, ea⟩ := exists_sq (div_pos h1' hδ)
        obtain ⟨c, hc, ec⟩ := exists_sq (div_pos h0 hδ)
        refine ⟨O, b.reindex (σ * Equiv.swap 0 1).symm, _, .hyperbola a c ha hc, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, sw, sw, Equiv.swap_apply_left, Equiv.swap_apply_right]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        rw [show y ^ 2 / a ^ 2 - x ^ 2 / c ^ 2 = (-(m₀ * x ^ 2 + m₁ * y ^ 2)) / δ by
          rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), ← ea, ← ec]; ring,
          div_eq_one_iff_eq hδ.ne']
        constructor <;> intro h' <;> linarith
    · rcases lt_trichotomy δ 0 with hδ | hδ | hδ
      · refine ⟨O, b.reindex σ.symm, _, .parallelLines √(-δ / m₀)
          (Real.sqrt_pos.2 (div_pos (neg_pos.2 hδ) h0)), fun p => ?_⟩
        rw [key, frame_eq, h1, Real.sq_sqrt (div_pos (neg_pos.2 hδ) h0).le, eq_div_iff h0.ne']
        constructor <;> intro h' <;> linarith
      · refine ⟨O, b.reindex σ.symm, _, .doubleLine, fun p => ?_⟩
        rw [key, frame_eq, h1, hδ]; simp [h0.ne']
      · refine ⟨O, b, _, .empty, fun p => ?_⟩
        rw [key, h1]
        exact iff_of_false (by positivity) id
  · -- parabola
    obtain ⟨σ, hσ⟩ : ∃ σ : Equiv.Perm (Fin 2), σ 0 = k := ⟨Equiv.swap 0 k, by simp⟩
    have h1 : l (σ 1) ≠ 0 := by
      intro h1
      refine hl (funext fun i => ?_)
      obtain ⟨j, rfl⟩ := σ.surjective i
      fin_cases j
      · exact (congrArg l hσ).trans hk
      · exact h1
    have key : ∀ p, f p = 0 ↔
        coord O b p (σ 1) ^ 2 = 2 * (-μ / l (σ 1)) * coord O b p (σ 0) := fun p => by
      rw [h, ← Equiv.sum_comp σ, Fin.sum_univ_two, hσ, hk]
      field_simp
      constructor <;> intro h' <;> linear_combination h'
    have hp : -μ / l (σ 1) ≠ 0 := div_ne_zero (neg_ne_zero.2 hμ) h1
    rcases lt_or_gt_of_ne hp with hp | hp
    · obtain ⟨b', hb'⟩ := exists_flip O (b.reindex σ.symm) 0
      refine ⟨O, b', _, .parabola _ (neg_pos.2 hp), fun p => ?_⟩
      rw [key, (hb' p).1, (hb' p).2 1 (by decide), frame_eq, frame_eq]
      constructor <;> intro h' <;> linear_combination h'
    · exact ⟨O, b.reindex σ.symm, _, .parabola _ hp, fun p => by rw [key, frame_eq, frame_eq]⟩

/-- **Entry 42, quadric surfaces of space.** The zero set of a polynomial function of degree two on a
three-dimensional Euclidean affine space has, in a suitable orthonormal frame, one of the reduced equations
of `ReducedQuadric`: ellipsoid, hyperboloid of one or two sheets, cone, elliptic or hyperbolic paraboloid,
elliptic, hyperbolic or parabolic cylinder, or a degenerate set (pair of planes, plane, line, point,
empty). -/
theorem classification_quadrics (hV : finrank ℝ V = 3) {f : P → ℝ} (hf : IsQuadratic f) :
    ∃ (O : P) (b : OrthonormalBasis (Fin 3) ℝ V) (F : ℝ → ℝ → ℝ → Prop), ReducedQuadric F ∧
      ∀ p, f p = 0 ↔ F (coord O b p 0) (coord O b p 1) (coord O b p 2) := by
  have sw : ∀ (σ : Equiv.Perm (Fin 3)) i, (σ * Equiv.swap 0 1 : Equiv.Perm (Fin 3)) i = σ (Equiv.swap 0 1 i) :=
    fun _ _ => rfl
  have sw2 : (Equiv.swap 0 1 : Equiv.Perm (Fin 3)) 2 = 2 := by decide
  obtain ⟨O, b, l, hl, ⟨γ, h⟩ | ⟨k, μ, hk, hμ, h⟩⟩ := reduction hV hf
  · obtain ⟨σ, s, hs, h0, h12⟩ := sort_three l hl
    have key : ∀ p, f p = 0 ↔ (s * l (σ 0)) * coord O b p (σ 0) ^ 2 +
        (s * l (σ 1)) * coord O b p (σ 1) ^ 2 + (s * l (σ 2)) * coord O b p (σ 2) ^ 2 + s * γ = 0 :=
      fun p => by
        rw [h, ← Equiv.sum_comp σ, Fin.sum_univ_three, zero_iff hs]
        constructor <;> intro h' <;> linear_combination h'
    have hs1 : l (σ 1) = 0 ↔ s * l (σ 1) = 0 := by simp [hs]
    have hs2 : l (σ 2) = 0 ↔ s * l (σ 2) = 0 := by simp [hs]
    rw [hs1, hs2] at h12
    generalize s * l (σ 0) = m₀ at *
    generalize s * l (σ 1) = m₁ at *
    generalize s * l (σ 2) = m₂ at *
    generalize s * γ = δ at *
    clear hs1 hs2
    rcases h12 with ⟨h1, h2 | h2 | h2⟩ | ⟨h1, h2⟩ | ⟨h1, h2⟩
    · -- (+, +, +)
      rcases lt_trichotomy δ 0 with hδ | hδ | hδ
      · obtain ⟨a, ha, ea⟩ := exists_sq (div_pos h0 (neg_pos.2 hδ))
        obtain ⟨c, hc, ec⟩ := exists_sq (div_pos h1 (neg_pos.2 hδ))
        obtain ⟨d, hd, ed⟩ := exists_sq (div_pos h2 (neg_pos.2 hδ))
        refine ⟨O, b.reindex σ.symm, _, .ellipsoid a c d ha hc hd, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, frame_eq]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        generalize coord O b p (σ 2) = z
        rw [show x ^ 2 / a ^ 2 + y ^ 2 / c ^ 2 + z ^ 2 / d ^ 2 =
            (m₀ * x ^ 2 + m₁ * y ^ 2 + m₂ * z ^ 2) / -δ by
          rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), div_eq_mul_one_div (z ^ 2),
            ← ea, ← ec, ← ed]; ring, div_eq_one_iff_eq (neg_pos.2 hδ).ne']
        constructor <;> intro h' <;> linarith
      · refine ⟨O, b.reindex σ.symm, _, .point, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, frame_eq, hδ, add_zero,
          add_eq_zero_iff_of_nonneg (by positivity) (by positivity),
          add_eq_zero_iff_of_nonneg (by positivity) (by positivity)]
        simp [h0.ne', h1.ne', h2.ne', and_assoc]
      · refine ⟨O, b, _, .empty, fun p => ?_⟩
        rw [key]
        exact iff_of_false (by positivity) id
    · -- (+, +, -)
      have h2' := neg_pos.2 h2
      rcases lt_trichotomy δ 0 with hδ | hδ | hδ
      · obtain ⟨a, ha, ea⟩ := exists_sq (div_pos h0 (neg_pos.2 hδ))
        obtain ⟨c, hc, ec⟩ := exists_sq (div_pos h1 (neg_pos.2 hδ))
        obtain ⟨d, hd, ed⟩ := exists_sq (div_pos h2' (neg_pos.2 hδ))
        refine ⟨O, b.reindex σ.symm, _, .hyperboloidOneSheet a c d ha hc hd, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, frame_eq]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        generalize coord O b p (σ 2) = z
        rw [show x ^ 2 / a ^ 2 + y ^ 2 / c ^ 2 - z ^ 2 / d ^ 2 =
            (m₀ * x ^ 2 + m₁ * y ^ 2 + m₂ * z ^ 2) / -δ by
          rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), div_eq_mul_one_div (z ^ 2),
            ← ea, ← ec, ← ed]; ring, div_eq_one_iff_eq (neg_pos.2 hδ).ne']
        constructor <;> intro h' <;> linarith
      · obtain ⟨a, ha, ea⟩ := exists_sq h0
        obtain ⟨c, hc, ec⟩ := exists_sq h1
        obtain ⟨d, hd, ed⟩ := exists_sq h2'
        refine ⟨O, b.reindex σ.symm, _, .cone a c d ha hc hd, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, frame_eq, hδ]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        generalize coord O b p (σ 2) = z
        rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), div_eq_mul_one_div (z ^ 2),
            ← ea, ← ec, ← ed]
        constructor <;> intro h' <;> linear_combination h'
      · obtain ⟨a, ha, ea⟩ := exists_sq (div_pos h0 hδ)
        obtain ⟨c, hc, ec⟩ := exists_sq (div_pos h1 hδ)
        obtain ⟨d, hd, ed⟩ := exists_sq (div_pos h2' hδ)
        refine ⟨O, b.reindex σ.symm, _, .hyperboloidTwoSheets a c d ha hc hd, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, frame_eq]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        generalize coord O b p (σ 2) = z
        rw [show x ^ 2 / a ^ 2 + y ^ 2 / c ^ 2 - z ^ 2 / d ^ 2 =
            (m₀ * x ^ 2 + m₁ * y ^ 2 + m₂ * z ^ 2) / δ by
          rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), div_eq_mul_one_div (z ^ 2),
            ← ea, ← ec, ← ed]; ring, div_eq_iff hδ.ne']
        constructor <;> intro h' <;> linarith
    · -- (+, +, 0)
      rcases lt_trichotomy δ 0 with hδ | hδ | hδ
      · obtain ⟨a, ha, ea⟩ := exists_sq (div_pos h0 (neg_pos.2 hδ))
        obtain ⟨c, hc, ec⟩ := exists_sq (div_pos h1 (neg_pos.2 hδ))
        refine ⟨O, b.reindex σ.symm, _, .ellipticCylinder a c ha hc, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, h2, zero_mul, add_zero]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        rw [show x ^ 2 / a ^ 2 + y ^ 2 / c ^ 2 = (m₀ * x ^ 2 + m₁ * y ^ 2) / -δ by
          rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), ← ea, ← ec]; ring,
          div_eq_one_iff_eq (neg_pos.2 hδ).ne']
        constructor <;> intro h' <;> linarith
      · refine ⟨O, b.reindex σ.symm, _, .line, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, hδ, h2, zero_mul, add_zero, add_zero,
          add_eq_zero_iff_of_nonneg (by positivity) (by positivity)]
        simp [h0.ne', h1.ne']
      · refine ⟨O, b, _, .empty, fun p => ?_⟩
        rw [key, h2, zero_mul, add_zero]
        exact iff_of_false (by positivity) id
    · -- (+, -, 0)
      have h1' := neg_pos.2 h1
      rcases lt_trichotomy δ 0 with hδ | hδ | hδ
      · obtain ⟨a, ha, ea⟩ := exists_sq (div_pos h0 (neg_pos.2 hδ))
        obtain ⟨c, hc, ec⟩ := exists_sq (div_pos h1' (neg_pos.2 hδ))
        refine ⟨O, b.reindex σ.symm, _, .hyperbolicCylinder a c ha hc, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, h2, zero_mul, add_zero]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        rw [show x ^ 2 / a ^ 2 - y ^ 2 / c ^ 2 = (m₀ * x ^ 2 + m₁ * y ^ 2) / -δ by
          rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), ← ea, ← ec]; ring,
          div_eq_one_iff_eq (neg_pos.2 hδ).ne']
        constructor <;> intro h' <;> linarith
      · obtain ⟨a, ha, ea⟩ := exists_sq h0
        obtain ⟨c, hc, ec⟩ := exists_sq h1'
        refine ⟨O, b.reindex σ.symm, _, .crossingPlanes a c ha hc, fun p => ?_⟩
        rw [key, frame_eq, frame_eq, hδ, h2]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), ← ea, ← ec]
        constructor <;> intro h' <;> linear_combination h'
      · obtain ⟨a, ha, ea⟩ := exists_sq (div_pos h1' hδ)
        obtain ⟨c, hc, ec⟩ := exists_sq (div_pos h0 hδ)
        refine ⟨O, b.reindex (σ * Equiv.swap 0 1).symm, _, .hyperbolicCylinder a c ha hc,
          fun p => ?_⟩
        rw [key, frame_eq, frame_eq, sw, sw, Equiv.swap_apply_left, Equiv.swap_apply_right, h2,
          zero_mul, add_zero]
        generalize coord O b p (σ 0) = x
        generalize coord O b p (σ 1) = y
        rw [show y ^ 2 / a ^ 2 - x ^ 2 / c ^ 2 = (-(m₀ * x ^ 2 + m₁ * y ^ 2)) / δ by
          rw [div_eq_mul_one_div (x ^ 2), div_eq_mul_one_div (y ^ 2), ← ea, ← ec]; ring,
          div_eq_one_iff_eq hδ.ne']
        constructor <;> intro h' <;> linarith
    · -- (+, 0, 0)
      rcases lt_trichotomy δ 0 with hδ | hδ | hδ
      · refine ⟨O, b.reindex σ.symm, _, .parallelPlanes √(-δ / m₀)
          (Real.sqrt_pos.2 (div_pos (neg_pos.2 hδ) h0)), fun p => ?_⟩
        rw [key, frame_eq, h1, h2, Real.sq_sqrt (div_pos (neg_pos.2 hδ) h0).le, eq_div_iff h0.ne']
        constructor <;> intro h' <;> linarith
      · refine ⟨O, b.reindex σ.symm, _, .doublePlane, fun p => ?_⟩
        rw [key, frame_eq, h1, h2, hδ]; simp [h0.ne']
      · refine ⟨O, b, _, .empty, fun p => ?_⟩
        rw [key, h1, h2, zero_mul, zero_mul, add_zero, add_zero]
        exact iff_of_false (by positivity) id
  · -- paraboloids and parabolic cylinders: move the isotropic axis to the last position
    obtain ⟨τ, hτ⟩ : ∃ τ : Equiv.Perm (Fin 3), τ 2 = k := ⟨Equiv.swap 2 k, by simp⟩
    -- `f = 0` iff `2 z' = m₀ x² + m₁ y²` with `z' = ± z`, after a further permutation of `x, y`
    obtain ⟨b', m₀, m₁, hm, hb'⟩ : ∃ (b' : OrthonormalBasis (Fin 3) ℝ V) (m₀ m₁ : ℝ),
        (0 < m₀ ∧ 0 < m₁ ∨ 0 < m₀ ∧ m₁ < 0 ∨ 0 < m₀ ∧ m₁ = 0) ∧
        ∀ p, f p = 0 ↔ coord O b' p 2 = m₀ * coord O b' p 0 ^ 2 + m₁ * coord O b' p 1 ^ 2 := by
      have h01 : l (τ 0) ≠ 0 ∨ l (τ 1) ≠ 0 := by
        by_contra h'; push Not at h'
        refine hl (funext fun i => ?_)
        obtain ⟨j, rfl⟩ := τ.surjective i
        fin_cases j
        · exact h'.1
        · exact h'.2
        · exact (congrArg l hτ).trans hk
      obtain ⟨σ, hσ, hl0⟩ : ∃ σ : Equiv.Perm (Fin 3), σ 2 = k ∧ l (σ 0) ≠ 0 := by
        rcases h01 with h' | h'
        · exact ⟨τ, hτ, h'⟩
        · exact ⟨τ * Equiv.swap 0 1, by rw [sw, sw2, hτ], by
            rw [sw, Equiv.swap_apply_left]; exact h'⟩
      -- `z = n₀ x² + n₁ y²`
      have base : ∀ p, f p = 0 ↔ coord O b p (σ 2) = (-l (σ 0) / (2 * μ)) * coord O b p (σ 0) ^ 2 +
          (-l (σ 1) / (2 * μ)) * coord O b p (σ 1) ^ 2 := fun p => by
        rw [h, ← Equiv.sum_comp σ, Fin.sum_univ_three, hσ, hk]
        field_simp
        constructor <;> intro h' <;> linear_combination h'
      have hn : -l (σ 0) / (2 * μ) ≠ 0 :=
        div_ne_zero (neg_ne_zero.2 hl0) (mul_ne_zero two_ne_zero hμ)
      generalize -l (σ 0) / (2 * μ) = n₀ at base hn
      generalize -l (σ 1) / (2 * μ) = n₁ at base
      rcases lt_or_gt_of_ne hn with hn | hn
      · obtain ⟨b', hb'⟩ := exists_flip O (b.reindex σ.symm) 2
        refine ⟨b', -n₀, -n₁, ?_, fun p => ?_⟩
        · rcases lt_trichotomy n₁ 0 with h' | h' | h'
          · exact .inl ⟨by linarith, by linarith⟩
          · exact .inr (.inr ⟨by linarith, by linarith⟩)
          · exact .inr (.inl ⟨by linarith, by linarith⟩)
        · rw [base, (hb' p).1, (hb' p).2 0 (by decide), (hb' p).2 1 (by decide), frame_eq, frame_eq,
            frame_eq]
          constructor <;> intro h' <;> linear_combination -h'
      · refine ⟨b.reindex σ.symm, n₀, n₁, ?_, fun p => by rw [base, frame_eq, frame_eq, frame_eq]⟩
        rcases lt_trichotomy n₁ 0 with h' | h' | h'
        · exact .inr (.inl ⟨hn, h'⟩)
        · exact .inr (.inr ⟨hn, h'⟩)
        · exact .inl ⟨hn, h'⟩
    rcases hm with ⟨h0, h1⟩ | ⟨h0, h1⟩ | ⟨h0, h1⟩
    · obtain ⟨a, ha, rfl⟩ := exists_sq h0
      obtain ⟨c, hc, rfl⟩ := exists_sq h1
      refine ⟨O, b', _, .ellipticParaboloid a c ha hc, fun p => ?_⟩
      rw [hb', div_mul_eq_mul_div, div_mul_eq_mul_div, one_mul, one_mul]
    · obtain ⟨a, ha, rfl⟩ := exists_sq h0
      obtain ⟨c, hc, ec⟩ := exists_sq (neg_pos.2 h1)
      refine ⟨O, b', _, .hyperbolicParaboloid a c ha hc, fun p => ?_⟩
      rw [hb', show m₁ = -(1 / c ^ 2) by linarith, div_mul_eq_mul_div, one_mul, neg_mul,
        div_mul_eq_mul_div, one_mul, ← sub_eq_add_neg]
    · refine ⟨O, b', _, .parabolicCylinder (1 / (2 * m₀)) (by positivity), fun p => ?_⟩
      rw [hb', h1]
      field_simp
      constructor <;> intro h' <;> linear_combination -h'

end Undergrad.Quadrics
