import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Algebra.MvPolynomial.Variables
import Mathlib.RingTheory.Localization.FractionRing
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.Analysis.SpecialFunctions.Gamma.Deriv
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Order.Filter.Germ.Basic
import Mathlib.Algebra.Ring.Pi
import Mathlib.Analysis.SpecialFunctions.Gamma.Beta
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Analysis.Calculus.LogDeriv
import Mathlib.Analysis.Calculus.Deriv.Polynomial
import Mathlib.Algebra.MvPolynomial.Funext
import Mathlib.Tactic

/-! # Hölder's theorem on the Gamma function -/

open Polynomial

namespace Thousand.Algebra4Holder

section abstract

variable {K : Type*} [Field K] [CharZero K] (σ : K →+* K) (b : ℕ → K) (z : K)

/-- The substitution `X i ↦ X i + b i`, with `σ` on the coefficients. -/
noncomputable def sh : MvPolynomial ℕ K →+* MvPolynomial ℕ K := MvPolynomial.eval₂Hom (MvPolynomial.C.comp σ) fun i => .X i + .C (b i)

@[simp] theorem sh_C (a : K) : sh σ b (.C a) = .C (σ a) := MvPolynomial.eval₂Hom_C _ _ _
@[simp] theorem sh_X (i : ℕ) : sh σ b (.X i) = .X i + .C (b i) := MvPolynomial.eval₂Hom_X' _ _ _

theorem sh_monomial (m : ℕ →₀ ℕ) (a : K) : ∃ q : MvPolynomial ℕ K, sh σ b (.monomial m a) = .monomial m (σ a) + q ∧ ∀ μ ∈ q.support, μ.degree < m.degree := by
  classical
  induction m using Finsupp.induction_linear generalizing a with
  | zero => exact ⟨0, by rw [add_zero]; exact sh_C σ b a, by simp⟩
  | add m m' ih ih' =>
    obtain ⟨q, h, hq⟩ := ih a
    obtain ⟨q', h', hq'⟩ := ih' 1
    refine ⟨q * .monomial m' 1 + .monomial m (σ a) * q' + q * q', ?_, ?_⟩
    · have e (x y : K) : MvPolynomial.monomial (m + m') (x * y) = MvPolynomial.monomial m x * MvPolynomial.monomial m' y := by rw [MvPolynomial.monomial_mul]
      have e1 := e a 1
      have e2 := e (σ a) 1
      rw [mul_one] at e1 e2
      rw [e1, map_mul, h, h', e2, map_one]; ring
    · intro μ hμ
      have key (p p' : MvPolynomial ℕ K) (h : μ ∈ (p * p').support) : ∃ u ∈ p.support, ∃ v ∈ p'.support, μ = u + v := by
        obtain ⟨u, hu, v, hv, e⟩ := Finset.mem_add.1 (MvPolynomial.support_mul p p' h)
        exact ⟨u, hu, v, hv, e.symm⟩
      have hm (m : ℕ →₀ ℕ) (a : K) (u) (hu : u ∈ (MvPolynomial.monomial m a).support) : u = m := Finset.mem_singleton.1 (MvPolynomial.support_monomial_subset hu)
      rw [map_add]
      rcases Finset.mem_union.1 (MvPolynomial.support_add hμ) with h1 | h1
      · rcases Finset.mem_union.1 (MvPolynomial.support_add h1) with h1 | h1
        · obtain ⟨u, hu, v, hv, rfl⟩ := key _ _ h1
          rw [hm _ _ _ hv, map_add]; have := hq u hu; omega
        · obtain ⟨u, hu, v, hv, rfl⟩ := key _ _ h1
          rw [hm _ _ _ hu, map_add]; have := hq' v hv; omega
      · obtain ⟨u, hu, v, hv, rfl⟩ := key _ _ h1
        rw [map_add]; have := hq u hu; have := hq' v hv; omega
  | single i n =>
    induction n generalizing a with
    | zero => rw [Finsupp.single_zero]; exact ⟨0, by rw [add_zero]; exact sh_C σ b a, by simp⟩
    | succ n ih =>
      obtain ⟨q, h, hq⟩ := ih a
      refine ⟨q * .X i + .C (b i) * (.monomial (Finsupp.single i n) (σ a) + q), ?_, ?_⟩
      · have e (x : K) : MvPolynomial.monomial (Finsupp.single i (n + 1)) x = MvPolynomial.monomial (Finsupp.single i n) x * .X i := by
          rw [MvPolynomial.X, MvPolynomial.monomial_mul, mul_one, Finsupp.single_add]
        rw [e, e, map_mul, h, sh_X]; ring
      · intro μ hμ
        rw [Finsupp.degree_single] at hq ⊢
        rcases Finset.mem_union.1 (MvPolynomial.support_add hμ) with h1 | h1
        · rw [MvPolynomial.support_mul_X] at h1
          obtain ⟨u, hu, rfl⟩ := Finset.mem_map.1 h1
          have := hq u hu
          simp only [addRightEmbedding_apply, map_add, Finsupp.degree_single]; omega
        · have h2 : μ ∈ (MvPolynomial.monomial (Finsupp.single i n) (σ a) + q).support := by
            rw [MvPolynomial.mem_support_iff, MvPolynomial.coeff_C_mul] at h1
            exact MvPolynomial.mem_support_iff.2 (right_ne_zero_of_mul h1)
          rcases Finset.mem_union.1 (MvPolynomial.support_add h2) with h3 | h3
          · rw [Finset.mem_singleton.1 (MvPolynomial.support_monomial_subset h3), Finsupp.degree_single]; omega
          · have := hq μ h3; omega

/-- The coefficients of the highest degree are only changed by `σ`. -/
theorem coeff_sh {p : MvPolynomial ℕ K} {D : ℕ} (hp : ∀ μ ∈ p.support, μ.degree ≤ D) {m : ℕ →₀ ℕ} (hm : D ≤ m.degree) :
    (sh σ b p).coeff m = σ (p.coeff m) := by
  classical
  conv_lhs => rw [p.as_sum, map_sum, MvPolynomial.coeff_sum]
  rw [Finset.sum_eq_single m]
  · obtain ⟨q, h, hq⟩ := sh_monomial σ b m (p.coeff m)
    rw [h, MvPolynomial.coeff_add, MvPolynomial.coeff_monomial, if_pos rfl, add_eq_left]
    by_contra h1; exact lt_irrefl _ (hq m (MvPolynomial.mem_support_iff.2 h1))
  · intro μ hμ hne
    obtain ⟨q, h, hq⟩ := sh_monomial σ b μ (p.coeff μ)
    rw [h, MvPolynomial.coeff_add, MvPolynomial.coeff_monomial, if_neg (Ne.symm hne), zero_add]
    by_contra h1
    have := hq m (MvPolynomial.mem_support_iff.2 h1)
    have := hp μ hμ; omega
  · intro h; rw [MvPolynomial.notMem_support_iff.1 h]; simp

theorem pderiv_sh (i : ℕ) (p : MvPolynomial ℕ K) : MvPolynomial.pderiv i (sh σ b p) = sh σ b (MvPolynomial.pderiv i p) := by
  classical
  induction p using MvPolynomial.induction_on with
  | C a => simp
  | add p q hp hq => simp only [map_add, hp, hq]
  | mul_X p j hp =>
    simp only [map_mul, Derivation.leibniz, hp, sh_X, map_add, MvPolynomial.pderiv_X, MvPolynomial.pderiv_C, smul_eq_mul, add_zero]
    congr 2
    by_cases h : i = j
    · subst h; simp
    · simp [Pi.single_apply, h]

theorem coeff_zero_sh (p : MvPolynomial ℕ K) : (sh σ b p).coeff 0 = MvPolynomial.eval₂ σ b p := by
  induction p using MvPolynomial.induction_on with
  | C a => simp
  | add p q hp hq => simp only [map_add, MvPolynomial.coeff_add, hp, hq, MvPolynomial.eval₂_add]
  | mul_X p j hp =>
    rw [map_mul, MvPolynomial.eval₂_mul, ← hp, sh_X, MvPolynomial.eval₂_X]
    change MvPolynomial.constantCoeff _ = MvPolynomial.constantCoeff _ * _
    simp

/-- The property of the shifts `b i`: they are linearly independent over the constants modulo the differences. -/
def Indep : Prop := ∀ (s : Finset ℕ) (c : ℕ → K) (ρ : K), (∀ i ∈ s, σ (c i) = c i) → σ ρ + ∑ i ∈ s, c i * b i = ρ → ∀ i ∈ s, c i = 0

theorem semi_invariant (hb : Indep σ b) (D : ℕ) : ∀ (p : MvPolynomial ℕ K) (h : K), (∀ μ ∈ p.support, μ.degree ≤ D) → sh σ b p = .C h * p → ∃ r, p = .C r := by
  classical
  induction D with
  | zero =>
    intro p _ hp _
    refine ⟨p.coeff 0, MvPolynomial.ext _ _ fun m => ?_⟩
    rw [MvPolynomial.coeff_C]
    split_ifs with h
    · rw [h]
    · by_contra h1
      exact h ((Finsupp.degree_eq_zero_iff m).1 (Nat.le_zero.1 (hp m (MvPolynomial.mem_support_iff.2 h1))))
  | succ D ih =>
    intro p h hp hs
    have h1 (i : ℕ) : ∃ c, MvPolynomial.pderiv i p = .C c := by
      refine ih _ h (fun μ hμ => ?_) (by rw [← pderiv_sh, hs, MvPolynomial.pderiv_C_mul])
      rw [MvPolynomial.mem_support_iff, MvPolynomial.coeff_pderiv] at hμ
      have := hp _ (MvPolynomial.mem_support_iff.2 (left_ne_zero_of_mul hμ))
      rw [map_add, Finsupp.degree_single] at this; omega
    choose c hc using h1
    have h2 (i : ℕ) : p.coeff (Finsupp.single i 1) = c i := by
      have := congrArg (fun p : MvPolynomial ℕ K => p.coeff 0) (hc i)
      rwa [MvPolynomial.coeff_pderiv, MvPolynomial.coeff_zero_C, zero_add, Finsupp.coe_zero, Pi.zero_apply, Nat.cast_zero, zero_add, mul_one] at this
    have h3 (m : ℕ →₀ ℕ) (hm : m ≠ 0) (hm' : ∀ i, m ≠ Finsupp.single i 1) : p.coeff m = 0 := by
      obtain ⟨i, hi⟩ := Finsupp.ne_iff.1 hm
      have hi : m i ≠ 0 := hi
      have e : m - Finsupp.single i 1 + Finsupp.single i 1 = m := tsub_add_cancel_of_le (Finsupp.single_le_iff.2 (Nat.one_le_iff_ne_zero.2 hi))
      have := congrArg (fun p : MvPolynomial ℕ K => p.coeff (m - Finsupp.single i 1)) (hc i)
      rw [MvPolynomial.coeff_pderiv, e, MvPolynomial.coeff_C, if_neg fun h => hm' i (by rw [← e, h, zero_add])] at this
      refine (mul_eq_zero.1 this).resolve_right ?_
      exact Nat.cast_add_one_ne_zero _
    have h4 : p = .C (p.coeff 0) + ∑ i ∈ p.vars, .C (c i) * .X i := by
      refine MvPolynomial.ext _ _ fun m => ?_
      rw [MvPolynomial.coeff_add, MvPolynomial.coeff_sum, MvPolynomial.coeff_C]
      simp only [MvPolynomial.coeff_C_mul, MvPolynomial.coeff_X]
      by_cases hm : m = 0
      · subst hm
        rw [if_pos rfl, Finset.sum_eq_zero, add_zero]
        intro i _; rw [if_neg, mul_zero]
        intro h; exact one_ne_zero (Finsupp.single_eq_zero.1 h.symm)
      · rw [if_neg hm, zero_add]
        by_cases hm' : ∃ i, m = Finsupp.single i 1
        · obtain ⟨i, rfl⟩ := hm'
          rw [h2]
          by_cases hi : i ∈ p.vars
          · rw [Finset.sum_eq_single i]
            · simp
            · intro j _ hj; rw [if_neg, mul_zero]; intro h; exact hj ((Finsupp.single_left_inj one_ne_zero).1 h.symm)
            · exact fun h => absurd hi h
          · have h5 : c i = 0 := by
              have h6 := hc i
              rw [MvPolynomial.pderiv_eq_zero_of_notMem_vars hi] at h6
              exact (MvPolynomial.C_eq_zero.1 h6.symm)
            rw [h5, Finset.sum_eq_zero]
            intro j hj; rw [if_neg, mul_zero]; intro h
            exact hi ((Finsupp.single_left_inj one_ne_zero).1 h.symm ▸ hj)
        · rw [h3 m hm fun i h => hm' ⟨i, h⟩, Finset.sum_eq_zero]
          intro j hj; rw [if_neg, mul_zero]; intro h; exact hm' ⟨j, h⟩
    have h5 (i : ℕ) : σ (c i) = h * c i := by
      have := congrArg (MvPolynomial.pderiv i) hs
      rw [pderiv_sh, MvPolynomial.pderiv_C_mul, hc, sh_C, ← map_mul] at this
      exact MvPolynomial.C_injective _ _ this
    have h6 : σ (p.coeff 0) + ∑ i ∈ p.vars, σ (c i) * b i = h * p.coeff 0 := by
      have h7 := congrArg (fun p : MvPolynomial ℕ K => p.coeff 0) hs
      rw [coeff_zero_sh, MvPolynomial.coeff_C_mul] at h7
      rw [← h7]
      conv_rhs => rw [h4]
      simp [MvPolynomial.eval₂_sum]
    by_cases h7 : ∀ i, c i = 0
    · refine ⟨p.coeff 0, ?_⟩
      conv_lhs => rw [h4]
      simp [h7]
    · push Not at h7
      obtain ⟨j, hj⟩ := h7
      have hh : h ≠ 0 := by
        rintro rfl; have := h5 j; rw [zero_mul, map_eq_zero] at this; exact hj this
      have h8 := hb p.vars (fun i => c i / c j) (p.coeff 0 / c j) (fun i _ => by rw [map_div₀, h5, h5, mul_div_mul_left _ _ hh]) (by
        have e : ∀ i, c i / c j * b i = σ (c i) * b i / σ (c j) := fun i => by rw [h5, h5]; field_simp
        simp only [e]
        rw [map_div₀, ← Finset.sum_div, ← add_div, h6, h5, mul_div_mul_left _ _ hh])
      have hjv : j ∈ p.vars := by
        by_contra hjv
        have h6 := hc j
        rw [MvPolynomial.pderiv_eq_zero_of_notMem_vars hjv] at h6
        exact hj (MvPolynomial.C_eq_zero.1 h6.symm)
      have := h8 j hjv
      rw [div_self hj] at this; exact absurd this one_ne_zero

/-- The substitution `X i ↦ X i + b i`, `Y ↦ z Y`. -/
noncomputable def sH : (MvPolynomial ℕ K)[X] →+* (MvPolynomial ℕ K)[X] := Polynomial.eval₂RingHom (Polynomial.C.comp (sh σ b)) (C (.C z) * X)

theorem coeff_sH (P : (MvPolynomial ℕ K)[X]) (e : ℕ) : (sH σ b z P).coeff e = .C (z ^ e) * sh σ b (P.coeff e) := by
  induction P using Polynomial.induction_on' with
  | add p q hp hq => simp only [map_add, coeff_add, hp, hq, mul_add]
  | monomial n a =>
    rw [sH, coe_eval₂RingHom, eval₂_monomial, mul_pow, ← C_pow, RingHom.comp_apply, ← mul_assoc, ← C_mul, coeff_C_mul_X_pow]
    by_cases h : e = n
    · subst h; rw [if_pos rfl, Polynomial.coeff_monomial_same, mul_comm, map_pow]
    · rw [if_neg h, Polynomial.coeff_monomial_of_ne _ h, map_zero, mul_zero]

/-- The combination of both: an ideal that is stable under the substitution and is not zero contains a power of `Y`. -/
theorem exists_pow (hz0 : z ≠ 0) (hb : Indep σ b) (hz : ∀ r : K, r ≠ 0 → ∀ k l : ℕ, z ^ k * σ r = z ^ l * r → k = l)
    (I : Ideal (MvPolynomial ℕ K)[X]) (hI : ∀ P ∈ I, sH σ b z P ∈ I) (hne : I ≠ ⊥) : ∃ e : ℕ, (X : (MvPolynomial ℕ K)[X]) ^ e ∈ I := by
  classical
  let F (D : ℕ) (P : (MvPolynomial ℕ K)[X]) : Prop := ∀ e, ∀ μ ∈ (P.coeff e).support, μ.degree ≤ D
  have hF : ∃ D, ∃ P ∈ I, P ≠ 0 ∧ F D P := by
    obtain ⟨P, hP, h0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hne
    refine ⟨P.support.sup fun e => (P.coeff e).totalDegree, P, hP, h0, fun e μ hμ => ?_⟩
    have h1 : e ∈ P.support := by
      rw [Polynomial.mem_support_iff]; intro h; rw [h] at hμ; simp at hμ
    refine le_trans ?_ (Finset.le_sup (f := fun e => (P.coeff e).totalDegree) h1)
    exact MvPolynomial.le_totalDegree hμ
  obtain ⟨hD, hmin⟩ := And.intro (Nat.find_spec hF) (fun D h => Nat.find_min hF (m := D) h)
  set D := Nat.find hF
  let top (P : (MvPolynomial ℕ K)[X]) : Finset (ℕ × (ℕ →₀ ℕ)) := P.support.biUnion fun e => ((P.coeff e).support.filter fun μ => μ.degree = D).map ⟨fun μ => (e, μ), fun _ _ h => (Prod.mk.inj h).2⟩
  have mem_top (P e μ) : (e, μ) ∈ top P ↔ (P.coeff e).coeff μ ≠ 0 ∧ μ.degree = D := by
    constructor
    · intro h
      obtain ⟨e', -, h⟩ := Finset.mem_biUnion.1 h
      obtain ⟨μ', h1, h'⟩ := Finset.mem_map.1 h
      obtain ⟨rfl, rfl⟩ := Prod.mk.inj h'
      obtain ⟨h1, h2⟩ := Finset.mem_filter.1 h1
      exact ⟨MvPolynomial.mem_support_iff.1 h1, h2⟩
    · rintro ⟨h, h'⟩
      exact Finset.mem_biUnion.2 ⟨e, Polynomial.mem_support_iff.2 fun h0 => h (by rw [h0]; simp), Finset.mem_map.2 ⟨μ, Finset.mem_filter.2 ⟨MvPolynomial.mem_support_iff.2 h, h'⟩, rfl⟩⟩
  have hN : ∃ n, ∃ P ∈ I, P ≠ 0 ∧ F D P ∧ (top P).card = n := by
    obtain ⟨P, h1, h2, h3⟩ := hD; exact ⟨_, P, h1, h2, h3, rfl⟩
  obtain ⟨hn, hmin'⟩ := And.intro (Nat.find_spec hN) (fun n h => Nat.find_min hN (m := n) h)
  set n := Nat.find hN
  obtain ⟨P, hP, h0, hPD, hcard⟩ := hn
  have hnon : (top P).Nonempty := by
    by_contra h
    rw [Finset.not_nonempty_iff_eq_empty] at h
    rcases Nat.eq_zero_or_pos D with hD0 | hD0
    · apply h0
      ext e μ
      by_contra h1
      have h2 := hPD e μ (MvPolynomial.mem_support_iff.2 h1)
      have := (mem_top P e μ).2 ⟨h1, by omega⟩
      rw [h] at this; simp at this
    · refine hmin (D - 1) (by omega) ⟨P, hP, h0, fun e μ hμ => ?_⟩
      have h1 := hPD e μ hμ
      have h2 : μ.degree ≠ D := fun h3 => by
        have := (mem_top P e μ).2 ⟨MvPolynomial.mem_support_iff.1 hμ, h3⟩
        rw [h] at this; simp at this
      omega
  obtain ⟨⟨e, m⟩, hm⟩ := hnon
  obtain ⟨ha, hmD⟩ := (mem_top _ _ _).1 hm
  set a := (P.coeff e).coeff m
  have hcoeff (e' μ) (hμ : D ≤ μ.degree) : ((sH σ b z P).coeff e').coeff μ = z ^ e' * σ ((P.coeff e').coeff μ) := by
    rw [coeff_sH, MvPolynomial.coeff_C_mul, coeff_sh σ b (hPD e') hμ]
  have key : C (.C a) * sH σ b z P = C (.C (z ^ e * σ a)) * P := by
    rw [← sub_eq_zero]
    by_contra h1
    set Q := C (.C a) * sH σ b z P - C (.C (z ^ e * σ a)) * P with hQ
    have hQI : Q ∈ I := I.sub_mem (I.mul_mem_left _ (hI P hP)) (I.mul_mem_left _ hP)
    have hQc (e' μ) (hμ : D ≤ μ.degree) : (Q.coeff e').coeff μ = a * (z ^ e' * σ ((P.coeff e').coeff μ)) - z ^ e * σ a * (P.coeff e').coeff μ := by
      rw [hQ, coeff_sub, coeff_C_mul, coeff_C_mul, MvPolynomial.coeff_sub, MvPolynomial.coeff_C_mul, MvPolynomial.coeff_C_mul, hcoeff _ _ hμ]
    have h0' (e' μ) (hμ : D < μ.degree) : (P.coeff e').coeff μ = 0 := by
      by_contra h; have := hPD e' μ (MvPolynomial.mem_support_iff.2 h); omega
    refine hmin' (top Q).card ?_ ⟨Q, hQI, h1, fun e' μ hμ => ?_, rfl⟩
    · rw [← hcard]
      refine Finset.card_lt_card (Finset.ssubset_iff_of_subset ?_ |>.2 ⟨(e, m), hm, fun h => ?_⟩)
      · rintro ⟨e', μ⟩ h
        obtain ⟨h, hμ⟩ := (mem_top _ _ _).1 h
        refine (mem_top _ _ _).2 ⟨fun h2 => h ?_, hμ⟩
        rw [hQc _ _ hμ.ge, h2]; simp
      · refine ((mem_top _ _ _).1 h).1 ?_
        rw [hQc _ _ hmD.ge]; change a * (z ^ e * σ a) - z ^ e * σ a * a = 0; ring
    · by_contra h
      refine MvPolynomial.mem_support_iff.1 hμ ?_
      rw [hQc _ _ (by omega), h0' _ _ (by omega)]; simp
  have hconst (e' : ℕ) : ∃ r, P.coeff e' = .C r := by
    refine semi_invariant σ b hb D _ ((a * z ^ e')⁻¹ * (z ^ e * σ a)) (hPD e') ?_
    have h1 := congrArg (fun p : (MvPolynomial ℕ K)[X] => p.coeff e') key
    simp only [coeff_C_mul, coeff_sH] at h1
    have h2 : a * z ^ e' ≠ 0 := mul_ne_zero ha (pow_ne_zero _ hz0)
    rw [← mul_assoc, ← map_mul] at h1
    rw [map_mul, mul_assoc, ← h1, ← mul_assoc, ← map_mul, inv_mul_cancel₀ h2, map_one, one_mul]
  choose r hr using hconst
  have hrel (e' : ℕ) : a * (z ^ e' * σ (r e')) = z ^ e * σ a * r e' := by
    have h1 := congrArg (fun p : (MvPolynomial ℕ K)[X] => p.coeff e') key
    simp only [coeff_C_mul, coeff_sH, hr, sh_C, ← map_mul] at h1
    exact MvPolynomial.C_injective _ _ h1
  have hre : r e ≠ 0 := by
    intro h; apply ha; change (P.coeff e).coeff m = 0; rw [hr, h]; simp
  have hzero (e' : ℕ) (he : e' ≠ e) : r e' = 0 := by
    by_contra h
    refine he (hz (r e' / a) (div_ne_zero h ha) e' e ?_)
    have hsa : σ a ≠ 0 := (map_ne_zero σ).2 ha
    rw [map_div₀, mul_div_assoc', div_eq_iff hsa]
    have := hrel e'
    field_simp
    linear_combination this
  have hP' : P = C (.C (r e)) * X ^ e := by
    refine Polynomial.ext fun e' => ?_
    rw [coeff_C_mul_X_pow, hr]
    split_ifs with h
    · rw [h]
    · rw [hzero e' h, map_zero]
  refine ⟨e, ?_⟩
  have := I.mul_mem_left (C (.C (r e)⁻¹)) hP
  rwa [hP', ← mul_assoc, ← C_mul, ← map_mul, inv_mul_cancel₀ hre, map_one, C_1, one_mul] at this

end abstract

section rational

/-- The shift `p(z) ↦ p(z + 1)` of polynomials. -/
noncomputable def T : ℂ[X] →+* ℂ[X] := compRingHom (X + 1)

theorem eval_T (p : ℂ[X]) (a : ℂ) : (T p).eval a = p.eval (a + 1) := by simp [T, eval_comp]

theorem natDegree_T (p : ℂ[X]) : (T p).natDegree = p.natDegree := by
  have : (X + 1 : ℂ[X]) = X + C 1 := by simp
  rw [T, coe_compRingHom_apply, natDegree_comp, this, natDegree_X_add_C, mul_one]

theorem T_injective : Function.Injective T := by
  rw [injective_iff_map_eq_zero]
  intro p h
  refine Polynomial.funext fun a => ?_
  have := eval_T p (a - 1)
  rw [h, eval_zero, sub_add_cancel] at this
  rw [← this, eval_zero]

/-- A difference `r - r(z + 1)` with poles only at `0` comes from a polynomial `r`. -/
theorem natDegree_eq_zero {p q u : ℂ[X]} (hq : q ≠ 0) (hpq : IsCoprime p q) {N : ℕ} (h : X ^ N * (p * T q - T p * q) = u * (q * T q)) : q.natDegree = 0 := by
  by_contra h0
  have hcop (a : ℂ) (ha : q.eval a = 0) : p.eval a ≠ 0 := by
    obtain ⟨s, t, e⟩ := hpq
    intro hp
    have := congrArg (eval a) e
    simp [ha, hp] at this
  obtain ⟨a0, ha0⟩ := IsAlgClosed.exists_root q fun h => h0 (natDegree_eq_of_degree_eq_some h)
  have mem (a : ℂ) : a ∈ q.roots.toFinset ↔ q.eval a = 0 := by simp [hq]
  have hne : q.roots.toFinset.Nonempty := ⟨a0, (mem a0).2 ha0⟩
  obtain ⟨a, ha, hmax⟩ := Finset.exists_max_image _ Complex.re hne
  obtain ⟨b, hb, hmin⟩ := Finset.exists_min_image _ Complex.re hne
  have ha1 : q.eval (a + 1) ≠ 0 := fun h => by
    have := hmax _ ((mem _).2 h); simp at this; linarith
  have hb1 : q.eval (b - 1) ≠ 0 := fun h => by
    have := hmin _ ((mem _).2 h); simp at this; linarith
  have h1 := congrArg (eval a) h
  have h2 := congrArg (eval (b - 1)) h
  simp only [eval_mul, eval_pow, eval_X, eval_sub, eval_T, (mem a).1 ha, sub_add_cancel, (mem b).1 hb, mul_zero, zero_mul, sub_zero, zero_sub, mul_neg, neg_eq_zero, mul_eq_zero] at h1 h2
  have h3 : a = 0 := by
    rcases h1 with h1 | h1 | h1
    · exact eq_zero_of_pow_eq_zero h1
    · exact absurd h1 (hcop a ((mem a).1 ha))
    · exact absurd h1 ha1
  have h4 : b - 1 = 0 := by
    rcases h2 with h1 | h1 | h1
    · exact eq_zero_of_pow_eq_zero h1
    · exact absurd h1 (hcop b ((mem b).1 hb))
    · exact absurd h1 hb1
  have h5 := hmin a ha
  rw [sub_eq_zero.1 h4, h3] at h5
  simp at h5; linarith

theorem const_of_T {p : ℂ[X]} (h : T p = p) : p = C (p.eval 0) := by
  have h1 (n : ℕ) : p.eval (n : ℂ) = p.eval 0 := by
    induction n with
    | zero => simp
    | succ n ih => rw [Nat.cast_succ, ← eval_T, h, ih]
  refine eq_of_infinite_eval_eq _ _ ((Set.infinite_range_of_injective (Nat.cast_injective (R := ℂ))).mono ?_)
  rintro _ ⟨n, rfl⟩
  simp [h1]

/-- The field of rational functions. -/
abbrev K := FractionRing ℂ[X]

/-- The shift of rational functions. -/
noncomputable def sig : K →+* K := IsFractionRing.map T_injective

theorem sig_alg (p : ℂ[X]) : sig (algebraMap ℂ[X] K p) = algebraMap ℂ[X] K (T p) := by
  rw [sig, IsFractionRing.map]; exact IsLocalization.map_eq _ _

theorem alg_inj {p q : ℂ[X]} (h : algebraMap ℂ[X] K p = algebraMap ℂ[X] K q) : p = q := IsFractionRing.injective _ _ h

theorem exists_frac (r : K) : ∃ p q : ℂ[X], q ≠ 0 ∧ IsCoprime p q ∧ r * algebraMap ℂ[X] K q = algebraMap ℂ[X] K p := by
  obtain ⟨p, q, h, e⟩ := IsFractionRing.exists_reduced_fraction (A := ℂ[X]) r
  exact ⟨p, q, nonZeroDivisors.ne_zero q.2, h.isCoprime, by rw [← e]; exact IsLocalization.mk'_spec' K p q ▸ (mul_comm _ _)⟩

/-- If `r - r(z + 1)` has poles only at `0`, then `r` is a polynomial. -/
theorem exists_poly {r : K} {N : ℕ} {u : ℂ[X]} (h : algebraMap ℂ[X] K (X ^ N) * (r - sig r) = algebraMap ℂ[X] K u) : ∃ p, r = algebraMap ℂ[X] K p := by
  obtain ⟨p, q, hq, hpq, e⟩ := exists_frac r
  have e' := congrArg sig e
  rw [map_mul, sig_alg, sig_alg] at e'
  have h1 : q.natDegree = 0 := by
    refine natDegree_eq_zero hq hpq (N := N) (u := u) (alg_inj ?_)
    rw [map_mul, map_sub, map_mul, map_mul, map_mul, map_mul, ← h, ← e, ← e']; ring
  obtain ⟨c, rfl⟩ : ∃ c, q = C c := ⟨_, eq_C_of_natDegree_eq_zero h1⟩
  have hc : c ≠ 0 := fun h => hq (by rw [h, C_0])
  refine ⟨p * C c⁻¹, ?_⟩
  rw [map_mul, ← e, mul_assoc, ← map_mul, ← C_mul, mul_inv_cancel₀ hc, C_1, map_one, mul_one]

theorem exists_const {r : K} (h : sig r = r) : ∃ c : ℂ, r = algebraMap ℂ[X] K (C c) := by
  obtain ⟨p, rfl⟩ := exists_poly (r := r) (N := 0) (u := 0) (by rw [h, sub_self, mul_zero, map_zero])
  rw [sig_alg] at h
  exact ⟨_, congrArg _ (const_of_T (alg_inj h))⟩

/-- The shifts of the derivatives of the digamma function, i.e. the derivatives of `1 / z`. -/
noncomputable def bb (i : ℕ) : K := algebraMap ℂ[X] K (C ((-1) ^ i * (i.factorial : ℂ))) / algebraMap ℂ[X] K X ^ (i + 1)

theorem X_ne : algebraMap ℂ[X] K X ≠ 0 := fun h => X_ne_zero (alg_inj (h.trans (map_zero _).symm))

theorem indep_bb : Indep sig bb := by
  classical
  intro s c ρ hc h
  choose! γ hγ using fun i hi => exists_const (hc i hi)
  set N := s.sup id + 1
  have hN (i) (hi : i ∈ s) : i + 1 ≤ N := Nat.succ_le_succ (Finset.le_sup (f := id) hi)
  let u : ℂ[X] := ∑ i ∈ s, C (γ i * ((-1) ^ i * (i.factorial : ℂ))) * X ^ (N - (i + 1))
  have hu : algebraMap ℂ[X] K (X ^ N) * (ρ - sig ρ) = algebraMap ℂ[X] K u := by
    have h1 : ρ - sig ρ = ∑ i ∈ s, c i * bb i := by linear_combination -h
    rw [h1, Finset.mul_sum, map_sum]
    refine Finset.sum_congr rfl fun i hi => ?_
    have h2 : (X : ℂ[X]) ^ N = X ^ (N - (i + 1)) * X ^ (i + 1) := by rw [← pow_add, Nat.sub_add_cancel (hN i hi)]
    have := X_ne
    conv_lhs => rw [hγ i hi]
    rw [bb, h2, C_mul]
    simp only [map_mul, map_pow]
    field_simp
  obtain ⟨p, rfl⟩ := exists_poly hu
  have hd : (X : ℂ[X]) ^ N ∣ u := ⟨p - T p, alg_inj (by rw [← hu, sig_alg, map_mul, map_sub])⟩
  rw [X_pow_dvd_iff] at hd
  intro i hi
  have h1 := hd (N - (i + 1)) (by have := hN i hi; omega)
  simp only [u, finsetSum_coeff, coeff_C_mul_X_pow] at h1
  rw [Finset.sum_eq_single i (fun j hj hne => if_neg (by have := hN i hi; have := hN j hj; omega)) (fun h => absurd hi h), if_pos rfl] at h1
  have h2 : γ i = 0 := (mul_eq_zero.1 h1).resolve_right (mul_ne_zero (pow_ne_zero _ (by norm_num)) (Nat.cast_ne_zero.2 (Nat.factorial_ne_zero i)))
  rw [hγ i hi, h2, C_0, map_zero]

theorem pow_eq {r : K} (hr : r ≠ 0) (k l : ℕ) (h : algebraMap ℂ[X] K X ^ k * sig r = algebraMap ℂ[X] K X ^ l * r) : k = l := by
  obtain ⟨p, q, hq, -, e⟩ := exists_frac r
  have e' := congrArg sig e
  rw [map_mul, sig_alg, sig_alg] at e'
  have hp : p ≠ 0 := by
    rintro rfl; rw [map_zero] at e
    exact (mul_ne_zero hr fun h => hq (alg_inj (h.trans (map_zero _).symm))) e
  have h1 : X ^ k * T p * q = X ^ l * p * T q := alg_inj (by
    simp only [map_mul, map_pow]; rw [← e, ← e']; linear_combination (algebraMap ℂ[X] K (T q) * algebraMap ℂ[X] K q) * h)
  have hT {p : ℂ[X]} (hp : p ≠ 0) : T p ≠ 0 := fun h => hp (T_injective (h.trans (map_zero _).symm))
  have hX (k : ℕ) : (X : ℂ[X]) ^ k ≠ 0 := pow_ne_zero _ X_ne_zero
  have h2 := congrArg natDegree h1
  rw [natDegree_mul (mul_ne_zero (hX _) (hT hp)) hq, natDegree_mul (hX _) (hT hp), natDegree_mul (mul_ne_zero (hX _) hp) (hT hq), natDegree_mul (hX _) hp,
    natDegree_T, natDegree_T, natDegree_X_pow, natDegree_X_pow] at h2
  omega

end rational

section analytic

/-- The polynomials with `f⁽ⁱ⁾ = f * B i (g, g', …)`, `g = f' / f`. -/
noncomputable def B : ℕ → MvPolynomial ℕ ℂ
  | 0 => 1
  | i + 1 => .X 0 * B i + MvPolynomial.mkDerivation ℂ (fun j => .X (j + 1)) (B i)

theorem analytic_iter {g : ℂ → ℂ} {U : Set ℂ} (hU : IsOpen U) (hg : DifferentiableOn ℂ g U) (i : ℕ) : DifferentiableOn ℂ (iteratedDeriv i g) U := by
  induction i with
  | zero => rwa [iteratedDeriv_zero]
  | succ i ih => rw [iteratedDeriv_succ]; exact ih.deriv hU

theorem hasDerivAt_eval {g : ℂ → ℂ} {U : Set ℂ} (hU : IsOpen U) (hg : DifferentiableOn ℂ g U) (Q : MvPolynomial ℕ ℂ) {z : ℂ} (hz : z ∈ U) :
    HasDerivAt (fun z => MvPolynomial.eval (fun j => iteratedDeriv j g z) Q)
      (MvPolynomial.eval (fun j => iteratedDeriv j g z) (MvPolynomial.mkDerivation ℂ (fun j => .X (j + 1)) Q)) z := by
  induction Q using MvPolynomial.induction_on with
  | C a => simpa using hasDerivAt_const z a
  | add p q hp hq => simp only [map_add]; exact hp.add hq
  | mul_X p j hp =>
    have h1 : HasDerivAt (iteratedDeriv j g) (iteratedDeriv (j + 1) g z) z := by
      rw [iteratedDeriv_succ]; exact ((analytic_iter hU hg j).differentiableAt (hU.mem_nhds hz)).hasDerivAt
    have := hp.mul h1
    simp only [map_mul, MvPolynomial.eval_X, Derivation.leibniz, MvPolynomial.mkDerivation_X, smul_eq_mul, map_add]
    convert this using 1
    ring

theorem iteratedDeriv_eq {f : ℂ → ℂ} {U : Set ℂ} (hU : IsOpen U) (hf : DifferentiableOn ℂ f U) (h0 : ∀ z ∈ U, f z ≠ 0) (i : ℕ) :
    ∀ z ∈ U, iteratedDeriv i f z = f z * MvPolynomial.eval (fun j => iteratedDeriv j (fun z => deriv f z / f z) z) (B i) := by
  have hg : DifferentiableOn ℂ (fun z => deriv f z / f z) U := (hf.deriv hU).div hf h0
  induction i with
  | zero => intro z _; simp [B]
  | succ i ih =>
    intro z hz
    have h1 : iteratedDeriv i f =ᶠ[nhds z] fun z => f z * MvPolynomial.eval (fun j => iteratedDeriv j (fun z => deriv f z / f z) z) (B i) := by
      filter_upwards [hU.mem_nhds hz] with w hw using ih w hw
    have h2 := ((hf.differentiableAt (hU.mem_nhds hz)).hasDerivAt.mul (hasDerivAt_eval hU hg (B i) hz)).deriv
    rw [iteratedDeriv_succ, h1.deriv_eq]
    refine h2.trans ?_
    have h3 := h0 z hz
    rw [B, map_add, map_mul, MvPolynomial.eval_X, iteratedDeriv_zero]
    field_simp

theorem iteratedDeriv_polynomial (p : ℂ[X]) (k : ℕ) (z : ℂ) : iteratedDeriv k (fun z => p.eval z) z = (derivative^[k] p).eval z := by
  induction k generalizing z with
  | zero => simp
  | succ k ih =>
    rw [iteratedDeriv_succ, funext ih, Polynomial.deriv, Function.iterate_succ_apply']

/-- The change of variables from `Γ, Γ', …` to `Γ, ψ, ψ', …`. -/
noncomputable def phi : MvPolynomial ℕ ℂ[X] →+* (MvPolynomial ℕ ℂ[X])[X] :=
  MvPolynomial.eval₂Hom (Polynomial.C.comp MvPolynomial.C) fun i => Polynomial.C (MvPolynomial.map Polynomial.C (B i)) * X

theorem phi_ne_zero {P : MvPolynomial ℕ ℂ[X]} (hP : P ≠ 0) : phi P ≠ 0 := by
  classical
  have h1 : P * .X 0 ≠ 0 := mul_ne_zero hP (MvPolynomial.X_ne_zero 0)
  obtain ⟨z, hz⟩ : ∃ z : ℂ, MvPolynomial.map (evalRingHom z) (P * .X 0) ≠ 0 := by
    obtain ⟨m, hm⟩ := MvPolynomial.ne_zero_iff.1 h1
    obtain ⟨z, hz⟩ : ∃ z : ℂ, ((P * .X 0).coeff m).eval z ≠ 0 := by
      by_contra h; push Not at h
      exact hm (Polynomial.funext fun z => by rw [h, eval_zero])
    exact ⟨z, fun h => hz (by have := congrArg (fun p : MvPolynomial ℕ ℂ => p.coeff m) h; rw [MvPolynomial.coeff_map] at this; simpa using this)⟩
  obtain ⟨y, hy⟩ : ∃ y : ℕ → ℂ, MvPolynomial.eval y (MvPolynomial.map (evalRingHom z) (P * .X 0)) ≠ 0 := by
    by_contra h; push Not at h
    exact hz (MvPolynomial.funext fun y => by rw [h, map_zero])
  rw [map_mul, map_mul, MvPolynomial.map_X, MvPolynomial.eval_X] at hy
  have hy0 := right_ne_zero_of_mul hy
  have hyP := left_ne_zero_of_mul hy
  obtain ⟨n, hn⟩ : ∃ n, ∀ i ∈ (MvPolynomial.map (evalRingHom z) P).vars, i < n :=
    ⟨(MvPolynomial.map (evalRingHom z) P).vars.sup id + 1, fun i hi => Nat.lt_succ_of_le (Finset.le_sup (f := id) hi)⟩
  let f : ℂ[X] := ∑ i ∈ Finset.range (n + 1), C (y i / i.factorial) * X ^ i
  have hfi (i : ℕ) (hi : i < n + 1) : iteratedDeriv i (fun z => f.eval z) 0 = y i := by
    have h1 : f.coeff i = y i / i.factorial := by
      simp only [f, finsetSum_coeff, coeff_C_mul_X_pow]
      rw [Finset.sum_eq_single i (fun j _ h => if_neg (Ne.symm h)) (fun h => absurd (Finset.mem_range.2 hi) h), if_pos rfl]
    have hi0 : (i.factorial : ℂ) ≠ 0 := Nat.cast_ne_zero.2 (Nat.factorial_ne_zero i)
    rw [iteratedDeriv_polynomial, ← coeff_zero_eq_eval_zero, coeff_iterate_derivative, zero_add, h1, Nat.descFactorial_self, nsmul_eq_mul, mul_div_cancel₀ _ hi0]
  have hf0 : f.eval 0 = y 0 := by rw [← hfi 0 (Nat.succ_pos _), iteratedDeriv_zero]
  let U : Set ℂ := {z | f.eval z ≠ 0}
  have hU : IsOpen U := isOpen_ne_fun f.continuous continuous_const
  have h0U : (0 : ℂ) ∈ U := by change f.eval 0 ≠ 0; rwa [hf0]
  have key (i : ℕ) (hi : i < n) := (hfi i (by omega)).symm.trans (iteratedDeriv_eq hU f.differentiable.differentiableOn (fun _ h => h) i 0 h0U)
  set x : ℕ → ℂ := fun j => iteratedDeriv j (fun z => deriv (fun z => f.eval z) z / f.eval z) 0
  intro h
  apply hyP
  have h2 : ((phi P).eval₂ (MvPolynomial.eval₂Hom (evalRingHom z) x) (y 0)) = MvPolynomial.eval (fun i => y 0 * MvPolynomial.eval x (B i)) (MvPolynomial.map (evalRingHom z) P) := by
    change (eval₂RingHom _ _).comp phi P = (MvPolynomial.eval _).comp (MvPolynomial.map (evalRingHom z)) P
    congr 1
    refine MvPolynomial.ringHom_ext (fun p => ?_) fun i => ?_
    · simp only [RingHom.comp_apply, phi, MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_C, coe_eval₂RingHom, eval₂_C, MvPolynomial.map_C, MvPolynomial.eval_C]
    · have : ∀ Q : MvPolynomial ℕ ℂ, MvPolynomial.eval₂ (evalRingHom z) x (MvPolynomial.map Polynomial.C Q) = MvPolynomial.eval x Q := by
        intro Q
        rw [MvPolynomial.eval₂_map, MvPolynomial.eval, MvPolynomial.coe_eval₂Hom]
        congr 1
        ext a <;> simp
      simp only [RingHom.comp_apply, phi, MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_X, coe_eval₂RingHom, eval₂_mul, eval₂_C, eval₂_X, this, MvPolynomial.map_X, MvPolynomial.eval_X]
      exact mul_comm _ _
  rw [h, eval₂_zero] at h2
  rw [h2]
  refine MvPolynomial.eval₂Hom_congr' rfl (fun i hi _ => ?_) rfl
  rw [key i (hn i hi), hf0]

end analytic

section gamma

open Filter

/-- The filter of the numbers with large real part. -/
abbrev Fl : Filter ℂ := comap Complex.re atTop

instance : Fl.NeBot := by
  refine comap_neBot fun t ht => ?_
  obtain ⟨x, hx⟩ := Filter.nonempty_of_mem ht
  exact ⟨(x : ℂ), by simpa using hx⟩

theorem ev_re (c : ℝ) : ∀ᶠ z : ℂ in Fl, c < z.re := (eventually_gt_atTop c).comap _

/-- The ring of germs. -/
abbrev A := Germ Fl ℂ

/-- Polynomials as germs. -/
noncomputable def gp : ℂ[X] →+* A := (Germ.coeRingHom Fl).comp (RingHom.pi (f := fun _ : ℂ => ℂ) fun z => evalRingHom z)

theorem gp_apply (p : ℂ[X]) : gp p = ((fun z => p.eval z : ℂ → ℂ) : A) := rfl

theorem eventually_ne {p : ℂ[X]} (hp : p ≠ 0) : ∀ᶠ z in Fl, p.eval z ≠ 0 := by
  classical
  have h : ∀ᶠ z : ℂ in Fl, ∀ a ∈ p.roots.toFinset, a.re < z.re := by
    rw [Filter.eventually_all_finset]; exact fun a _ => ev_re _
  filter_upwards [h] with z hz h0
  exact lt_irrefl _ (hz z (by simp [hp, h0]))

theorem isUnit_gp {p : ℂ[X]} (hp : p ≠ 0) : IsUnit (gp p) := by
  refine IsUnit.of_mul_eq_one (((fun z => (p.eval z)⁻¹ : ℂ → ℂ) : A)) ?_
  rw [gp_apply, ← Germ.coe_mul, ← Germ.coe_one]
  refine Germ.coe_eq.2 ?_
  filter_upwards [eventually_ne hp] with z hz using mul_inv_cancel₀ hz

/-- Rational functions as germs. -/
noncomputable def gr : K →+* A := IsLocalization.lift (M := nonZeroDivisors ℂ[X]) (g := gp) fun y => isUnit_gp (nonZeroDivisors.ne_zero y.2)

theorem gr_alg (p : ℂ[X]) : gr (algebraMap ℂ[X] K p) = gp p := IsLocalization.lift_eq _ _

theorem tendsto_shift : Tendsto (fun z : ℂ => z + 1) Fl Fl := by
  rw [tendsto_comap_iff]
  have : Complex.re ∘ (fun z : ℂ => z + 1) = (fun x => x + 1) ∘ Complex.re := by ext z; simp
  rw [this]
  exact (tendsto_atTop_add_const_right _ 1 tendsto_id).comp tendsto_comap

/-- The shift of germs. -/
def sA : A →+* A where
  toFun f := f.compTendsto _ tendsto_shift
  map_one' := rfl
  map_zero' := rfl
  map_mul' f g := Quotient.inductionOn₂' f g fun _ _ => rfl
  map_add' f g := Quotient.inductionOn₂' f g fun _ _ => rfl

theorem sA_coe (f : ℂ → ℂ) : sA (f : A) = ((fun z => f (z + 1) : ℂ → ℂ) : A) := rfl

/-- The derivatives of the digamma function. -/
noncomputable def psi (i : ℕ) : ℂ → ℂ := iteratedDeriv i fun z => deriv Complex.Gamma z / Complex.Gamma z

/-- The right half-plane. -/
def H : Set ℂ := {z | 0 < z.re}

theorem isOpen_H : IsOpen H := isOpen_lt continuous_const Complex.continuous_re

theorem H_ne {z : ℂ} (hz : z ∈ H) (m : ℕ) : z ≠ -m := by
  rintro rfl
  have h : 0 < (-(m : ℂ)).re := hz
  simp at h; exact absurd h (not_lt.2 (Nat.cast_nonneg m))

theorem diff_Gamma : DifferentiableOn ℂ Complex.Gamma H := fun z hz => (Complex.differentiableAt_Gamma z (H_ne hz)).differentiableWithinAt

theorem psi_shift (i : ℕ) : ∀ z ∈ H, psi i (z + 1) = psi i z + (-1) ^ i * i.factorial / z ^ (i + 1) := by
  have hS {z : ℂ} (hz : z ∈ H) : z + 1 ∈ H := by
    have : 0 < z.re := hz
    change 0 < (z + 1).re; simp; linarith
  have hz0 {z : ℂ} (hz : z ∈ H) : z ≠ 0 := by simpa using H_ne hz 0
  have hG {z : ℂ} (hz : z ∈ H) : Complex.Gamma z ≠ 0 := Complex.Gamma_ne_zero (H_ne hz)
  have hdiff : DifferentiableOn ℂ (fun z => deriv Complex.Gamma z / Complex.Gamma z) H := (diff_Gamma.deriv isOpen_H).div diff_Gamma fun _ h => hG h
  induction i with
  | zero =>
    intro z hz
    have h1 : (fun z => Complex.Gamma (z + 1)) =ᶠ[nhds z] fun z => z * Complex.Gamma z := by
      filter_upwards [isOpen_H.mem_nhds hz] with w hw using Complex.Gamma_add_one w (hz0 hw)
    have h2 := h1.deriv_eq
    rw [deriv_comp_add_const, deriv_fun_mul differentiableAt_fun_id (diff_Gamma.differentiableAt (isOpen_H.mem_nhds hz)), deriv_id''] at h2
    simp only [psi, iteratedDeriv_zero]
    rw [h2, Complex.Gamma_add_one z (hz0 hz)]
    have := hz0 hz; have := hG hz
    simp; field_simp; ring
  | succ i ih =>
    intro z hz
    have h1 : (fun z => psi i (z + 1)) =ᶠ[nhds z] fun z => psi i z + (-1) ^ i * i.factorial / z ^ (i + 1) := by
      filter_upwards [isOpen_H.mem_nhds hz] with w hw using ih w hw
    have h2 := h1.deriv_eq
    have h3 : HasDerivAt (psi i) (psi (i + 1) z) z := by
      rw [psi, psi, iteratedDeriv_succ]; exact ((analytic_iter isOpen_H hdiff i).differentiableAt (isOpen_H.mem_nhds hz)).hasDerivAt
    have h4 : HasDerivAt (fun z : ℂ => (-1) ^ i * (i.factorial : ℂ) / z ^ (i + 1)) ((-1) ^ (i + 1) * ((i + 1).factorial : ℂ) / z ^ (i + 1 + 1)) z := by
      have h5 := ((hasDerivAt_pow (i + 1) z).inv (pow_ne_zero _ (hz0 hz))).const_mul ((-1) ^ i * (i.factorial : ℂ))
      refine h5.congr_deriv ?_
      have := hz0 hz
      rw [Nat.factorial_succ]; push_cast; field_simp; ring
    rw [deriv_comp_add_const, (h3.fun_add h4).deriv] at h2
    rw [← h2, psi, psi, iteratedDeriv_succ]

/-- The value of a polynomial in `Γ, ψ, ψ', …` with rational coefficients as a germ. -/
noncomputable def ev : (MvPolynomial ℕ K)[X] →+* A := eval₂RingHom (MvPolynomial.eval₂Hom gr fun i => (psi i : A)) (Complex.Gamma : A)

theorem ev_sH : sA.comp ev = ev.comp (sH sig bb (algebraMap ℂ[X] K X)) := by
  have hX : gr (algebraMap ℂ[X] K X) = ((fun z => z : ℂ → ℂ) : A) := by rw [gr_alg, gp_apply]; simp
  refine Polynomial.ringHom_ext' (MvPolynomial.ringHom_ext' ?_ fun i => ?_) ?_
  · refine IsLocalization.ringHom_ext (nonZeroDivisors ℂ[X]) (RingHom.ext fun p => ?_)
    simp only [RingHom.comp_apply, ev, sH, coe_eval₂RingHom, eval₂_C, MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_C, sh_C, sig_alg, gr_alg, gp_apply, sA_coe, eval_T]
  · simp only [RingHom.comp_apply, ev, sH, coe_eval₂RingHom, eval₂_C, MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_C, MvPolynomial.eval₂_X, sh_X, MvPolynomial.eval₂_add, sA_coe]
    have h1 : gr (bb i) = ((fun z => (-1) ^ i * (i.factorial : ℂ) / z ^ (i + 1) : ℂ → ℂ) : A) := by
      have h2 : gr (bb i) * gp (X ^ (i + 1)) = gp (C ((-1) ^ i * (i.factorial : ℂ))) := by
        rw [← gr_alg, ← gr_alg, ← map_mul, bb, map_pow, div_mul_cancel₀ _ (pow_ne_zero _ X_ne)]
      refine (isUnit_gp (pow_ne_zero (i + 1) X_ne_zero)).mul_right_cancel (h2.trans ?_)
      rw [gp_apply, gp_apply, ← Germ.coe_mul]
      refine Germ.coe_eq.2 ?_
      filter_upwards [ev_re 0] with z hz
      have : z ≠ 0 := by rintro rfl; simp at hz
      simp; field_simp
    rw [h1, ← Germ.coe_add]
    refine Germ.coe_eq.2 ?_
    filter_upwards [ev_re 0] with z hz using psi_shift i z hz
  · simp only [RingHom.comp_apply, ev, sH, coe_eval₂RingHom, eval₂_X, eval₂_mul, eval₂_C, MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_C, hX, sA_coe]
    rw [← Germ.coe_mul]
    refine Germ.coe_eq.2 ?_
    filter_upwards [ev_re 0] with z hz
    exact Complex.Gamma_add_one z (by rintro rfl; simp at hz)

/-- A version for the points with large real part. -/
theorem holder' (P : MvPolynomial ℕ ℂ[X])
    (h : ∀ᶠ z in Fl, MvPolynomial.eval₂ (evalRingHom z) (fun i => iteratedDeriv i Complex.Gamma z) P = 0) : P = 0 := by
  by_contra hP
  let ι : (MvPolynomial ℕ ℂ[X])[X] →+* (MvPolynomial ℕ K)[X] := mapRingHom (MvPolynomial.map (algebraMap ℂ[X] K))
  have hι : Function.Injective ι := Polynomial.map_injective _ (MvPolynomial.map_injective _ (IsFractionRing.injective _ _))
  have h1 : ι (phi P) ≠ 0 := fun h => phi_ne_zero hP (hι (h.trans (map_zero ι).symm))
  have h2 : ev (ι (phi P)) = ((fun z => MvPolynomial.eval₂ (evalRingHom z) (fun i => iteratedDeriv i Complex.Gamma z) P : ℂ → ℂ) : A) := by
    let w : MvPolynomial ℕ ℂ[X] →+* A := (Germ.coeRingHom Fl).comp (RingHom.pi (f := fun _ : ℂ => ℂ) fun z => MvPolynomial.eval₂Hom (evalRingHom z) fun i => iteratedDeriv i Complex.Gamma z)
    change (ev.comp (ι.comp phi)) P = w P
    congr 1
    refine MvPolynomial.ringHom_ext (fun p => ?_) fun i => ?_
    · simp only [RingHom.comp_apply, phi, MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_C, ι, coe_mapRingHom, map_C, MvPolynomial.map_C, ev, coe_eval₂RingHom, eval₂_C, gr_alg, w]
      rw [gp_apply]
      refine congrArg _ (funext fun z => ?_)
      simp
    · have h3 : ∀ Q : MvPolynomial ℕ ℂ, MvPolynomial.eval₂ gr (fun i => (psi i : A)) (MvPolynomial.map (algebraMap ℂ[X] K) (MvPolynomial.map Polynomial.C Q)) =
          ((fun z => MvPolynomial.eval (fun j => psi j z) Q : ℂ → ℂ) : A) := by
        intro Q
        induction Q using MvPolynomial.induction_on with
        | C a => simp only [MvPolynomial.map_C, MvPolynomial.eval₂_C, gr_alg, gp_apply, eval_C, MvPolynomial.eval_C]
        | add p q hp hq => simp only [map_add, MvPolynomial.eval₂_add, hp, hq]; rfl
        | mul_X p j hp => simp only [map_mul, MvPolynomial.eval₂_mul, hp, MvPolynomial.map_X, MvPolynomial.eval₂_X, MvPolynomial.eval_X]; rfl
      simp only [RingHom.comp_apply, phi, MvPolynomial.coe_eval₂Hom, MvPolynomial.eval₂_X, ι, coe_mapRingHom, Polynomial.map_mul, map_C, map_X, ev, coe_eval₂RingHom, eval₂_mul, eval₂_C, eval₂_X, h3, w]
      refine Germ.coe_eq.2 ?_
      filter_upwards [ev_re 0] with z hz
      have h4 := iteratedDeriv_eq isOpen_H diff_Gamma (fun z hz => Complex.Gamma_ne_zero (H_ne hz)) i z hz
      refine Eq.trans ?_ (h4.symm.trans ?_)
      · exact mul_comm _ _
      · simp
  have h3 : ι (phi P) ∈ RingHom.ker ev := by
    rw [RingHom.mem_ker, h2]; exact Germ.coe_eq.2 h
  obtain ⟨e, he⟩ := exists_pow sig bb (algebraMap ℂ[X] K X) X_ne indep_bb (fun r hr k l h => pow_eq hr k l h) (RingHom.ker ev)
    (fun Q hQ => by
      rw [RingHom.mem_ker] at hQ ⊢
      rw [← RingHom.comp_apply, ← ev_sH, RingHom.comp_apply, hQ, map_zero])
    (fun h => h1 (by rwa [h] at h3))
  rw [RingHom.mem_ker, map_pow, ev, coe_eval₂RingHom, eval₂_X, ← Germ.coe_pow] at he
  have h4 : ∀ᶠ z in Fl, Complex.Gamma z ^ e = 0 := Germ.coe_eq.1 he
  obtain ⟨z, h5, h6⟩ := (h4.and (ev_re 0)).exists
  exact pow_ne_zero e (Complex.Gamma_ne_zero (H_ne (z := z) h6)) h5

/-- Q1995468, **Hölder's theorem** on the Gamma function: there is no nonzero polynomial `P` in `Y 0, Y 1, …` with coefficients in `ℂ[z]` such that
`P(z; Γ(z), Γ'(z), Γ''(z), …) = 0` for all complex numbers `z` different from `0, -1, -2, …`. -/
theorem holder (P : MvPolynomial ℕ ℂ[X]) (hP : P ≠ 0) :
    ¬ ∀ z : ℂ, (∀ m : ℕ, z ≠ -m) → MvPolynomial.eval₂ (evalRingHom z) (fun i => iteratedDeriv i Complex.Gamma z) P = 0 :=
  fun h => hP (holder' P (by filter_upwards [ev_re 0] with z hz using h z (H_ne hz)))

end gamma

end Thousand.Algebra4Holder
