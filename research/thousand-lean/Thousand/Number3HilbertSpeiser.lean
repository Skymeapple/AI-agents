import Mathlib.NumberTheory.NumberField.Cyclotomic.Ideal
import Mathlib.NumberTheory.NumberField.Cyclotomic.Galois
import Mathlib.NumberTheory.NumberField.ExistsRamified
import Mathlib.NumberTheory.RamificationInertia.Unramified
import Mathlib.FieldTheory.Galois.Abelian
import Mathlib.FieldTheory.Minpoly.IsConjRoot
import Mathlib.RingTheory.Frobenius
import Mathlib.RingTheory.Filtration
import Mathlib.Tactic

/-! # The Hilbert–Speiser theorem -/

open NumberField
open scoped Pointwise

namespace Thousand.Number3HilbertSpeiser

section tameInertia

variable {S : Type*} [CommRing S] [IsDedekindDomain S] {G : Type*} [Group G] [MulSemiringAction G S]
  (P : Ideal S) [hP : P.IsPrime]

omit [IsDedekindDomain S] hP in
theorem pow_sub_mem {τ : G} (h1 : ∀ x : S, τ • x - x ∈ P) (h2 : ∀ y ∈ P, τ • y - y ∈ P ^ 2) :
    ∀ k : ℕ, ∀ z ∈ P ^ (k + 1), τ • z - z ∈ P ^ (k + 2) := by
  intro k
  induction k with
  | zero => intro z hz; rw [zero_add, pow_one] at hz; exact h2 z hz
  | succ k ih =>
    intro z hz
    rw [pow_succ] at hz
    refine Submodule.mul_induction_on hz (fun a ha b hb => ?_) fun a b ha hb => ?_
    · have e : τ • (a * b) - a * b = (τ • a - a) * (τ • b) + a * (τ • b - b) := by rw [smul_mul']; ring
      have hb' : τ • b ∈ P := by
        have := P.add_mem (h1 b) hb
        rwa [sub_add_cancel] at this
      rw [e]
      refine add_mem ?_ ?_
      · rw [pow_succ]; exact Ideal.mul_mem_mul (ih a ha) hb'
      · have := Ideal.mul_mem_mul ha (h2 b hb)
        rwa [← pow_add] at this
    · rw [smul_add]
      have := add_mem ha hb
      convert this using 1; ring

/-- An element of the inertia group of order prime to the residue characteristic that acts trivially on `P / P²`
is trivial. -/
theorem trivial_of_trivial_sq {τ : G} (h1 : ∀ x : S, τ • x - x ∈ P) (h2 : ∀ y ∈ P, τ • y - y ∈ P ^ 2) {n : ℕ}
    (hn : τ ^ n = 1) (hnP : (n : S) ∉ P) (x : S) : τ • x = x := by
  have key : ∀ k : ℕ, ∀ x : S, τ • x - x ∈ P ^ (k + 1) := by
    intro k
    induction k with
    | zero => intro x; rw [zero_add, pow_one]; exact h1 x
    | succ k ih =>
      intro x
      have hi : ∀ i : ℕ, τ ^ i • x - x - i * (τ • x - x) ∈ P ^ (k + 2) := by
        intro i
        induction i with
        | zero => simp
        | succ i hi =>
          have e1 := pow_sub_mem P h1 h2 (k + 1) _ hi
          have e2 := pow_sub_mem P h1 h2 k _ (ih x)
          have e3 := add_mem (add_mem (Ideal.pow_le_pow_right (Nat.le_succ _) e1) hi)
            (Ideal.mul_mem_left _ (i : S) e2)
          convert e3 using 1
          have hcast : τ • (i : S) = i := by
            change MulSemiringAction.toRingHom G S τ (i : S) = i
            exact map_natCast _ i
          rw [smul_sub, smul_sub, smul_mul', smul_sub, hcast, pow_succ', mul_smul]
          push_cast; ring
      have h3 := hi n
      rw [hn, one_smul, sub_self, zero_sub, neg_mem_iff] at h3
      exact (Ideal.IsPrime.mul_mem_pow P h3).resolve_left hnP
  have hinf := Ideal.iInf_pow_eq_bot_of_isDomain P hP.ne_top
  have : τ • x - x ∈ ⨅ i : ℕ, P ^ i := by
    rw [Ideal.mem_iInf]
    intro i
    exact Ideal.pow_le_pow_right (Nat.le_succ i) (key i x)
  rw [hinf, Ideal.mem_bot, sub_eq_zero] at this
  exact this

/-- The inertia group at a prime above `p` in a tame abelian extension of `ℚ` has at most `p - 1` elements. -/
theorem card_inertia_le [Finite G] [FaithfulSMul G S] (hbot : P ≠ ⊥) {p : ℕ} (hp1' : 1 < p) {φ : G}
    (hφ : ∀ x : S, φ • x - x ^ p ∈ P) (hcomm : ∀ σ : G, φ * σ = σ * φ)
    (hcard : (Nat.card (P.toAddSubgroup.inertia G) : S) ∉ P) : Nat.card (P.toAddSubgroup.inertia G) ≤ p - 1 := by
  classical
  have hp : 0 < p := by omega
  have hlt : P ^ 2 < P := by simpa using Ideal.pow_right_strictAnti P hbot hP.ne_top (show 1 < 2 by norm_num)
  obtain ⟨π, hπ, hπ2⟩ := SetLike.exists_of_lt hlt
  have hdiv (y : S) (hy : y ∈ P) : ∃ a, y - a * π ∈ P ^ 2 := by
    obtain ⟨d, e, he, h⟩ := Ideal.exists_mul_add_mem_pow_succ hbot (i := 1) π y (by rwa [pow_one])
      hπ2 (by rwa [pow_one])
    exact ⟨d, by rw [← h]; convert he using 1; ring⟩
  have hcancel (y : S) (hy : y * π ∈ P ^ 2) : y ∈ P := (Ideal.IsPrime.mul_mem_pow P hy).resolve_right hπ2
  have hst (σ : G) (hσ : ∀ x : S, σ • x - x ∈ P) (y) (hy : y ∈ P) : σ • y ∈ P := by
    have := P.add_mem (hσ y) hy
    rwa [sub_add_cancel] at this
  have hφP (y) (hy : y ∈ P) : φ • y ∈ P := by
    have := P.add_mem (hφ y) (P.pow_mem_of_mem hy p hp)
    rwa [sub_add_cancel] at this
  have hst2 (σ : G) (hσ : ∀ y ∈ P, σ • y ∈ P) (y) (hy : y ∈ P ^ 2) : σ • y ∈ P ^ 2 := by
    rw [pow_two] at hy ⊢
    refine Submodule.mul_induction_on hy (fun a ha b hb => ?_) fun a b ha hb => ?_
    · rw [smul_mul']; exact Ideal.mul_mem_mul (hσ a ha) (hσ b hb)
    · rw [smul_add]; exact add_mem ha hb
  let I := P.toAddSubgroup.inertia G
  have hI (σ : I) (x : S) : σ.1 • x - x ∈ P := σ.2 x
  choose θ hθ using fun σ : I => hdiv (σ.1 • π) (hst σ.1 (hI σ) π hπ)
  -- `φ • π = c π` modulo `P²` with `c` prime to `P`
  obtain ⟨c, hc⟩ := hdiv (φ • π) (hφP π hπ)
  have hcP : c ∉ P := by
    intro h
    have h1 : φ • π ∈ P ^ 2 := by
      have := add_mem hc (by rw [pow_two]; exact Ideal.mul_mem_mul h hπ : c * π ∈ P ^ 2)
      rwa [sub_add_cancel] at this
    have hinv : ∀ y ∈ P, φ⁻¹ • y ∈ P := by
      obtain ⟨n, hn, hn1⟩ := isOfFinOrder_iff_pow_eq_one.1 (isOfFinOrder_of_finite φ)
      have e : φ⁻¹ = φ ^ (n - 1) := by
        rw [inv_eq_iff_mul_eq_one, ← pow_succ', Nat.sub_add_cancel hn, hn1]
      have : ∀ m : ℕ, ∀ y ∈ P, φ ^ m • y ∈ P := by
        intro m
        induction m with
        | zero => simp
        | succ m ih => intro y hy; rw [pow_succ, mul_smul]; exact ih _ (hφP y hy)
      rw [e]; exact this _
    have h2 := hst2 φ⁻¹ hinv _ h1
    rw [inv_smul_smul] at h2
    exact hπ2 h2
  have hθP (σ : I) : θ σ ∉ P := by
    intro h
    have h1 : σ.1 • π ∈ P ^ 2 := by
      have := add_mem (hθ σ) (by rw [pow_two]; exact Ideal.mul_mem_mul h hπ : θ σ * π ∈ P ^ 2)
      rwa [sub_add_cancel] at this
    have h2 := hst2 (σ⁻¹ : I).1 (hst _ (hI σ⁻¹)) _ h1
    rw [Subgroup.coe_inv, inv_smul_smul] at h2
    exact hπ2 h2
  have hθp (σ : I) : θ σ ^ p - θ σ ∈ P := by
    have h1 : φ • σ.1 • π - σ.1 • φ • π = 0 := by rw [← mul_smul, ← mul_smul, hcomm, sub_self]
    have e1 := hst2 φ hφP _ (hθ σ)
    have e2 := hst2 σ.1 (hst _ (hI σ)) _ hc
    rw [smul_sub, smul_mul'] at e1 e2
    have e3 : (φ • θ σ - θ σ ^ p) * (φ • π) ∈ P ^ 2 := by
      rw [pow_two]; exact Ideal.mul_mem_mul (hφ _) (hφP π hπ)
    have e4 : (σ.1 • c - c) * (σ.1 • π) ∈ P ^ 2 := by
      rw [pow_two]; exact Ideal.mul_mem_mul (hI σ _) (hst _ (hI σ) π hπ)
    have e5 := Ideal.mul_mem_left (P ^ 2) (θ σ ^ p) hc
    have e6 := Ideal.mul_mem_left (P ^ 2) c (hθ σ)
    have e7 : c * (θ σ ^ p - θ σ) * π ∈ P ^ 2 := by
      have := sub_mem (add_mem (add_mem e2 e4) e6) (add_mem (add_mem e1 e3) e5)
      convert this using 1
      linear_combination h1
    exact (hP.mem_or_mem (hcancel _ e7)).resolve_left hcP
  have hinj : Function.Injective fun σ : I => (Ideal.Quotient.mk P (θ σ)) := by
    intro σ τ h
    have h1 : θ σ - θ τ ∈ P := by rwa [← Ideal.Quotient.eq]
    have h2 : σ.1 • π - τ.1 • π ∈ P ^ 2 := by
      have := add_mem (sub_mem (hθ σ) (hθ τ)) (by rw [pow_two]; exact Ideal.mul_mem_mul h1 hπ : _ ∈ P ^ 2)
      convert this using 1; ring
    have h3 := hst2 (τ⁻¹ : I).1 (hst _ (hI τ⁻¹)) _ h2
    rw [smul_sub, Subgroup.coe_inv, inv_smul_smul, ← mul_smul] at h3
    have hρ : ∀ x : S, (τ.1⁻¹ * σ.1) • x - x ∈ P := hI (τ⁻¹ * σ)
    have h4 := trivial_of_trivial_sq P hρ (fun y hy => by
      obtain ⟨b, hb⟩ := hdiv y hy
      have e1 := hst2 _ (hst _ hρ) _ hb
      rw [smul_sub, smul_mul'] at e1
      have e2 : ((τ.1⁻¹ * σ.1) • b - b) * ((τ.1⁻¹ * σ.1) • π) ∈ P ^ 2 := by
        rw [pow_two]; exact Ideal.mul_mem_mul (hρ b) (hst _ hρ π hπ)
      have := add_mem (sub_mem (add_mem e1 e2) hb) (Ideal.mul_mem_left (P ^ 2) b h3)
      convert this using 1; ring) (n := Nat.card I) (by
        have : (τ⁻¹ * σ) ^ Nat.card I = 1 := pow_card_eq_one'
        exact congrArg Subtype.val this) hcard
    have h5 : τ.1⁻¹ * σ.1 = 1 := FaithfulSMul.eq_of_smul_eq_smul fun x : S => by rw [h4, one_smul]
    exact Subtype.ext (inv_mul_eq_one.1 h5).symm
  have hp1 : p - 1 ≠ 0 := by omega
  have hroot (σ : I) : Ideal.Quotient.mk P (θ σ) ∈ (Polynomial.nthRoots (p - 1) (1 : S ⧸ P)).toFinset := by
    rw [Multiset.mem_toFinset, Polynomial.mem_nthRoots (Nat.pos_of_ne_zero hp1), ← map_pow, ← map_one (Ideal.Quotient.mk P),
      Ideal.Quotient.eq]
    have h1 : θ σ * (θ σ ^ (p - 1) - 1) ∈ P := by
      have := hθp σ
      convert this using 1
      obtain ⟨q, rfl⟩ : ∃ q, p = q + 1 := ⟨p - 1, by omega⟩
      rw [Nat.add_sub_cancel]; ring
    exact (hP.mem_or_mem h1).resolve_left (hθP σ)
  calc Nat.card I ≤ Nat.card (Polynomial.nthRoots (p - 1) (1 : S ⧸ P)).toFinset :=
        Nat.card_le_card_of_injective (fun σ => ⟨_, hroot σ⟩) fun σ τ h => hinj (congrArg Subtype.val h)
    _ ≤ p - 1 := by
        rw [Nat.card_eq_fintype_card, Fintype.card_coe]
        exact (Multiset.toFinset_card_le _).trans (Polynomial.card_nthRoots _ _)

end tameInertia

section tameFields

/-- A number field is tame over `ℚ` if at each prime `P` of its ring of integers the ramification index is not
divisible by the residue characteristic `p`. -/
def IsTame (K : Type*) [Field K] [NumberField K] : Prop :=
  ∀ p : ℕ, p.Prime → ∀ P : Ideal (𝓞 K), P.IsPrime → P.LiesOver (Ideal.span {(p : ℤ)}) → ¬ p ∣ P.ramificationIdx ℤ

theorem card_inertia (K : Type*) [Field K] [NumberField K] [IsGalois ℚ K] {p : ℕ} (hp : p.Prime) (P : Ideal (𝓞 K))
    [P.IsPrime] [P.LiesOver (Ideal.span {(p : ℤ)})] :
    Nat.card (P.inertia Gal(K/ℚ)) = P.ramificationIdx ℤ := by
  have : Fact p.Prime := ⟨hp⟩
  have : (Ideal.span {(p : ℤ)}).IsPrime :=
    (Ideal.span_singleton_prime (by exact_mod_cast hp.ne_zero)).2 (Nat.prime_iff_prime_int.1 hp)
  rw [Ideal.card_inertia_eq_ramificationIdxIn (G := Gal(K/ℚ)) (Ideal.span {(p : ℤ)}) P,
    Ideal.ramificationIdxIn_eq_ramificationIdx (Ideal.span {(p : ℤ)}) P Gal(K/ℚ)]

theorem restrict_mem_inertia {M : Type*} [Field M] [NumberField M] (F : IntermediateField ℚ M) [Normal ℚ F]
    (P : Ideal (𝓞 M)) {σ : Gal(M/ℚ)} (hσ : σ ∈ P.inertia Gal(M/ℚ)) :
    AlgEquiv.restrictNormalHom F σ ∈ (P.under (𝓞 F)).inertia Gal(F/ℚ) := by
  intro x
  change algebraMap (𝓞 F) (𝓞 M) (_ - x) ∈ P
  have h := hσ (algebraMap (𝓞 F) (𝓞 M) x)
  have e : algebraMap (𝓞 F) (𝓞 M) (AlgEquiv.restrictNormalHom F σ • x) = σ • algebraMap (𝓞 F) (𝓞 M) x :=
    RingOfIntegers.ext (AlgEquiv.restrictNormal_commutes σ F x)
  rw [map_sub, e]
  exact h

theorem card_iSup_le {G ι : Type*} [Group G] [IsMulCommutative G] (H : ι → Subgroup G) (s : Finset ι) :
    Nat.card (⨆ i ∈ s, H i : Subgroup G) ≤ ∏ i ∈ s, Nat.card (H i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | insert a s ha ih =>
    rw [Finset.iSup_insert, Finset.prod_insert ha]
    have hn : (⨆ i ∈ s, H i : Subgroup G).Normal := ⟨fun n hn g => by rwa [mul_comm' g n, mul_inv_cancel_right]⟩
    have h1 : Nat.card (H a ⊔ ⨆ i ∈ s, H i : Subgroup G) = Nat.card ((H a : Set G) * ((⨆ i ∈ s, H i : Subgroup G) : Set G) : Set G) := by
      rw [← Subgroup.mul_normal]; rfl
    rw [h1]
    exact (Set.natCard_mul_le).trans (Nat.mul_le_mul_left _ ih)

theorem isPrime_span {p : ℕ} (hp : p.Prime) : (Ideal.span {(p : ℤ)}).IsPrime :=
  (Ideal.span_singleton_prime (by exact_mod_cast hp.ne_zero)).2 (Nat.prime_iff_prime_int.1 hp)

theorem natCast_mem {K : Type*} [Field K] [NumberField K] {p : ℕ} (P : Ideal (𝓞 K))
    [h : P.LiesOver (Ideal.span {(p : ℤ)})] : (p : 𝓞 K) ∈ P := by
  have h1 : (p : ℤ) ∈ P.under ℤ := by rw [← h.over]; exact Ideal.mem_span_singleton_self _
  simpa using h1

theorem natCast_notMem {K : Type*} [Field K] [NumberField K] {p : ℕ} (P : Ideal (𝓞 K)) [P.IsPrime]
    [h : P.LiesOver (Ideal.span {(p : ℤ)})] {n : ℕ} (hn : ¬ p ∣ n) : (n : 𝓞 K) ∉ P := by
  intro h1
  have h2 : (n : ℤ) ∈ P.under ℤ := by simpa using h1
  rw [← h.over, Ideal.mem_span_singleton] at h2
  exact hn (by exact_mod_cast h2)

section compositum

variable {M : Type*} [Field M] [NumberField M] [IsAbelianGalois ℚ M] {m : ℕ} [NeZero m] (K₁ C : IntermediateField ℚ M)
  [hC : IsCyclotomicExtension {m} ℚ C]

theorem ramificationIdx_cyclotomic (hm : Squarefree m) {p : ℕ} (hp : p.Prime) (P : Ideal (𝓞 C)) [P.IsPrime]
    [P.LiesOver (Ideal.span {(p : ℤ)})] : P.ramificationIdx ℤ = if p ∣ m then p - 1 else 1 := by
  have : Fact p.Prime := ⟨hp⟩
  split_ifs with h
  · obtain ⟨q, hq⟩ := h
    have hpq : ¬ p ∣ q := fun ⟨r, hr⟩ => hp.one_lt.ne' (Nat.isUnit_iff.1 (hm p ⟨r, by rw [hq, hr, mul_assoc]⟩))
    have h1 := IsCyclotomicExtension.Rat.ramificationIdx_eq (p := p) (k := 0) (m := q) m C P (by rw [hq]; ring) hpq
    simpa using h1
  · exact IsCyclotomicExtension.Rat.ramificationIdx_eq_of_not_dvd p C P h

/-- The order of the inertia group in the compositum of a tame field and a cyclotomic field. -/
theorem inertia_trivial_of (hsup : K₁ ⊔ C = ⊤) (hm : Squarefree m) {p : ℕ} (hp : p.Prime) (P : Ideal (𝓞 M))
    [P.IsPrime] [P.LiesOver (Ideal.span {(p : ℤ)})] {σ : Gal(M/ℚ)} (hσ : σ ∈ P.inertia Gal(M/ℚ)) {n : ℕ}
    (hn : σ ^ n = 1) (h1 : n.Coprime ((P.under (𝓞 K₁)).ramificationIdx ℤ)) (h2 : n.Coprime (if p ∣ m then p - 1 else 1)) :
    σ = 1 := by
  have : (Ideal.span {(p : ℤ)}).IsPrime := isPrime_span hp
  have key (F : IntermediateField ℚ M) [IsGalois ℚ F] (h : n.Coprime ((P.under (𝓞 F)).ramificationIdx ℤ)) :
      AlgEquiv.restrictNormalHom F σ = 1 := by
    have : (P.under (𝓞 F)).LiesOver (Ideal.span {(p : ℤ)}) := Ideal.LiesOver.tower_bot P _ _
    have h3 := restrict_mem_inertia F P hσ
    rw [← card_inertia F hp] at h
    have h4 : (⟨_, h3⟩ : (P.under (𝓞 F)).inertia Gal(F/ℚ)) ^ Nat.card ((P.under (𝓞 F)).inertia Gal(F/ℚ)) = 1 :=
      pow_card_eq_one'
    have h5 := congrArg Subtype.val h4
    have h6 : AlgEquiv.restrictNormalHom F σ ^ n = 1 := by rw [← map_pow, hn, map_one]
    exact orderOf_eq_one_iff.1 (Nat.eq_one_of_dvd_coprimes h (orderOf_dvd_of_pow_eq_one h6) (orderOf_dvd_of_pow_eq_one h5))
  have e1 := key K₁ h1
  have : (P.under (𝓞 C)).LiesOver (Ideal.span {(p : ℤ)}) := Ideal.LiesOver.tower_bot P _ _
  have e2 := key C (by rwa [ramificationIdx_cyclotomic C hm hp])
  have hfix (F : IntermediateField ℚ M) [Normal ℚ F] (h : AlgEquiv.restrictNormalHom F σ = 1) :
      F ≤ IntermediateField.fixedField (Subgroup.zpowers σ) := by
    rw [IntermediateField.le_iff_le, Subgroup.zpowers_le]
    intro x
    have := AlgEquiv.restrictNormal_commutes σ F x
    change algebraMap F M (AlgEquiv.restrictNormalHom F σ x) = _ at this
    rw [h] at this
    exact this.symm
  have h7 := sup_le (hfix K₁ e1) (hfix C e2)
  rw [hsup, IntermediateField.le_iff_le, IntermediateField.fixingSubgroup_top, Subgroup.zpowers_le] at h7
  simpa using h7

/-- Ramified primes of the fixed field of a group that contains an inertia group. -/
theorem ramificationIdx_under_eq_one {p : ℕ} (hp : p.Prime) (P : Ideal (𝓞 M)) [P.IsPrime]
    [P.LiesOver (Ideal.span {(p : ℤ)})] (E : IntermediateField ℚ M) (h : P.inertia Gal(M/ℚ) ≤ E.fixingSubgroup) :
    (P.under (𝓞 E)).ramificationIdx ℤ = 1 := by
  have h1 := Ideal.ramificationIdx_tower (R := ℤ) (P.under (𝓞 E)) P
  have h2 : Nat.card (P.inertia Gal(M/E)) = P.ramificationIdx (𝓞 E) := by
    rw [Ideal.card_inertia_eq_ramificationIdxIn (G := Gal(M/E)) (P.under (𝓞 E)) P,
      Ideal.ramificationIdxIn_eq_ramificationIdx (P.under (𝓞 E)) P Gal(M/E)]
  have h3 : Nat.card (P.inertia Gal(M/ℚ)) ≤ Nat.card (P.inertia Gal(M/E)) := by
    refine Nat.card_le_card_of_injective
      (fun σ => ⟨IntermediateField.fixingSubgroupEquiv E ⟨σ.1, h σ.2⟩, fun x => σ.2 x⟩) fun σ τ hστ => ?_
    have h4 := (IntermediateField.fixingSubgroupEquiv E).injective (congrArg Subtype.val hστ)
    exact Subtype.ext (congrArg (fun z : E.fixingSubgroup => z.1) h4)
  rw [card_inertia M hp, h2, h1] at h3
  have h5 : 0 < P.ramificationIdx (𝓞 E) := Ideal.ramificationIdx_pos _ _
  have h6 : 0 < (P.under (𝓞 E)).ramificationIdx ℤ := Ideal.ramificationIdx_pos _ _
  have h7 := Nat.le_of_mul_le_mul_right (h3.trans_eq (one_mul _).symm) h5
  omega

theorem totient_squarefree {m : ℕ} (hm : Squarefree m) : m.totient = ∏ p ∈ m.primeFactors, (p - 1) := by
  rw [Nat.totient_eq_prod_factorization hm.ne_zero, Finsupp.prod, Nat.support_factorization]
  refine Finset.prod_congr rfl fun p hp => ?_
  have h1 := (Nat.squarefree_iff_factorization_le_one hm.ne_zero).1 hm p
  have h2 := (Nat.prime_of_mem_primeFactors hp).factorization_pos_of_dvd hm.ne_zero (Nat.dvd_of_mem_primeFactors hp)
  rw [show m.factorization p = 1 by omega]; simp

/-- A tame field inside a compositum is contained in the cyclotomic field. -/
theorem cyclotomic_eq_top (hsup : K₁ ⊔ C = ⊤) (hm : Squarefree m) (hK : IsTame K₁)
    (hram : ∀ p : ℕ, p.Prime → ¬ p ∣ m → ∀ P : Ideal (𝓞 K₁), P.IsPrime → P.LiesOver (Ideal.span {(p : ℤ)}) →
      P.ramificationIdx ℤ = 1) : C = ⊤ := by
  classical
  have hex (p : ℕ) (hp : p.Prime) : ∃ P : Ideal (𝓞 M), P.IsPrime ∧ P.LiesOver (Ideal.span {(p : ℤ)}) := by
    have := isPrime_span hp
    obtain ⟨⟨P, h1, h2⟩⟩ := (Ideal.span {(p : ℤ)}).nonempty_primesOver (S := 𝓞 M)
    exact ⟨P, h1, h2⟩
  choose! P hP hPp using hex
  let N : Subgroup Gal(M/ℚ) := ⨆ p ∈ m.primeFactors, (P p).inertia Gal(M/ℚ)
  have hunder (p : ℕ) (hp : p.Prime) : ((P p).under (𝓞 K₁)).IsPrime ∧
      ((P p).under (𝓞 K₁)).LiesOver (Ideal.span {(p : ℤ)}) := by
    have := hP p hp
    have := hPp p hp
    exact ⟨inferInstance, Ideal.LiesOver.tower_bot (P p) _ _⟩
  -- the inertia groups
  have h1 (p : ℕ) (hp : p.Prime) (hpm : p ∣ m) : Nat.card ((P p).inertia Gal(M/ℚ)) ≤ p - 1 := by
    have := hP p hp
    have := hPp p hp
    have := isPrime_span hp
    have hbot : P p ≠ ⊥ := by
      intro h
      have := natCast_mem (p := p) (P p)
      rw [h, Ideal.mem_bot] at this
      exact hp.ne_zero (by exact_mod_cast this)
    have : (P p).IsMaximal := Ring.DimensionLEOne.maximalOfPrime hbot inferInstance
    have : Finite (𝓞 M ⧸ P p) := Ideal.finiteQuotientOfFreeOfNeBot _ hbot
    have : FaithfulSMul Gal(M/ℚ) (𝓞 M) := IsGaloisGroup.faithful ℤ
    obtain ⟨φ, hφ⟩ := IsArithFrobAt.exists_of_isInvariant ℤ Gal(M/ℚ) (P p)
    refine card_inertia_le (P p) hbot hp.one_lt (φ := φ) (fun x => ?_) (fun σ => mul_comm' _ _) ?_
    · have := hφ x
      rwa [← (hPp p hp).over, Nat.card_congr (Int.quotientSpanNatEquivZMod p).toEquiv, Nat.card_zmod] at this
    · refine natCast_notMem (p := p) (P p) fun hdvd => ?_
      have : Fact p.Prime := ⟨hp⟩
      obtain ⟨τ, hτ⟩ := exists_prime_orderOf_dvd_card' p hdvd
      have h2 : τ.1 = 1 := inertia_trivial_of K₁ C hsup hm hp (P p) τ.2 (n := p)
        (congrArg Subtype.val (orderOf_dvd_iff_pow_eq_one.1 hτ.dvd))
        ((Nat.Prime.coprime_iff_not_dvd hp).2 (hK p hp _ (hunder p hp).1 (hunder p hp).2))
        (by rw [if_pos hpm]; exact (Nat.Prime.coprime_iff_not_dvd hp).2
              (Nat.not_dvd_of_pos_of_lt (by have := hp.two_le; omega) (by have := hp.two_le; omega)))
      have h3 : τ = 1 := Subtype.ext h2
      rw [h3, orderOf_one] at hτ
      exact hp.one_lt.ne hτ
  have h2 (p : ℕ) (hp : p.Prime) (hpm : ¬ p ∣ m) : (P p).inertia Gal(M/ℚ) = ⊥ := by
    have := hP p hp
    have := hPp p hp
    rw [Subgroup.eq_bot_iff_forall]
    intro σ hσ
    refine inertia_trivial_of K₁ C hsup hm hp (P p) hσ (n := orderOf σ) (pow_orderOf_eq_one σ) ?_ ?_
    · rw [hram p hp hpm _ (hunder p hp).1 (hunder p hp).2]; exact Nat.coprime_one_right _
    · rw [if_neg hpm]; exact Nat.coprime_one_right _
  have hN (p : ℕ) (hp : p.Prime) : (P p).inertia Gal(M/ℚ) ≤ N := by
    by_cases hpm : p ∣ m
    · exact le_iSup₂_of_le p (Nat.mem_primeFactors.2 ⟨hp, hpm, hm.ne_zero⟩) le_rfl
    · rw [h2 p hp hpm]; exact bot_le
  -- the fixed field of the inertia groups is unramified
  let E := IntermediateField.fixedField N
  have hE : Module.finrank ℚ E = 1 := by
    by_contra hne
    have hpos : 0 < Module.finrank ℚ E := Module.finrank_pos
    obtain ⟨p, hp, hPr⟩ := NumberField.exists_not_isUnramifiedAt_int_of_isGalois (K := E) (𝒪 := 𝓞 E) (by omega)
    have := hP p hp
    have := hPp p hp
    have : ((P p).under (𝓞 E)).LiesOver (Ideal.span {(p : ℤ)}) := Ideal.LiesOver.tower_bot (P p) _ _
    refine hPr ((P p).under (𝓞 E)) inferInstance (natCast_mem _) ?_
    rw [← Ideal.ramificationIdx_eq_one_iff]
    exact ramificationIdx_under_eq_one hp (P p) E (by rw [IntermediateField.fixingSubgroup_fixedField]; exact hN p hp)
  have hNtop : N = ⊤ := by
    have h3 : E = ⊥ := IntermediateField.finrank_eq_one_iff.1 hE
    rw [← IntermediateField.fixingSubgroup_fixedField N]
    change E.fixingSubgroup = ⊤
    rw [h3, IntermediateField.fixingSubgroup_bot]
  have h4 : Module.finrank ℚ M ≤ m.totient := by
    rw [← IsGalois.card_aut_eq_finrank, ← Subgroup.card_top, ← hNtop, totient_squarefree hm]
    refine (card_iSup_le _ _).trans (Finset.prod_le_prod' fun p hp => ?_)
    exact h1 p (Nat.prime_of_mem_primeFactors hp) (Nat.dvd_of_mem_primeFactors hp)
  refine IntermediateField.eq_of_le_of_finrank_le le_top ?_
  rw [IntermediateField.finrank_top', IsCyclotomicExtension.Rat.finrank m C]
  exact h4

end compositum

/-- A subfield of a tame field is tame. -/
theorem IsTame.of_algHom {K L : Type*} [Field K] [NumberField K] [Field L] [NumberField L] (j : K →ₐ[ℚ] L)
    (hL : IsTame L) : IsTame K := by
  letI := j.toRingHom.toAlgebra
  intro p hp P hP hPp hdvd
  obtain ⟨⟨Q, h1, h2⟩⟩ := P.nonempty_primesOver (S := 𝓞 L)
  have : Q.LiesOver (Ideal.span {(p : ℤ)}) := Ideal.LiesOver.trans Q P _
  refine hL p hp Q h1 this ?_
  rw [Ideal.ramificationIdx_tower (R := ℤ) P Q]
  exact hdvd.mul_right _

/-- The instance for the algebra structure of `CyclotomicField m ℚ` as a field of characteristic zero. -/
theorem isCyclotomicExtension_rat (m : ℕ) [NeZero m] : IsCyclotomicExtension {m} ℚ (CyclotomicField m ℚ) := by
  have h := CyclotomicField.isCyclotomicExtension m ℚ
  have e : (CyclotomicField.algebra m ℚ) = (inferInstance : Algebra ℚ (CyclotomicField m ℚ)) := Subsingleton.elim _ _
  rw [e] at h
  exact h

/-- A tame abelian number field lies in a cyclotomic field of squarefree conductor. -/
theorem IsTame.exists_cyclotomic {K : Type*} [Field K] [NumberField K] [IsAbelianGalois ℚ K] (hK : IsTame K) :
    ∃ m : ℕ, Squarefree m ∧ Nonempty (K →ₐ[ℚ] CyclotomicField m ℚ) := by
  classical
  let m := ∏ p ∈ (discr K).natAbs.primeFactors, p
  have hd0 : (discr K).natAbs ≠ 0 := Int.natAbs_ne_zero.2 (discr_ne_zero K)
  have hm : Squarefree m := by
    refine Finset.squarefree_prod_of_pairwise_isCoprime (fun p hp q hq hpq => ?_) fun p hp =>
      (Nat.prime_of_mem_primeFactors hp).squarefree
    exact Nat.coprime_iff_isRelPrime.1 ((Nat.coprime_primes (Nat.prime_of_mem_primeFactors hp)
      (Nat.prime_of_mem_primeFactors hq)).2 hpq)
  have : NeZero m := ⟨hm.ne_zero⟩
  have hpm (p : ℕ) (hp : p.Prime) (h : ¬ p ∣ m) : ¬ (p : ℤ) ∣ discr K := fun h1 => h
    (Finset.dvd_prod_of_mem _ (Nat.mem_primeFactors.2 ⟨hp, Int.natCast_dvd.1 h1, hd0⟩))
  let M := CyclotomicField m K
  have : NumberField M := IsCyclotomicExtension.numberField {m} K M
  let K₁ : IntermediateField ℚ M := (IsScalarTower.toAlgHom ℚ K M).fieldRange
  let e : K ≃ₐ[ℚ] K₁ := AlgEquiv.ofInjectiveField (IsScalarTower.toAlgHom ℚ K M)
  have hζ := IsCyclotomicExtension.zeta_spec m K M
  let C : IntermediateField ℚ M := IntermediateField.adjoin ℚ {IsCyclotomicExtension.zeta m K M}
  have hC : IsCyclotomicExtension {m} ℚ C := hζ.intermediateField_adjoin_isCyclotomicExtension ℚ
  have hsup : K₁ ⊔ C = ⊤ := by
    rw [eq_top_iff]
    intro x _
    have hx : x ∈ Algebra.adjoin K {IsCyclotomicExtension.zeta m K M} := by
      rw [IsCyclotomicExtension.adjoin_primitive_root_eq_top hζ]; trivial
    refine Algebra.adjoin_induction (fun y hy => ?_) (fun y => ?_) (fun a b _ _ ha hb => add_mem ha hb)
      (fun a b _ _ ha hb => mul_mem ha hb) hx
    · exact (le_sup_right : C ≤ K₁ ⊔ C) (IntermediateField.subset_adjoin _ _ hy)
    · exact (le_sup_left : K₁ ≤ K₁ ⊔ C) ⟨y, rfl⟩
  have : IsAbelianGalois ℚ K₁ := .of_algHom e.symm.toAlgHom
  have : IsAbelianGalois ℚ C := IsCyclotomicExtension.isAbelianGalois {m} ℚ C
  have : IsAbelianGalois ℚ M := by
    have h1 : IsAbelianGalois ℚ (K₁ ⊔ C : IntermediateField ℚ M) := inferInstance
    rw [hsup] at h1
    exact .of_algHom (IntermediateField.topEquiv (F := ℚ) (E := M)).symm.toAlgHom
  have hCtop := cyclotomic_eq_top K₁ C hsup hm (hK.of_algHom e.symm.toAlgHom) fun p hp hpm' P hP hPp => by
    have h1 := hpm p hp hpm'
    rw [discr_eq_discr_of_algEquiv K e, not_dvd_discr_iff_forall_mem K₁ (𝓞 K₁) (Nat.prime_iff_prime_int.1 hp)] at h1
    have := h1 P hP (by simpa using natCast_mem (p := p) P)
    exact Ideal.ramificationIdx_eq_one P ℤ
  refine ⟨m, hm, ⟨?_⟩⟩
  have := isCyclotomicExtension_rat m
  let f : C ≃ₐ[ℚ] CyclotomicField m ℚ := IsCyclotomicExtension.algEquiv {m} ℚ C _
  have hle : K₁ ≤ C := hCtop ▸ le_top
  exact (f.toAlgHom.comp (IntermediateField.inclusion hle)).comp e.toAlgHom

end tameFields

section normalBasis

theorem smul_sum' {G S ι : Type*} [Group G] [CommRing S] [MulSemiringAction G S] (σ : G) (s : Finset ι) (f : ι → S) :
    σ • ∑ i ∈ s, f i = ∑ i ∈ s, σ • f i := map_sum (MulSemiringAction.toRingHom G S σ) f s

theorem smul_zsmul' {G S : Type*} [Group G] [CommRing S] [MulSemiringAction G S] (σ : G) (n : ℤ) (a : S) :
    σ • n • a = n • σ • a := map_zsmul (MulSemiringAction.toRingHom G S σ) n a

theorem bijective_out_mul {G : Type*} [Group G] (T : Subgroup G) :
    Function.Bijective fun q : (G ⧸ T) × T => q.1.out * q.2.1 := by
  constructor
  · rintro ⟨q, h⟩ ⟨q', h'⟩ he
    have h1 : ∀ (q : G ⧸ T) (h : T), ((q.out * h.1 : G) : G ⧸ T) = q := fun q h => by
      rw [QuotientGroup.mk_mul_of_mem _ h.2, QuotientGroup.out_eq']
    have h2 : q = q' := by rw [← h1 q h, ← h1 q' h']; exact congrArg _ he
    subst h2
    exact Prod.ext rfl (Subtype.ext (mul_left_cancel he))
  · intro σ
    exact ⟨((σ : G ⧸ T), ⟨(σ : G ⧸ T).out⁻¹ * σ, QuotientGroup.eq.1 (QuotientGroup.out_eq' _)⟩),
      mul_inv_cancel_left _ _⟩

/-- A normal integral basis of `K` over `ℚ`: a `ℤ`-basis of the ring of integers that consists of the conjugates of
one element. -/
def HasNormalIntegralBasis (K : Type*) [Field K] [NumberField K] : Prop :=
  ∃ (x : 𝓞 K) (b : Module.Basis Gal(K/ℚ) ℤ (𝓞 K)), ∀ σ, b σ = σ • x

theorem HasNormalIntegralBasis.isTame {K : Type*} [Field K] [NumberField K] [IsAbelianGalois ℚ K]
    (h : HasNormalIntegralBasis K) : IsTame K := by
  classical
  obtain ⟨x, b, hb⟩ := h
  intro p hp P hP hPp hdvd
  have : Fact p.Prime := ⟨hp⟩
  rw [← card_inertia K hp P] at hdvd
  obtain ⟨⟨τ, hτP⟩, hτ⟩ := exists_prime_orderOf_dvd_card' p hdvd
  have hτ' : orderOf τ = p := by rw [← hτ]; exact (Subgroup.orderOf_mk τ hτP).symm
  let T := Subgroup.zpowers τ
  have hT : T ≤ P.inertia Gal(K/ℚ) := by rwa [Subgroup.zpowers_le]
  have hTcard : Fintype.card T = p := by rw [Fintype.card_zpowers, hτ']
  -- the sum of all conjugates of `x` lies in `P`
  have h1 (y : 𝓞 K) : ∑ h : T, h.1 • y ∈ P := by
    have h2 : ∑ h : T, h.1 • y = ∑ h : T, (h.1 • y - y) + p * y := by
      rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, hTcard, nsmul_eq_mul, sub_add_cancel]
    rw [h2]
    exact add_mem (sum_mem fun h _ => hT h.2 y) (Ideal.mul_mem_right _ _ (natCast_mem P))
  have h2 : ∑ σ : Gal(K/ℚ), σ • x ∈ P := by
    have h3 : ∑ σ : Gal(K/ℚ), σ • x = ∑ q : (Gal(K/ℚ) ⧸ T) × T, (q.1.out * q.2.1) • x :=
      ((Equiv.ofBijective _ (bijective_out_mul T)).sum_comp fun σ : Gal(K/ℚ) => σ • x).symm
    rw [h3, Fintype.sum_prod_type]
    refine sum_mem fun q _ => ?_
    have h4 : ∀ h : T, (q.out * h.1) • x = h.1 • q.out • x := fun h => by rw [mul_comm' q.out h.1, mul_smul]
    simp only [h4]
    exact h1 _
  -- `1` is a multiple of this sum
  have h3 (σ τ : Gal(K/ℚ)) : b.repr 1 (σ * τ) = b.repr 1 τ := by
    have h4 : (1 : 𝓞 K) = ∑ τ, b.repr 1 (σ⁻¹ * τ) • b τ := by
      have h5 : (1 : 𝓞 K) = σ • (1 : 𝓞 K) := (smul_one σ).symm
      conv_lhs => rw [h5, ← b.sum_repr 1, smul_sum']
      refine Fintype.sum_equiv (Equiv.mulLeft σ) _ _ fun τ => ?_
      rw [Equiv.coe_mulLeft, inv_mul_cancel_left, hb, hb, mul_smul, smul_zsmul']
    have h5 := congrArg (fun y => b.repr y (σ * τ)) h4
    simp only [b.repr_sum_self, inv_mul_cancel_left] at h5
    exact h5
  refine hP.ne_top ((Ideal.eq_top_iff_one P).2 ?_)
  have h4 : (1 : 𝓞 K) = b.repr 1 1 • ∑ σ : Gal(K/ℚ), σ • x := by
    conv_lhs => rw [← b.sum_repr 1]
    rw [Finset.smul_sum]
    refine Finset.sum_congr rfl fun σ _ => ?_
    have := h3 σ 1
    rw [mul_one] at this
    rw [this, hb]
  rw [h4, zsmul_eq_mul]
  exact Ideal.mul_mem_left _ _ h2

/-- Conjugates that span the ring of integers form a basis. -/
theorem of_span {K : Type*} [Field K] [NumberField K] [IsGalois ℚ K] (x : 𝓞 K)
    (h : ∀ y : 𝓞 K, y ∈ Submodule.span ℤ (Set.range fun σ : Gal(K/ℚ) => σ • x)) : HasNormalIntegralBasis K := by
  have h1 : ⊤ ≤ Submodule.span ℚ (Set.range fun σ : Gal(K/ℚ) => ((σ • x : 𝓞 K) : K)) := by
    intro z _
    obtain ⟨⟨a, n, hn⟩, ha⟩ := IsLocalization.surj (Algebra.algebraMapSubmonoid (𝓞 K) (nonZeroDivisors ℤ)) z
    obtain ⟨n, hn, rfl⟩ := hn
    have hn0 : (n : ℚ) ≠ 0 := by exact_mod_cast nonZeroDivisors.ne_zero hn
    have h2 : (a : K) ∈ Submodule.span ℚ (Set.range fun σ : Gal(K/ℚ) => ((σ • x : 𝓞 K) : K)) := by
      refine Submodule.span_induction (p := fun (y : 𝓞 K) _ => (y : K) ∈ Submodule.span ℚ
        (Set.range fun σ : Gal(K/ℚ) => ((σ • x : 𝓞 K) : K))) ?_ ?_ ?_ ?_ (h a)
      · rintro _ ⟨σ, rfl⟩; exact Submodule.subset_span ⟨σ, rfl⟩
      · simp
      · intro u v _ _ hu hv; exact add_mem hu hv
      · intro c u _ hu
        have : ((c • u : 𝓞 K) : K) = (c : ℚ) • (u : K) := by
          have h6 : ((c • u : 𝓞 K) : K) = c • (u : K) := map_zsmul (algebraMap (𝓞 K) K) c u
          rw [h6, zsmul_eq_mul, Algebra.smul_def]; simp
        rw [this]; exact Submodule.smul_mem _ _ hu
    have h3 : z = (n : ℚ)⁻¹ • (a : K) := by
      change z * algebraMap (𝓞 K) K (algebraMap ℤ (𝓞 K) n) = (a : K) at ha
      have h4 : algebraMap (𝓞 K) K (algebraMap ℤ (𝓞 K) n) = (n : K) := by simp
      have h5 : (n : K) ≠ 0 := by exact_mod_cast nonZeroDivisors.ne_zero hn
      rw [← ha, h4, Algebra.smul_def, map_inv₀, map_intCast]
      field_simp
    rw [h3]; exact Submodule.smul_mem _ _ h2
  have hli : LinearIndependent ℚ fun σ : Gal(K/ℚ) => ((σ • x : 𝓞 K) : K) :=
    linearIndependent_of_top_le_span_of_card_eq_finrank h1 (by
      rw [← Nat.card_eq_fintype_card, IsGalois.card_aut_eq_finrank])
  have hli' : LinearIndependent ℤ fun σ : Gal(K/ℚ) => σ • x := by
    have h4 := hli.restrict_scalars (R := ℤ) (fun a b hab => by simpa using hab)
    exact LinearIndependent.of_comp (Algebra.linearMap (𝓞 K) K |>.restrictScalars ℤ) h4
  exact ⟨x, Module.Basis.mk hli' fun y _ => h y, fun σ => by rw [Module.Basis.mk_apply]⟩

/-- For squarefree `m` the primitive `m`-th roots of unity form a normal integral basis. -/
theorem cyclotomic_hasNormalIntegralBasis {m : ℕ} [NeZero m] (hm : Squarefree m) (L : Type*) [Field L] [NumberField L]
    [IsCyclotomicExtension {m} ℚ L] [IsGalois ℚ L] : HasNormalIntegralBasis L := by
  classical
  have hζ' := IsCyclotomicExtension.zeta_spec m ℚ L
  let ζ : 𝓞 L := hζ'.toInteger
  have hζ : IsPrimitiveRoot ζ m := hζ'.toInteger_isPrimitiveRoot
  refine of_span ζ fun y => ?_
  set N := Submodule.span ℤ (Set.range fun σ : Gal(L/ℚ) => σ • ζ) with hN
  have hconj (ω : 𝓞 L) (hω : IsPrimitiveRoot ω m) : ω ∈ N := by
    have hω' : IsPrimitiveRoot (ω : L) m := hω.map_of_injective RingOfIntegers.coe_injective
    have hirr := Polynomial.cyclotomic.irreducible_rat (NeZero.pos m)
    have h1 : IsConjRoot ℚ (ζ : L) (ω : L) := by
      have e1 := hζ'.minpoly_eq_cyclotomic_of_irreducible hirr
      have e2 := hω'.minpoly_eq_cyclotomic_of_irreducible hirr
      exact e1.symm.trans e2
    obtain ⟨σ, hσ⟩ := isConjRoot_iff_exists_algEquiv.1 h1.symm
    exact Submodule.subset_span ⟨σ, RingOfIntegers.ext hσ⟩
  have key : ∀ k e : ℕ, e * k = m → ∀ ω : 𝓞 L, IsPrimitiveRoot ω e → ω ∈ N := by
    intro k
    induction k using Nat.strong_induction_on with
    | _ k ih =>
      intro e he ω hω
      by_cases hk : k = 1
      · rw [hk, mul_one] at he; exact hconj ω (he ▸ hω)
      · obtain ⟨p, hp, q, rfl⟩ := Nat.exists_prime_and_dvd hk
        have hm0 : m ≠ 0 := hm.ne_zero
        have hq0 : q ≠ 0 := by rintro rfl; simp at he; exact hm0 he.symm
        have hcop : e.Coprime p := by
          refine (Nat.Coprime.symm ((Nat.Prime.coprime_iff_not_dvd hp).2 ?_))
          rintro ⟨e', rfl⟩
          exact hp.one_lt.ne' (Nat.isUnit_iff.1 (hm p ⟨e' * q, by rw [← he]; ring⟩))
        have hη : IsPrimitiveRoot (ζ ^ (e * q)) p := hζ.pow (NeZero.pos m) (by rw [← he]; ring)
        have hsum := hη.geom_sum_eq_zero hp.one_lt
        obtain ⟨r, rfl⟩ : ∃ r, p = r + 1 := ⟨p - 1, by have := hp.pos; omega⟩
        rw [Finset.sum_range_succ', pow_zero] at hsum
        have h1 : ω = -∑ i ∈ Finset.range r, ω * (ζ ^ (e * q)) ^ (i + 1) := by
          rw [← Finset.mul_sum]
          linear_combination ω * hsum
        rw [h1]
        refine neg_mem (sum_mem fun i hi => ?_)
        refine ih q (lt_mul_of_one_lt_left (Nat.pos_of_ne_zero hq0) hp.one_lt) (e * (r + 1)) (by rw [← he]; ring) _ ?_
        have h2 : IsPrimitiveRoot ((ζ ^ (e * q)) ^ (i + 1)) (r + 1) := by
          refine hη.pow_of_coprime _ (Nat.Coprime.symm ((Nat.Prime.coprime_iff_not_dvd hp).2 ?_))
          exact Nat.not_dvd_of_pos_of_lt (Nat.succ_pos _) (Nat.succ_lt_succ (Finset.mem_range.1 hi))
        rw [IsPrimitiveRoot.iff_orderOf, (Commute.all _ _).orderOf_mul_eq_mul_orderOf_of_coprime
          (by rwa [← hω.eq_orderOf, ← h2.eq_orderOf]), ← hω.eq_orderOf, ← h2.eq_orderOf]
  have hpow (j : ℕ) : ζ ^ j ∈ N := by
    have h1 := IsPrimitiveRoot.orderOf (ζ ^ j)
    obtain ⟨k, hk⟩ : orderOf (ζ ^ j) ∣ m := orderOf_dvd_of_pow_eq_one (by rw [← pow_mul, mul_comm, pow_mul, hζ.pow_eq_one, one_pow])
    exact key k _ hk.symm _ h1
  have h2 : y ∈ Algebra.adjoin ℤ {ζ} := by
    rw [IsCyclotomicExtension.Rat.adjoin_singleton_eq_top hζ']; trivial
  rw [Algebra.adjoin_singleton_eq_range_aeval] at h2
  obtain ⟨f, rfl⟩ := h2
  change Polynomial.aeval ζ f ∈ N
  rw [Polynomial.aeval_eq_sum_range]
  exact sum_mem fun i _ => Submodule.smul_mem _ _ (hpow i)

/-- The trace of a normal integral generator is a normal integral generator of a subfield. -/
theorem HasNormalIntegralBasis.tower_bot {K L : Type*} [Field K] [NumberField K] [Field L] [NumberField L] [Algebra K L]
    [IsAbelianGalois ℚ L] [IsGalois ℚ K] (h : HasNormalIntegralBasis L) : HasNormalIntegralBasis K := by
  classical
  obtain ⟨x, b, hb⟩ := h
  have : IsGalois K L := IsGalois.tower_top_of_isGalois ℚ K L
  have hθint : IsIntegral ℤ (Algebra.trace K L (x : L)) := Algebra.isIntegral_trace (RingOfIntegers.isIntegral_coe x)
  let θ : 𝓞 K := ⟨Algebra.trace K L (x : L), hθint⟩
  have hθ : algebraMap (𝓞 K) (𝓞 L) θ = ∑ h : Gal(L/K), (h.restrictScalars ℚ : Gal(L/ℚ)) • x := by
    apply RingOfIntegers.ext
    have := trace_eq_sum_automorphisms (K := K) (x : L)
    refine this.trans ?_
    exact (map_sum (algebraMap (𝓞 L) L) (fun h : Gal(L/K) => (h.restrictScalars ℚ : Gal(L/ℚ)) • x)
      Finset.univ).symm
  have hinj : Function.Injective (algebraMap (𝓞 K) (𝓞 L)) := FaithfulSMul.algebraMap_injective _ _
  let g : Gal(K/ℚ) → Gal(L/ℚ) := fun τ => τ.liftNormal L
  have hg (τ : Gal(K/ℚ)) (y : 𝓞 K) : algebraMap (𝓞 K) (𝓞 L) (τ • y) = g τ • algebraMap (𝓞 K) (𝓞 L) y :=
    RingOfIntegers.ext (AlgEquiv.liftNormal_commutes τ L (y : K)).symm
  have hbij : Function.Bijective fun q : Gal(K/ℚ) × Gal(L/K) => (q.2.restrictScalars ℚ : Gal(L/ℚ)) * g q.1 := by
    constructor
    · rintro ⟨τ, h⟩ ⟨τ', h'⟩ he
      have e1 : τ = τ' := by
        ext y
        have := DFunLike.congr_fun he (algebraMap K L y)
        change h (g τ (algebraMap K L y)) = h' (g τ' (algebraMap K L y)) at this
        rw [AlgEquiv.liftNormal_commutes, AlgEquiv.liftNormal_commutes, AlgEquiv.commutes, AlgEquiv.commutes] at this
        exact (algebraMap K L).injective this
      subst e1
      have e2 := mul_right_cancel he
      have e3 : h = h' := by
        ext z; exact DFunLike.congr_fun e2 z
      rw [e3]
    · intro σ
      let τ := σ.restrictNormal K
      have h1 : ∀ y : K, (σ * (g τ)⁻¹) (algebraMap K L y) = algebraMap K L y := by
        intro y
        have h2 : (g τ)⁻¹ (algebraMap K L y) = algebraMap K L (τ.symm y) := by
          rw [AlgEquiv.aut_inv, AlgEquiv.symm_apply_eq, AlgEquiv.liftNormal_commutes, AlgEquiv.apply_symm_apply]
        rw [AlgEquiv.mul_apply, h2, ← AlgEquiv.restrictNormal_commutes, AlgEquiv.apply_symm_apply]
      refine ⟨(τ, (AlgEquiv.ofRingEquiv (R := K) (e := (σ * (g τ)⁻¹).toRingEquiv) h1)), ?_⟩
      ext z
      change (σ * (g τ)⁻¹) (g τ z) = σ z
      rw [← AlgEquiv.mul_apply, inv_mul_cancel_right]
  refine of_span θ fun y => ?_
  let c := b.repr (algebraMap (𝓞 K) (𝓞 L) y)
  have hc (h : Gal(L/K)) (σ : Gal(L/ℚ)) : c ((h.restrictScalars ℚ : Gal(L/ℚ)) * σ) = c σ := by
    set h₀ : Gal(L/ℚ) := h.restrictScalars ℚ with hh₀
    have h4 : algebraMap (𝓞 K) (𝓞 L) y = ∑ τ, c (h₀⁻¹ * τ) • b τ := by
      have h5 : algebraMap (𝓞 K) (𝓞 L) y = h₀ • algebraMap (𝓞 K) (𝓞 L) y :=
        RingOfIntegers.ext (h.commutes (y : K)).symm
      conv_lhs => rw [h5, ← b.sum_repr (algebraMap (𝓞 K) (𝓞 L) y), smul_sum']
      refine Fintype.sum_equiv (Equiv.mulLeft h₀) _ _ fun τ => ?_
      rw [Equiv.coe_mulLeft, inv_mul_cancel_left, hb, hb, mul_smul, smul_zsmul']
    have h5 := congrArg (fun y => b.repr y (h₀ * σ)) h4
    simp only [b.repr_sum_self, inv_mul_cancel_left] at h5
    exact h5
  have hy : y = ∑ τ : Gal(K/ℚ), c (g τ) • τ • θ := by
    apply hinj
    rw [map_sum]
    conv_lhs => rw [← b.sum_repr (algebraMap (𝓞 K) (𝓞 L) y)]
    rw [← (Equiv.ofBijective _ hbij).sum_comp, Fintype.sum_prod_type]
    refine Finset.sum_congr rfl fun τ _ => ?_
    rw [map_zsmul, hg, hθ, smul_sum', Finset.smul_sum]
    refine Finset.sum_congr rfl fun h _ => ?_
    change c ((h.restrictScalars ℚ : Gal(L/ℚ)) * g τ) • b ((h.restrictScalars ℚ : Gal(L/ℚ)) * g τ) = _
    rw [hc, hb, mul_comm', mul_smul]
  rw [hy]
  exact sum_mem fun τ _ => Submodule.smul_mem _ _ (Submodule.subset_span ⟨τ, rfl⟩)

end normalBasis

/-- Q3527093, **Hilbert–Speiser theorem**: for a finite abelian extension `K` of `ℚ` the following are equivalent:
the ring of integers of `K` has a normal integral basis (a `ℤ`-basis that consists of the conjugates of one element);
`K` is tamely ramified over `ℚ`; `K` embeds in a cyclotomic field `ℚ(ζ_m)` with `m` squarefree. -/
theorem hilbert_speiser (K : Type*) [Field K] [NumberField K] [IsAbelianGalois ℚ K] :
    List.TFAE [HasNormalIntegralBasis K, IsTame K,
      ∃ m : ℕ, Squarefree m ∧ Nonempty (K →ₐ[ℚ] CyclotomicField m ℚ)] := by
  tfae_have 1 → 2 := HasNormalIntegralBasis.isTame
  tfae_have 2 → 3 := IsTame.exists_cyclotomic
  tfae_have 3 → 1 := by
    rintro ⟨m, hm, ⟨j⟩⟩
    have : NeZero m := ⟨hm.ne_zero⟩
    have := isCyclotomicExtension_rat m
    letI := j.toRingHom.toAlgebra
    have : IsAbelianGalois ℚ (CyclotomicField m ℚ) := IsCyclotomicExtension.isAbelianGalois {m} ℚ _
    exact (cyclotomic_hasNormalIntegralBasis hm (CyclotomicField m ℚ)).tower_bot
  tfae_finish

end Thousand.Number3HilbertSpeiser
