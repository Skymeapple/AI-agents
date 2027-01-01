import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Tactic

/-! # The Bondareva–Shapley theorem -/

namespace Thousand.Shapley

open Finset

variable {N : Type*} [Fintype N] [DecidableEq N]

/-- The core of the transferable utility game `v`: payoffs that distribute exactly `v(N)` and give every coalition
`S` at least `v(S)`. -/
def core (v : Finset N → ℝ) : Set (N → ℝ) := {x | ∑ i, x i = v univ ∧ ∀ S, v S ≤ ∑ i ∈ S, x i}

/-- A balanced collection of weights: nonnegative, and for every player the weights of the coalitions that contain the
player sum to 1. -/
def IsBalancedWeight (w : Finset N → ℝ) : Prop :=
  (∀ S, 0 ≤ w S) ∧ ∀ i, ∑ S ∈ univ.filter (fun S : Finset N => i ∈ S), w S = 1

/-- The game `v` is balanced: `∑ S, w S * v S ≤ v N` for all balanced weights. -/
def IsBalanced (v : Finset N → ℝ) : Prop := ∀ w, IsBalancedWeight w → ∑ S, w S * v S ≤ v univ

theorem sum_weights {w : Finset N → ℝ} (x : N → ℝ) :
    ∑ S, w S * ∑ i ∈ S, x i = ∑ i, (∑ S ∈ univ.filter (fun S : Finset N => i ∈ S), w S) * x i := by
  have h1 : ∀ S : Finset N, w S * ∑ i ∈ S, x i = ∑ i, if i ∈ S then w S * x i else 0 := by
    intro S; rw [mul_sum, sum_ite_mem, univ_inter]
  simp_rw [h1]
  rw [sum_comm]
  refine sum_congr rfl fun i _ => ?_
  rw [sum_mul, sum_filter]

theorem balanced_of_core {v : Finset N → ℝ} (h : (core v).Nonempty) : IsBalanced v := by
  obtain ⟨x, hx, hS⟩ := h
  rintro w ⟨hw, hw1⟩
  calc ∑ S, w S * v S ≤ ∑ S, w S * ∑ i ∈ S, x i := sum_le_sum fun S _ => mul_le_mul_of_nonneg_left (hS S) (hw S)
    _ = v univ := by rw [sum_weights, ← hx]; exact sum_congr rfl fun i _ => by rw [hw1, one_mul]

/-- Up to an arbitrarily small surplus, a balanced game has a payoff that no coalition can improve. The proof
separates the convex hull of the normalised coalitions from a vertical half line. -/
theorem approx [Nonempty N] {v : Finset N → ℝ} (h0 : v ∅ = 0) (h : IsBalanced v) {ε : ℝ} (hε : 0 < ε) :
    ∃ x : N → ℝ, (∀ S, v S ≤ ∑ i ∈ S, x i) ∧ ∑ i, x i ≤ v univ + ε := by
  obtain ⟨n, hnd⟩ : ∃ n : ℝ, n = Fintype.card N := ⟨_, rfl⟩
  have hn : 0 < n := by rw [hnd]; exact_mod_cast Fintype.card_pos
  let L : (Finset N → ℝ) →ₗ[ℝ] (N → ℝ) × ℝ :=
    { toFun := fun μ => (fun i => ∑ S, μ S * (if i ∈ S then (#S : ℝ)⁻¹ else 0), ∑ S, μ S * ((#S : ℝ)⁻¹ * v S))
      map_add' := by
        intro μ ν; ext <;> simp [add_mul, sum_add_distrib, -mul_ite]
      map_smul' := by
        intro c μ; ext <;> simp [mul_sum, mul_assoc] }
  have hLc : Continuous L := L.continuous_of_finiteDimensional
  set K : Set ((N → ℝ) × ℝ) := L '' stdSimplex ℝ (Finset N) with hK
  set D : Set ((N → ℝ) × ℝ) := {fun _ => n⁻¹} ×ˢ Set.Ici (n⁻¹ * (v univ + ε)) with hD
  have hKc : IsCompact K := (isCompact_stdSimplex ℝ _).image hLc
  have hKx : Convex ℝ K := (convex_stdSimplex ℝ _).linear_image L
  have hDc : IsClosed D := isClosed_singleton.prod isClosed_Ici
  have hDx : Convex ℝ D := (convex_singleton _).prod (convex_Ici _)
  have hdisj : Disjoint K D := by
    rw [Set.disjoint_left]
    rintro _ ⟨μ, ⟨hμ0, hμ1⟩, rfl⟩ ⟨hy1, hy2⟩
    have hy1' : ∀ i, ∑ S, μ S * (if i ∈ S then (#S : ℝ)⁻¹ else 0) = n⁻¹ := fun i => congrFun hy1 i
    have hy2' : n⁻¹ * (v univ + ε) ≤ ∑ S, μ S * ((#S : ℝ)⁻¹ * v S) := hy2
    have hb := h (fun S => n * (μ S * (#S : ℝ)⁻¹)) ⟨fun S => by have := hμ0 S; positivity, fun i => by
      rw [← mul_sum, sum_filter, ← mul_inv_cancel₀ hn.ne', ← hy1' i]
      congr 1; refine sum_congr rfl fun S _ => ?_
      split_ifs <;> simp⟩
    have e : ∑ S, n * (μ S * (#S : ℝ)⁻¹) * v S = n * ∑ S, μ S * ((#S : ℝ)⁻¹ * v S) := by
      rw [mul_sum]; exact sum_congr rfl fun S _ => by ring
    rw [e] at hb
    have := mul_le_mul_of_nonneg_left hy2' hn.le
    rw [mul_inv_cancel_left₀ hn.ne'] at this
    linarith
  obtain ⟨f, u, u', hf1, huu, hf2⟩ := geometric_hahn_banach_compact_closed hKx hKc hDx hDc hdisj
  obtain ⟨a, ha⟩ : ∃ a : N → ℝ, a = fun i => f (Pi.single i 1, 0) := ⟨_, rfl⟩
  obtain ⟨b, hb⟩ : ∃ b : ℝ, b = f (0, 1) := ⟨_, rfl⟩
  have hf : ∀ (y : N → ℝ) (t : ℝ), f (y, t) = ∑ i, y i * a i + t * b := by
    intro y t
    have e1 : (y, t) = ∑ i, y i • ((Pi.single i 1, 0) : (N → ℝ) × ℝ) + t • ((0, 1) : (N → ℝ) × ℝ) := by
      ext j
      · simp [Prod.fst_sum, Finset.sum_apply, Pi.single_apply]
      · simp [Prod.snd_sum]
    rw [e1, map_add, map_sum, map_smul, ha, hb]
    simp only [map_smul, smul_eq_mul]
  have hS : ∀ S : Finset N, S.Nonempty → (#S : ℝ)⁻¹ * (∑ i ∈ S, a i + v S * b) < u := by
    intro S hS
    have h1 := hf1 _ ⟨Pi.single S 1, ⟨fun T => by
      by_cases hT : T = S
      · subst hT; simp
      · simp [hT], by simp⟩, rfl⟩
    have h2 : L (Pi.single S 1) = (fun i => if i ∈ S then (#S : ℝ)⁻¹ else 0, (#S : ℝ)⁻¹ * v S) := by
      ext <;> simp [L, Pi.single_apply, -mul_ite]
    rw [h2, hf] at h1
    convert h1 using 1
    simp only [ite_mul, zero_mul, sum_ite_mem, univ_inter]
    rw [← mul_sum]; ring
  have hray := hf2 (fun _ => n⁻¹, n⁻¹ * (v univ + ε)) ⟨rfl, Set.mem_Ici.2 le_rfl⟩
  rw [hf, ← mul_sum] at hray
  have hN := hS univ univ_nonempty
  rw [card_univ, ← hnd] at hN
  have hbpos : 0 < b := by
    have h1 : 0 < n⁻¹ * ε * b := by nlinarith
    exact (mul_pos_iff_of_pos_left (by positivity)).1 h1
  refine ⟨fun i => (u - a i) / b, fun S => ?_, ?_⟩
  · rcases S.eq_empty_or_nonempty with rfl | hne
    · simp [h0]
    · have hs : (0 : ℝ) < #S := by exact_mod_cast hne.card_pos
      have h1 := hS S hne
      rw [inv_mul_lt_iff₀ hs] at h1
      rw [← sum_div, le_div_iff₀ hbpos, sum_sub_distrib, sum_const, nsmul_eq_mul]
      linarith
  · rw [← sum_div, div_le_iff₀ hbpos, sum_sub_distrib, sum_const, nsmul_eq_mul, card_univ, ← hnd]
    have h1 : n * u < n * (n⁻¹ * ∑ i, a i + n⁻¹ * (v univ + ε) * b) := by
      apply mul_lt_mul_of_pos_left _ hn; linarith
    rw [show n * (n⁻¹ * ∑ i, a i + n⁻¹ * (v univ + ε) * b) = ∑ i, a i + (v univ + ε) * b by field_simp] at h1
    linarith

/-- Q4941364, **Bondareva–Shapley theorem**: a game with transferable utility on a finite set of players (a function
`v` on coalitions with `v ∅ = 0`) has a nonempty core iff it is balanced. -/
theorem bondareva_shapley (v : Finset N → ℝ) (h0 : v ∅ = 0) : (core v).Nonempty ↔ IsBalanced v := by
  refine ⟨balanced_of_core, fun h => ?_⟩
  rcases isEmpty_or_nonempty N with hN | hN
  · refine ⟨0, ?_, fun S => ?_⟩
    · simp [univ_eq_empty, h0]
    · rw [S.eq_empty_of_isEmpty]; simp [h0]
  -- the undominated payoffs of total at most `v N + 1` form a compact set
  set A : Set (N → ℝ) := {x | (∀ S, v S ≤ ∑ i ∈ S, x i) ∧ ∑ i, x i ≤ v univ + 1} with hA
  have hAc : IsCompact A := by
    refine (isCompact_univ_pi fun i : N => isCompact_Icc (a := v {i})
      (b := v univ + 1 - v (univ.erase i))).of_isClosed_subset ?_ ?_
    · have hAe : A = (⋂ S, {x : N → ℝ | v S ≤ ∑ i ∈ S, x i}) ∩ {x : N → ℝ | ∑ i, x i ≤ v univ + 1} := by
        ext x; simp [hA]
      rw [hAe]
      exact (isClosed_iInter fun S => isClosed_le continuous_const (by fun_prop)).inter
        (isClosed_le (by fun_prop) continuous_const)
    · intro x hx i _
      have h1 := hx.1 {i}
      have h2 := hx.1 (univ.erase i)
      have h3 := add_sum_erase univ x (mem_univ i)
      have h4 := hx.2
      rw [sum_singleton] at h1
      exact ⟨h1, by linarith⟩
  obtain ⟨x0, hx0, hx0'⟩ := approx h0 h one_pos
  obtain ⟨x, hx, hmin⟩ := hAc.exists_isMinOn ⟨x0, hx0, hx0'⟩
    (f := fun x : N → ℝ => ∑ i, x i) (by fun_prop)
  refine ⟨x, le_antisymm ?_ (hx.1 univ), hx.1⟩
  refine le_of_forall_pos_le_add fun ε hε => ?_
  obtain ⟨y, hy, hy'⟩ := approx h0 h (lt_min hε one_pos)
  have h1 : ∑ i, x i ≤ ∑ i, y i := hmin ⟨hy, hy'.trans (by linarith [min_le_right ε 1])⟩
  linarith [min_le_left ε 1]

end Thousand.Shapley
