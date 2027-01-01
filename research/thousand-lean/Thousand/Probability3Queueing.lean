import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Analysis.Normed.Group.InfiniteSum
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Topology.Algebra.InfiniteSum.Ring
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Logic.Relation
import Mathlib.Tactic

/-!
# Networks of queues: the theorems of Jackson and Gordon–Newell and the arrival theorem

A continuous-time Markov chain with a countable set of states is given by its transition rates `q x y`. A stationary
distribution is a probability distribution `π` with the global balance equations
`∑ x, π x * q x y = π y * ∑ x, q y x`.
-/

set_option autoImplicit false

open Finset

namespace Thousand.Queueing

/-! ### Stationary distributions -/

section Chain

variable {X : Type*}

/-- `π` is a stationary distribution of the Markov chain with transition rates `q`: it is a probability distribution,
and the flow into each state `y` is equal to the flow out of `y`. -/
structure IsStationary (q : X → X → ℝ) (π : X → ℝ) : Prop where
  nonneg : ∀ x, 0 ≤ π x
  hasSum : HasSum π 1
  balance : ∀ y, HasSum (fun x => π x * q x y) (π y * ∑' z, q y z)

theorem tsum_flow {w : X → ℝ} {q : X → X → ℝ} (h : Summable fun p : X × X => w p.1 * q p.1 p.2) :
    (Summable fun y => ∑' x, w x * q x y) ∧ ∑' y, ∑' x, w x * q x y = ∑' x, w x * ∑' y, q x y := by
  have h' : Summable (Function.uncurry fun y x => w x * q x y) := by
    rw [← (Equiv.prodComm X X).summable_iff] at h
    exact h
  refine ⟨h'.prod, ?_⟩
  refine (Summable.tsum_comm (f := fun x y => w x * q x y) h).trans ?_
  exact tsum_congr fun x => tsum_mul_left

/-- A chain that is irreducible on a set `S` of states and has bounded rates on `S` has at most one stationary distribution
that is concentrated on `S`. -/
theorem IsStationary.unique {q : X → X → ℝ} {S : Set X} {Λ : ℝ} (hq : ∀ x y, 0 ≤ q x y) (hqs : ∀ x, Summable (q x))
    (hΛ : ∀ x ∈ S, ∑' y, q x y ≤ Λ) (hirr : ∀ x ∈ S, ∀ y ∈ S, Relation.ReflTransGen (fun x y => 0 < q x y) x y)
    {π σ : X → ℝ} (hπ : IsStationary q π) (hσ : IsStationary q σ) (hπS : ∀ x ∉ S, π x = 0) (hσS : ∀ x ∉ S, σ x = 0) :
    π = σ := by
  obtain ⟨ν, hν⟩ : ∃ ν : X → ℝ, ν = fun x => σ x - π x := ⟨_, rfl⟩
  have hνs : HasSum ν 0 := by rw [hν]; simpa using hσ.hasSum.sub hπ.hasSum
  have hνb (y : X) : HasSum (fun x => ν x * q x y) (ν y * ∑' z, q y z) := by
    have := (hσ.balance y).sub (hπ.balance y)
    simpa only [hν, sub_mul] using this
  have hνa : Summable fun x => |ν x| := hνs.summable.abs
  obtain ⟨out, hout⟩ : ∃ out : X → ℝ, out = fun x => ∑' z, q x z := ⟨_, rfl⟩
  have hνb (y : X) : HasSum (fun x => ν x * q x y) (ν y * out y) := by rw [hout]; exact hνb y
  have hout0 (x) : 0 ≤ out x := by rw [hout]; exact tsum_nonneg (hq x)
  have hflow : Summable fun x => |ν x| * out x :=
    Summable.of_nonneg_of_le (fun x => mul_nonneg (abs_nonneg _) (hout0 x))
      (fun x => by
        by_cases hx : x ∈ S
        · exact mul_le_mul_of_nonneg_left (by rw [hout]; exact hΛ x hx) (abs_nonneg _)
        · simp [hν, hπS x hx, hσS x hx]) (hνa.mul_right Λ)
  have hjoint : Summable fun p : X × X => |ν p.1| * q p.1 p.2 := by
    have h0 (p : X × X) : 0 ≤ |ν p.1| * q p.1 p.2 := mul_nonneg (abs_nonneg (ν p.1)) (hq p.1 p.2)
    refine (summable_prod_of_nonneg (f := fun p : X × X => |ν p.1| * q p.1 p.2) h0).2 ⟨fun x => (hqs x).mul_left |ν x|, ?_⟩
    simpa only [tsum_mul_left, hout] using hflow
  have hcol (y : X) : Summable fun x => |ν x| * q x y :=
    hjoint.comp_injective (i := fun x : X => ((x, y) : X × X)) fun _ _ h => congrArg Prod.fst h
  -- the absolute value is subinvariant, so it is invariant
  have hsub (y : X) : |ν y| * out y ≤ ∑' x, |ν x| * q x y := by
    have h1 : |ν y| * out y = |∑' x, ν x * q x y| := by
      rw [(hνb y).tsum_eq, abs_mul, abs_of_nonneg (hout0 y)]
    rw [h1]
    have h2 (x : X) : ‖ν x * q x y‖ = |ν x| * q x y := by rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (hq x y)]
    have h3 := norm_tsum_le_tsum_norm (f := fun x => ν x * q x y) ((hcol y).congr fun x => (h2 x).symm)
    exact h3.trans_eq (tsum_congr h2)
  obtain ⟨hcols, htot⟩ := tsum_flow (w := fun x => |ν x|) hjoint
  have htot : ∑' y, ∑' x, |ν x| * q x y = ∑' y, |ν y| * out y := by rw [hout]; exact htot
  have heq (y : X) : |ν y| * out y = ∑' x, |ν x| * q x y := by
    have h1 : HasSum (fun y => ∑' x, |ν x| * q x y - |ν y| * out y) 0 := by
      have := hcols.hasSum.sub hflow.hasSum
      rwa [htot, sub_self] at this
    have h2 := (hasSum_zero_iff_of_nonneg fun y => sub_nonneg.2 (hsub y)).1 h1
    have h3 := congrFun h2 y
    simp only [Pi.zero_apply] at h3; linarith
  -- the positive part
  have hpos (y : X) : HasSum (fun x => (|ν x| + ν x) * q x y) ((|ν y| + ν y) * out y) := by
    have := ((hcol y).hasSum_iff.2 (heq y).symm).add (hνb y)
    simpa only [add_mul] using this
  have hprop {x y : X} (hxy : 0 < q x y) (hx : 0 < ν x) : 0 < ν y := by
    by_contra hy
    have h1 : |ν y| + ν y = 0 := by rw [abs_of_nonpos (not_lt.1 hy)]; ring
    have h2 := hpos y
    rw [h1, zero_mul] at h2
    have h3 := congrFun ((hasSum_zero_iff_of_nonneg fun z =>
      mul_nonneg (by linarith [neg_abs_le (ν z)]) (hq z y)).1 h2) x
    have h4 : 0 < |ν x| + ν x := add_pos (abs_pos.2 hx.ne') hx
    exact (mul_pos h4 hxy).ne' h3
  have hνle (x : X) : ν x ≤ 0 := by
    by_contra hx
    rw [not_le] at hx
    have hxS : x ∈ S := by
      by_contra h; simp [hν, hπS x h, hσS x h] at hx
    have hpath (z) (hz : Relation.ReflTransGen (fun x y => 0 < q x y) x z) : 0 < ν z := by
      induction hz with
      | refl => exact hx
      | tail _ h ih => exact hprop h ih
    have hall (y : X) : 0 ≤ ν y := by
      by_cases hy : y ∈ S
      · refine le_of_lt ?_
        have h := hirr x hxS y hy
        exact hpath y h
      · simp [hν, hπS y hy, hσS y hy]
    have h0 := congrFun ((hasSum_zero_iff_of_nonneg hall).1 hνs) x
    exact hx.ne' h0
  have h1 : HasSum (fun x => -ν x) 0 := by simpa using hνs.neg
  have h2 := (hasSum_zero_iff_of_nonneg fun x => neg_nonneg.2 (hνle x)).1 h1
  ext x
  have := congrFun h2 x
  simp only [hν, Pi.zero_apply] at this; linarith

end Chain

/-! ### Sums over the states of a network -/

/-- The sum of a product over all tuples is the product of the sums. -/
theorem hasSum_pi_fin (n : ℕ) (f : Fin n → ℕ → ℝ) (hf : ∀ i k, 0 ≤ f i k) (Z : Fin n → ℝ) (hZ : ∀ i, HasSum (f i) (Z i)) :
    HasSum (fun x : Fin n → ℕ => ∏ i, f i (x i)) (∏ i, Z i) := by
  induction n with
  | zero =>
    simp only [univ_eq_empty, prod_empty]
    exact hasSum_unique _
  | succ n ih =>
    have ih := ih (fun i => f i.succ) (fun i => hf i.succ) (fun i => Z i.succ) fun i => hZ i.succ
    have hs : Summable fun p : ℕ × (Fin n → ℕ) => f 0 p.1 * ∏ i : Fin n, f i.succ (p.2 i) :=
      summable_mul_of_summable_norm (f := f 0) (g := fun y : Fin n → ℕ => ∏ i : Fin n, f i.succ (y i)) 
        (by simpa only [Real.norm_eq_abs] using (hZ 0).summable.abs)
        (by simpa only [Real.norm_eq_abs] using ih.summable.abs)
    have h := (hZ 0).mul ih hs
    rw [Fin.prod_univ_succ, ← (Fin.insertNthEquiv (fun _ : Fin (n + 1) => ℕ) 0).hasSum_iff]
    refine h.congr_fun fun p => ?_
    simp [Fin.prod_univ_succ]

theorem hasSum_pi {J : Type*} [Fintype J] {f : J → ℕ → ℝ} (hf : ∀ i k, 0 ≤ f i k) {Z : J → ℝ}
    (hZ : ∀ i, HasSum (f i) (Z i)) : HasSum (fun x : J → ℕ => ∏ i, f i (x i)) (∏ i, Z i) := by
  have e := Fintype.equivFin J
  have h := hasSum_pi_fin _ (fun i => f (e.symm i)) (fun i => hf _) (fun i => Z (e.symm i)) fun i => hZ _
  rw [e.symm.prod_comp Z, ← (Equiv.arrowCongr e (Equiv.refl ℕ)).hasSum_iff] at h
  convert h using 1
  ext x
  rw [← e.symm.prod_comp]
  simp [Equiv.arrowCongr]

/-! ### Networks -/

/-- A network of queues with exponential service times. Customers arrive from outside at the node `i` in a Poisson stream
of rate `arrival i`; if there are `k` customers at the node `i`, then the service is completed at the rate `service i k`;
a customer who leaves the node `i` goes to the node `j` with probability `route i j`, and leaves the network with
probability `1 - ∑ j, route i j`. -/
structure Network (J : Type*) [Fintype J] where
  arrival : J → ℝ
  service : J → ℕ → ℝ
  route : J → J → ℝ
  arrival_nonneg : ∀ i, 0 ≤ arrival i
  service_zero : ∀ i, service i 0 = 0
  service_pos : ∀ i k, 0 < service i (k + 1)
  route_nonneg : ∀ i j, 0 ≤ route i j
  route_le : ∀ i, ∑ j, route i j ≤ 1

variable {J : Type*} [Fintype J] [DecidableEq J]

/-- One customer at the node `i`. -/
def e (i : J) : J → ℕ := Pi.single i 1

theorem e_self (i : J) : e i i = 1 := by simp [e]

theorem sum_e (i : J) : ∑ j, e i j = 1 := by simp [e]

theorem sub_add_e {m : J → ℕ} {i : J} (h : 0 < m i) : m - e i + e i = m := by
  ext j; by_cases hj : j = i
  · subst hj; simp [e]; omega
  · simp [e, hj]

theorem add_sub_e (m : J → ℕ) (i : J) : m + e i - e i = m := by ext j; simp

namespace Network

variable (N : Network J)

theorem service_nonneg (i : J) (k : ℕ) : 0 ≤ N.service i k := by
  cases k with
  | zero => exact (N.service_zero i).ge
  | succ k => exact (N.service_pos i k).le

/-- The transition rates of the process of queue lengths: an arrival from outside, a customer who leaves the network, and
a customer who goes from `i` to `j`. (A customer who returns to the same node does not change the state.) -/
noncomputable def rate (m n : J → ℕ) : ℝ :=
  (∑ i, if n = m + e i then N.arrival i else 0) +
    (∑ i, if n = m - e i then N.service i (m i) * (1 - ∑ j, N.route i j) else 0) +
      ∑ i, ∑ j, if n = m - e i + e j then N.service i (m i) * N.route i j else 0

theorem rate_nonneg (m n : J → ℕ) : 0 ≤ N.rate m n := by
  refine add_nonneg (add_nonneg (sum_nonneg fun i _ => ?_) (sum_nonneg fun i _ => ?_))
    (sum_nonneg fun i _ => sum_nonneg fun j _ => ?_)
  · split_ifs; exacts [N.arrival_nonneg i, le_rfl]
  · split_ifs; exacts [mul_nonneg (N.service_nonneg i _) (sub_nonneg.2 (N.route_le i)), le_rfl]
  · split_ifs; exacts [mul_nonneg (N.service_nonneg i _) (N.route_nonneg i j), le_rfl]

/-- The total rate at which the state `m` is left. -/
theorem hasSum_rate (m : J → ℕ) : HasSum (N.rate m) (∑ i, N.arrival i + ∑ i, N.service i (m i)) := by
  have h1 : HasSum (fun n => ∑ i, if n = m + e i then N.arrival i else 0) (∑ i, N.arrival i) :=
    hasSum_sum fun i _ => hasSum_ite_eq _ _
  have h2 : HasSum (fun n => ∑ i, if n = m - e i then N.service i (m i) * (1 - ∑ j, N.route i j) else 0)
      (∑ i, N.service i (m i) * (1 - ∑ j, N.route i j)) := hasSum_sum fun i _ => hasSum_ite_eq _ _
  have h3 : HasSum (fun n => ∑ i, ∑ j, if n = m - e i + e j then N.service i (m i) * N.route i j else 0)
      (∑ i, ∑ j, N.service i (m i) * N.route i j) :=
    hasSum_sum fun i _ => hasSum_sum fun j _ => hasSum_ite_eq _ _
  have h : ∑ i, N.arrival i + ∑ i, N.service i (m i) =
      ∑ i, N.arrival i + ∑ i, N.service i (m i) * (1 - ∑ j, N.route i j) +
        ∑ i, ∑ j, N.service i (m i) * N.route i j := by
    have h4 : ∑ i, N.service i (m i) =
        ∑ i, N.service i (m i) * (1 - ∑ j, N.route i j) + ∑ i, ∑ j, N.service i (m i) * N.route i j := by
      rw [← sum_add_distrib]
      refine sum_congr rfl fun i _ => ?_
      rw [← mul_sum]; ring
    rw [add_assoc, ← h4]
  rw [h]
  exact (h1.add h2).add h3

theorem rate_arrival_pos {i : J} (h : 0 < N.arrival i) (m : J → ℕ) : 0 < N.rate m (m + e i) := by
  refine add_pos_of_pos_of_nonneg (add_pos_of_pos_of_nonneg ?_ (sum_nonneg fun i _ => ?_))
    (sum_nonneg fun i _ => sum_nonneg fun j _ => ?_)
  · refine sum_pos' (fun i _ => ?_) ⟨i, mem_univ _, by simpa using h⟩
    split_ifs; exacts [N.arrival_nonneg i, le_rfl]
  · split_ifs; exacts [mul_nonneg (N.service_nonneg i _) (sub_nonneg.2 (N.route_le i)), le_rfl]
  · split_ifs; exacts [mul_nonneg (N.service_nonneg i _) (N.route_nonneg i j), le_rfl]

theorem rate_exit_pos {i : J} (h : ∑ j, N.route i j < 1) (m : J → ℕ) : 0 < N.rate (m + e i) m := by
  refine add_pos_of_pos_of_nonneg (add_pos_of_nonneg_of_pos (sum_nonneg fun i _ => ?_) ?_)
    (sum_nonneg fun i _ => sum_nonneg fun j _ => ?_)
  · split_ifs; exacts [N.arrival_nonneg i, le_rfl]
  · refine sum_pos' (fun i _ => ?_) ⟨i, mem_univ _, ?_⟩
    · split_ifs; exacts [mul_nonneg (N.service_nonneg i _) (sub_nonneg.2 (N.route_le i)), le_rfl]
    · rw [if_pos (add_sub_e m i).symm, Pi.add_apply, e_self]
      exact mul_pos (N.service_pos i _) (sub_pos.2 h)
  · split_ifs; exacts [mul_nonneg (N.service_nonneg i _) (N.route_nonneg i j), le_rfl]

theorem rate_route_pos {i j : J} (h : 0 < N.route i j) (m : J → ℕ) : 0 < N.rate (m + e i) (m + e j) := by
  refine add_pos_of_nonneg_of_pos (add_nonneg (sum_nonneg fun i _ => ?_) (sum_nonneg fun i _ => ?_)) ?_
  · split_ifs; exacts [N.arrival_nonneg i, le_rfl]
  · split_ifs; exacts [mul_nonneg (N.service_nonneg i _) (sub_nonneg.2 (N.route_le i)), le_rfl]
  · have h0 (x y : J → ℕ) (i j : J) : 0 ≤ if y = x - e i + e j then N.service i (x i) * N.route i j else 0 := by
      split_ifs; exacts [mul_nonneg (N.service_nonneg i _) (N.route_nonneg i j), le_rfl]
    refine sum_pos' (fun i _ => sum_nonneg fun j _ => h0 _ _ i j) ⟨i, mem_univ _, ?_⟩
    refine sum_pos' (fun j _ => h0 _ _ i j) ⟨j, mem_univ _, ?_⟩
    rw [add_sub_e, if_pos rfl, Pi.add_apply, e_self]
    exact mul_pos (N.service_pos i _) h

/-- A customer can move along every path of the routing. -/
theorem reach_route {i j : J} (h : Relation.ReflTransGen (fun i j => 0 < N.route i j) i j) (m : J → ℕ) :
    Relation.ReflTransGen (fun x y => 0 < N.rate x y) (m + e i) (m + e j) := by
  induction h with
  | refl => exact .refl
  | tail _ h ih => exact ih.tail (N.rate_route_pos h m)

/-! ### The balance equations for the product form -/

theorem hasSum_source_arrival (f : (J → ℕ) → ℝ) (n : J → ℕ) (i : J) :
    HasSum (fun m => if n = m + e i then f m else 0) (if 0 < n i then f (n - e i) else 0) := by
  by_cases h : 0 < n i
  · rw [if_pos h]
    have h1 := hasSum_single (f := fun m => if n = m + e i then f m else 0) (n - e i) fun m hm => by
      refine if_neg fun h2 => hm ?_
      rw [h2, add_sub_e]
    rwa [if_pos (sub_add_e h).symm] at h1
  · rw [if_neg h]
    convert hasSum_zero with m
    refine if_neg fun h2 => h ?_
    rw [h2, Pi.add_apply, e_self]; omega

theorem hasSum_source_exit {f : (J → ℕ) → ℝ} {i : J} (hf : ∀ m, m i = 0 → f m = 0) (n : J → ℕ) :
    HasSum (fun m => if n = m - e i then f m else 0) (f (n + e i)) := by
  have h1 := hasSum_single (f := fun m => if n = m - e i then f m else 0) (n + e i) fun m hm => by
    by_cases h : m i = 0
    · rw [hf m h, ite_self]
    · refine if_neg fun h2 => hm ?_
      rw [h2, sub_add_e (Nat.pos_of_ne_zero h)]
  rwa [if_pos (add_sub_e n i).symm] at h1

theorem hasSum_source_route {f : (J → ℕ) → ℝ} {i : J} (hf : ∀ m, m i = 0 → f m = 0) (n : J → ℕ) (j : J) :
    HasSum (fun m => if n = m - e i + e j then f m else 0) (if 0 < n j then f (n - e j + e i) else 0) := by
  by_cases h : 0 < n j
  · rw [if_pos h]
    convert hasSum_source_exit hf (n - e j) using 1
    ext m
    congr 1
    refine propext ⟨fun h2 => by rw [h2, add_sub_e], fun h2 => by rw [← h2, sub_add_e h]⟩
  · rw [if_neg h]
    convert hasSum_zero with m
    refine if_neg fun h2 => h ?_
    rw [h2, Pi.add_apply, e_self]; omega

/-- The unnormalized weight of `k` customers at the node `i`, if `v i` is the rate at which customers come to `i`. -/
noncomputable def weight (v : J → ℝ) (i : J) (k : ℕ) : ℝ := ∏ l ∈ range k, v i / N.service i (l + 1)

/-- The unnormalized product form. -/
noncomputable def prodForm (v : J → ℝ) (n : J → ℕ) : ℝ := ∏ i, N.weight v i (n i)

theorem weight_nonneg {v : J → ℝ} (hv : ∀ i, 0 ≤ v i) (i : J) (k : ℕ) : 0 ≤ N.weight v i k :=
  prod_nonneg fun l _ => div_nonneg (hv i) (N.service_pos i l).le

theorem prodForm_add (v : J → ℝ) (n : J → ℕ) (i : J) :
    N.prodForm v (n + e i) * N.service i (n i + 1) = v i * N.prodForm v n := by
  have h1 : ∏ j ∈ univ.erase i, N.weight v j ((n + e i) j) = ∏ j ∈ univ.erase i, N.weight v j (n j) :=
    prod_congr rfl fun j hj => by simp [e, ne_of_mem_erase hj]
  rw [prodForm, prodForm, ← mul_prod_erase univ _ (mem_univ i), ← mul_prod_erase univ _ (mem_univ i), h1, Pi.add_apply,
    e_self, weight, weight, prod_range_succ]
  have := (N.service_pos i (n i)).ne'
  field_simp

/-- The balance equations. The traffic equations say that `v i` is the total rate at which customers come to `i`. -/
theorem balance_prodForm {v : J → ℝ} (hv : ∀ j, v j = N.arrival j + ∑ i, v i * N.route i j) (n : J → ℕ) :
    HasSum (fun m => N.prodForm v m * N.rate m n)
      (N.prodForm v n * (∑ i, N.arrival i + ∑ i, N.service i (n i))) := by
  set p := N.prodForm v with hp
  have h1 : HasSum (fun m => ∑ i, if n = m + e i then p m * N.arrival i else 0)
      (∑ i, if 0 < n i then p (n - e i) * N.arrival i else 0) :=
    hasSum_sum fun i _ => hasSum_source_arrival (fun m => p m * N.arrival i) n i
  have h2 : HasSum (fun m => ∑ i, if n = m - e i then p m * (N.service i (m i) * (1 - ∑ j, N.route i j)) else 0)
      (∑ i, p (n + e i) * (N.service i ((n + e i) i) * (1 - ∑ j, N.route i j))) :=
    hasSum_sum fun i _ => hasSum_source_exit (f := fun m => p m * (N.service i (m i) * (1 - ∑ j, N.route i j)))
      (fun m hm => by simp only [hm, N.service_zero]; ring) n
  have h3 : HasSum (fun m => ∑ i, ∑ j, if n = m - e i + e j then p m * (N.service i (m i) * N.route i j) else 0)
      (∑ i, ∑ j, if 0 < n j then p (n - e j + e i) * (N.service i ((n - e j + e i) i) * N.route i j) else 0) :=
    hasSum_sum fun i _ => hasSum_sum fun j _ =>
      hasSum_source_route (f := fun m => p m * (N.service i (m i) * N.route i j))
        (fun m hm => by simp only [hm, N.service_zero]; ring) n j
  have hfun : (fun m => p m * N.rate m n) = fun m =>
      (∑ i, if n = m + e i then p m * N.arrival i else 0) +
        (∑ i, if n = m - e i then p m * (N.service i (m i) * (1 - ∑ j, N.route i j)) else 0) +
          ∑ i, ∑ j, if n = m - e i + e j then p m * (N.service i (m i) * N.route i j) else 0 := by
    ext m
    rw [rate, mul_add, mul_add, mul_sum, mul_sum, mul_sum]
    simp only [mul_sum, mul_ite, mul_zero]
  rw [hfun]
  convert (h1.add h2).add h3 using 1
  have hp1 (m : J → ℕ) (i : J) : p (m + e i) * N.service i ((m + e i) i) = v i * p m := by
    rw [Pi.add_apply, e_self]; exact N.prodForm_add v m i
  -- the customers who leave the network
  have e2 : ∑ i, p (n + e i) * (N.service i ((n + e i) i) * (1 - ∑ j, N.route i j)) = p n * ∑ i, N.arrival i := by
    have h4 : ∑ i, v i = ∑ i, N.arrival i + ∑ i, v i * ∑ j, N.route i j := by
      conv_lhs => rw [sum_congr rfl fun j _ => hv j]
      rw [sum_add_distrib, sum_comm]; simp only [mul_sum]
    calc _ = ∑ i, (p n * v i - p n * (v i * ∑ j, N.route i j)) := sum_congr rfl fun i _ => by
          rw [← mul_assoc, hp1]; ring
      _ = p n * ∑ i, N.arrival i := by rw [sum_sub_distrib, ← mul_sum, ← mul_sum, h4]; ring
  -- the customers who come to a node
  have e3 : (∑ i, if 0 < n i then p (n - e i) * N.arrival i else 0) +
      (∑ i, ∑ j, if 0 < n j then p (n - e j + e i) * (N.service i ((n - e j + e i) i) * N.route i j) else 0) =
        p n * ∑ i, N.service i (n i) := by
    rw [sum_comm, ← sum_add_distrib, mul_sum]
    refine sum_congr rfl fun j _ => ?_
    by_cases h : 0 < n j
    · simp only [if_pos h, ← mul_assoc, hp1]
      have h4 := hp1 (n - e j) j
      rw [sub_add_e h] at h4
      rw [h4, hv j, add_mul, sum_mul]
      congr 1
      · ring
      · exact sum_congr rfl fun i _ => by ring
    · simp only [if_neg h, sum_const_zero, add_zero]
      rw [Nat.eq_zero_of_not_pos h, N.service_zero, mul_zero]
  rw [e2, mul_add, ← e3]; ring

end Network

end Thousand.Queueing
