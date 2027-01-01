import Mathlib.RingTheory.HahnSeries.PowerSeries
import Mathlib.RingTheory.HahnSeries.Summable
import Mathlib.RingTheory.LaurentSeries
import Mathlib.RingTheory.Polynomial.ScaleRoots
import Mathlib.Algebra.Polynomial.Lifts
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.Tactic

/-! # Puiseux's theorem -/

open Polynomial

namespace Thousand.Algebra3Puiseux

variable {K : Type*} [Field K]

/-! ### Hensel's lemma for factorizations over power series -/

theorem solve {g h : K[X]} (hg : g.Monic) (hh : h.Monic) (hc : IsCoprime g h) (c : K[X])
    (hdeg : c.degree < g.degree + h.degree) :
    ∃ x : K[X] × K[X], g * x.2 + x.1 * h = c ∧ x.1.degree < g.degree ∧ x.2.degree < h.degree := by
  obtain ⟨u, v, huv⟩ := hc
  set a := (c * v) %ₘ g with ha
  set q := (c * v) /ₘ g with hq
  have h1 : a + g * q = c * v := modByMonic_add_div _ _
  have hda : a.degree < g.degree := degree_modByMonic_lt _ hg
  have h2 : g * (c * u + q * h) + a * h = c := by
    calc _ = c * u * g + (a + g * q) * h := by ring
      _ = c * (u * g + v * h) := by rw [h1]; ring
      _ = c := by rw [huv, mul_one]
  refine ⟨(a, c * u + q * h), h2, hda, ?_⟩
  have h3 : (g * (c * u + q * h)).degree < g.degree + h.degree := by
    rw [eq_sub_of_add_eq h2]
    refine (degree_sub_le _ _).trans_lt (max_lt hdeg ?_)
    rw [degree_mul]
    have hb : h.degree ≠ ⊥ := degree_ne_bot.2 hh.ne_zero
    exact WithBot.add_lt_add_right hb hda
  rw [degree_mul] at h3
  exact lt_of_add_lt_add_left h3

/-- The coefficients of the two factors. -/
noncomputable def seq (S : K[X] → K[X] × K[X]) (F : ℕ → K[X]) (x₀ : K[X] × K[X]) : ℕ → K[X] × K[X]
  | 0 => x₀
  | k + 1 => S (F (k + 1) - ∑ i : Fin k, (seq S F x₀ (i + 1)).1 * (seq S F x₀ (k - i)).2)
  decreasing_by all_goals omega

theorem hensel_seq {g h : K[X]} (hg : g.Monic) (hh : h.Monic) (hc : IsCoprime g h) (F : ℕ → K[X])
    (h0 : F 0 = g * h) (hF : ∀ k, (F (k + 1)).degree < g.degree + h.degree) :
    ∃ G H : ℕ → K[X], G 0 = g ∧ H 0 = h ∧ (∀ k, (G (k + 1)).degree < g.degree) ∧ (∀ k, (H (k + 1)).degree < h.degree) ∧
      ∀ k, ∑ x ∈ Finset.HasAntidiagonal.antidiagonal k, G x.1 * H x.2 = F k := by
  classical
  have h1 (c : K[X]) : ∃ x : K[X] × K[X], c.degree < g.degree + h.degree →
      g * x.2 + x.1 * h = c ∧ x.1.degree < g.degree ∧ x.2.degree < h.degree := by
    by_cases hc' : c.degree < g.degree + h.degree
    · obtain ⟨x, hx⟩ := solve hg hh hc c hc'
      exact ⟨x, fun _ => hx⟩
    · exact ⟨0, fun h => absurd h hc'⟩
  choose S hS using h1
  set s := seq S F (g, h) with hs
  have s0 : s 0 = (g, h) := by rw [hs, seq]
  have s1 (k) : s (k + 1) = S (F (k + 1) - ∑ i : Fin k, (s (i + 1)).1 * (s (k - i)).2) := by rw [hs, seq]
  have hgb : g.degree ≠ ⊥ := degree_ne_bot.2 hg.ne_zero
  have key (k : ℕ) : (s (k + 1)).1.degree < g.degree ∧ (s (k + 1)).2.degree < h.degree ∧
      g * (s (k + 1)).2 + (s (k + 1)).1 * h = F (k + 1) - ∑ i : Fin k, (s (i + 1)).1 * (s (k - i)).2 := by
    induction k using Nat.strong_induction_on with
    | _ k ih =>
      have h2 : (F (k + 1) - ∑ i : Fin k, (s (i + 1)).1 * (s (k - i)).2).degree < g.degree + h.degree := by
        refine (degree_sub_le _ _).trans_lt (max_lt (hF k) ?_)
        refine (Polynomial.degree_sum_le _ _).trans_lt ?_
        refine (Finset.sup_lt_iff (bot_lt_iff_ne_bot.2 (by
          rw [Ne, WithBot.add_eq_bot, not_or]
          exact ⟨hgb, degree_ne_bot.2 hh.ne_zero⟩))).2 fun i _ => ?_
        rw [degree_mul]
        obtain ⟨j, hj⟩ : ∃ j, k - i = j + 1 := ⟨k - i - 1, by omega⟩
        rw [hj]
        exact (add_le_add_right (ih j (by omega)).2.1.le _).trans_lt
          (WithBot.add_lt_add_right (degree_ne_bot.2 hh.ne_zero) (ih i i.2).1)
      have h3 := hS _ h2
      rw [← s1] at h3
      exact ⟨h3.2.1, h3.2.2, h3.1⟩
  refine ⟨fun k => (s k).1, fun k => (s k).2, congrArg Prod.fst s0, congrArg Prod.snd s0, fun k => (key k).1, fun k => (key k).2.1,
    fun k => ?_⟩
  rcases k with - | k
  · simp [s0, h0]
  · rw [Finset.Nat.sum_antidiagonal_eq_sum_range_succ (fun i j => (s i).1 * (s j).2), Finset.sum_range_succ,
      Finset.sum_range_succ', Nat.sub_self, Nat.sub_zero, s0]
    have h4 := (key k).2.2
    rw [Finset.sum_range fun i => (s (i + 1)).1 * (s (k + 1 - (i + 1))).2]
    simp only [Nat.add_sub_add_right]
    linear_combination h4

/-- A polynomial over the power series from a sequence of polynomials of bounded degree. -/
noncomputable def assemble (n : ℕ) (G : ℕ → K[X]) : (PowerSeries K)[X] :=
  ∑ i ∈ Finset.range (n + 1), monomial i (PowerSeries.mk fun k => (G k).coeff i)

theorem coeff_assemble {n : ℕ} {G : ℕ → K[X]} (hG : ∀ k, (G k).natDegree ≤ n) (i k : ℕ) :
    PowerSeries.coeff k ((assemble n G).coeff i) = (G k).coeff i := by
  rw [assemble, finsetSum_coeff]
  simp only [coeff_monomial, Finsupp.single_apply]
  rw [Finset.sum_ite_eq (Finset.range (n + 1)) i]
  split_ifs with h
  · simp
  · rw [Finset.mem_range] at h
    rw [map_zero, coeff_eq_zero_of_natDegree_lt ((hG k).trans_lt (by omega))]

theorem assemble_monic {G : ℕ → K[X]} (h0 : (G 0).Monic) (hG : ∀ k, (G (k + 1)).degree < (G 0).degree) :
    (∀ k, (G k).natDegree ≤ (G 0).natDegree) ∧ (assemble (G 0).natDegree G).Monic ∧
      (assemble (G 0).natDegree G).natDegree = (G 0).natDegree := by
  have h1 (k) : (G k).natDegree ≤ (G 0).natDegree := by
    rcases k with - | k
    · exact le_rfl
    · exact natDegree_le_natDegree (hG k).le
  have h2 : (assemble (G 0).natDegree G).natDegree ≤ (G 0).natDegree := by
    rw [natDegree_le_iff_coeff_eq_zero]
    intro i hi
    ext k
    rw [coeff_assemble h1, map_zero, coeff_eq_zero_of_natDegree_lt ((h1 k).trans_lt hi)]
  have h3 : (assemble (G 0).natDegree G).coeff (G 0).natDegree = 1 := by
    ext k
    rw [coeff_assemble h1, PowerSeries.coeff_one]
    rcases k with - | k
    · rw [if_pos rfl]; exact h0
    · rw [if_neg (Nat.succ_ne_zero k)]
      refine coeff_eq_zero_of_degree_lt ((hG k).trans_le ?_)
      rw [degree_eq_natDegree h0.ne_zero]
  refine ⟨h1, monic_of_natDegree_le_of_coeff_eq_one _ h2 h3, le_antisymm h2 ?_⟩
  exact le_natDegree_of_ne_zero (by rw [h3]; exact one_ne_zero)

/-- **Hensel's lemma**: a coprime factorization of the reduction lifts. -/
theorem hensel {F : (PowerSeries K)[X]} (hF : F.Monic) {g h : K[X]} (hg : g.Monic) (hh : h.Monic)
    (hc : IsCoprime g h) (h0 : F.map PowerSeries.constantCoeff = g * h) :
    ∃ G H : (PowerSeries K)[X], G.Monic ∧ H.Monic ∧ G.natDegree = g.natDegree ∧ H.natDegree = h.natDegree ∧ F = G * H := by
  have hn : F.natDegree = g.natDegree + h.natDegree := by
    rw [← hg.natDegree_mul hh, ← h0, hF.natDegree_map]
  let f : ℕ → K[X] := fun k => ∑ i ∈ Finset.range (F.natDegree + 1), monomial i (PowerSeries.coeff k (F.coeff i))
  have hf (k i : ℕ) : (f k).coeff i = PowerSeries.coeff k (F.coeff i) := by
    simp only [f, finsetSum_coeff, coeff_monomial, Finsupp.single_apply]
    rw [Finset.sum_ite_eq (Finset.range (F.natDegree + 1)) i]
    split_ifs with h
    · rfl
    · rw [coeff_eq_zero_of_natDegree_lt (by simpa using h), map_zero]
  have hf0 : f 0 = g * h := by
    rw [← h0]; ext i
    rw [hf, coeff_map, PowerSeries.coeff_zero_eq_constantCoeff_apply]
  have hdeg : g.degree + h.degree = (F.natDegree : WithBot ℕ) := by
    rw [hn, degree_eq_natDegree hg.ne_zero, degree_eq_natDegree hh.ne_zero]; rfl
  obtain ⟨G, H, hG0, hH0, hG, hH, hGH⟩ := hensel_seq hg hh hc f hf0 fun k => by
    rw [hdeg, degree_lt_iff_coeff_zero]
    intro i hi
    rw [hf]
    rcases hi.eq_or_lt with rfl | hi
    · rw [show F.coeff F.natDegree = 1 from hF, PowerSeries.coeff_one, if_neg (Nat.succ_ne_zero k)]
    · rw [coeff_eq_zero_of_natDegree_lt hi, map_zero]
  subst hG0 hH0
  obtain ⟨a1, a2, a3⟩ := assemble_monic hg hG
  obtain ⟨b1, b2, b3⟩ := assemble_monic hh hH
  refine ⟨_, _, a2, b2, a3, b3, ?_⟩
  ext i k
  rw [← hf, ← hGH k, finsetSum_coeff, coeff_mul, map_sum]
  simp only [coeff_mul, PowerSeries.coeff_mul, coeff_assemble a1, coeff_assemble b1]
  exact Finset.sum_comm

/-! ### The field of Puiseux series -/

open HahnSeries

/-- The exponents of `f` are integer multiples of `1 / n`. -/
def Den (n : ℕ) (f : HahnSeries ℚ K) : Prop := ∀ q ∈ f.support, ∃ k : ℤ, q = k / n

/-- The embedding of the Laurent series: the variable goes to `T ^ (1 / n)`. -/
noncomputable def ι (n : ℕ) (hn : 0 < n) : HahnSeries ℤ K →+* HahnSeries ℚ K :=
  embDomainRingHom (Γ := ℤ) (Γ' := ℚ) { toFun := fun k => (k : ℚ) / n, map_zero' := by simp, map_add' := fun a b => by push_cast; ring }
    (fun a b h => by
      have : (n : ℚ) ≠ 0 := by positivity
      have h' : (a : ℚ) / n = (b : ℚ) / n := h
      field_simp at h'
      exact_mod_cast h')
    (fun a b => by
      have : (0 : ℚ) < n := by positivity
      change (a : ℚ) / n ≤ (b : ℚ) / n ↔ _
      rw [div_le_div_iff_of_pos_right this]
      exact Int.cast_le)

theorem ι_coeff {n : ℕ} (hn : 0 < n) (g : HahnSeries ℤ K) (k : ℤ) : (ι n hn g).coeff (k / n) = g.coeff k :=
  embDomain_mk_coeff (f := fun k : ℤ => (k : ℚ) / n) _ _

theorem ι_den {n : ℕ} (hn : 0 < n) (g : HahnSeries ℤ K) : Den n (ι n hn g) := by
  intro q hq
  by_contra h
  refine hq (embDomain_of_notMem_range ?_)
  rintro ⟨k, rfl⟩
  exact h ⟨k, rfl⟩

theorem ι_surj {n : ℕ} (hn : 0 < n) {f : HahnSeries ℚ K} (hf : Den n f) : ∃ g, ι n hn g = f := by
  have hn' : (0 : ℚ) < n := by positivity
  let e : ℤ → ℚ := fun k => k / n
  have he : StrictMono e := fun a b h => div_lt_div_of_pos_right (by exact_mod_cast h) hn'
  have hp : (e ⁻¹' f.support).IsPWO := by
    have := f.isPWO_support
    rw [Set.isPWO_iff_exists_monotone_subseq] at this ⊢
    intro u hu
    obtain ⟨φ, hφ⟩ := this (fun k => e (u k)) hu
    exact ⟨φ, fun a b h => he.le_iff_le.1 (hφ h)⟩
  refine ⟨⟨fun k => f.coeff (e k), hp⟩, ?_⟩
  ext q
  by_cases h : ∃ k : ℤ, q = k / n
  · obtain ⟨k, rfl⟩ := h
    rw [ι_coeff]
  · have h1 : q ∉ f.support := fun h' => h (hf q h')
    have h2 : q ∉ (ι n hn ⟨fun k => f.coeff (e k), hp⟩).support := fun h' => h (ι_den hn _ q h')
    rw [mem_support, not_not] at h1 h2
    rw [h1, h2]

theorem Den.mono {n m : ℕ} (hm : 0 < m) {f : HahnSeries ℚ K} (h : Den n f) : Den (n * m) f := by
  intro q hq
  obtain ⟨k, rfl⟩ := h q hq
  have : (m : ℚ) ≠ 0 := by positivity
  refine ⟨k * m, ?_⟩
  push_cast
  rw [mul_div_mul_right _ _ this]

variable (K) in
/-- The field of **Puiseux series** `∑ a_k T ^ (k / n)` over `K`: the Hahn series with rational exponents that have
a common denominator (the exponents of a Hahn series form a well-ordered set, so that only finitely many of them are
negative here). It is the union of the fields of Laurent series in `T ^ (1 / n)`. -/
noncomputable def Puiseux : Subfield (HahnSeries ℚ K) where
  carrier := {f | ∃ n : ℕ, 0 < n ∧ Den n f}
  zero_mem' := ⟨1, one_pos, fun q hq => by simp at hq⟩
  one_mem' := ⟨1, one_pos, fun q hq => by
    have : q = 0 := by
      by_contra h
      exact hq (by rw [HahnSeries.coeff_one, if_neg h])
    exact ⟨0, by simp [this]⟩⟩
  add_mem' := by
    rintro a b ⟨n, hn, ha⟩ ⟨m, hm, hb⟩
    have hb' := hb.mono hn
    rw [mul_comm] at hb'
    obtain ⟨a', rfl⟩ := ι_surj (Nat.mul_pos hn hm) (ha.mono hm)
    obtain ⟨b', rfl⟩ := ι_surj (Nat.mul_pos hn hm) hb'
    exact ⟨_, Nat.mul_pos hn hm, by rw [← map_add]; exact ι_den _ _⟩
  mul_mem' := by
    rintro a b ⟨n, hn, ha⟩ ⟨m, hm, hb⟩
    have hb' := hb.mono hn
    rw [mul_comm] at hb'
    obtain ⟨a', rfl⟩ := ι_surj (Nat.mul_pos hn hm) (ha.mono hm)
    obtain ⟨b', rfl⟩ := ι_surj (Nat.mul_pos hn hm) hb'
    exact ⟨_, Nat.mul_pos hn hm, by rw [← map_mul]; exact ι_den _ _⟩
  neg_mem' := by
    rintro a ⟨n, hn, ha⟩
    exact ⟨n, hn, fun q hq => ha q (by rwa [HahnSeries.support_neg] at hq)⟩
  inv_mem' := by
    rintro a ⟨n, hn, ha⟩
    obtain ⟨a', rfl⟩ := ι_surj hn ha
    exact ⟨n, hn, by rw [← map_inv₀]; exact ι_den _ _⟩

theorem mem_puiseux {f : HahnSeries ℚ K} : f ∈ Puiseux K ↔ ∃ n : ℕ, 0 < n ∧ ∀ q ∈ f.support, ∃ k : ℤ, q = k / n := Iff.rfl

theorem single_mem (r : ℚ) (a : K) : single r a ∈ Puiseux K := by
  refine ⟨r.den, r.pos, fun q hq => ⟨r.num, ?_⟩⟩
  have : q = r := by
    by_contra h
    exact hq (coeff_single_of_ne h)
  rw [this, Rat.num_div_den]

/-- Finitely many Puiseux series have a common denominator. -/
theorem common_den (s : Finset ℕ) (a : ℕ → Puiseux K) : ∃ n : ℕ, 0 < n ∧ ∀ i ∈ s, Den n (a i : HahnSeries ℚ K) := by
  classical
  induction s using Finset.induction_on with
  | empty => exact ⟨1, one_pos, by simp⟩
  | insert i s _ ih =>
    obtain ⟨n, hn, h⟩ := ih
    obtain ⟨m, hm, h'⟩ := (a i).2
    refine ⟨n * m, Nat.mul_pos hn hm, fun j hj => ?_⟩
    rcases Finset.mem_insert.1 hj with rfl | hj
    · rw [mul_comm]; exact Den.mono hn h'
    · exact (h j hj).mono hm

/-- The power series in `T ^ (1 / n)`. -/
noncomputable def φ (n : ℕ) (hn : 0 < n) : PowerSeries K →+* Puiseux K :=
  ((ι n hn).comp (ofPowerSeries ℤ K)).codRestrict (Puiseux K) fun g => ⟨n, hn, ι_den hn _⟩

theorem φ_coeff {n : ℕ} (hn : 0 < n) (g : PowerSeries K) (k : ℕ) :
    (φ n hn g : HahnSeries ℚ K).coeff (k / n) = PowerSeries.coeff k g := by
  have h1 := ι_coeff hn (ofPowerSeries ℤ K g) k
  rw [ofPowerSeries_apply_coeff] at h1
  rw [Int.cast_natCast] at h1
  exact h1

theorem φ_surj {n : ℕ} (hn : 0 < n) {f : Puiseux K} (hf : Den n (f : HahnSeries ℚ K))
    (h0 : ∀ q ∈ (f : HahnSeries ℚ K).support, 0 ≤ q) : ∃ g, φ n hn g = f := by
  refine ⟨PowerSeries.mk fun k => (f : HahnSeries ℚ K).coeff (k / n), Subtype.ext ?_⟩
  ext q
  have hn' : (0 : ℚ) < n := by positivity
  set g := PowerSeries.mk fun k => (f : HahnSeries ℚ K).coeff (k / n)
  by_cases h : ∃ k : ℕ, q = k / n
  · obtain ⟨k, rfl⟩ := h
    rw [φ_coeff, PowerSeries.coeff_mk]
  · have h1 : (f : HahnSeries ℚ K).coeff q = 0 := by
      by_contra h'
      obtain ⟨k, rfl⟩ := hf q h'
      have h2 := h0 _ h'
      have h3 : (0 : ℚ) ≤ k := by
        by_contra h3
        rw [not_le] at h3
        exact absurd h2 (not_le.2 (div_neg_of_neg_of_pos h3 hn'))
      obtain ⟨m, rfl⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ k by exact_mod_cast h3)
      exact h ⟨m, by simp⟩
    have h2 : (φ n hn g : HahnSeries ℚ K).coeff q = 0 := by
      by_contra h'
      obtain ⟨k, rfl⟩ := ι_den hn (ofPowerSeries ℤ K g) q h'
      have h3 : (ofPowerSeries ℤ K g).coeff k ≠ 0 := by rw [← ι_coeff hn]; exact h'
      refine h3 (embDomain_of_notMem_range ?_)
      rintro ⟨m, rfl⟩
      exact h ⟨m, by simp⟩
    rw [h1, h2]

/-! ### Roots -/

section roots

variable [IsAlgClosed K] [CharZero K]

/-- A monic polynomial over `K` without a term of degree `n - 1`, other than `X ^ n`, has a coprime factorization. -/
theorem residue_factor {p : K[X]} (hp : p.Monic) (hn : 0 < p.natDegree) (h1 : p.coeff (p.natDegree - 1) = 0)
    (h2 : ∃ i < p.natDegree, p.coeff i ≠ 0) :
    ∃ g h : K[X], g.Monic ∧ h.Monic ∧ IsCoprime g h ∧ 0 < g.natDegree ∧ 0 < h.natDegree ∧ p = g * h := by
  obtain ⟨α, hα⟩ := IsAlgClosed.exists_root p (by rw [degree_eq_natDegree hp.ne_zero]; exact_mod_cast hn.ne')
  obtain ⟨h, hph, hh⟩ := exists_eq_pow_rootMultiplicity_mul_and_not_dvd p hp.ne_zero α
  set k := p.rootMultiplicity α
  have hg : ((X - Polynomial.C α) ^ k).Monic := (monic_X_sub_C α).pow k
  have hh1 : h.Monic := by
    rw [hph] at hp; exact hg.of_mul_monic_left hp
  have hk : 0 < k := (rootMultiplicity_pos hp.ne_zero).2 hα
  have hgd : ((X - Polynomial.C α) ^ k).natDegree = k := by rw [natDegree_pow, natDegree_X_sub_C, mul_one]
  refine ⟨_, h, hg, hh1, ?_, by rwa [hgd], ?_, hph⟩
  · refine IsCoprime.pow_left ((irreducible_X_sub_C α).coprime_iff_not_dvd.2 hh)
  · by_contra h0
    have h3 : h = 1 := eq_one_of_monic_natDegree_zero hh1 (by omega)
    rw [h3, mul_one] at hph
    have hkn : p.natDegree = k := by rw [hph, hgd]
    have h4 : p.coeff (k - 1) = -((k : K) * α) := by
      have h5 := nextCoeff_of_natDegree_pos (p := (X - Polynomial.C α) ^ k) (by rwa [hgd])
      rw [hgd, (monic_X_sub_C α).nextCoeff_pow, nextCoeff_X_sub_C] at h5
      rw [hph, ← h5]; simp
    rw [hkn, h4, neg_eq_zero, mul_eq_zero] at h1
    have h5 : α = 0 := h1.resolve_left (by exact_mod_cast hk.ne')
    obtain ⟨i, hi, hi'⟩ := h2
    rw [hph, h5, Polynomial.C_0, sub_zero, coeff_X_pow] at hi'
    exact hi' (if_neg (by omega))

theorem exists_root (n : ℕ) : ∀ p : (Puiseux K)[X], p.Monic → p.natDegree = n → 0 < n → ∃ x, p.eval x = 0 := by
  classical
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro p hp hpn hn
    have hn0 : (n : Puiseux K) ≠ 0 := by
      intro h
      have h1 : (HahnSeries.C (n : K) : HahnSeries ℚ K) = HahnSeries.C 0 := by
        rw [map_natCast, map_zero]; exact congrArg Subtype.val h
      have h2 : (n : K) = 0 := HahnSeries.C_injective h1
      exact hn.ne' (by exact_mod_cast h2)
    -- remove the term of degree `n - 1`
    set b := p.coeff (n - 1) / n with hb
    set q := p.comp (X - Polynomial.C b) with hq
    have hqm : q.Monic := hp.comp_X_sub_C b
    have hqn : q.natDegree = n := by rw [hq, natDegree_comp, natDegree_X_sub_C, mul_one, hpn]
    have hq1 : q.coeff (n - 1) = 0 := by
      have h1 : q = taylor (-b) p := by rw [taylor_apply, hq, Polynomial.C_neg, sub_eq_add_neg]
      have h2 : (hasseDeriv (n - 1) p).natDegree ≤ 1 := (natDegree_hasseDeriv_le p (n - 1)).trans (by omega)
      rw [h1, taylor_coeff, eq_X_add_C_of_natDegree_le_one h2]
      simp only [hasseDeriv_coeff, eval_add, eval_mul, eval_C, eval_X]
      rw [zero_add, Nat.choose_self, show 1 + (n - 1) = n by omega, show p.coeff n = 1 by rw [← hpn]; exact hp,
        show n.choose (n - 1) = n by rw [Nat.choose_symm (by omega : 1 ≤ n), Nat.choose_one_right], hb]
      field_simp
      simp
    suffices h : ∃ x, q.eval x = 0 by
      obtain ⟨x, hx⟩ := h
      exact ⟨x - b, by rw [hq, eval_comp] at hx; simpa using hx⟩
    by_cases hall : ∀ i < n, q.coeff i = 0
    · refine ⟨0, ?_⟩
      rw [← coeff_zero_eq_eval_zero]; exact hall 0 hn
    push Not at hall
    -- rescale
    let w : ℕ → ℚ := fun i => (q.coeff i : HahnSeries ℚ K).order / ((n : ℚ) - i)
    obtain ⟨i₀, hi₀, hmin⟩ := Finset.exists_min_image ((Finset.range n).filter fun i => q.coeff i ≠ 0) w
      (by obtain ⟨i, hi, hi'⟩ := hall; exact ⟨i, Finset.mem_filter.2 ⟨Finset.mem_range.2 hi, hi'⟩⟩)
    rw [Finset.mem_filter, Finset.mem_range] at hi₀
    set r := w i₀ with hr
    let s : Puiseux K := ⟨single (-r) 1, single_mem _ _⟩
    have hs0 : s ≠ 0 := by
      intro h
      have h1 : (single (-r) (1 : K)) = 0 := congrArg Subtype.val h
      exact one_ne_zero (single_eq_zero_iff.1 h1)
    set Q := scaleRoots q s with hQ
    have hQc (i : ℕ) (hi : i ≤ n) (x : ℚ) : (Q.coeff i : HahnSeries ℚ K).coeff x =
        (q.coeff i : HahnSeries ℚ K).coeff (x + r * (n - i)) := by
      rw [hQ, coeff_scaleRoots, hqn]
      change ((q.coeff i : HahnSeries ℚ K) * (single (-r) (1 : K)) ^ (n - i)).coeff x = _
      rw [single_pow, one_pow, coeff_mul_single, mul_one, nsmul_eq_mul, Nat.cast_sub hi]
      congr 1; ring
    have hQm : Q.Monic := (monic_scaleRoots_iff s).2 hqm
    have hQn : Q.natDegree = n := by rw [hQ, natDegree_scaleRoots, hqn]
    have hQ0 (i : ℕ) (hi : i ≤ n) : ∀ x ∈ (Q.coeff i : HahnSeries ℚ K).support, 0 ≤ x := by
      intro x hx
      rcases hi.eq_or_lt with rfl | hi'
      · have h1 : Q.coeff i = 1 := by rw [← hQn]; exact hQm
        rw [h1] at hx
        have : x = 0 := by
          by_contra h
          exact hx (by rw [OneMemClass.coe_one, HahnSeries.coeff_one, if_neg h])
        exact this.ge
      · have h1 : (q.coeff i : HahnSeries ℚ K).coeff (x + r * (n - i)) ≠ 0 := by rw [← hQc i hi]; exact hx
        have h2 : q.coeff i ≠ 0 := by
          intro h; rw [h] at h1; exact h1 rfl
        have h3 := hmin i (Finset.mem_filter.2 ⟨Finset.mem_range.2 hi', h2⟩)
        have h4 : (0 : ℚ) < n - i := by rw [sub_pos]; exact_mod_cast hi'
        have h5 : r * (n - i) ≤ (q.coeff i : HahnSeries ℚ K).order := (le_div_iff₀ h4).1 h3
        have h6 := order_le_of_coeff_ne_zero h1
        linarith
    obtain ⟨N, hN, hden⟩ := common_den (Finset.range (n + 1)) fun i => Q.coeff i
    have hlift : Q ∈ lifts (φ (K := K) N hN) := by
      rw [lifts_iff_coeff_lifts]
      intro i
      rcases le_or_gt i n with hi | hi
      · obtain ⟨g, hg⟩ := φ_surj hN (hden i (Finset.mem_range.2 (by omega))) (hQ0 i hi)
        exact ⟨g, hg⟩
      · exact ⟨0, by rw [map_zero, coeff_eq_zero_of_natDegree_lt (by omega)]⟩
    obtain ⟨F, hFQ, hFn, hFm⟩ := lifts_and_natDegree_eq_and_monic hlift hQm
    rw [hQn] at hFn
    set p₀ := F.map PowerSeries.constantCoeff with hp₀
    have hp₀m : p₀.Monic := hFm.map _
    have hp₀n : p₀.natDegree = n := by rw [hp₀, hFm.natDegree_map, hFn]
    have hp₀c (i : ℕ) (hi : i ≤ n) : p₀.coeff i = (q.coeff i : HahnSeries ℚ K).coeff (r * (n - i)) := by
      have h1 := φ_coeff hN (F.coeff i) 0
      rw [← coeff_map, hFQ, Nat.cast_zero, zero_div, hQc i hi, zero_add] at h1
      rw [hp₀, coeff_map, ← PowerSeries.coeff_zero_eq_constantCoeff_apply, h1]
    obtain ⟨g, h, hg, hh, hgh, hg0, hh0, hpgh⟩ := residue_factor hp₀m (by omega)
      (by rw [hp₀n, hp₀c _ (by omega), hq1]; rfl) ⟨i₀, by omega, by
        rw [hp₀c _ hi₀.1.le]
        have h4 : (n : ℚ) - i₀ ≠ 0 := by
          rw [sub_ne_zero]; exact_mod_cast hi₀.1.ne'
        rw [hr]
        simp only [w]
        rw [div_mul_cancel₀ _ h4, Ne, coeff_order_eq_zero]
        intro h; exact hi₀.2 (Subtype.ext h)⟩
    have hsum : g.natDegree + h.natDegree = n := by rw [← hg.natDegree_mul hh, ← hpgh, hp₀n]
    obtain ⟨G, H, hG, hH, hGn, hHn, hGH⟩ := hensel hFm hg hh hgh hpgh
    obtain ⟨x, hx⟩ := ih g.natDegree (by omega) (G.map (φ N hN)) (hG.map _) (by rw [hG.natDegree_map, hGn]) hg0
    have hQx : Q.eval x = 0 := by rw [← hFQ, hGH, Polynomial.map_mul, eval_mul, hx, zero_mul]
    refine ⟨s⁻¹ * x, ?_⟩
    have h1 := scaleRoots_eval_mul q (s⁻¹ * x) s
    rw [mul_inv_cancel_left₀ hs0, ← hQ, hQx] at h1
    exact (mul_eq_zero.1 h1.symm).resolve_left (pow_ne_zero _ hs0)

/-- Q401319, **Puiseux's theorem** (Newton–Puiseux): if `K` is an algebraically closed field of characteristic `0`, then
the field of Puiseux series over `K` is algebraically closed. -/
instance puiseux : IsAlgClosed (Puiseux K) :=
  IsAlgClosed.of_exists_root _ fun p hp hirr => exists_root p.natDegree p hp rfl hirr.natDegree_pos

end roots

/-! ### Puiseux series are algebraic over the Laurent series -/

/-- The inclusion of the Laurent series in the Puiseux series. -/
noncomputable def laurent : LaurentSeries K →+* Puiseux K :=
  (ι 1 one_pos).codRestrict (Puiseux K) fun g => ⟨1, one_pos, ι_den _ _⟩

/-- The power `T ^ r` of the variable. -/
noncomputable def T (r : ℚ) : Puiseux K := ⟨single r 1, single_mem _ _⟩

theorem T_pow {n : ℕ} (hn : 0 < n) (j : ℕ) : (T ((j : ℚ) / n) : Puiseux K) ^ n = laurent (single (j : ℤ) 1) := by
  have hn' : (n : ℚ) ≠ 0 := by positivity
  refine Subtype.ext ?_
  change (single ((j : ℚ) / n) (1 : K)) ^ n = ι 1 one_pos (single (j : ℤ) 1)
  rw [single_pow, one_pow, nsmul_eq_mul, mul_div_cancel₀ _ hn']
  have h2 : ι 1 one_pos (single (j : ℤ) (1 : K)) = single (((j : ℤ) : ℚ) / (1 : ℕ)) 1 := embDomain_single
  rw [h2]; simp

theorem decompose (f : Puiseux K) : ∃ n : ℕ, 0 < n ∧ ∃ g : ℕ → HahnSeries ℤ K,
    f = ∑ j ∈ Finset.range n, laurent (g j) * T ((j : ℚ) / n) := by
  obtain ⟨n, hn, hf⟩ := f.2
  have hn' : (0 : ℚ) < n := by positivity
  -- split the exponents according to the residue of the numerator
  have hpart (j : ℕ) : ∃ g : HahnSeries ℤ K, ∀ k : ℤ, g.coeff k = (f : HahnSeries ℚ K).coeff (k + j / n) := by
    let e : ℤ → ℚ := fun k => k + j / n
    have he : StrictMono e := fun a b h => add_lt_add_left (by exact_mod_cast h) _
    refine ⟨⟨fun k => (f : HahnSeries ℚ K).coeff (e k), ?_⟩, fun k => rfl⟩
    change (e ⁻¹' (f : HahnSeries ℚ K).support).IsPWO
    have := (f : HahnSeries ℚ K).isPWO_support
    rw [Set.isPWO_iff_exists_monotone_subseq] at this ⊢
    intro u hu
    obtain ⟨φ, hφ⟩ := this (fun k => e (u k)) hu
    exact ⟨φ, fun a b h => he.le_iff_le.1 (hφ h)⟩
  choose g hg using hpart
  have key : f = ∑ j ∈ Finset.range n, laurent (g j) * T ((j : ℚ) / n) := by
    refine Subtype.ext ?_
    rw [show ((∑ j ∈ Finset.range n, laurent (g j) * T ((j : ℚ) / n) : Puiseux K) : HahnSeries ℚ K) = _ from map_sum (Puiseux K).subtype _ _]
    change (f : HahnSeries ℚ K) = ∑ j ∈ Finset.range n, ι 1 one_pos (g j) * single ((j : ℚ) / n) 1
    ext q
    rw [HahnSeries.coeff_sum]
    simp only [coeff_mul_single, mul_one]
    have hz (j : ℕ) (h : ¬ ∃ k : ℤ, q - j / n = k) : (ι 1 one_pos (g j)).coeff (q - j / n) = 0 := by
      by_contra h'
      obtain ⟨k, hk⟩ := ι_den one_pos (g j) _ h'
      exact h ⟨k, by simpa using hk⟩
    have hv (j : ℕ) (k : ℤ) (h : q - j / n = k) : (ι 1 one_pos (g j)).coeff (q - j / n) = (f : HahnSeries ℚ K).coeff q := by
      have h1 := ι_coeff one_pos (g j) k
      rw [Nat.cast_one, div_one] at h1
      rw [h, h1, hg, ← h, sub_add_cancel]
    by_cases hq : ∃ m : ℤ, q = m / n
    · obtain ⟨m, rfl⟩ := hq
      have hnz : (n : ℤ) ≠ 0 := by positivity
      have h1 := Int.emod_nonneg m hnz
      have h2 := Int.emod_lt_of_pos m (show (0 : ℤ) < n by positivity)
      obtain ⟨j, hj⟩ := Int.eq_ofNat_of_zero_le h1
      have h3 := Int.emod_add_mul_ediv m n
      have h4 : (m : ℚ) / n - j / n = ((m / n : ℤ) : ℚ) := by
        rw [← sub_div, div_eq_iff hn'.ne', sub_eq_iff_eq_add]
        have : (m : ℚ) = ((m % n + n * (m / n) : ℤ) : ℚ) := by rw [h3]
        rw [this, hj]; push_cast; ring
      rw [Finset.sum_eq_single j]
      · exact (hv j _ h4).symm
      · intro i hi hij
        refine hz i ?_
        rintro ⟨k, hk⟩
        apply hij
        rw [← sub_div, div_eq_iff hn'.ne'] at hk
        have h5 : m - i = k * n := by exact_mod_cast hk
        have h6 := Finset.mem_range.1 hi
        have h7 : m % n = i := by
          rw [show m = i + k * n by omega, Int.add_mul_emod_self_right]
          exact Int.emod_eq_of_lt (by positivity) (by exact_mod_cast h6)
        omega
      · intro h; exact absurd (Finset.mem_range.2 (by omega)) h
    · have h0 : (f : HahnSeries ℚ K).coeff q = 0 := by
        by_contra h; exact hq (hf q h)
      rw [h0]
      refine (Finset.sum_eq_zero fun j _ => hz j ?_).symm
      rintro ⟨k, hk⟩
      refine hq ⟨k * n + j, ?_⟩
      rw [sub_eq_iff_eq_add] at hk
      rw [hk]; push_cast; field_simp
  exact ⟨n, hn, g, key⟩

/-- Every Puiseux series is algebraic over the field of Laurent series (over any field `K`). With `puiseux`, the field
of Puiseux series is an algebraic closure of the field of Laurent series. -/
theorem algebraic (f : Puiseux K) : ∃ p : (LaurentSeries K)[X], p ≠ 0 ∧ p.eval₂ laurent f = 0 := by
  letI : Algebra (LaurentSeries K) (Puiseux K) := laurent.toAlgebra
  suffices h : IsAlgebraic (LaurentSeries K) f from h
  obtain ⟨n, hn, g, key⟩ := decompose f
  have hT (j : ℕ) : IsAlgebraic (LaurentSeries K) (T ((j : ℚ) / n) : Puiseux K) := by
    refine IsAlgebraic.of_pow hn ?_
    rw [T_pow hn]
    exact isAlgebraic_algebraMap (A := Puiseux K) (single (j : ℤ) (1 : K) : LaurentSeries K)
  rw [key]
  exact Finset.sum_induction _ (IsAlgebraic (LaurentSeries K)) (fun _ _ => IsAlgebraic.add) isAlgebraic_zero
    fun j _ => (isAlgebraic_algebraMap (A := Puiseux K) (g j : LaurentSeries K)).mul (hT j)

end Thousand.Algebra3Puiseux
