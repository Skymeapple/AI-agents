import Thousand.Probability3Queueing
import Mathlib.Algebra.Order.Antidiag.Pi

/-!
# Jackson's theorem, the Gordon–Newell theorem and the arrival theorem
-/

set_option autoImplicit false

open Finset Thousand.Queueing

namespace Thousand.QueueingNetworks

variable {J : Type*} [Fintype J] [DecidableEq J] (N : Network J)

/-- The state `m + e i + e j - ...`: every state with a customer is of the form `m + e i`. -/
theorem exists_eq_add_e {n : J → ℕ} (h : ∑ i, n i ≠ 0) : ∃ m i, n = m + e i := by
  obtain ⟨i, -, hi⟩ := exists_ne_zero_of_sum_ne_zero h
  exact ⟨n - e i, i, (sub_add_e (Nat.pos_of_ne_zero hi)).symm⟩

theorem sum_add_e (m : J → ℕ) (i : J) : ∑ j, (m + e i) j = ∑ j, m j + 1 := by
  simp only [Pi.add_apply, sum_add_distrib, sum_e]

/-! ### Open networks -/

/-- There is a path of the routing from the node `i` to the node `j`. -/
def Path (i j : J) : Prop := Relation.ReflTransGen (fun i j => 0 < N.route i j) i j

/-- The network is open: customers from outside can come to every node, and customers can leave the network from every
node. -/
def IsOpen : Prop :=
  (∀ j, ∃ i, 0 < N.arrival i ∧ Path N i j) ∧ ∀ i, ∃ j, Path N i j ∧ ∑ k, N.route j k < 1

theorem irreducible_open {N : Network J} (hN : IsOpen N) (m n : J → ℕ) :
    Relation.ReflTransGen (fun x y => 0 < N.rate x y) m n := by
  have hup (m : J → ℕ) (j : J) : Relation.ReflTransGen (fun x y => 0 < N.rate x y) m (m + e j) := by
    obtain ⟨i, hi, hij⟩ := hN.1 j
    exact .head (N.rate_arrival_pos hi m) (N.reach_route hij m)
  have hdown (m : J → ℕ) (i : J) : Relation.ReflTransGen (fun x y => 0 < N.rate x y) (m + e i) m := by
    obtain ⟨j, hij, hj⟩ := hN.2 i
    exact (N.reach_route hij m).tail (N.rate_exit_pos hj m)
  have h0 (k : ℕ) : ∀ n : J → ℕ, ∑ i, n i = k → Relation.ReflTransGen (fun x y => 0 < N.rate x y) n 0 ∧
      Relation.ReflTransGen (fun x y => 0 < N.rate x y) 0 n := by
    induction k with
    | zero =>
      intro n hn
      have : n = 0 := by ext i; exact (sum_eq_zero_iff.1 hn) i (mem_univ i)
      rw [this]; exact ⟨.refl, .refl⟩
    | succ k ih =>
      intro n hn
      obtain ⟨m, i, rfl⟩ := exists_eq_add_e (n := n) (by omega)
      rw [sum_add_e] at hn
      have := ih m (by omega)
      exact ⟨(hdown m i).trans this.1, this.2.trans (hup m i)⟩
  exact (h0 _ m rfl).1.trans (h0 _ n rfl).2

/-- The product form distribution of an open network: the numbers of customers at the nodes are independent, and the
probability of `k` customers at the node `i` is proportional to `v i ^ k / (service i 1 ⋯ service i k)`. -/
noncomputable def openDist (v : J → ℝ) (n : J → ℕ) : ℝ := ∏ i, N.weight v i (n i) / ∑' k, N.weight v i k

/-- **Jackson's theorem** for general service rates: if `v` solves the traffic equations and the weights of every node
are summable, then the product form is a stationary distribution. If the network is open and the service rates are
bounded, it is the only one. -/
theorem jackson_general {v : J → ℝ} (hv0 : ∀ i, 0 ≤ v i) (hv : ∀ j, v j = N.arrival j + ∑ i, v i * N.route i j)
    (hs : ∀ i, Summable (N.weight v i)) :
    IsStationary N.rate (openDist N v) ∧
      (IsOpen N → (∃ M, ∀ i k, N.service i k ≤ M) → ∀ σ, IsStationary N.rate σ → σ = openDist N v) := by
  have hw := N.weight_nonneg hv0
  have hZ (i : J) : 0 < ∑' k, N.weight v i k := by
    have h1 := (hs i).sum_le_tsum {0} fun k _ => hw i k
    simp only [sum_singleton, Network.weight, range_zero, prod_empty] at h1
    exact lt_of_lt_of_le one_pos h1
  have hst : IsStationary N.rate (openDist N v) := by
    refine ⟨fun n => prod_nonneg fun i _ => div_nonneg (hw i _) (hZ i).le, ?_, fun n => ?_⟩
    · have h1 := hasSum_pi (f := fun i k => N.weight v i k / ∑' k, N.weight v i k)
        (fun i k => div_nonneg (hw i _) (hZ i).le) (Z := fun _ => 1) fun i => by
          have := (hs i).hasSum.div_const (∑' k, N.weight v i k)
          rwa [div_self (hZ i).ne'] at this
      rwa [prod_const_one] at h1
    · have e1 (m : J → ℕ) : openDist N v m = (∏ i, ∑' k, N.weight v i k)⁻¹ * N.prodForm v m := by
        rw [openDist, prod_div_distrib, div_eq_inv_mul, Network.prodForm]
      simp only [e1, mul_assoc, (N.hasSum_rate n).tsum_eq]
      exact (N.balance_prodForm hv n).mul_left _
  refine ⟨hst, fun hopen ⟨M, hM⟩ σ hσ => ?_⟩
  refine IsStationary.unique (S := Set.univ) (Λ := ∑ i, N.arrival i + ∑ _i : J, M) N.rate_nonneg
    (fun m => (N.hasSum_rate m).summable) (fun m _ => ?_) (fun m _ n _ => irreducible_open hopen m n) hσ hst
    (fun _ h => absurd (Set.mem_univ _) h) (fun _ h => absurd (Set.mem_univ _) h)
  rw [(N.hasSum_rate m).tsum_eq]
  exact add_le_add le_rfl (sum_le_sum fun i _ => hM i _)

/-- Q2524990, **Jackson's theorem**: consider an open network of `M/M/1` queues: customers arrive from outside at the node
`i` in a Poisson stream of rate `arrival i`, each node has one server with exponential service times of rate `μ i`, and a
customer who leaves the node `i` goes to the node `j` with probability `route i j` or else leaves the network. Let `v`
solve the traffic equations `v j = arrival j + ∑ i, v i * route i j`, and let the utilization `ρ i = v i / μ i` be less
than 1 at every node. Then the equilibrium distribution exists, it is unique, and it is the product of the geometric
distributions `(1 - ρ i) * ρ i ^ k` of the single queues. -/
theorem jackson {μ v : J → ℝ} (hμ : ∀ i k, N.service i (k + 1) = μ i) (hopen : IsOpen N) (hv0 : ∀ i, 0 ≤ v i)
    (hv : ∀ j, v j = N.arrival j + ∑ i, v i * N.route i j) (hρ : ∀ i, v i / μ i < 1) (σ : (J → ℕ) → ℝ) :
    IsStationary N.rate σ ↔ σ = fun n => ∏ i, (1 - v i / μ i) * (v i / μ i) ^ n i := by
  have hμ0 (i : J) : 0 < μ i := by rw [← hμ i 0]; exact N.service_pos i 0
  have hρ0 (i : J) : 0 ≤ v i / μ i := div_nonneg (hv0 i) (hμ0 i).le
  have hw (i : J) (k : ℕ) : N.weight v i k = (v i / μ i) ^ k := by
    simp only [Network.weight, hμ, prod_const, card_range]
  have hsum (i : J) : HasSum (N.weight v i) (1 - v i / μ i)⁻¹ := by
    have := hasSum_geometric_of_lt_one (hρ0 i) (hρ i)
    rwa [show N.weight v i = fun k => (v i / μ i) ^ k from funext (hw i)]
  have hd : openDist N v = fun n => ∏ i, (1 - v i / μ i) * (v i / μ i) ^ n i := by
    ext n; refine prod_congr rfl fun i _ => ?_
    rw [(hsum i).tsum_eq, hw, div_inv_eq_mul, mul_comm]
  have h := jackson_general N hv0 hv fun i => (hsum i).summable
  rw [hd] at h
  refine ⟨fun hσ => h.2 hopen ⟨∑ i, μ i, fun i k => ?_⟩ σ hσ, fun hσ => hσ ▸ h.1⟩
  have h1 : μ i ≤ ∑ i, μ i := single_le_sum (fun i _ => (hμ0 i).le) (mem_univ i)
  cases k with
  | zero => rw [N.service_zero]; exact (hμ0 i).le.trans h1
  | succ k => rw [hμ]; exact h1

/-! ### Closed networks -/

/-- The network is closed: no customer comes from outside, and no customer leaves. -/
structure IsClosed : Prop where
  arrival : ∀ i, N.arrival i = 0
  route : ∀ i, ∑ j, N.route i j = 1

/-- The normalizing constant: the sum of the product form over all distributions of `K` customers to the nodes. -/
noncomputable def normConst (v : J → ℝ) (K : ℕ) : ℝ := ∑ n ∈ piAntidiag univ K, N.prodForm v n

/-- The product form distribution of a closed network with `K` customers. -/
noncomputable def closedDist (v : J → ℝ) (K : ℕ) (n : J → ℕ) : ℝ :=
  if ∑ i, n i = K then N.prodForm v n / normConst N v K else 0

theorem closedDist_of_eq {v : J → ℝ} {K : ℕ} {n : J → ℕ} (h : ∑ i, n i = K) :
    closedDist N v K n = N.prodForm v n / normConst N v K := if_pos h

theorem closedDist_of_ne {v : J → ℝ} {K : ℕ} {n : J → ℕ} (h : ∑ i, n i ≠ K) : closedDist N v K n = 0 := if_neg h

theorem mem_piAntidiag_univ {K : ℕ} {n : J → ℕ} : n ∈ piAntidiag univ K ↔ ∑ i, n i = K := by
  simp [mem_piAntidiag]

theorem prodForm_pos {v : J → ℝ} (hv : ∀ i, 0 < v i) (n : J → ℕ) : 0 < N.prodForm v n :=
  prod_pos fun i _ => prod_pos fun l _ => div_pos (hv i) (N.service_pos i l)

theorem normConst_pos [Nonempty J] {v : J → ℝ} (hv : ∀ i, 0 < v i) (K : ℕ) : 0 < normConst N v K := by
  obtain ⟨i⟩ := ‹Nonempty J›
  exact sum_pos (fun n _ => prodForm_pos N hv n) ⟨Pi.single i K, mem_piAntidiag_univ.2 (by simp)⟩

theorem hasSum_closedDist [Nonempty J] {v : J → ℝ} (hv : ∀ i, 0 < v i) (K : ℕ) : HasSum (closedDist N v K) 1 := by
  have h1 : HasSum (closedDist N v K) (∑ n ∈ piAntidiag univ K, closedDist N v K n) :=
    hasSum_sum_of_ne_finset_zero fun n hn => if_neg fun h => hn (mem_piAntidiag_univ.2 h)
  have h2 : ∑ n ∈ piAntidiag univ K, closedDist N v K n = 1 := by
    rw [sum_congr rfl fun n hn => closedDist_of_eq N (mem_piAntidiag_univ.1 hn), ← sum_div]
    exact div_self (normConst_pos N hv K).ne'
  rwa [h2] at h1

/-- The number of customers in a closed network does not change. -/
theorem sum_eq_of_rate_ne_zero {N : Network J} (hN : IsClosed N) {m n : J → ℕ} (h : N.rate m n ≠ 0) :
    ∑ i, m i = ∑ i, n i := by
  by_contra hne
  refine h ?_
  have hsub {i : J} (hi : N.service i (m i) ≠ 0) : m - e i + e i = m :=
    sub_add_e (Nat.pos_of_ne_zero fun h0 => hi (by rw [h0, N.service_zero]))
  simp only [Network.rate, hN.arrival, hN.route, sub_self, mul_zero, ite_self, sum_const_zero, zero_add]
  refine sum_eq_zero fun i _ => sum_eq_zero fun j _ => ?_
  by_cases hi : N.service i (m i) = 0
  · rw [hi, zero_mul, ite_self]
  · refine if_neg fun h1 => hne ?_
    rw [h1, sum_add_e, ← sum_add_e _ i, hsub hi]

theorem irreducible_closed {N : Network J} (hN : ∀ i j, Path N i j) (K : ℕ) :
    ∀ x y k : J → ℕ, ∑ i, x i = K → ∑ i, y i = K →
      Relation.ReflTransGen (fun x y => 0 < N.rate x y) (x + k) (y + k) := by
  induction K with
  | zero =>
    intro x y k hx hy
    have h1 : x = y := by
      ext i; rw [(sum_eq_zero_iff.1 hx) i (mem_univ i), (sum_eq_zero_iff.1 hy) i (mem_univ i)]
    rw [h1]
  | succ K ih =>
    intro x y k hx hy
    obtain ⟨x, i, rfl⟩ := exists_eq_add_e (n := x) (by omega)
    obtain ⟨y, j, rfl⟩ := exists_eq_add_e (n := y) (by omega)
    rw [sum_add_e] at hx hy
    have h1 := N.reach_route (hN i j) (x + k)
    have h2 := ih x y (k + e j) (by omega) (by omega)
    rw [show x + e i + k = x + k + e i by abel, show y + e j + k = y + (k + e j) by abel]
    rw [← add_assoc x] at h2
    exact h1.trans h2

/-- Q5586067, **Gordon–Newell theorem**: consider a closed network with `K` customers and exponential service times, in
which a customer can get from every node to every other node. Let `v` be a positive solution of the traffic equations
`v j = ∑ i, v i * route i j`. Then there is exactly one stationary distribution on the states with `K` customers, and it
is the product form `∏ i, v i ^ n i / (service i 1 ⋯ service i (n i))`, divided by its sum over all these states. (For
single servers with the rates `μ i` the product is `∏ i, (v i / μ i) ^ n i`.) -/
theorem gordon_newell [Nonempty J] (hN : IsClosed N) (hirr : ∀ i j, Path N i j) {v : J → ℝ} (hv0 : ∀ i, 0 < v i)
    (hv : ∀ j, v j = ∑ i, v i * N.route i j) (K : ℕ) (σ : (J → ℕ) → ℝ) :
    (IsStationary N.rate σ ∧ ∀ n, ∑ i, n i ≠ K → σ n = 0) ↔ σ = closedDist N v K := by
  have hst : IsStationary N.rate (closedDist N v K) := by
    refine ⟨fun n => ?_, hasSum_closedDist N hv0 K, fun n => ?_⟩
    · rw [closedDist]; split_ifs
      · exact div_nonneg (prodForm_pos N hv0 n).le (normConst_pos N hv0 K).le
      · exact le_rfl
    · have h1 := N.balance_prodForm (v := v) (fun j => by rw [hN.arrival, zero_add]; exact hv j) n
      rw [(N.hasSum_rate n).tsum_eq]
      have h2 (m : J → ℕ) : closedDist N v K m * N.rate m n =
          (if ∑ i, n i = K then (normConst N v K)⁻¹ else 0) * (N.prodForm v m * N.rate m n) := by
        by_cases h : N.rate m n = 0
        · rw [h]; simp
        · rw [closedDist, sum_eq_of_rate_ne_zero hN h]; split_ifs <;> ring
      simp only [h2]
      convert h1.mul_left (if ∑ i, n i = K then (normConst N v K)⁻¹ else 0) using 1
      rw [closedDist]; split_ifs <;> ring
  constructor
  · rintro ⟨hσ, hσ0⟩
    obtain ⟨Λ, hΛ⟩ := ((piAntidiag univ K).image fun m : J → ℕ => ∑' n, N.rate m n).exists_le
    refine IsStationary.unique (S := {n | ∑ i, n i = K}) (Λ := Λ) N.rate_nonneg (fun m => (N.hasSum_rate m).summable)
      (fun m hm => hΛ _ (mem_image_of_mem _ (mem_piAntidiag_univ.2 hm)))
      (fun m hm n hn => by simpa using irreducible_closed hirr K m n 0 hm hn) hσ hst hσ0 (fun n hn => closedDist_of_ne N hn)
  · rintro rfl
    exact ⟨hst, fun n hn => closedDist_of_ne N hn⟩

/-! ### The arrival theorem -/

/-- The rate, in equilibrium, of the events that a customer comes to the node `j` and sees the other customers in the
state `m`: the customer comes from outside, or completes the service at a node `i` in the state `m + e i` and is routed
to `j`. -/
noncomputable def seenRate (π : (J → ℕ) → ℝ) (j : J) (m : J → ℕ) : ℝ :=
  π m * N.arrival j + ∑ i, π (m + e i) * N.service i (m i + 1) * N.route i j

/-- The distribution of the state that a customer sees when he comes to the node `j`: the fraction of the arrivals at
`j` that see the other customers in the state `m`. -/
noncomputable def arrivalDist (π : (J → ℕ) → ℝ) (j : J) (m : J → ℕ) : ℝ := seenRate N π j m / ∑' m', seenRate N π j m'

theorem arrivalDist_eq {π τ : (J → ℕ) → ℝ} {j : J} {c : ℝ} (hc : c ≠ 0) (hτ : HasSum τ 1)
    (h : ∀ m, seenRate N π j m = c * τ m) : arrivalDist N π j = τ := by
  ext m
  rw [arrivalDist, tsum_congr h, tsum_mul_left, hτ.tsum_eq, h, mul_one, mul_div_cancel_left₀ _ hc]

/-- Q283690, **Arrival theorem** (closed networks): in the equilibrium of a closed network with `K + 1` customers, a
customer who comes to a node `j` sees the other customers distributed as in the equilibrium of the same network with `K`
customers. -/
theorem arrival_theorem [Nonempty J] (hN : IsClosed N) {v : J → ℝ} (hv0 : ∀ i, 0 < v i)
    (hv : ∀ j, v j = ∑ i, v i * N.route i j) (K : ℕ) (j : J) :
    arrivalDist N (closedDist N v (K + 1)) j = closedDist N v K := by
  have hG := (normConst_pos N hv0 K).ne'
  have hG' := (normConst_pos N hv0 (K + 1)).ne'
  refine arrivalDist_eq N (c := v j * normConst N v K / normConst N v (K + 1)) ?_ (hasSum_closedDist N hv0 K) fun m => ?_
  · exact div_ne_zero (mul_ne_zero (hv0 j).ne' hG) hG'
  rw [seenRate, hN.arrival, mul_zero, zero_add]
  have h1 (i : J) : closedDist N v (K + 1) (m + e i) * N.service i (m i + 1) * N.route i j =
      (if ∑ i, m i = K then N.prodForm v m / normConst N v (K + 1) else 0) * (v i * N.route i j) := by
    rw [closedDist, sum_add_e]
    by_cases h : ∑ i, m i = K
    · rw [if_pos (by rw [h]), if_pos h, div_mul_eq_mul_div, N.prodForm_add]; ring
    · rw [if_neg (by omega), if_neg h]; ring
  rw [sum_congr rfl fun i _ => h1 i, ← mul_sum, ← hv j, closedDist]
  split_ifs
  · field_simp
  · ring

/-- The **arrival theorem** for open networks: a customer who comes to a node `j`, from outside or from another node, sees
the other customers in the equilibrium distribution of the network. -/
theorem arrival_theorem_open {v : J → ℝ} (hv0 : ∀ i, 0 ≤ v i) (hv : ∀ j, v j = N.arrival j + ∑ i, v i * N.route i j)
    (hs : ∀ i, Summable (N.weight v i)) {j : J} (hj : v j ≠ 0) :
    arrivalDist N (openDist N v) j = openDist N v := by
  have hst := (jackson_general N hv0 hv hs).1
  refine arrivalDist_eq N hj hst.hasSum fun m => ?_
  have e1 (m : J → ℕ) : openDist N v m = (∏ i, ∑' k, N.weight v i k)⁻¹ * N.prodForm v m := by
    rw [openDist, prod_div_distrib, div_eq_inv_mul, Network.prodForm]
  have h1 (i : J) : openDist N v (m + e i) * N.service i (m i + 1) * N.route i j =
      openDist N v m * (v i * N.route i j) := by
    rw [e1, e1, mul_assoc _ (N.prodForm v (m + e i)), N.prodForm_add]; ring
  rw [seenRate, sum_congr rfl fun i _ => h1 i, ← mul_sum, ← mul_add, ← hv j, mul_comm]

end Thousand.QueueingNetworks
