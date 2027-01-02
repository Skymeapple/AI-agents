import Mathlib.FieldTheory.IsRealClosed.Basic
import Mathlib.FieldTheory.KummerExtension
import Mathlib.FieldTheory.Relrank
import Mathlib.FieldTheory.Perfect
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.FieldTheory.Galois.Basic
import Mathlib.RingTheory.RootsOfUnity.AlgebraicallyClosed
import Mathlib.RingTheory.Trace.Basic
import Mathlib.GroupTheory.Perm.Cycle.Type
import Mathlib.Tactic

/-! # The Artin–Schreier theorem -/

open Polynomial Module IntermediateField

namespace Thousand.Algebra2ArtinSchreier

section galois

variable {E L : Type*} [Field E] [Field L] [Algebra E L] [FiniteDimensional E L] [IsAlgClosed L]
  [IsGalois E L]

theorem mem_of_fixed {p : ℕ} (hp : p.Prime) (h : finrank E L = p) {σ : Gal(L/E)} (hσ : σ ≠ 1) {x : L}
    (hx : σ x = x) : x ∈ Set.range (algebraMap E L) := by
  have : Fact p.Prime := ⟨hp⟩
  rw [IsGalois.mem_range_algebraMap_iff_fixed]
  intro τ
  have h1 : Subgroup.zpowers σ = ⊤ := zpowers_eq_top_of_prime_card (p := p)
    (by rw [IsGalois.card_aut_eq_finrank, h]) hσ
  have h2 : τ ∈ Subgroup.zpowers σ := h1 ▸ Subgroup.mem_top τ
  have h3 : Subgroup.zpowers σ ≤ MulAction.stabilizer Gal(L/E) x := by
    rw [Subgroup.zpowers_le]; exact hx
  exact h3 h2

theorem exists_ne_one {p : ℕ} (hp : p.Prime) (h : finrank E L = p) : ∃ σ : Gal(L/E), σ ≠ 1 := by
  have h1 : Nat.card Gal(L/E) = p := by rw [IsGalois.card_aut_eq_finrank, h]
  have : Nontrivial Gal(L/E) := (Nat.card_pos_iff.1 (h1 ▸ hp.pos)).2 |> fun _ =>
    Finite.one_lt_card_iff_nontrivial.1 (h1 ▸ hp.one_lt)
  exact exists_ne 1

theorem exists_notMem {p : ℕ} (hp : p.Prime) (h : finrank E L = p) :
    ∃ x : L, x ∉ Set.range (algebraMap E L) := by
  by_contra! hall
  have h1 : (⊥ : Subalgebra E L) = ⊤ := eq_top_iff.2 fun x _ => Algebra.mem_bot.2 (hall x)
  have h2 := Subalgebra.bot_eq_top_iff_finrank_eq_one.1 h1
  rw [h] at h2
  exact hp.one_lt.ne' h2

/-- The degree is not the characteristic. -/
theorem char_ne {p : ℕ} (hp : p.Prime) (h : finrank E L = p) : (p : E) ≠ 0 := by
  intro hpE
  have : Fact p.Prime := ⟨hp⟩
  have hE : CharP E p := (CharP.charP_iff_prime_eq_zero hp).2 hpE
  have hL : CharP L p := charP_of_injective_algebraMap (algebraMap E L).injective p
  obtain ⟨σ, hσ⟩ := exists_ne_one (L := L) hp h
  -- an element with `σ x = x + c`, `c ∈ E`, `c ≠ 0`
  obtain ⟨x, hx, hx0⟩ : ∃ x : L, σ (σ x - x) = σ x - x ∧ σ x - x ≠ 0 := by
    by_contra! hno
    let D : Module.End E L := σ.toLinearMap - 1
    have hD (x : L) : D x = σ x - x := rfl
    have h2 (x : L) (hx : D (D x) = 0) : D x = 0 := hno x (sub_eq_zero.1 hx)
    have h3 (k : ℕ) (x : L) (hx : (D ^ (k + 1)) x = 0) : D x = 0 := by
      induction k with
      | zero => simpa using hx
      | succ k ih =>
        refine ih ?_
        rw [pow_succ', Module.End.mul_apply, pow_succ', Module.End.mul_apply] at hx
        rw [pow_succ', Module.End.mul_apply]
        exact h2 _ hx
    have h4 : D ^ p = 0 := by
      have : CharP (Module.End E L) p := charP_of_injective_algebraMap
        (FaithfulSMul.algebraMap_injective E (Module.End E L)) p
      have hc : Commute σ.toLinearMap (1 : Module.End E L) := Commute.one_right _
      rw [show D ^ p = _ from sub_pow_char_of_commute p hc, one_pow, sub_eq_zero]
      have h5 : σ ^ p = 1 := by
        rw [← h, ← IsGalois.card_aut_eq_finrank]; exact pow_card_eq_one'
      have h6 (k : ℕ) (x : L) : (σ.toLinearMap ^ k) x = (σ ^ k) x := by
        induction k generalizing x with
        | zero => rfl
        | succ k ih => rw [pow_succ, pow_succ, Module.End.mul_apply, ih]; rfl
      ext x
      rw [h6, h5]; rfl
    obtain ⟨x, hx⟩ := exists_notMem (E := E) (L := L) hp h
    obtain ⟨k, hk⟩ : ∃ k, p = k + 1 := ⟨p - 1, by have := hp.pos; omega⟩
    have := h3 k x (by rw [← hk, h4]; rfl)
    exact hx (mem_of_fixed hp h hσ (sub_eq_zero.1 this))
  obtain ⟨c, hc⟩ := mem_of_fixed hp h hσ hx
  have hc0 : c ≠ 0 := by rintro rfl; rw [map_zero] at hc; exact hx0 hc.symm
  have hcL : algebraMap E L c ≠ 0 := by simpa using hc0
  set α := x / algebraMap E L c with hα
  have hσα : σ α = α + 1 := by
    rw [hα, map_div₀, AlgEquiv.commutes, eq_add_of_sub_eq hc.symm, add_div, div_self hcL, add_comm]
  -- `t ↦ t ^ p - t` is surjective on `E`, by the trace
  have hsurj (e : E) : ∃ d : E, d ^ p - d = e := by
    obtain ⟨y, hy⟩ := Algebra.trace_surjective E L e
    obtain ⟨z, hz⟩ : ∃ z : L, z ^ p - z = y := by
      have hdeg : (X ^ p - (X + C y) : L[X]).degree ≠ 0 := by
        rw [degree_sub_eq_left_of_degree_lt (by
          rw [degree_X_add_C, degree_X_pow]; exact_mod_cast hp.one_lt), degree_X_pow]
        exact_mod_cast hp.ne_zero
      obtain ⟨z, hz⟩ := IsAlgClosed.exists_root _ hdeg
      exact ⟨z, by simp [sub_eq_zero] at hz; rw [hz]; ring⟩
    refine ⟨Algebra.trace E L z, (algebraMap E L).injective ?_⟩
    rw [map_sub, map_pow, ← hy, _root_.trace_eq_sum_automorphisms, _root_.trace_eq_sum_automorphisms,
      sum_pow_char p, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun τ _ => by rw [← hz, map_sub, map_pow]
  have hfix : σ (α ^ p - α) = α ^ p - α := by
    rw [map_sub, map_pow, hσα, add_pow_char, one_pow]; ring
  obtain ⟨e, he⟩ := mem_of_fixed hp h hσ hfix
  obtain ⟨d, hd⟩ := hsurj e
  have h7 : (α - algebraMap E L d) ^ p = α - algebraMap E L d := by
    rw [sub_pow_char, ← map_pow, ← sub_eq_zero]
    have : algebraMap E L (d ^ p) - algebraMap E L d = α ^ p - α := by rw [← map_sub, hd, he]
    linear_combination -this
  -- so `α - d` lies in the prime field
  have h8 : σ (α - algebraMap E L d) = α - algebraMap E L d := by
    obtain ⟨n, hn⟩ := (mem_bot_iff_intCast p L).1 ((Subfield.mem_bot_iff_pow_eq_self L p).2 h7)
    rw [← hn, map_intCast]
  rw [map_sub, hσα, AlgEquiv.commutes] at h8
  exact one_ne_zero (α := L) (by linear_combination h8)

/-- The degree is `2`, and `-1` is not a square in `E`. -/
theorem prime_degree {p : ℕ} (hp : p.Prime) (h : finrank E L = p) :
    p = 2 ∧ ∀ i : E, i ^ 2 ≠ -1 := by
  have hpE := char_ne (L := L) hp h
  have : Fact p.Prime := ⟨hp⟩
  have hpL : ((p : ℕ) : L) ≠ 0 := fun h0 =>
    hpE ((algebraMap E L).injective (by rw [map_natCast, map_zero]; exact h0))
  have : NeZero ((p : ℕ) : L) := ⟨hpL⟩
  -- a primitive root of unity in `E`
  obtain ⟨ζ, hζ⟩ := HasEnoughRootsOfUnity.exists_isPrimitiveRoot L p
  obtain ⟨z, hz⟩ : ζ ∈ Set.range (algebraMap E L) := by
    have hint : IsIntegral E ζ := Algebra.IsIntegral.isIntegral ζ
    have h1 : (minpoly E ζ).natDegree ∣ p := h ▸ minpoly.degree_dvd hint
    have h2 : (minpoly E ζ).natDegree ≤ p - 1 := by
      have h3 : minpoly E ζ ∣ cyclotomic p E := minpoly.dvd _ _ (by
        rw [aeval_def, ← eval_map, map_cyclotomic]
        exact hζ.isRoot_cyclotomic hp.pos)
      have h4 := natDegree_le_of_dvd h3 (cyclotomic_ne_zero p E)
      rwa [natDegree_cyclotomic, Nat.totient_prime hp] at h4
    rcases (Nat.dvd_prime hp).1 h1 with h1 | h1
    · exact minpoly.mem_range_of_degree_eq_one E ζ ((degree_eq_iff_natDegree_eq_of_pos one_pos).2 h1)
    · have := hp.pos; omega
  have hzp : IsPrimitiveRoot z p := IsPrimitiveRoot.of_map_of_injective (f := algebraMap E L)
    (hz ▸ hζ) (algebraMap E L).injective
  -- a Kummer generator
  have : IsCyclic Gal(L/E) := isCyclic_of_prime_card (p := p) (by rw [IsGalois.card_aut_eq_finrank, h])
  obtain ⟨α, ⟨a, ha⟩, hα⟩ := exists_root_adjoin_eq_top_of_isCyclic E L
    ⟨z, by rw [h]; exact (mem_primitiveRoots hp.pos).2 hzp⟩
  rw [h] at ha
  have hαE : α ∉ Set.range (algebraMap E L) := by
    intro h1
    rw [adjoin_simple_eq_bot_iff.2 (mem_bot.2 h1)] at hα
    obtain ⟨x, hx⟩ := exists_notMem (E := E) (L := L) hp h
    exact hx (mem_bot.1 (hα ▸ mem_top : x ∈ (⊥ : IntermediateField E L)))
  have hno (b : E) : b ^ p ≠ a := by
    intro hb
    rcases eq_or_ne b 0 with rfl | hb0
    · rw [zero_pow hp.ne_zero] at hb
      rw [← hb, map_zero] at ha
      exact hαE ⟨0, by rw [map_zero, (pow_eq_zero_iff hp.ne_zero).1 ha.symm]⟩
    have hbL : algebraMap E L b ≠ 0 := by simpa using hb0
    obtain ⟨i, -, hi⟩ := hζ.eq_pow_of_pow_eq_one (ξ := α / algebraMap E L b) (by
      rw [div_pow, ← ha, ← hb, map_pow, div_self (pow_ne_zero _ hbL)])
    exact hαE ⟨z ^ i * b, by rw [map_mul, map_pow, hz, hi, div_mul_cancel₀ _ hbL]⟩
  have hp2 : p = 2 := by
    by_contra hp2
    have hirr := irreducible_X_pow_sub_C_of_prime_pow_of_ne_two hp hp2 2 hno
    have h1 := hirr.natDegree_dvd_finrank (K := E) (L := L) (IsAlgClosed.splits _)
    rw [natDegree_X_pow_sub_C, h] at h1
    have := Nat.le_of_dvd hp.pos h1
    have h2 := hp.one_lt
    nlinarith
  refine ⟨hp2, fun i hi => ?_⟩
  subst hp2
  obtain ⟨σ, hσ⟩ := exists_ne_one (L := L) hp h
  obtain ⟨β, hβ⟩ := IsAlgClosed.exists_pow_nat_eq α two_pos
  have hσσ (x : L) : σ (σ x) = x := by
    have h5 : σ ^ 2 = 1 := by
      rw [← h, ← IsGalois.card_aut_eq_finrank]; exact pow_card_eq_one'
    exact DFunLike.congr_fun h5 x
  obtain ⟨c, hc⟩ := mem_of_fixed hp h hσ (x := β * σ β) (by rw [map_mul, hσσ, mul_comm])
  have hσα : σ α = -α := by
    have h1 : σ α ^ 2 = α ^ 2 := by rw [← map_pow, ← ha, AlgEquiv.commutes]
    exact (sq_eq_sq_iff_eq_or_eq_neg.1 h1).resolve_left fun h2 => hαE (mem_of_fixed hp h hσ h2)
  refine hno (i * c) ((algebraMap E L).injective ?_)
  rw [map_pow, map_mul, hc, mul_pow, mul_pow, ← map_pow, ← map_pow σ, hi, hβ, hσα, ha, map_neg, map_one]
  ring

end galois

section main

variable {K L : Type*} [Field K] [Field L] [Algebra K L] [FiniteDimensional K L] [IsAlgClosed L]

/-- A field with an algebraically closed extension of finite degree is perfect. -/
theorem perfect (K L : Type*) [Field K] [Field L] [Algebra K L] [FiniteDimensional K L] [IsAlgClosed L] :
    PerfectField K := by
  obtain ⟨p, hp⟩ := ExpChar.exists K
  have hL : ExpChar L p := expChar_of_injective_algebraMap (algebraMap K L).injective p
  have : PerfectRing K p := by
    refine PerfectRing.ofSurjective K p fun x => ?_
    let F : Subfield L := (algebraMap K L).fieldRange
    have h1 : F.map (frobenius L p) ≤ F := by
      rintro _ ⟨_, ⟨y, rfl⟩, rfl⟩
      exact ⟨y ^ p, by rw [map_pow]; rfl⟩
    have h2 : (⊤ : Subfield L).map (frobenius L p) = ⊤ := by
      refine eq_top_iff.2 fun y _ => ?_
      obtain ⟨z, hz⟩ := IsAlgClosed.exists_pow_nat_eq y (expChar_pos L p)
      exact ⟨z, trivial, hz⟩
    have h3 := Subfield.relfinrank_map_map (frobenius L p) (A := F) (B := ⊤)
    rw [h2] at h3
    have h4 := Subfield.relfinrank_mul_relfinrank h1 (le_top : F ≤ ⊤)
    have h5 : Subfield.relfinrank F ⊤ ≠ 0 := by
      rw [Subfield.relfinrank_top_right]
      have : finrank K L = finrank F L := Algebra.finrank_eq_of_equiv_equiv
        (RingEquiv.ofBijective (algebraMap K L).rangeRestrictField
          (algebraMap K L).rangeRestrictField_bijective) (RingEquiv.refl L) (by ext; rfl)
      rw [← this]
      exact finrank_pos.ne'
    have h6 : Subfield.relfinrank (F.map (frobenius L p)) F = 1 := by
      rw [h3] at h4; exact (Nat.mul_eq_right h5).1 h4
    obtain ⟨_, ⟨y, rfl⟩, hy⟩ := Subfield.relfinrank_eq_one_iff.1 h6 ⟨x, rfl⟩
    exact ⟨y, (algebraMap K L).injective (by rw [← hy]; simp [frobenius_def])⟩
  exact PerfectRing.toPerfectField K p

/-- Q2068227, **Artin–Schreier theorem**: let `L` be an algebraically closed field that is a finite
extension of the field `K`, and `L ≠ K` (that is, `K` is not algebraically closed). Then `K` is a real
closed field, and `L = K(i)` with `i² = -1` has degree `2` over `K`. -/
theorem artin_schreier (hK : ¬IsAlgClosed K) :
    IsRealClosed K ∧ finrank K L = 2 ∧ ∃ i : L, i ^ 2 = -1 ∧ K⟮i⟯ = ⊤ := by
  have := perfect K L
  have : Algebra.IsSeparable K L := Algebra.IsAlgebraic.isSeparable_of_perfectField
  have : Normal K L := normal_iff.2 fun x => ⟨Algebra.IsIntegral.isIntegral x, IsAlgClosed.splits _⟩
  have : IsGalois K L := ⟨⟩
  obtain ⟨i, hi⟩ := IsAlgClosed.exists_pow_nat_eq (-1 : L) two_pos
  -- `L = F` for every intermediate field that contains `i`
  have key (F : IntermediateField K L) (hF : i ∈ F) : F = ⊤ := by
    by_contra hne
    have h1 : Nat.card F.fixingSubgroup ≠ 1 := by
      intro h
      have h2 := (Subgroup.card_eq_one).1 h
      have h3 := IsGalois.fixedField_fixingSubgroup F
      rw [h2, fixedField_bot] at h3
      exact hne h3.symm
    obtain ⟨p, hp, hpd⟩ := Nat.exists_prime_and_dvd h1
    have : Fact p.Prime := ⟨hp⟩
    obtain ⟨σ, hσ⟩ := exists_prime_orderOf_dvd_card' p hpd
    let E := fixedField (Subgroup.zpowers (σ : Gal(L/K)))
    have hE : finrank E L = p := by
      rw [finrank_fixedField_eq_card, Nat.card_zpowers, Subgroup.orderOf_coe, hσ]
    have hiE : i ∈ E := by
      have h4 : F ≤ E := by
        rw [le_iff_le, Subgroup.zpowers_le]; exact σ.2
      exact h4 hF
    exact (prime_degree hp hE).2 ⟨i, hiE⟩ (Subtype.ext hi)
  have htop : K⟮i⟯ = ⊤ := key _ (mem_adjoin_simple_self K i)
  have hiK : i ∉ Set.range (algebraMap K L) := by
    intro h
    have h1 : (⊥ : IntermediateField K L) = ⊤ := key _ (mem_bot.2 h)
    have h2 : Function.Bijective (algebraMap K L) := ⟨(algebraMap K L).injective, fun x =>
      mem_bot.1 (h1 ▸ mem_top : x ∈ (⊥ : IntermediateField K L))⟩
    refine hK (IsAlgClosed.of_exists_root K fun q _ hq => ?_)
    obtain ⟨x, hx⟩ := IsAlgClosed.exists_aeval_eq_zero L q (degree_pos_of_irreducible hq).ne'
    obtain ⟨y, rfl⟩ := h2.2 x
    exact ⟨y, h2.1 (by rw [map_zero, ← hx, aeval_algebraMap_apply]; rfl)⟩
  have hnosq (c : K) : c ^ 2 ≠ -1 := fun hc => hiK (by
    have h1 : i ^ 2 = algebraMap K L c ^ 2 := by rw [hi, ← map_pow, hc, map_neg, map_one]
    rcases sq_eq_sq_iff_eq_or_eq_neg.1 h1 with h2 | h2
    · exact ⟨c, h2.symm⟩
    · exact ⟨-c, by rw [map_neg, h2]⟩)
  -- the elements of `L`
  have hrep (x : L) : ∃ c d : K, x = algebraMap K L c + algebraMap K L d * i := by
    have hx : x ∈ Algebra.adjoin K {i} := by
      rw [← adjoin_simple_toSubalgebra_of_isAlgebraic (Algebra.IsAlgebraic.isAlgebraic i), htop]
      exact mem_top
    induction hx using Algebra.adjoin_induction with
    | mem x hx => exact ⟨0, 1, by rw [Set.mem_singleton_iff.1 hx]; simp⟩
    | algebraMap c => exact ⟨c, 0, by simp⟩
    | add x y _ _ hx hy =>
      obtain ⟨c, d, rfl⟩ := hx
      obtain ⟨c', d', rfl⟩ := hy
      exact ⟨c + c', d + d', by simp only [map_add]; ring⟩
    | mul x y _ _ hx hy =>
      obtain ⟨c, d, rfl⟩ := hx
      obtain ⟨c', d', rfl⟩ := hy
      refine ⟨c * c' - d * d', c * d' + d * c', ?_⟩
      simp only [map_add, map_sub, map_mul]
      linear_combination algebraMap K L d * algebraMap K L d' * hi
  have huniq (c d : K) (h : algebraMap K L c + algebraMap K L d * i = 0) : c = 0 ∧ d = 0 := by
    have hd : d = 0 := by
      by_contra hd
      refine hiK ⟨-c / d, ?_⟩
      have : algebraMap K L d ≠ 0 := by simpa using hd
      rw [map_div₀, map_neg]
      field_simp
      linear_combination -h
    subst hd
    simpa using h
  have hdeg : finrank K L = 2 := by
    let φ : K × K →ₗ[K] L :=
      (Algebra.linearMap K L).coprod (LinearMap.toSpanSingleton K L i)
    have hφ (c d : K) : φ (c, d) = algebraMap K L c + algebraMap K L d * i := by
      simp [φ, Algebra.smul_def]
    have hb : Function.Bijective φ := by
      constructor
      · rw [injective_iff_map_eq_zero]
        rintro ⟨c, d⟩ h
        obtain ⟨h1, h2⟩ := huniq c d (by rw [← hφ]; exact h)
        rw [h1, h2]; rfl
      · intro x
        obtain ⟨c, d, h⟩ := hrep x
        exact ⟨(c, d), by rw [hφ, h]⟩
    rw [← (LinearEquiv.ofBijective φ hb).finrank_eq]; simp
  -- a square root in `L`
  have hsq (x y : K) : ∃ c d : K, c ^ 2 - d ^ 2 = x ∧ 2 * c * d = y := by
    obtain ⟨z, hz⟩ := IsAlgClosed.exists_pow_nat_eq (algebraMap K L x + algebraMap K L y * i) two_pos
    obtain ⟨c, d, rfl⟩ := hrep z
    obtain ⟨h1, h2⟩ := huniq (c ^ 2 - d ^ 2 - x) (2 * c * d - y) (by
      simp only [map_sub, map_mul, map_pow, map_ofNat]
      linear_combination hz - (algebraMap K L d) ^ 2 * hi)
    exact ⟨c, d, sub_eq_zero.1 h1, sub_eq_zero.1 h2⟩
  have hsum (x y : K) : IsSquare (x ^ 2 + y ^ 2) := by
    obtain ⟨c, d, h1, h2⟩ := hsq x y
    exact ⟨c ^ 2 + d ^ 2, by rw [← h1, ← h2]; ring⟩
  have hsumsq (s : K) (hs : IsSumSq s) : IsSquare s := by
    induction hs with
    | zero => exact ⟨0, by simp⟩
    | sq_add a _ ih =>
      obtain ⟨b, rfl⟩ := ih
      have := hsum a b
      rwa [sq, sq] at this
  have h2 : (2 : K) ≠ 0 := by
    intro h2
    exact hnosq 1 (by linear_combination h2)
  have hsemi : IsSemireal K := ⟨fun {s} hs h => by
    obtain ⟨b, rfl⟩ := hsumsq s hs
    exact hnosq b (by linear_combination h)⟩
  refine ⟨{ isSquare_or_isSquare_neg := fun x => ?_, exists_isRoot_of_odd_natDegree := fun {f} hf => ?_ },
    hdeg, i, hi, htop⟩
  · obtain ⟨c, d, h1, h3⟩ := hsq x 0
    rcases mul_eq_zero.1 h3 with h4 | h4
    · have h5 := (mul_eq_zero.1 h4).resolve_left h2
      subst h5
      exact .inr ⟨d, by rw [← h1]; ring⟩
    · subst h4
      exact .inl ⟨c, by rw [← h1]; ring⟩
  · refine exists_root_of_odd_natDegree_irreducible_imp_natDegree_eq_one (fun {q} _ hq hirr => ?_) f hf
    have h1 := hirr.natDegree_dvd_finrank (K := K) (L := L) (IsAlgClosed.splits _)
    rw [hdeg] at h1
    rcases (Nat.dvd_prime Nat.prime_two).1 h1 with h3 | h3
    · exact h3
    · rw [h3] at hq; exact absurd hq (by decide)

end main

end Thousand.Algebra2ArtinSchreier
