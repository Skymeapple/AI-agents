import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-! # The Buckingham π theorem -/

namespace Thousand.Buckingham

open Finset Matrix

variable {ι J : Type*} [Fintype ι] [Fintype J] [DecidableEq J]

/-- The change of units: the quantity `j` has the dimension `∏ i, (base unit i) ^ D i j`. If the base unit `i` is divided by `t i`, then
the numerical value of the quantity `j` is multiplied by `∏ i, t i ^ D i j`. -/
noncomputable def rescale (D : Matrix ι J ℚ) (t : ι → ℝ) (q : J → ℝ) (j : J) : ℝ := q j * ∏ i, t i ^ (D i j : ℝ)

/-- A relation between positive quantities is dimensionally homogeneous if its truth does not depend on the choice of the units. -/
def Homogeneous (D : Matrix ι J ℚ) (R : (J → ℝ) → Prop) : Prop :=
  ∀ t : ι → ℝ, (∀ i, 0 < t i) → ∀ q : J → ℝ, (∀ j, 0 < q j) → (R (rescale D t q) ↔ R q)

/-- The linear algebra: a maximal system of independent integer solutions of `D p = 0`, with matrices `B`, `C` that express that the
vectors orthogonal to these solutions are combinations of the rows of `D`. -/
theorem exists_exponents [DecidableEq ι] (D : Matrix ι J ℚ) : ∃ P : Fin (Fintype.card J - D.rank) → J → ℤ,
    LinearIndependent ℚ (fun l j => (P l j : ℚ)) ∧ (∀ l, D *ᵥ (fun j => (P l j : ℚ)) = 0) ∧
    ∃ (B : J → Fin (Fintype.card J - D.rank) → ℚ) (C : ι → J → ℚ),
      ∀ j j', (if j = j' then (1 : ℚ) else 0) = (∑ l, B j' l * P l j) + ∑ i, D i j' * C i j := by
  set L := Fintype.card J - D.rank with hL
  have hrk : D.rank ≤ Fintype.card J := D.rank_le_card_width
  have hK : Module.finrank ℚ (LinearMap.ker D.mulVecLin) = L := by
    have := D.mulVecLin.finrank_range_add_finrank_ker
    rw [Module.finrank_fintype_fun_eq_card] at this
    rw [finrank_range_mulVecLin] at this; omega
  let b := Module.finBasisOfFinrankEq ℚ (LinearMap.ker D.mulVecLin) hK
  -- clear the denominators
  let N : Fin L → ℕ := fun l => ∏ j, ((b l : J → ℚ) j).den
  have hN : ∀ l, (N l : ℚ) ≠ 0 := fun l => by
    exact_mod_cast prod_ne_zero_iff.2 fun j _ => ((b l : J → ℚ) j).den_ne_zero
  have hint : ∀ l j, ∃ z : ℤ, (z : ℚ) = N l * (b l : J → ℚ) j := by
    intro l j
    refine ⟨(∏ k ∈ univ.erase j, (((b l : J → ℚ) k).den : ℤ)) * ((b l : J → ℚ) j).num, ?_⟩
    have h1 : (((b l : J → ℚ) j).den : ℚ) * (b l : J → ℚ) j = ((b l : J → ℚ) j).num := Rat.den_mul_eq_num _
    simp only [N]
    rw [← mul_prod_erase univ _ (mem_univ j)]
    push_cast
    rw [← h1]; ring
  choose P hP using hint
  have hPb : ∀ l, (fun j => (P l j : ℚ)) = (N l : ℚ) • (b l : J → ℚ) := fun l => funext fun j => by rw [hP]; rfl
  have hli : LinearIndependent ℚ (fun l j => (P l j : ℚ)) := by
    have h1 : LinearIndependent ℚ (fun l => (b l : J → ℚ)) :=
      b.linearIndependent.map' (Submodule.subtype _) (Submodule.ker_subtype _)
    have h2 := h1.units_smul fun l => Units.mk0 (N l : ℚ) (hN l)
    convert h2 using 1
    funext l; exact hPb l
  have hker : ∀ l, D *ᵥ (fun j => (P l j : ℚ)) = 0 := by
    intro l
    rw [hPb, mulVec_smul, show D *ᵥ (b l : J → ℚ) = 0 from LinearMap.mem_ker.1 (b l).2, smul_zero]
  refine ⟨P, hli, hker, ?_⟩
  -- the values of the exponent vectors on a vector
  let Q : Matrix (Fin L) J ℚ := fun l j => P l j
  have hQr : Q.rank = L := by
    rw [Matrix.rank_eq_finrank_span_row]
    exact (finrank_span_eq_card hli).trans (Fintype.card_fin L)
  have hsurj : Function.Surjective Q.mulVecLin := by
    rw [← LinearMap.range_eq_top]
    refine Submodule.eq_top_of_finrank_eq ?_
    rw [Module.finrank_fintype_fun_eq_card, Fintype.card_fin, finrank_range_mulVecLin, hQr]
  have hrange : LinearMap.range Dᵀ.mulVecLin = LinearMap.ker Q.mulVecLin := by
    refine Submodule.eq_of_le_of_finrank_eq ?_ ?_
    · rintro _ ⟨c, rfl⟩
      rw [LinearMap.mem_ker, mulVecLin_apply, mulVecLin_apply]
      funext l
      rw [Pi.zero_apply]
      change (fun j => (P l j : ℚ)) ⬝ᵥ (Dᵀ *ᵥ c) = 0
      rw [dotProduct_mulVec, vecMul_transpose, hker, zero_dotProduct]
    · have h1 := Q.mulVecLin.finrank_range_add_finrank_ker
      rw [Module.finrank_fintype_fun_eq_card] at h1
      rw [finrank_range_mulVecLin] at h1
      rw [finrank_range_mulVecLin, rank_transpose]; omega
  obtain ⟨g, hg⟩ := Q.mulVecLin.exists_rightInverse_of_surjective (LinearMap.range_eq_top.2 hsurj)
  have hC : ∀ j, ∃ c : ι → ℚ, Dᵀ *ᵥ c = Pi.single j 1 - g (Q *ᵥ Pi.single j 1) := by
    intro j
    have : Pi.single j 1 - g (Q *ᵥ Pi.single j 1) ∈ LinearMap.range Dᵀ.mulVecLin := by
      rw [hrange, LinearMap.mem_ker, map_sub, sub_eq_zero]
      exact (LinearMap.congr_fun hg (Q *ᵥ Pi.single j 1)).symm
    exact this
  choose C hC using hC
  refine ⟨fun j' l => g (Pi.single l 1) j', fun i j => C j i, fun j j' => ?_⟩
  have h1 := congrFun (hC j) j'
  have h2 : g (Q *ᵥ Pi.single j 1) j' = ∑ l, g (Pi.single l 1) j' * (P l j : ℚ) := by
    have : Q *ᵥ Pi.single j 1 = ∑ l, (P l j : ℚ) • (Pi.single l 1 : Fin L → ℚ) := by
      funext l
      rw [Finset.sum_apply]
      simp only [Q, mulVec_single_one, Pi.smul_apply, smul_eq_mul, Pi.single_apply, mul_ite, mul_one, mul_zero, sum_ite_eq, mem_univ, if_true]
      change ∑ k, (P l k : ℚ) * Pi.single (M := fun _ => ℚ) j 1 k = _
      simp [Pi.single_apply]
    rw [this, map_sum, Finset.sum_apply]
    exact sum_congr rfl fun l _ => by rw [map_smul, Pi.smul_apply, smul_eq_mul, mul_comm]
  rw [Pi.sub_apply, h2] at h1
  change ∑ i, D i j' * C j i = _ at h1
  rw [h1, Pi.single_apply]
  simp only [eq_comm (a := j) (b := j')]
  ring

/-- Q999783, **Buckingham π theorem**: let `n` positive physical quantities `q j` have the dimensions given by the matrix `D` of the exponents
with respect to the base units, and let `r` be the rank of `D`. Then there are `n - r` independent dimensionless products of powers
`π l = ∏ j, q j ^ P l j` with integer exponents such that every dimensionally homogeneous relation between the quantities is
equivalent to a relation `F` between these `n - r` products. The products depend only on `D`, not on the relation. -/
theorem buckingham_pi (D : Matrix ι J ℚ) : ∃ P : Fin (Fintype.card J - D.rank) → J → ℤ,
    LinearIndependent ℚ (fun l j => (P l j : ℚ)) ∧ (∀ l, D *ᵥ (fun j => (P l j : ℚ)) = 0) ∧
    (∀ t : ι → ℝ, (∀ i, 0 < t i) → ∀ q : J → ℝ, (∀ j, 0 < q j) → ∀ l, ∏ j, rescale D t q j ^ P l j = ∏ j, q j ^ P l j) ∧
    ∀ R : (J → ℝ) → Prop, Homogeneous D R →
      ∃ F : (Fin (Fintype.card J - D.rank) → ℝ) → Prop, ∀ q : J → ℝ, (∀ j, 0 < q j) → (R q ↔ F fun l => ∏ j, q j ^ P l j) := by
  classical
  obtain ⟨P, hli, hker, B, C, hBC⟩ := exists_exponents D
  refine ⟨P, hli, hker, ?_, ?_⟩
  · intro t ht q hq l
    have hk : ∀ i, ∑ j, (D i j : ℝ) * (P l j : ℝ) = 0 := by
      intro i
      have := congrFun (hker l) i
      have h2 : ∑ j, D i j * (P l j : ℚ) = 0 := this
      exact_mod_cast h2
    simp only [rescale, mul_zpow, prod_mul_distrib]
    have : ∏ j, (∏ i, t i ^ (D i j : ℝ)) ^ P l j = 1 := by
      simp_rw [← prod_zpow]
      rw [prod_comm]
      refine prod_eq_one fun i _ => ?_
      have e : ∀ j, (t i ^ (D i j : ℝ)) ^ P l j = t i ^ ((D i j : ℝ) * (P l j : ℝ)) := fun j => by
        rw [Real.rpow_mul (ht i).le, Real.rpow_intCast]
      simp_rw [e]
      rw [← Real.rpow_sum_of_pos (ht i), hk, Real.rpow_zero]
    rw [this, mul_one]
  · intro R hR
    refine ⟨fun v => ∃ q : J → ℝ, (∀ j, 0 < q j) ∧ (fun l => ∏ j, q j ^ P l j) = v ∧ R q, fun q hq => ⟨fun h => ⟨q, hq, rfl, h⟩, ?_⟩⟩
    rintro ⟨q', hq', hv, h⟩
    -- `q` and `q'` differ by a change of units
    let x : J → ℝ := fun j => Real.log (q j) - Real.log (q' j)
    have hx : ∀ l, ∑ j, x j * (P l j : ℝ) = 0 := by
      intro l
      have h1 := congrArg Real.log (congrFun hv l)
      rw [Real.log_prod fun j _ => zpow_ne_zero _ (hq' j).ne', Real.log_prod fun j _ => zpow_ne_zero _ (hq j).ne'] at h1
      simp only [Real.log_zpow] at h1
      simp only [x, sub_mul, sum_sub_distrib]
      rw [sub_eq_zero]
      simp_rw [mul_comm _ (P l _ : ℝ)]; exact h1.symm
    let s : ι → ℝ := fun i => ∑ j, (C i j : ℝ) * x j
    have hxs : ∀ j', x j' = ∑ i, (D i j' : ℝ) * s i := by
      intro j'
      have h1 : ∀ j, (if j = j' then (1 : ℝ) else 0) = (∑ l, (B j' l : ℝ) * (P l j : ℝ)) + ∑ i, (D i j' : ℝ) * (C i j : ℝ) := by
        intro j
        have := congrArg (fun z : ℚ => (z : ℝ)) (hBC j j')
        push_cast at this; rw [← this]; split_ifs <;> simp
      have h2 : x j' = ∑ j, x j * (if j = j' then (1 : ℝ) else 0) := by simp
      rw [h2]
      simp_rw [h1, mul_add, sum_add_distrib, mul_sum]
      rw [sum_comm]
      have h3 : ∑ l, ∑ j, x j * ((B j' l : ℝ) * (P l j : ℝ)) = 0 := by
        refine sum_eq_zero fun l _ => ?_
        rw [← mul_zero (B j' l : ℝ), ← hx l, mul_sum]
        exact sum_congr rfl fun j _ => by ring
      rw [h3, zero_add, sum_comm]
      refine sum_congr rfl fun i _ => ?_
      simp only [s, mul_sum]
      exact sum_congr rfl fun j _ => by ring
    have hq'' : q = rescale D (fun i => Real.exp (s i)) q' := by
      funext j
      rw [rescale]
      simp_rw [← Real.exp_mul]
      rw [← Real.exp_sum]
      have : ∑ i, s i * (D i j : ℝ) = x j := by
        rw [hxs]; exact sum_congr rfl fun i _ => mul_comm _ _
      rw [this, Real.exp_sub, Real.exp_log (hq j), Real.exp_log (hq' j)]
      have := (hq' j).ne'; field_simp
    rw [hq'']
    exact (hR _ (fun i => Real.exp_pos _) q' hq').2 h

end Thousand.Buckingham
