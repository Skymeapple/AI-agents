import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Symmetric
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Tactic

/-! # Electric networks: Thévenin, Norton, Blondel -/

namespace Thousand.Circuits

open Finset

/-! ### Linear networks with resistors and sources -/

/-- A network: a finite directed graph with the nodes `N` and the branches `B`; the branch `b` goes from `src b` to `tgt b` and has the resistance `r b > 0`. -/
structure Network (N B : Type*) where
  src : B → N
  tgt : B → N
  r : B → ℝ
  r_pos : ∀ b, 0 < r b

variable {N B : Type*} [Fintype N] [DecidableEq N] [Fintype B] (G : Network N B)

/-- The network is in the state with the node potentials `φ` and the branch currents `i`. Every branch is a resistor in series with a voltage source `e b`, and a
current source `j b` is parallel to both (`e b = 0` or `j b = 0` if there is no such source): this gives Ohm's law for the branch. The current `I`
leaves the network at the terminal `p`, flows through the external circuit and comes back at the terminal `q`; Kirchhoff's current law
holds in every node. (Kirchhoff's voltage law is expressed by the potentials.) -/
structure IsState (e j : B → ℝ) (p q : N) (φ : N → ℝ) (i : B → ℝ) (I : ℝ) : Prop where
  ohm : ∀ b, φ (G.src b) - φ (G.tgt b) = G.r b * (i b - j b) - e b
  kcl : ∀ n, (∑ b, if G.src b = n then i b else 0) - (∑ b, if G.tgt b = n then i b else 0) = (if n = q then I else 0) - if n = p then I else 0

/-- Two nodes that are joined by a path of branches, whose direction does not matter. -/
def Network.Joined (G : Network N B) : N → N → Prop := Relation.EqvGen fun m n => ∃ b, G.src b = m ∧ G.tgt b = n

/-- The sum over the nodes of a potential times the divergence of a current. -/
theorem sum_div (φ : N → ℝ) (i : B → ℝ) :
    ∑ n, φ n * ((∑ b, if G.src b = n then i b else 0) - ∑ b, if G.tgt b = n then i b else 0) = ∑ b, (φ (G.src b) - φ (G.tgt b)) * i b := by
  simp_rw [mul_sub, mul_sum, sum_sub_distrib, mul_ite, mul_zero]
  rw [sum_comm, sum_comm (s := univ) (t := univ) (f := fun n b => if G.tgt b = n then φ n * i b else 0), ← sum_sub_distrib]
  refine sum_congr rfl fun b _ => ?_
  simp [sub_mul]

theorem const_of_joined {φ : N → ℝ} (h : ∀ b, φ (G.src b) = φ (G.tgt b)) {m n : N} (hmn : G.Joined m n) : φ m = φ n := by
  induction hmn with
  | rel _ _ h' => obtain ⟨b, rfl, rfl⟩ := h'; exact h b
  | refl => rfl
  | symm _ _ _ ih => exact ih.symm
  | trans _ _ _ _ _ h1 h2 => exact h1.trans h2

/-- The linear map from potentials to the divergence of the currents that they cause in the resistors. -/
noncomputable def lap : (N → ℝ) →ₗ[ℝ] (N → ℝ) where
  toFun φ n := (∑ b, if G.src b = n then (φ (G.src b) - φ (G.tgt b)) / G.r b else 0) - ∑ b, if G.tgt b = n then (φ (G.src b) - φ (G.tgt b)) / G.r b else 0
  map_add' φ ψ := by
    funext n
    simp only [Pi.add_apply]
    rw [sub_add_sub_comm, ← sum_add_distrib, ← sum_add_distrib]
    congr 1 <;> refine sum_congr rfl fun b _ => ?_ <;> split_ifs <;> ring
  map_smul' c φ := by
    funext n
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    rw [mul_sub, mul_sum, mul_sum]
    congr 1 <;> refine sum_congr rfl fun b _ => ?_ <;> split_ifs <;> ring

theorem sum_lap (ψ φ : N → ℝ) : ∑ n, ψ n * lap G φ n = ∑ b, (ψ (G.src b) - ψ (G.tgt b)) * (φ (G.src b) - φ (G.tgt b)) / G.r b := by
  have := sum_div G ψ fun b => (φ (G.src b) - φ (G.tgt b)) / G.r b
  refine this.trans (sum_congr rfl fun b _ => by ring)

/-- A vector of node currents is caused by potentials if it is orthogonal to all potentials without drop along the branches. -/
theorem exists_potential {f : N → ℝ} (hf : ∀ ψ : N → ℝ, (∀ b, ψ (G.src b) = ψ (G.tgt b)) → ∑ n, ψ n * f n = 0) : ∃ φ, lap G φ = f := by
  let L : EuclideanSpace ℝ N →ₗ[ℝ] EuclideanSpace ℝ N := (WithLp.linearEquiv 2 ℝ (N → ℝ)).symm.toLinearMap ∘ₗ lap G ∘ₗ (WithLp.linearEquiv 2 ℝ (N → ℝ)).toLinearMap
  have hin : ∀ x y : EuclideanSpace ℝ N, inner ℝ x (L y) = ∑ n, x n * lap G (WithLp.ofLp y) n := by
    intro x y
    rw [PiLp.inner_apply]
    exact sum_congr rfl fun n _ => by simp [L, mul_comm]
  have hsymm : L.IsSymmetric := by
    intro x y
    rw [real_inner_comm, hin, hin, sum_lap, sum_lap]
    exact sum_congr rfl fun b _ => by ring
  have hmem : WithLp.toLp 2 f ∈ LinearMap.range L := by
    have h1 : (LinearMap.range L)ᗮ = LinearMap.ker L := hsymm.orthogonal_range
    have h2 : LinearMap.range L = (LinearMap.ker L)ᗮ := by rw [← h1, Submodule.orthogonal_orthogonal]
    rw [h2, Submodule.mem_orthogonal]
    intro u hu
    have h3 : lap G (WithLp.ofLp u) = 0 := by
      have : L u = 0 := hu
      have := congrArg WithLp.ofLp this
      simpa [L] using this
    have h4 := sum_lap G (WithLp.ofLp u) (WithLp.ofLp u)
    rw [h3] at h4
    simp only [Pi.zero_apply, mul_zero, sum_const_zero] at h4
    have h5 := (sum_eq_zero_iff_of_nonneg fun b _ => div_nonneg (mul_self_nonneg _) (G.r_pos b).le).1 h4.symm
    have h6 := hf (WithLp.ofLp u) fun b => by
      have := (div_eq_zero_iff.1 (h5 b (mem_univ _))).resolve_right (G.r_pos b).ne'
      exact sub_eq_zero.1 (mul_self_eq_zero.1 this)
    rw [PiLp.inner_apply, ← h6]
    exact sum_congr rfl fun n _ => by simp [mul_comm]
  obtain ⟨x, hx⟩ := hmem
  refine ⟨WithLp.ofLp x, ?_⟩
  have := congrArg WithLp.ofLp hx
  simpa [L] using this

/-- For every external current there is a state. -/
theorem exists_state (e j : B → ℝ) {p q : N} (hpq : G.Joined p q) (I : ℝ) : ∃ φ i, IsState G e j p q φ i I := by
  obtain ⟨φ, hφ⟩ := exists_potential G (f := fun n => ((if n = q then I else 0) - if n = p then I else 0) -
      ((∑ b, if G.src b = n then (j b + e b / G.r b) else 0) - ∑ b, if G.tgt b = n then (j b + e b / G.r b) else 0)) (by
    intro ψ hψ
    simp_rw [mul_sub (ψ _) (_ - _), sum_sub_distrib]
    rw [sum_div G ψ, sum_eq_zero (s := univ) (f := fun b => (ψ (G.src b) - ψ (G.tgt b)) * (j b + e b / G.r b)) fun b _ => by rw [hψ b]; ring]
    simp [mul_sub, sum_sub_distrib, const_of_joined G hψ hpq])
  refine ⟨φ, fun b => (φ (G.src b) - φ (G.tgt b)) / G.r b + (j b + e b / G.r b), fun b => ?_, fun n => ?_⟩
  · have := (G.r_pos b).ne'; field_simp; ring
  · have h := congrFun hφ n
    simp only [lap, LinearMap.coe_mk, AddHom.coe_mk] at h
    rw [eq_sub_iff_add_eq] at h
    rw [← h, sub_add_sub_comm, ← sum_add_distrib, ← sum_add_distrib]
    congr 1 <;> refine sum_congr rfl fun b _ => ?_ <;> split_ifs <;> ring

/-- Differences of states, and multiples, are states of the network without sources. -/
theorem IsState.sub {e j : B → ℝ} {p q : N} {φ φ' : N → ℝ} {i i' : B → ℝ} {I I' : ℝ} (h : IsState G e j p q φ i I) (h' : IsState G e j p q φ' i' I') :
    IsState G 0 0 p q (fun n => φ n - φ' n) (fun b => i b - i' b) (I - I') := by
  refine ⟨fun b => ?_, fun n => ?_⟩
  · simp only [Pi.zero_apply]; linear_combination h.ohm b - h'.ohm b
  · have h1 := h.kcl n; have h2 := h'.kcl n
    have e1 : ∀ (c : B → N) , (∑ b, if c b = n then i b - i' b else 0) = (∑ b, if c b = n then i b else 0) - ∑ b, if c b = n then i' b else 0 := by
      intro c; rw [← sum_sub_distrib]; exact sum_congr rfl fun b _ => by split_ifs <;> ring
    rw [e1, e1]
    have e2 : ∀ m : N, (if n = m then I - I' else 0) = (if n = m then I else 0) - if n = m then I' else 0 := fun m => by split_ifs <;> ring
    rw [e2, e2]; linear_combination h1 - h2

/-- Energy balance of the network without sources. -/
theorem IsState.energy {p q : N} {φ ψ : N → ℝ} {i k : B → ℝ} {I K : ℝ} (h : IsState G 0 0 p q φ i I) (h' : IsState G 0 0 p q ψ k K) :
    (φ p - φ q) * K = -∑ b, G.r b * i b * k b := by
  have h1 := sum_div G φ k
  simp_rw [h'.kcl] at h1
  have h2 : ∑ n, φ n * ((if n = q then K else 0) - if n = p then K else 0) = (φ q - φ p) * K := by
    simp [mul_sub, sum_sub_distrib]; ring
  rw [h2] at h1
  have h3 : ∑ b, (φ (G.src b) - φ (G.tgt b)) * k b = ∑ b, G.r b * i b * k b := sum_congr rfl fun b _ => by
    rw [h.ohm b]; simp
  rw [h3] at h1; linarith

/-- Q241868, **Thévenin's theorem**: take a network of resistors, voltage sources and current sources, and two different terminals `p`, `q` that are joined in the
network. There is a resistance `R > 0`, which does not depend on the sources, and, for all sources, a voltage `U₀` such that the network behaves
between the terminals like a voltage source `U₀` in series with the resistance `R`: the voltage `U` from `p` to `q` and the external current `I`
are possible together if and only if `U = U₀ - R I`. (So `U₀` is the voltage of the open circuit.) -/
theorem thevenin {p q : N} (hne : p ≠ q) (hpq : G.Joined p q) : ∃ R > 0, ∀ e j : B → ℝ, ∃ U₀ : ℝ, ∀ U I : ℝ,
    (∃ φ i, IsState G e j p q φ i I ∧ φ p - φ q = U) ↔ U = U₀ - R * I := by
  obtain ⟨ψ, k, hk⟩ := exists_state G 0 0 hpq 1
  have hE := hk.energy G hk
  rw [mul_one] at hE
  have hR : 0 < -(ψ p - ψ q) := by
    rw [hE, neg_neg]
    have hnn : ∀ b ∈ univ, 0 ≤ G.r b * k b * k b := fun b _ => by rw [mul_assoc]; exact mul_nonneg (G.r_pos b).le (mul_self_nonneg _)
    refine lt_of_le_of_ne (sum_nonneg hnn) fun h0 => ?_
    have h1 := (sum_eq_zero_iff_of_nonneg hnn).1 h0.symm
    have h2 : ∀ b, k b = 0 := fun b => by
      have := h1 b (mem_univ _)
      rw [mul_assoc] at this
      exact mul_self_eq_zero.1 ((mul_eq_zero.1 this).resolve_left (G.r_pos b).ne')
    have h3 := hk.kcl p
    simp [h2, hne] at h3
  refine ⟨_, hR, fun e j => ?_⟩
  obtain ⟨φ₀, i₀, h₀⟩ := exists_state G e j hpq 0
  have key : ∀ {φ i I}, IsState G e j p q φ i I → φ p - φ q = φ₀ p - φ₀ q - -(ψ p - ψ q) * I := by
    intro φ i I h
    have h1 := h.sub G h₀
    have h2 := h1.energy G hk
    have h3 := hk.energy G h1
    have h4 : ∑ b, G.r b * (i b - i₀ b) * k b = ∑ b, G.r b * k b * (i b - i₀ b) := sum_congr rfl fun b _ => by ring
    rw [h4, ← h3] at h2
    linear_combination h2
  refine ⟨φ₀ p - φ₀ q, fun U I => ⟨?_, ?_⟩⟩
  · rintro ⟨φ, i, h, rfl⟩; exact key h
  · rintro rfl
    obtain ⟨φ, i, h⟩ := exists_state G e j hpq I
    exact ⟨φ, i, h, key h⟩

/-- Q651593, **Norton's theorem**: in the situation of Thévenin's theorem, the network behaves between the terminals like a current source `I₀` with a parallel
resistance `R > 0` that does not depend on the sources: the voltage `U` and the external current `I` are possible together if and only if
`I = I₀ - U / R`. (So `I₀` is the current of the short circuit.) -/
theorem norton {p q : N} (hne : p ≠ q) (hpq : G.Joined p q) : ∃ R > 0, ∀ e j : B → ℝ, ∃ I₀ : ℝ, ∀ U I : ℝ,
    (∃ φ i, IsState G e j p q φ i I ∧ φ p - φ q = U) ↔ I = I₀ - U / R := by
  obtain ⟨R, hR, h⟩ := thevenin G hne hpq
  refine ⟨R, hR, fun e j => ?_⟩
  obtain ⟨U₀, hU⟩ := h e j
  refine ⟨U₀ / R, fun U I => (hU U I).trans ?_⟩
  rw [← sub_div, eq_div_iff hR.ne']
  constructor <;> intro h <;> linarith

/-! ### Blondel's theorem -/

/-- The reading of a wattmeter over the time from `0` to `T`: the mean of the product of the voltage `u` at its voltage coil and the current `i` in its
current coil. -/
noncomputable def wattmeter (T : ℝ) (u i : ℝ → ℝ) : ℝ := (∫ t in (0 : ℝ)..T, u t * i t) / T

/-- Q4927458, **Blondel's theorem**: a system is supplied through the wires `κ`; `v k` and `i k` are the potential and the current of the wire `k`, with arbitrary
wave forms, and the sum of the currents is zero. The mean power is the sum of the readings of one wattmeter in every wire, if all voltage
coils are connected to one common point, whose potential `v₀` is arbitrary. If the common point lies on the wire `k₀`, then the wattmeter in
this wire shows nothing, and one wattmeter less is enough. -/
theorem blondel {κ : Type*} [Fintype κ] [DecidableEq κ] {T : ℝ} {v i : κ → ℝ → ℝ} (hkcl : ∀ t, ∑ k, i k t = 0) :
    (∀ v₀ : ℝ → ℝ, (∀ k, IntervalIntegrable (fun t => (v k t - v₀ t) * i k t) MeasureTheory.volume 0 T) →
      (∫ t in (0 : ℝ)..T, ∑ k, v k t * i k t) / T = ∑ k, wattmeter T (fun t => v k t - v₀ t) (i k)) ∧
    ∀ k₀, (∀ k, IntervalIntegrable (fun t => (v k t - v k₀ t) * i k t) MeasureTheory.volume 0 T) →
      wattmeter T (fun t => v k₀ t - v k₀ t) (i k₀) = 0 ∧
      (∫ t in (0 : ℝ)..T, ∑ k, v k t * i k t) / T = ∑ k ∈ univ.erase k₀, wattmeter T (fun t => v k t - v k₀ t) (i k) := by
  have h1 : ∀ v₀ : ℝ → ℝ, (∀ k, IntervalIntegrable (fun t => (v k t - v₀ t) * i k t) MeasureTheory.volume 0 T) →
      (∫ t in (0 : ℝ)..T, ∑ k, v k t * i k t) / T = ∑ k, wattmeter T (fun t => v k t - v₀ t) (i k) := by
    intro v₀ hint
    simp only [wattmeter]
    rw [← Finset.sum_div, ← intervalIntegral.integral_finsetSum fun k _ => hint k]
    congr 1
    refine intervalIntegral.integral_congr fun t _ => ?_
    simp only [sub_mul, sum_sub_distrib, ← mul_sum, hkcl, mul_zero, sub_zero]
  refine ⟨h1, fun k₀ hint => ?_⟩
  have h0 : wattmeter T (fun t => v k₀ t - v k₀ t) (i k₀) = 0 := by simp [wattmeter]
  exact ⟨h0, by rw [h1 _ hint, ← add_sum_erase _ _ (mem_univ k₀), h0, zero_add]⟩

end Thousand.Circuits
