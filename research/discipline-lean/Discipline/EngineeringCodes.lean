import Mathlib

/-! # Bounds for codes and Reed-Solomon codes (56) -/

namespace Discipline.Codes

open Finset Polynomial

variable {ι α : Type*} [Fintype ι] [DecidableEq ι] [Fintype α] [DecidableEq α]

/-- All distinct words of the code `C` have Hamming distance at least `d`. -/
def MinDist (C : Finset (ι → α)) (d : ℕ) : Prop := ∀ x ∈ C, ∀ y ∈ C, x ≠ y → d ≤ hammingDist x y

/-- The number of words at distance `i` from `x`. -/
theorem card_sphere (x : ι → α) (i : ℕ) : #{y : ι → α | hammingDist x y = i} =
    (Fintype.card ι).choose i * (Fintype.card α - 1) ^ i := by
  have h1 : ({y : ι → α | hammingDist x y = i} : Finset _) = (powersetCard i univ).biUnion
      fun S => Fintype.piFinset fun j => if j ∈ S then univ.erase (x j) else {x j} := by
    ext y
    simp only [mem_filter, mem_univ, true_and, mem_biUnion, mem_powersetCard, subset_univ,
      Fintype.mem_piFinset]
    constructor
    · intro h
      refine ⟨univ.filter fun j => x j ≠ y j, h, fun j => ?_⟩
      by_cases hj : x j = y j
      · simp [hj]
      · simp [hj, Ne.symm hj]
    · rintro ⟨S, hS, hy⟩
      have : ({j | x j ≠ y j} : Finset ι) = S := by
        ext j
        have := hy j
        by_cases hj : j ∈ S
        · simp only [hj, if_true, mem_erase] at this
          simp [hj, this.1.symm]
        · simp only [hj, if_false, mem_singleton] at this
          simp [hj, this]
      rw [hammingDist, this, hS]
  rw [h1, card_biUnion]
  · rw [sum_congr rfl (g := fun _ => (Fintype.card α - 1) ^ i), sum_const, card_powersetCard,
      card_univ, smul_eq_mul]
    intro S hS
    rw [mem_powersetCard] at hS
    have h2 : ∀ j, (if j ∈ S then univ.erase (x j) else {x j} : Finset α).card =
        if j ∈ S then Fintype.card α - 1 else 1 := fun j => by
      by_cases hj : j ∈ S
      · simp [hj, card_erase_of_mem]
      · simp [hj]
    rw [Fintype.card_piFinset]
    simp_rw [h2]
    rw [prod_ite_mem, univ_inter, prod_const, hS.2]
  · intro S _ T _ hST
    rw [Function.onFun, disjoint_left]
    intro y hS hT
    rw [Fintype.mem_piFinset] at hS hT
    refine hST (ext fun j => ?_)
    have a := hS j; have b := hT j
    by_cases h1 : j ∈ S <;> by_cases h2 : j ∈ T <;> simp_all

/-- Entry 56, **Hamming bound** (sphere packing): a code of length `n` over `q` symbols whose words have
pairwise distance at least `2 t + 1` has at most `qⁿ / ∑_{i ≤ t} C(n, i) (q - 1)ⁱ` words. -/
theorem hamming_bound {C : Finset (ι → α)} {t : ℕ} (hC : MinDist C (2 * t + 1)) :
    #C * ∑ i ∈ range (t + 1), (Fintype.card ι).choose i * (Fintype.card α - 1) ^ i ≤
      Fintype.card α ^ Fintype.card ι := by
  have hball : ∀ x : ι → α, #{y : ι → α | hammingDist x y ≤ t} =
      ∑ i ∈ range (t + 1), (Fintype.card ι).choose i * (Fintype.card α - 1) ^ i := fun x => by
    rw [card_eq_sum_card_fiberwise (f := fun y => hammingDist x y) (t := range (t + 1))]
    · refine sum_congr rfl fun i hi => ?_
      rw [← card_sphere x i, filter_filter]
      congr 1
      ext y
      simp only [mem_filter, mem_univ, true_and, and_iff_right_iff_imp]
      rintro rfl
      exact Nat.lt_succ_iff.1 (mem_range.1 hi)
    · intro y hy
      simpa [Nat.lt_succ_iff] using hy
  have hdisj : (C : Set (ι → α)).PairwiseDisjoint fun x => ({y : ι → α | hammingDist x y ≤ t} : Finset _) := by
    intro x hx y hy hxy
    rw [Function.onFun, disjoint_left]
    intro z hz hz'
    simp only [mem_filter, mem_univ, true_and] at hz hz'
    have h1 := hC x hx y hy hxy
    have h2 := hammingDist_triangle x z y
    rw [hammingDist_comm z y] at h2
    omega
  calc _ = ∑ x ∈ C, #{y : ι → α | hammingDist x y ≤ t} := by
        rw [sum_congr rfl fun x _ => hball x, sum_const, smul_eq_mul]
    _ = #(C.biUnion fun x => {y : ι → α | hammingDist x y ≤ t}) := (card_biUnion hdisj).symm
    _ ≤ Fintype.card (ι → α) := card_le_univ _
    _ = _ := by rw [Fintype.card_fun]

/-- Entry 56, **Singleton bound**: a code of length `n` over `q` symbols whose words have pairwise
distance at least `d`, `1 ≤ d ≤ n + 1`, has at most `q^{n - d + 1}` words. -/
theorem singleton_bound {C : Finset (ι → α)} {d : ℕ} (hC : MinDist C d) (hd : 1 ≤ d)
    (hdn : d ≤ Fintype.card ι + 1) : #C ≤ Fintype.card α ^ (Fintype.card ι + 1 - d) := by
  obtain ⟨S, -, hS⟩ := exists_subset_card_eq (s := (univ : Finset ι)) (n := d - 1)
    (by rw [card_univ]; omega)
  -- delete the `d - 1` coordinates in `S`
  let f : (ι → α) → ({j // j ∉ S} → α) := fun x j => x j
  have hinj : Set.InjOn f C := by
    intro x hx y hy hxy
    by_contra hne
    have h1 := hC x hx y hy hne
    have h2 : hammingDist x y ≤ #S := card_le_card fun j hj => by
      by_contra hjS
      exact (mem_filter.1 hj).2 (congrFun hxy ⟨j, hjS⟩)
    omega
  calc #C = #(C.image f) := (card_image_of_injOn hinj).symm
    _ ≤ Fintype.card ({j // j ∉ S} → α) := card_le_univ _
    _ = _ := by
      rw [Fintype.card_fun, Fintype.card_subtype_compl, Fintype.card_coe, hS]
      congr 1; omega

section ReedSolomon

variable {F : Type*} [Field F] [Fintype F] [DecidableEq F]

/-- The Reed-Solomon code: the values of the polynomials of degree less than `k` at the points `a j`. -/
noncomputable def reedSolomon (a : ι → F) (k : ℕ) : Submodule F (ι → F) :=
  (degreeLT F k).map (LinearMap.pi fun j => (Polynomial.leval (a j)))

omit [DecidableEq ι] [Fintype F] in
/-- A nonzero polynomial of degree less than `k` has more than `n - k` nonzero values among `n` points. -/
theorem weight_ge {a : ι → F} (ha : Function.Injective a) {k : ℕ} {p : F[X]} (hp : p ≠ 0)
    (hk : p.degree < k) : Fintype.card ι + 1 - k ≤ #{j | p.eval (a j) ≠ 0} := by
  have h1 : #{j | p.eval (a j) = 0} ≤ p.natDegree := by
    rw [← card_image_of_injective _ ha]
    refine (card_le_card (t := p.roots.toFinset) fun x hx => ?_).trans
      ((Multiset.toFinset_card_le _).trans p.card_roots')
    obtain ⟨j, hj, rfl⟩ := mem_image.1 hx
    rw [Multiset.mem_toFinset, mem_roots hp]
    exact (mem_filter.1 hj).2
  have h2 : p.natDegree < k := (natDegree_lt_iff_degree_lt hp).2 hk
  have h3 := card_filter_add_card_filter_not (s := (univ : Finset ι)) fun j => p.eval (a j) = 0
  rw [card_univ] at h3
  have h4 : #{j | p.eval (a j) ≠ 0} = #{j | ¬ p.eval (a j) = 0} := rfl
  omega

/-- Entry 56, **Reed-Solomon codes meet the Singleton bound**: for `n` distinct points and `1 ≤ k ≤ n`,
the code has dimension `k` and `q^k` words, its minimal distance `d` is exactly `n - k + 1`, and so the
number of words is `q^{n - d + 1}`. -/
theorem reedSolomon_mds {a : ι → F} (ha : Function.Injective a) {k : ℕ} (hk1 : 1 ≤ k)
    (hkn : k ≤ Fintype.card ι) :
    ∃ C : Finset (ι → F), (C : Set (ι → F)) = reedSolomon a k ∧
      Module.finrank F (reedSolomon a k) = k ∧ #C = Fintype.card F ^ k ∧
      MinDist C (Fintype.card ι - k + 1) ∧
      (∃ x ∈ C, ∃ y ∈ C, x ≠ y ∧ hammingDist x y = Fintype.card ι - k + 1) ∧
      #C = Fintype.card F ^ (Fintype.card ι + 1 - (Fintype.card ι - k + 1)) := by
  classical
  let C : Finset (ι → F) := univ.filter (· ∈ reedSolomon a k)
  have hCs : (C : Set (ι → F)) = reedSolomon a k := by ext x; simp [C]
  have hmem : ∀ x, x ∈ C ↔ ∃ p : F[X], p.degree < k ∧ (fun j => p.eval (a j)) = x := fun x => by
    have : x ∈ C ↔ x ∈ reedSolomon a k := by simp [C]
    rw [this, reedSolomon, Submodule.mem_map]
    simp only [mem_degreeLT]; rfl
  have hinj : Set.InjOn (LinearMap.pi fun j => (Polynomial.leval (a j) : F[X] →ₗ[F] F))
      (degreeLT F k : Set F[X]) := by
    intro p hp q hq hpq
    by_contra hne
    have h1 := weight_ge ha (sub_ne_zero.2 hne)
      (mem_degreeLT.1 (Submodule.sub_mem _ hp hq))
    have h2 : #{j | (p - q).eval (a j) ≠ 0} = 0 := by
      rw [card_eq_zero, filter_eq_empty_iff]
      intro j _
      rw [not_not, eval_sub, sub_eq_zero]
      exact congrFun hpq j
    omega
  have hrank : Module.finrank F (reedSolomon a k) = k := by
    have e : degreeLT F k ≃ₗ[F] reedSolomon a k :=
      LinearEquiv.ofBijective ((LinearMap.pi fun j => Polynomial.leval (a j)).submoduleMap _)
        ⟨fun p q h => Subtype.ext (hinj p.2 q.2 (congrArg Subtype.val h)),
          LinearMap.submoduleMap_surjective _ _⟩
    rw [← e.finrank_eq, (degreeLTEquiv F k).finrank_eq, Module.finrank_fin_fun]
  have hcard : #C = Fintype.card F ^ k := by
    have h1 := Module.card_eq_pow_finrank (K := F) (V := reedSolomon a k)
    rw [hrank] at h1
    rw [← h1, Fintype.card_subtype]
  have hdist : MinDist C (Fintype.card ι - k + 1) := by
    intro x hx y hy hxy
    obtain ⟨p, hp, rfl⟩ := (hmem x).1 hx
    obtain ⟨q, hq, rfl⟩ := (hmem y).1 hy
    have hne : p - q ≠ 0 := sub_ne_zero.2 fun h => hxy (by rw [h])
    have h1 := weight_ge ha hne (mem_degreeLT.1 (Submodule.sub_mem _ (mem_degreeLT.2 hp)
      (mem_degreeLT.2 hq)))
    have h2 : #{j | (p - q).eval (a j) ≠ 0} =
        hammingDist (fun j => p.eval (a j)) fun j => q.eval (a j) := by
      unfold hammingDist
      congr 1; ext j; simp [sub_eq_zero]
    omega
  refine ⟨C, hCs, hrank, hcard, hdist, ?_, by rw [hcard]; congr 1; omega⟩
  by_contra hcon
  push Not at hcon
  have h1 : MinDist C (Fintype.card ι - k + 2) := fun x hx y hy hxy => by
    have := hdist x hx y hy hxy
    have := hcon x hx y hy hxy
    omega
  have h2 := singleton_bound h1 (by omega) (by omega)
  rw [hcard, Nat.pow_le_pow_iff_right Fintype.one_lt_card] at h2
  omega

end ReedSolomon

end Discipline.Codes
