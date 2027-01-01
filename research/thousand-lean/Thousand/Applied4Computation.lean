import Mathlib.Analysis.Asymptotics.Lemmas
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Vector
import Mathlib.Data.Finsupp.Basic
import Mathlib.Logic.Relation
import Mathlib.Tactic

/-! # Godunov's theorem, no free lunch, the CAP theorem, the structured program theorem -/

namespace Thousand.Computation

open Finset

/-! ### Godunov -/

section Godunov

open Asymptotics Filter Topology

/-- One time step of the linear scheme with the coefficients `γ`: the new value at the grid point `j` is `∑ m, γ m * u (j + m)`. -/
noncomputable def scheme (γ : ℤ →₀ ℝ) (u : ℤ → ℝ) (j : ℤ) : ℝ := ∑ m ∈ γ.support, γ m * u (j + m)

/-- The scheme preserves monotonicity: a nondecreasing grid function stays nondecreasing. (By linearity, the same holds then for nonincreasing ones.) -/
def MonotonicityPreserving (γ : ℤ →₀ ℝ) : Prop := ∀ u : ℤ → ℝ, Monotone u → Monotone (scheme γ u)

/-- The scheme is accurate of the order `p` for the advection equation `u_t + c u_x = 0`. `ν = c Δt / Δx` is the Courant number, which is kept fixed. The exact solution at the time `Δt`
is `u (x - c Δt) = u (x - ν h)` with the mesh size `h = Δx`. For analytic initial values `u` (so this is a weaker condition than the one for all smooth initial values) the error of one step is `O(h ^ (p + 1))`. -/
def Accurate (γ : ℤ →₀ ℝ) (ν : ℝ) (p : ℕ) : Prop :=
  ∀ u : ℝ → ℝ, ContDiff ℝ ⊤ u → ∀ x : ℝ, (fun h : ℝ => scheme γ (fun j => u (x + j * h)) 0 - u (x - ν * h)) =O[𝓝 0] fun h => h ^ (p + 1)

theorem coeff_nonneg {γ : ℤ →₀ ℝ} (h : MonotonicityPreserving γ) (m : ℤ) : 0 ≤ γ m := by
  have h1 := h (fun j => if 0 ≤ j then 1 else 0) (fun a b hab => by dsimp only; split_ifs <;> first | (exfalso; omega) | norm_num) (show -m - 1 ≤ -m by omega)
  simp only [scheme, mul_ite, mul_one, mul_zero] at h1
  rw [← sub_nonneg, ← sum_sub_distrib] at h1
  have h2 : ∀ k : ℤ, ((if 0 ≤ -m + k then γ k else 0) - if 0 ≤ -m - 1 + k then γ k else 0) = if k = m then γ k else 0 := fun k => by
    split_ifs <;> first | omega | simp
  rw [sum_congr rfl fun k _ => h2 k, sum_ite_eq'] at h1
  by_cases hm : m ∈ γ.support
  · rwa [if_pos hm] at h1
  · rw [Finsupp.notMem_support_iff.1 hm]

/-- A monomial that is small of a higher order vanishes. -/
theorem monomial_zero {a : ℝ} {k p : ℕ} (hk : k < p) (h : (fun h : ℝ => a * h ^ k) =O[𝓝 0] fun h => h ^ p) : a = 0 := by
  have h1 : (fun h : ℝ => h ^ p) =o[𝓝 0] fun h => h ^ k := isLittleO_pow_pow hk
  have h2 := h.trans_isLittleO h1
  have h3 := (h2.tendsto_div_nhds_zero).mono_left (nhdsWithin_le_nhds (s := {0}ᶜ))
  have h4 : Tendsto (fun h : ℝ => a * h ^ k / h ^ k) (𝓝[≠] 0) (𝓝 a) := by
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with h hh
    exact (mul_div_cancel_right₀ _ (pow_ne_zero k hh)).symm
  exact tendsto_nhds_unique h4 h3

/-- Q17017973, **Godunov's theorem**: a linear scheme for the advection equation that preserves monotonicity is at most of the first order, except in the trivial case that the Courant number is an integer (then the
exact solution is a shift of the grid). -/
theorem godunov {γ : ℤ →₀ ℝ} {ν : ℝ} (hmono : MonotonicityPreserving γ) (h2 : Accurate γ ν 2) : ∃ k : ℤ, ν = k := by
  have moment : ∀ k : ℕ, k < 3 → ∑ m ∈ γ.support, γ m * (m : ℝ) ^ k = (-ν) ^ k := by
    intro k hk
    have h := h2 (fun x => x ^ k) (contDiff_id.pow k) 0
    rw [← sub_eq_zero]
    refine monomial_zero hk (h.congr_left fun h => ?_)
    simp only [scheme, zero_add, zero_sub, mul_pow, neg_mul_eq_neg_mul]
    rw [sub_mul, sum_mul]
    exact congrArg (· - _) (sum_congr rfl fun m _ => by ring)
  have m0 := moment 0 (by norm_num)
  have m1 := moment 1 (by norm_num)
  have m2 := moment 2 (by norm_num)
  simp only [pow_zero, mul_one, pow_one] at m0 m1
  have hsum : ∑ m ∈ γ.support, γ m * ((m : ℝ) + ν) ^ 2 = 0 := by
    have : ∀ m : ℤ, γ m * ((m : ℝ) + ν) ^ 2 = γ m * (m : ℝ) ^ 2 + 2 * ν * (γ m * m) + ν ^ 2 * γ m := fun m => by ring
    simp_rw [this, sum_add_distrib, ← mul_sum]
    rw [m0, m1, m2]; ring
  have hz := (sum_eq_zero_iff_of_nonneg fun m _ => mul_nonneg (coeff_nonneg hmono m) (sq_nonneg _)).1 hsum
  have hne : γ.support.Nonempty := by
    by_contra h
    rw [not_nonempty_iff_eq_empty] at h
    rw [h, sum_empty] at m0; exact zero_ne_one m0
  obtain ⟨m, hm⟩ := hne
  have h3 := (mul_eq_zero.1 (hz m hm)).resolve_left (Finsupp.mem_support_iff.1 hm)
  have h4 : (m : ℝ) + ν = 0 := pow_eq_zero_iff (two_ne_zero) |>.1 h3
  exact ⟨-m, by push_cast; linarith⟩

end Godunov

/-! ### No free lunch -/

section NoFreeLunch

variable {X Y : Type*} [Fintype X] [DecidableEq X] [Fintype Y] [DecidableEq Y]

/-- A search algorithm: from the history of the points visited and the values found there (the last one first) it chooses the next point, and it never visits a point again as long as there are
new ones. -/
structure Search (X Y : Type*) [Fintype X] where
  next : List (X × Y) → X
  fresh : ∀ h : List (X × Y), (h.map Prod.fst).Nodup → h.length < Fintype.card X → next h ∉ h.map Prod.fst

/-- The history after `m` steps of the search on the objective function `f`. -/
def Search.run (a : Search X Y) (f : X → Y) : ℕ → List (X × Y)
  | 0 => []
  | m + 1 => (a.next (a.run f m), f (a.next (a.run f m))) :: a.run f m

/-- The values found in `m` steps. -/
def Search.values (a : Search X Y) (f : X → Y) (m : ℕ) : List Y := (a.run f m).map Prod.snd

/-- The history of the search if it finds the given values. -/
def Search.hist (a : Search X Y) : List Y → List (X × Y)
  | [] => []
  | y :: ys => (a.next (a.hist ys), y) :: a.hist ys

theorem Search.hist_length (a : Search X Y) (ys : List Y) : (a.hist ys).length = ys.length := by
  induction ys with
  | nil => rfl
  | cons y ys ih => simp [hist, ih]

theorem Search.hist_nodup (a : Search X Y) (ys : List Y) (h : ys.length ≤ Fintype.card X) : ((a.hist ys).map Prod.fst).Nodup := by
  induction ys with
  | nil => simp [hist]
  | cons y ys ih =>
    rw [List.length_cons] at h
    have := ih (by omega)
    simp only [hist, List.map_cons, List.nodup_cons]
    exact ⟨a.fresh _ this (by rw [hist_length]; omega), this⟩

theorem Search.run_eq (a : Search X Y) (f : X → Y) (ys : List Y) : a.values f ys.length = ys ↔ ∀ p ∈ a.hist ys, f p.1 = p.2 := by
  have key : ∀ ys : List Y, (∀ p ∈ a.hist ys, f p.1 = p.2) → a.run f ys.length = a.hist ys := by
    intro ys
    induction ys with
    | nil => intro _; rfl
    | cons y ys ih =>
      intro h
      simp only [hist, List.mem_cons, forall_eq_or_imp] at h
      have := ih h.2
      simp only [List.length_cons, run, this, hist, h.1]
  have snd : ∀ ys : List Y, (a.hist ys).map Prod.snd = ys := by
    intro ys
    induction ys with
    | nil => rfl
    | cons y ys ih => simp [hist, ih]
  constructor
  · intro h
    induction ys with
    | nil => simp [hist]
    | cons y ys ih =>
      simp only [values, List.length_cons, run, List.map_cons, List.cons.injEq] at h
      have h2 := ih h.2
      have h3 := key ys h2
      rw [h3] at h
      simp only [hist, List.mem_cons, forall_eq_or_imp]
      exact ⟨h.1, h2⟩
  · intro h; rw [values, key ys h, snd]

/-- The number of the functions with given values at some points. -/
theorem card_prescribed (h : List (X × Y)) (hn : (h.map Prod.fst).Nodup) :
    (univ.filter fun f : X → Y => ∀ p ∈ h, f p.1 = p.2).card = Fintype.card Y ^ (Fintype.card X - h.length) := by
  have e : (univ.filter fun f : X → Y => ∀ p ∈ h, f p.1 = p.2) = Fintype.piFinset fun x => univ.filter fun y => ∀ p ∈ h, p.1 = x → y = p.2 := by
    ext f
    simp only [mem_filter, mem_univ, true_and, Fintype.mem_piFinset]
    exact ⟨fun H x p hp hx => hx ▸ H p hp, fun H p hp => H p.1 p hp rfl⟩
  rw [e, Fintype.card_piFinset]
  have c : ∀ x, (univ.filter fun y : Y => ∀ p ∈ h, p.1 = x → y = p.2).card = if x ∈ (h.map Prod.fst).toFinset then 1 else Fintype.card Y := by
    intro x
    split_ifs with hx
    · rw [List.mem_toFinset, List.mem_map] at hx
      obtain ⟨p, hp, rfl⟩ := hx
      rw [card_eq_one]
      refine ⟨p.2, ?_⟩
      ext y
      simp only [mem_filter, mem_univ, true_and, mem_singleton]
      refine ⟨fun H => H p hp rfl, ?_⟩
      rintro rfl q hq hqp
      rw [List.inj_on_of_nodup_map hn hq hp hqp]
    · rw [filter_true_of_mem, card_univ]
      intro y _ p hp hpx
      exact absurd (List.mem_toFinset.2 (List.mem_map.2 ⟨p, hp, hpx⟩)) hx
  rw [prod_congr rfl fun x _ => c x, prod_ite, prod_const_one, one_mul, prod_const]
  congr 1
  rw [filter_not, card_sdiff_of_subset (filter_subset _ _), card_univ, filter_mem_eq_inter, univ_inter, List.toFinset_card_of_nodup hn, List.length_map]

/-- Every sequence of values is found for the same number of objective functions, whatever the algorithm is. -/
theorem card_values (a : Search X Y) (ys : List Y) (h : ys.length ≤ Fintype.card X) :
    (univ.filter fun f : X → Y => a.values f ys.length = ys).card = Fintype.card Y ^ (Fintype.card X - ys.length) := by
  simp_rw [a.run_eq]
  rw [card_prescribed _ (a.hist_nodup ys h), a.hist_length]

theorem Search.length_values (a : Search X Y) (f : X → Y) (m : ℕ) : (a.values f m).length = m := by
  induction m with
  | zero => rfl
  | succ m ih => simp only [values, run, List.map_cons, List.length_cons] at ih ⊢; rw [ih]

theorem nfl_deterministic (a b : Search X Y) {m : ℕ} (hm : m ≤ Fintype.card X) (Φ : List Y → ℝ) :
    ∑ f : X → Y, Φ (a.values f m) = ∑ f : X → Y, Φ (b.values f m) := by
  classical
  have key : ∀ a : Search X Y, ∑ f : X → Y, Φ (a.values f m) =
      ∑ v : List.Vector Y m, ((Fintype.card Y ^ (Fintype.card X - m) : ℕ) : ℝ) * Φ v.toList := by
    intro a
    let g : (X → Y) → List.Vector Y m := fun f => ⟨a.values f m, a.length_values f m⟩
    rw [← sum_fiberwise (s := univ) (g := g)]
    refine sum_congr rfl fun v _ => ?_
    have h1 := card_values a v.toList (by rw [v.toList_length]; exact hm)
    rw [v.toList_length] at h1
    have h2 : (univ.filter fun f : X → Y => g f = v) = univ.filter fun f : X → Y => a.values f m = v.toList := by
      ext f
      simp only [mem_filter, mem_univ, true_and]
      exact Subtype.ext_iff
    rw [h2, ← h1, ← nsmul_eq_mul, ← sum_const]
    exact sum_congr rfl fun f hf => by rw [(mem_filter.1 hf).2]
  rw [key a, key b]

/-- Q7045226, **No free lunch theorem** (Wolpert and Macready): `X` is a finite search space and `Y` a finite set of values. Two search algorithms, which may choose their moves at random
(the algorithm `a i` is used with the probability `p i`, and `b j` with the probability `q j`), have the same mean performance after `m` steps if one takes the
mean over all objective functions `f : X → Y`. The performance is any function `Φ` of the sequence of the values found. -/
theorem no_free_lunch {ι κ : Type*} [Fintype ι] [Fintype κ] {p : ι → ℝ} {q : κ → ℝ} (hp : ∑ i, p i = 1) (hq : ∑ j, q j = 1) (a : ι → Search X Y)
    (b : κ → Search X Y) {m : ℕ} (hm : m ≤ Fintype.card X) (Φ : List Y → ℝ) :
    (∑ f : X → Y, ∑ i, p i * Φ ((a i).values f m)) / Fintype.card (X → Y) = (∑ f : X → Y, ∑ j, q j * Φ ((b j).values f m)) / Fintype.card (X → Y) := by
  congr 1
  rw [sum_comm, sum_comm (s := univ) (t := univ) (f := fun (f : X → Y) j => q j * Φ ((b j).values f m))]
  simp_rw [← mul_sum]
  by_cases hι : IsEmpty ι
  · simp at hp
  obtain ⟨i₀⟩ := not_isEmpty_iff.1 hι
  have h1 : ∀ i, ∑ f : X → Y, Φ ((a i).values f m) = ∑ f : X → Y, Φ ((a i₀).values f m) := fun i => nfl_deterministic _ _ hm Φ
  have h2 : ∀ j, ∑ f : X → Y, Φ ((b j).values f m) = ∑ f : X → Y, Φ ((a i₀).values f m) := fun j => nfl_deterministic _ _ hm Φ
  simp_rw [h1, h2]
  rw [← sum_mul, ← sum_mul, hp, hq]

end NoFreeLunch

/-! ### The CAP theorem -/

section CAP

variable {N V : Type*}

/-- The requests of a client to a register with values in `V`. -/
inductive Request (V : Type*)
  | read
  | write (v : V)

/-- What can happen at a node: a client sends a request, a message of another node arrives, or the node makes a step of its own (for example after a timeout). -/
inductive Input (V M : Type*)
  | request (r : Request V)
  | message (m : M)
  | tick

/-- A protocol: each node has a state; on every input it changes its state, sends messages to other nodes, and possibly answers the client: `some (some v)` is the answer `v` to a read request,
`some none` the confirmation of a write request. -/
structure Protocol (N V : Type*) where
  State : Type*
  Msg : Type*
  init : N → State
  next : N → State → Input V Msg → State
  send : N → State → Input V Msg → List (N × Msg)
  answer : N → State → Input V Msg → Option (Option V)

variable (P : Protocol N V)

/-- The event number `t` of a history `e` happens at the node `(e t).1` and is the input `(e t).2`. This is the state of the node `n` before the event number `t`. -/
def Protocol.state [DecidableEq N] (e : ℕ → N × Input V P.Msg) (n : N) : ℕ → P.State
  | 0 => P.init n
  | t + 1 => if (e t).1 = n then P.next n (Protocol.state e n t) (e t).2 else Protocol.state e n t

/-- The answer that is given to the client in the event number `t`. -/
def Protocol.out [DecidableEq N] (e : ℕ → N × Input V P.Msg) (t : ℕ) : Option (Option V) := P.answer (e t).1 (P.state e (e t).1 t) (e t).2

/-- The event number `t` is the request `r`. -/
def IsRequest {M : Type*} (e : ℕ → N × Input V M) (t : ℕ) (r : Request V) : Prop := (e t).2 = Input.request r

/-- The request in the event number `t` is answered by `o` in the event number `s`: this is the first answer of the same node from then on. -/
def Protocol.Answered [DecidableEq N] (e : ℕ → N × Input V P.Msg) (t s : ℕ) (o : Option V) : Prop :=
  t ≤ s ∧ (e s).1 = (e t).1 ∧ P.out e s = some o ∧ ∀ s', t ≤ s' → s' < s → (e s').1 = (e t).1 → P.out e s' = none

/-- The possible histories in an asynchronous network that can lose messages: a message that arrives has been sent before (but a message that has been sent need not arrive, and it may arrive more than once); a client waits for
the answer before the next request to the same node; and every node makes infinitely many steps (no node crashes). -/
structure Protocol.Possible [DecidableEq N] (e : ℕ → N × Input V P.Msg) : Prop where
  sent : ∀ t m, (e t).2 = Input.message m → ∃ s < t, ((e t).1, m) ∈ P.send (e s).1 (P.state e (e s).1 s) (e s).2
  waits : ∀ t t' r r', t < t' → (e t).1 = (e t').1 → IsRequest e t r → IsRequest e t' r' → ∃ s < t', ∃ o, P.Answered e t s o
  fair : ∀ n t, ∃ s, t ≤ s ∧ (e s).1 = n ∧ (e s).2 = Input.tick

/-- Availability: in every possible history every request is answered. -/
def Protocol.Available [DecidableEq N] : Prop := ∀ e, P.Possible e → ∀ t r, IsRequest e t r → ∃ s o, P.Answered e t s o

/-- Atomic consistency (linearizability) of a history for the initial value `v₀`: one can assign to the operations `L`, which contain all answered ones, different moments `τ` between request and answer, such that every
read operation gives the value of the last write operation before it, or `v₀` if there is none. -/
def Protocol.Linearizable [DecidableEq N] (v₀ : V) (e : ℕ → N × Input V P.Msg) : Prop :=
  ∃ (L : Set ℕ) (τ : ℕ → ℝ), (∀ t ∈ L, ∃ r, IsRequest e t r) ∧ (∀ t r s o, IsRequest e t r → P.Answered e t s o → t ∈ L) ∧ Set.InjOn τ L ∧
    (∀ t ∈ L, (t : ℝ) ≤ τ t) ∧ (∀ t ∈ L, ∀ s o, P.Answered e t s o → τ t ≤ s) ∧
    ∀ t ∈ L, IsRequest e t Request.read → ∀ s o, P.Answered e t s o →
      (o = some v₀ ∧ ∀ w ∈ L, ∀ v, IsRequest e w (Request.write v) → τ t < τ w) ∨
      ∃ w ∈ L, ∃ v, IsRequest e w (Request.write v) ∧ o = some v ∧ τ w < τ t ∧ ∀ w' ∈ L, ∀ v', IsRequest e w' (Request.write v') → τ w' < τ t → τ w' ≤ τ w

theorem exists_schedule [Finite N] [Nonempty N] : ∃ σ : ℕ → N, ∀ n t, ∃ s, t ≤ s ∧ σ s = n := by
  obtain ⟨k, ⟨f⟩⟩ := Finite.exists_equiv_fin N
  have hk : 0 < k := by
    obtain ⟨n⟩ := ‹Nonempty N›; exact (f n).pos
  refine ⟨fun t => f.symm ⟨t % k, Nat.mod_lt _ hk⟩, fun n t => ⟨k * t + (f n).val, by nlinarith, ?_⟩⟩
  rw [Equiv.symm_apply_eq]
  ext
  simp [Nat.mod_eq_of_lt (f n).isLt]

theorem Protocol.state_congr [DecidableEq N] {e e' : ℕ → N × Input V P.Msg} {n : N} {t : ℕ} (h : ∀ s < t, ((e s).1 = n ↔ (e' s).1 = n) ∧ ((e s).1 = n → e s = e' s)) :
    P.state e n t = P.state e' n t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    have h1 := ih fun s hs => h s (by omega)
    obtain ⟨h2, h3⟩ := h t (by omega)
    simp only [state]
    by_cases hn : (e t).1 = n
    · rw [if_pos hn, if_pos (h2.1 hn), h1, h3 hn]
    · rw [if_neg hn, if_neg fun h => hn (h2.2 h), h1]

/-- Q856032, **CAP theorem** (Brewer's conjecture, in the form of Gilbert and Lynch): in an asynchronous network with at least two nodes that can lose messages (partition tolerance), no protocol for a read/write register with at least
two values is both available (every request is answered, as long as the nodes work) and consistent (every possible history is linearizable). -/
theorem cap [DecidableEq N] [Finite N] [Nontrivial N] [Nontrivial V] (v₀ : V) : ¬ (P.Available ∧ ∀ e, P.Possible e → P.Linearizable v₀ e) := by
  classical
  rintro ⟨hA, hC⟩
  obtain ⟨p, q, hpq⟩ := exists_pair_ne N
  obtain ⟨v₁, hv⟩ := exists_ne v₀
  obtain ⟨σ, hσ⟩ := exists_schedule (N := N)
  -- a write request at the node `p`, and no message arrives
  let α : ℕ → N × Input V P.Msg := fun t => if t = 0 then (p, .request (.write v₁)) else (σ t, .tick)
  have hα : P.Possible α := by
    refine ⟨fun t m h => ?_, fun t t' r r' htt _ _ h' => ?_, fun n t => ?_⟩
    · by_cases ht : t = 0 <;> simp [α, ht] at h
    · have ht : t' ≠ 0 := by omega
      simp [α, IsRequest, ht] at h'
    · obtain ⟨s, hs, hn⟩ := hσ n (t + 1)
      have : s ≠ 0 := by omega
      exact ⟨s, by omega, by simp [α, this, hn], by simp [α, this]⟩
  obtain ⟨r, o, hr⟩ := hA α hα 0 (.write v₁) (by simp [α, IsRequest])
  -- then a read request at the node `q`; in the second history there is no write request
  let β : Input V P.Msg → ℕ → N × Input V P.Msg := fun i t => if t = 0 then (p, i) else if t = r + 1 then (q, .request .read) else (σ t, .tick)
  have hβ0 : ∀ i, β i 0 = (p, i) := fun i => by simp [β]
  have hβr : ∀ i, β i (r + 1) = (q, .request .read) := fun i => by simp [β]
  have hβt : ∀ i t, t ≠ 0 → t ≠ r + 1 → β i t = (σ t, .tick) := fun i t h1 h2 => by simp [β, h1, h2]
  have hαβ : ∀ t ≤ r, α t = β (.request (.write v₁)) t := fun t ht => by
    by_cases h0 : t = 0
    · simp [α, β, h0]
    · simp [α, β, h0, show t ≠ r + 1 by omega]
  have hans : P.Answered (β (.request (.write v₁))) 0 r o := by
    obtain ⟨h1, h2, h3, h4⟩ := hr
    have hout : ∀ t ≤ r, P.out (β (.request (.write v₁))) t = P.out α t := fun t ht => by
      unfold Protocol.out
      rw [← hαβ t ht, P.state_congr (e := β (.request (.write v₁))) (e' := α) fun s hs => by rw [hαβ s (by omega)]; exact ⟨Iff.rfl, fun _ => rfl⟩]
    refine ⟨h1, by rw [← hαβ r le_rfl, ← hαβ 0 (by omega)]; exact h2, by rw [hout r le_rfl]; exact h3, fun s' hs hs' hn => ?_⟩
    rw [hout s' hs'.le]
    exact h4 s' hs hs' (by rw [hαβ s' hs'.le, hαβ 0 (by omega)]; exact hn)
  have hreq : ∀ i t r', IsRequest (β i) t r' → t = 0 ∨ t = r + 1 := by
    intro i t r' h
    by_contra hc
    push Not at hc
    rw [IsRequest, hβt i t hc.1 hc.2] at h; cases h
  have hpos : ∀ i, (i = .request (.write v₁) ∨ i = .tick) → P.Possible (β i) := by
    intro i hi
    refine ⟨fun t m h => ?_, fun t t' r₁ r₂ htt hn h1 h2 => ?_, fun n t => ?_⟩
    · by_cases h0 : t = 0
      · rw [h0, hβ0] at h; rcases hi with rfl | rfl <;> cases h
      · by_cases h1 : t = r + 1
        · rw [h1, hβr] at h; cases h
        · rw [hβt i t h0 h1] at h; cases h
    · rcases hreq i t r₁ h1 with rfl | rfl
      · rcases hreq i t' r₂ h2 with rfl | rfl
        · omega
        · rw [hβ0, hβr] at hn; exact absurd hn hpq
      · rcases hreq i t' r₂ h2 with rfl | rfl <;> omega
    · obtain ⟨s, hs, hn⟩ := hσ n (t + r + 2)
      refine ⟨s, by omega, ?_, ?_⟩ <;> rw [hβt i s (by omega) (by omega)]
      exact hn
  obtain ⟨s, o', hs⟩ := hA _ (hpos _ (Or.inl rfl)) (r + 1) .read (by rw [IsRequest, hβr])
  -- consistency of the first history: the answer is the new value
  have h1 : o' = some v₁ := by
    obtain ⟨L, τ, -, hL, -, h4, h5, h6⟩ := hC _ (hpos _ (Or.inl rfl))
    have hw : IsRequest (β (.request (.write v₁))) 0 (.write v₁) := by rw [IsRequest, hβ0]
    have hrd : IsRequest (β (.request (.write v₁))) (r + 1) .read := by rw [IsRequest, hβr]
    have hwL := hL 0 _ r o hw hans
    have hrL := hL (r + 1) _ s o' hrd hs
    have hlt : τ 0 < τ (r + 1) := by
      have a := h5 0 hwL r o hans
      have b := h4 (r + 1) hrL
      push_cast at b; linarith
    rcases h6 (r + 1) hrL hrd s o' hs with ⟨-, h⟩ | ⟨w, -, v, hwr, ho, -⟩
    · exact absurd (h 0 hwL v₁ hw) (not_lt.2 hlt.le)
    · rcases hreq _ w _ hwr with rfl | rfl
      · rw [IsRequest, hβ0] at hwr; cases hwr; exact ho
      · rw [IsRequest, hβr] at hwr; cases hwr
  -- the node `q` cannot see any difference
  have hsame : ∀ t, (β (.request (.write v₁)) t).1 = (β .tick t).1 ∧ ((β .tick t).1 = q → β (.request (.write v₁)) t = β .tick t) := by
    intro t
    by_cases h0 : t = 0
    · rw [h0, hβ0, hβ0]; exact ⟨rfl, fun h => absurd h hpq⟩
    · by_cases h1 : t = r + 1
      · rw [h1, hβr, hβr]; exact ⟨rfl, fun _ => rfl⟩
      · rw [hβt _ t h0 h1, hβt _ t h0 h1]; exact ⟨rfl, fun _ => rfl⟩
  have hout : ∀ t, (β .tick t).1 = q → P.out (β .tick) t = P.out (β (.request (.write v₁))) t := by
    intro t ht
    unfold Protocol.out
    rw [(hsame t).2 ht, ht]
    congr 1
    exact (P.state_congr fun s _ => ⟨by rw [(hsame s).1], fun h => (hsame s).2 (by rw [← (hsame s).1]; exact h)⟩).symm
  have hs' : P.Answered (β .tick) (r + 1) s o' := by
    obtain ⟨a1, a2, a3, a4⟩ := hs
    rw [hβr] at a2 a4
    have a2' : (β .tick s).1 = q := by rw [← (hsame s).1]; exact a2
    refine ⟨a1, by rw [hβr]; exact a2', by rw [hout s a2']; exact a3, fun s' b1 b2 b3 => ?_⟩
    rw [hβr] at b3
    rw [hout s' b3]
    exact a4 s' b1 b2 (by rw [(hsame s').1]; exact b3)
  have h2 : o' = some v₀ := by
    obtain ⟨L, τ, -, hL, -, -, -, h6⟩ := hC _ (hpos _ (Or.inr rfl))
    have hrd : IsRequest (β .tick) (r + 1) .read := by rw [IsRequest, hβr]
    rcases h6 (r + 1) (hL (r + 1) _ s o' hrd hs') hrd s o' hs' with ⟨h, -⟩ | ⟨w, -, v, hwr, -⟩
    · exact h
    · rcases hreq _ w _ hwr with rfl | rfl
      · rw [IsRequest, hβ0] at hwr; cases hwr
      · rw [IsRequest, hβr] at hwr; cases hwr
  rw [h1] at h2
  exact hv (Option.some.inj h2)

/-- Possible histories exist: no requests and no messages. -/
example [DecidableEq N] [Finite N] [Nonempty N] : ∃ e, P.Possible e := by
  obtain ⟨σ, hσ⟩ := exists_schedule (N := N)
  refine ⟨fun t => (σ t, .tick), ⟨fun t m h => (by cases h), fun t t' r r' _ _ h _ => (by cases h), fun n t => ?_⟩⟩
  obtain ⟨s, h1, h2⟩ := hσ n t
  exact ⟨s, h1, h2, rfl⟩

end CAP

/-! ### The structured program theorem -/

section Structured

/-- A box of a flowchart with the basic actions `A`, the tests `T` and the boxes `Fin n`: an action with one exit, a test with two exits, or the end. -/
inductive Box (A T : Type*) (n : ℕ)
  | act (a : A) (next : Fin n)
  | test (b : T) (yes no : Fin n)
  | halt

/-- A flowchart: finitely many boxes, which are connected by arbitrary jumps, and a start. -/
structure Flowchart (A T : Type*) where
  n : ℕ
  box : Fin n → Box A T n
  start : Fin n

/-- Structured programs with the same actions and tests and one additional variable `pc` for a natural number, which can be set to a constant and compared with a constant (`Sum.inr k` is the test `pc ≠ k`): sequence, selection and iteration. -/
inductive Prog (A T : Type*)
  | act (a : A)
  | set (k : ℕ)
  | seq (p q : Prog A T)
  | ite (b : T ⊕ ℕ) (p q : Prog A T)
  | while (b : T ⊕ ℕ) (p : Prog A T)

variable {A T S : Type*} (run : A → S → S) (val : T → S → Bool)

/-- One step of a flowchart; `S` are the states of the memory, `run` is the meaning of the actions and `val` the meaning of the tests. -/
inductive Flowchart.Step (F : Flowchart A T) : Fin F.n × S → Fin F.n × S → Prop
  | act {i j a s} : F.box i = .act a j → F.Step (i, s) (j, run a s)
  | yes {i j k b s} : F.box i = .test b j k → val b s = true → F.Step (i, s) (j, s)
  | no {i j k b s} : F.box i = .test b j k → val b s = false → F.Step (i, s) (k, s)

/-- The flowchart, started in the memory state `s`, reaches the end with the memory state `s'`. -/
def Flowchart.Computes (F : Flowchart A T) (s s' : S) : Prop :=
  ∃ i, F.box i = .halt ∧ Relation.ReflTransGen (F.Step run val) (F.start, s) (i, s')

/-- The value of a test of a structured program: `Sum.inr k` is the test `pc ≠ k`. -/
def holds : T ⊕ ℕ → S × ℕ → Bool
  | .inl b, s => val b s.1
  | .inr k, s => s.2 ≠ k

/-- The meaning of structured programs: `p` started in the state `s` terminates in the state `s'`. -/
inductive Exec : Prog A T → S × ℕ → S × ℕ → Prop
  | act {a s} : Exec (.act a) s (run a s.1, s.2)
  | set {k s} : Exec (.set k) s (s.1, k)
  | seq {p q s s' s''} : Exec p s s' → Exec q s' s'' → Exec (.seq p q) s s''
  | ite_true {b p q s s'} : holds val b s = true → Exec p s s' → Exec (.ite b p q) s s'
  | ite_false {b p q s s'} : holds val b s = false → Exec q s s' → Exec (.ite b p q) s s'
  | while_true {b p s s' s''} : holds val b s = true → Exec p s s' → Exec (.while b p) s' s'' → Exec (.while b p) s s''
  | while_false {b p s} : holds val b s = false → Exec (.while b p) s s

/-- The program for one box: do the action or the test and put the number of the next box (plus 1) into `pc`; the end is the number `0`. -/
def boxProg {n : ℕ} : Box A T n → Prog A T
  | .act a j => .seq (.act a) (.set (j + 1))
  | .test b j k => .ite (.inl b) (.set (j + 1)) (.set (k + 1))
  | .halt => .set 0

/-- The selection of the box with the number `pc`, from a list of boxes. -/
def select {n : ℕ} (box : Fin n → Box A T n) : List (Fin n) → Prog A T
  | [] => .set 0
  | i :: l => .ite (.inr (i + 1)) (select box l) (boxProg (box i))

/-- The structured program for a flowchart. -/
def Flowchart.structured (F : Flowchart A T) : Prog A T :=
  .seq (.set (F.start + 1)) (.while (.inr 0) (select F.box (List.finRange F.n)))

/-- The number of loops in a structured program. -/
def Prog.loops : Prog A T → ℕ
  | .act _ => 0
  | .set _ => 0
  | .seq p q => p.loops + q.loops
  | .ite _ p q => p.loops + q.loops
  | .while _ p => p.loops + 1

/-- The effect of one box. -/
def effect {n : ℕ} : Box A T n → S → S × ℕ
  | .act a j, s => (run a s, j + 1)
  | .test b j k, s => (s, if val b s then j + 1 else k + 1)
  | .halt, s => (s, 0)

theorem exec_set {k : ℕ} {s t : S × ℕ} : Exec run val (.set k) s t ↔ t = (s.1, k) :=
  ⟨fun h => by cases h; rfl, fun h => h ▸ .set⟩

theorem exec_ite {b : T ⊕ ℕ} {p q : Prog A T} {s t : S × ℕ} :
    Exec run val (.ite b p q) s t ↔ if holds val b s then Exec run val p s t else Exec run val q s t := by
  constructor
  · intro h
    cases h with
    | ite_true h1 h2 => rwa [if_pos h1]
    | ite_false h1 h2 => rwa [if_neg (by rw [h1]; exact Bool.false_ne_true)]
  · intro h
    by_cases hb : holds val b s = true
    · rw [if_pos hb] at h; exact .ite_true hb h
    · rw [if_neg hb] at h; exact .ite_false (Bool.eq_false_iff.2 hb) h

theorem exec_boxProg {n : ℕ} (b : Box A T n) (s t : S × ℕ) : Exec run val (boxProg b) s t ↔ t = effect run val b s.1 := by
  cases b with
  | act a j =>
    constructor
    · intro h; cases h with | seq h1 h2 => cases h1; exact (exec_set run val).1 h2
    · rintro rfl; exact .seq .act .set
  | test b j k =>
    simp only [boxProg, exec_ite, exec_set, effect, holds]
    split_ifs <;> rfl
  | halt => exact exec_set run val

theorem exec_select {n : ℕ} (box : Fin n → Box A T n) {i : Fin n} {l : List (Fin n)} (hi : i ∈ l) (s : S) (t : S × ℕ) :
    Exec run val (select box l) (s, i + 1) t ↔ t = effect run val (box i) s := by
  induction l with
  | nil => cases hi
  | cons j l ih =>
    simp only [select, exec_ite, holds]
    by_cases h : i = j
    · subst h; simp [exec_boxProg]
    · have h1 : (i : ℕ) ≠ j := fun h' => h (Fin.ext h')
      simpa [h1] using ih ((List.mem_cons.1 hi).resolve_left h)

theorem exec_loop (F : Flowchart A T) {s t : S × ℕ} (h : Exec run val (.while (.inr 0) (select F.box (List.finRange F.n))) s t) :
    ∀ i : Fin F.n, s.2 = i + 1 → t.2 = 0 ∧ ∃ j, F.box j = .halt ∧ Relation.ReflTransGen (F.Step run val) (i, s.1) (j, t.1) := by
  generalize hp : Prog.while (.inr 0) (select F.box (List.finRange F.n)) = p at h
  induction h with
  | act | set | seq | ite_true | ite_false => cases hp
  | @while_false b p s h1 => cases hp; intro i hi; simp [holds, hi] at h1
  | @while_true b p s s' s'' h1 h2 h3 _ ih =>
    cases hp
    intro i hi
    have e : s = (s.1, (i : ℕ) + 1) := Prod.ext rfl hi
    rw [e, exec_select run val F.box (List.mem_finRange i)] at h2
    cases hb : F.box i with
    | act a j =>
      rw [hb] at h2; subst h2
      obtain ⟨h4, k, h5, h6⟩ := ih rfl j rfl
      exact ⟨h4, k, h5, .head (.act hb) h6⟩
    | test b j k =>
      rw [hb] at h2; subst h2
      by_cases hv : val b s.1 = true
      · obtain ⟨h4, k, h5, h6⟩ := ih rfl j (by simp [effect, hv])
        exact ⟨h4, k, h5, .head (.yes hb hv) h6⟩
      · obtain ⟨h4, k', h5, h6⟩ := ih rfl k (by simp [effect, hv])
        exact ⟨h4, k', h5, .head (.no hb (Bool.eq_false_iff.2 hv)) h6⟩
    | halt =>
      rw [hb] at h2; subst h2
      cases h3 with
      | while_true h => simp [holds, effect] at h
      | while_false => exact ⟨rfl, i, hb, .refl⟩

theorem loop_exec (F : Flowchart A T) {c d : Fin F.n × S} (h : Relation.ReflTransGen (F.Step run val) c d) (hd : F.box d.1 = .halt) :
    Exec run val (.while (.inr 0) (select F.box (List.finRange F.n))) (c.2, c.1 + 1) (d.2, 0) := by
  have body : ∀ (i : Fin F.n) (s : S), Exec run val (select F.box (List.finRange F.n)) (s, i + 1) (effect run val (F.box i) s) := fun i s =>
    (exec_select run val F.box (List.mem_finRange i) s _).2 rfl
  have go : ∀ (i : Fin F.n) (s : S), holds val (.inr 0) (s, (i : ℕ) + 1) = true := fun i s => by simp [holds]
  induction h using Relation.ReflTransGen.head_induction_on with
  | refl =>
    have := body d.1 d.2
    rw [hd] at this
    exact .while_true (go _ _) this (.while_false (by simp [holds, effect]))
  | head h1 _ ih =>
    cases h1 with
    | @act i j a s hb => have := body i s; rw [hb] at this; exact .while_true (go _ _) this ih
    | @yes i j k b s hb hv => have := body i s; rw [hb] at this; simp only [effect, hv, if_true] at this; exact .while_true (go _ _) this ih
    | @no i j k b s hb hv => have := body i s; rw [hb] at this; simp only [effect, hv] at this; exact .while_true (go _ _) this ih

theorem loops_structured (F : Flowchart A T) : F.structured.loops = 1 := by
  have h1 : ∀ b : Box A T F.n, (boxProg b).loops = 0 := fun b => by cases b <;> rfl
  have h2 : ∀ l, (select F.box l).loops = 0 := fun l => by
    induction l with
    | nil => rfl
    | cons i l ih => simp [select, Prog.loops, ih, h1]
  simp [Flowchart.structured, Prog.loops, h2]

/-- Q2635326, **Structured program theorem** (Böhm and Jacopini): for every flowchart there is a program with the same basic actions and tests that uses only sequence, selection and iteration, and one additional variable, and
that computes the same: for all meanings of the actions and tests, started in the memory state `s` (with any value of the additional variable) it terminates in `s'` if and only if the flowchart does. One
loop is enough. -/
theorem structured_program (F : Flowchart A T) : ∃ p : Prog A T, p.loops = 1 ∧ ∀ (S : Type*) (run : A → S → S) (val : T → S → Bool) (s s' : S) (k : ℕ),
    (∃ k', Exec run val p (s, k) (s', k')) ↔ F.Computes run val s s' := by
  refine ⟨F.structured, loops_structured F, fun S run val s s' k => ⟨?_, ?_⟩⟩
  · rintro ⟨k', h⟩
    cases h with
    | seq h1 h2 =>
      cases h1
      exact (exec_loop run val F h2 F.start rfl).2
  · rintro ⟨i, hi, h⟩
    exact ⟨0, .seq .set (loop_exec run val F h hi)⟩

end Structured

end Thousand.Computation
