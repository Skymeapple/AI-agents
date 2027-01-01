import Mathlib

/-! # Error of polynomial interpolation (159) -/

namespace Undergrad.Interpolation

open Set Polynomial

/-- Iterated Rolle: if `F 0` has `n + 1` distinct zeros in `[a, b]` and `F (k + 1)` is the
derivative of `F k`, then `F n` has a zero in `[a, b]`. -/
theorem iterated_rolle {a b : ℝ} (n : ℕ) : ∀ (F : ℕ → ℝ → ℝ)
    (_ : ∀ k < n, ∀ x ∈ Icc a b, HasDerivAt (F k) (F (k + 1) x) x) (z : Fin (n + 1) → ℝ)
    (_ : StrictMono z) (_ : ∀ i, z i ∈ Icc a b) (_ : ∀ i, F 0 (z i) = 0),
    ∃ ξ ∈ Icc a b, F n ξ = 0 := by
  induction n with
  | zero => exact fun F _ z _ hz h0 => ⟨z 0, hz 0, h0 0⟩
  | succ n ih =>
    intro F hF z hmono hz h0
    have hstep : ∀ i : Fin (n + 1), ∃ w ∈ Ioo (z i.castSucc) (z i.succ), F 1 w = 0 := fun i => by
      have hsub : Icc (z i.castSucc) (z i.succ) ⊆ Icc a b :=
        Icc_subset_Icc (hz _).1 (hz _).2
      exact exists_hasDerivAt_eq_zero (hmono i.castSucc_lt_succ)
        (fun x hx => (hF 0 (by omega) x (hsub hx)).continuousAt.continuousWithinAt)
        (by rw [h0, h0]) (fun x hx => hF 0 (by omega) x (hsub (Ioo_subset_Icc_self hx)))
    choose w hw hw0 using hstep
    obtain ⟨ξ, hξ, h⟩ := ih (fun k => F (k + 1)) (fun k hk => hF (k + 1) (by omega)) w
      (Fin.strictMono_iff_lt_succ.2 fun i => by
        have h1 := (hw i.castSucc).2
        have h2 := (hw i.succ).1
        rw [Fin.succ_castSucc] at h1
        exact h1.trans h2)
      (fun i => ⟨(hz _).1.trans (hw i).1.le, (hw i).2.le.trans (hz _).2⟩) hw0
    exact ⟨ξ, hξ, h⟩

theorem iterate_derivative_monic {p : ℝ[X]} {n : ℕ} (hp : p.Monic) (hn : p.natDegree = n) :
    derivative^[n] p = C (n.factorial : ℝ) := by
  have hd : (derivative^[n] p).natDegree = 0 := by
    have := natDegree_iterate_derivative p n; omega
  rw [eq_C_of_natDegree_eq_zero hd, coeff_iterate_derivative]
  have : p.coeff (0 + n) = 1 := by rw [zero_add, ← hn]; exact hp
  rw [this, zero_add, Nat.descFactorial_self]; simp

/-- Entry 159, **error of Lagrange interpolation**. Let `f` be `n` times differentiable on `[a, b]`
with successive derivatives `F 0 = f, F 1, …, F n`, and let `P` interpolate `f` at the `n` distinct
nodes `s ⊆ [a, b]`. For each `x ∈ [a, b]` there is `ξ ∈ [a, b]` with
`f x - P x = F n ξ / n! · ∏_{t ∈ s} (x - t)`. -/
theorem interpolation_error {a b : ℝ} {n : ℕ} (F : ℕ → ℝ → ℝ)
    (hF : ∀ k < n, ∀ x ∈ Icc a b, HasDerivAt (F k) (F (k + 1) x) x) {s : Finset ℝ}
    (hs : s.card = n) (hsub : ∀ t ∈ s, t ∈ Icc a b) {x : ℝ} (hx : x ∈ Icc a b) :
    ∃ ξ ∈ Icc a b, F 0 x - (Lagrange.interpolate s id (F 0)).eval x =
      F n ξ / n.factorial * ∏ t ∈ s, (x - t) := by
  set P := Lagrange.interpolate s id (F 0) with hP
  have hinj : Set.InjOn (id : ℝ → ℝ) s := injOn_id _
  by_cases hxs : x ∈ s
  · refine ⟨x, hx, ?_⟩
    have := Lagrange.eval_interpolate_at_node (F 0) hinj hxs
    rw [id] at this
    rw [hP, this, Finset.prod_eq_zero hxs (sub_self x)]; simp
  set N := Lagrange.nodal s (id : ℝ → ℝ) with hN
  have hNx : ∀ y, N.eval y = ∏ t ∈ s, (y - t) := fun y => by simp [hN, Lagrange.eval_nodal]
  have hne : N.eval x ≠ 0 := by
    rw [hNx, Finset.prod_ne_zero_iff]
    intro t ht h
    exact hxs (by rwa [sub_eq_zero.1 h])
  set K := (F 0 x - P.eval x) / N.eval x with hK
  let Q : ℝ[X] := P + C K * N
  let G : ℕ → ℝ → ℝ := fun k y => F k y - (derivative^[k] Q).eval y
  have hG : ∀ k < n, ∀ y ∈ Icc a b, HasDerivAt (G k) (G (k + 1) y) y := fun k hk y hy => by
    simp only [G, Function.iterate_succ_apply']
    exact (hF k hk y hy).sub (Polynomial.hasDerivAt _ _)
  have hcard : (insert x s).card = n + 1 := by rw [Finset.card_insert_of_notMem hxs, hs]
  have hz0 : ∀ y ∈ insert x s, G 0 y = 0 := by
    intro y hy
    simp only [G, Function.iterate_zero, id, Q, eval_add, eval_mul, eval_C]
    rcases Finset.mem_insert.1 hy with rfl | hy
    · rw [hK, div_mul_cancel₀ _ hne]; ring
    · have := Lagrange.eval_interpolate_at_node (F 0) hinj hy
      rw [id] at this
      rw [hP, this, hNx, Finset.prod_eq_zero hy (sub_self y)]; ring
  obtain ⟨ξ, hξ, h⟩ := iterated_rolle n G hG ((insert x s).orderEmbOfFin hcard)
    ((insert x s).orderEmbOfFin hcard).strictMono
    (fun i => by
      rcases Finset.mem_insert.1 (Finset.orderEmbOfFin_mem _ hcard i) with h | h
      · rw [h]; exact hx
      · exact hsub _ h)
    (fun i => hz0 _ (Finset.orderEmbOfFin_mem _ hcard i))
  refine ⟨ξ, hξ, ?_⟩
  have hdP : derivative^[n] P = 0 := by
    rcases Nat.eq_zero_or_pos n with h0 | h0
    · have : s = ∅ := Finset.card_eq_zero.1 (hs.trans h0)
      subst h0; simp [hP, this]
    · refine iterate_derivative_eq_zero ?_
      have := Lagrange.degree_interpolate_lt (F 0) hinj
      rw [hs] at this
      rcases eq_or_ne P 0 with h1 | h1
      · rw [h1]; simpa using h0
      · exact (natDegree_lt_iff_degree_lt h1).2 this
  have hdN : derivative^[n] N = C (n.factorial : ℝ) :=
    iterate_derivative_monic (Lagrange.nodal_monic) (by rw [hN, Lagrange.natDegree_nodal, hs])
  have hfac : (n.factorial : ℝ) ≠ 0 := by exact_mod_cast n.factorial_ne_zero
  have hval : F n ξ = K * n.factorial := by
    have h2 : derivative^[n] Q = C (K * n.factorial) := by
      simp only [Q]
      rw [iterate_map_add, iterate_derivative_C_mul, hdP, hdN, zero_add, C_mul]
    simp only [G, h2, eval_C] at h
    linarith
  rw [hval, mul_div_assoc, div_self hfac, mul_one, ← hNx, hK, div_mul_cancel₀ _ hne]

/-- Entry 159, the resulting bound: `|f x - P x| ≤ M / n! · ∏ |x - t|` when `|f⁽ⁿ⁾| ≤ M`. -/
theorem interpolation_error_le {a b M : ℝ} {n : ℕ} (F : ℕ → ℝ → ℝ)
    (hF : ∀ k < n, ∀ x ∈ Icc a b, HasDerivAt (F k) (F (k + 1) x) x)
    (hM : ∀ x ∈ Icc a b, |F n x| ≤ M) {s : Finset ℝ}
    (hs : s.card = n) (hsub : ∀ t ∈ s, t ∈ Icc a b) {x : ℝ} (hx : x ∈ Icc a b) :
    |F 0 x - (Lagrange.interpolate s id (F 0)).eval x| ≤
      M / n.factorial * ∏ t ∈ s, |x - t| := by
  obtain ⟨ξ, hξ, h⟩ := interpolation_error F hF hs hsub hx
  rw [h, abs_mul, abs_div, Finset.abs_prod, Nat.abs_cast]
  gcongr
  exact hM ξ hξ

end Undergrad.Interpolation
