import Mathlib

/-! # Correctness of RSA, and perfect secrecy (78) -/

namespace Discipline.Crypto

open scoped ENNReal

/-! ### RSA -/

theorem pow_modEq_of_prime {p : ℕ} (hp : p.Prime) {k : ℕ} (hk : p - 1 ∣ k) (m : ℕ) :
    m ^ (k + 1) ≡ m [MOD p] := by
  haveI := Fact.mk hp
  rw [← ZMod.natCast_eq_natCast_iff]
  push_cast
  obtain ⟨j, rfl⟩ := hk
  by_cases h : (m : ZMod p) = 0
  · simp [h]
  · rw [pow_succ, pow_mul, ZMod.pow_card_sub_one_eq_one h, one_pow, one_mul]

/-- Entry 78, **RSA decryption inverts encryption**: let `p ≠ q` be primes and let the exponents satisfy
`e * d ≡ 1` modulo `φ (p * q)`. Then decrypting the ciphertext `m ^ e mod p * q` with `d` gives back `m`,
for every message `m < p * q`, whether or not it is coprime to the modulus. -/
theorem rsa_correct {p q e d : ℕ} (hp : p.Prime) (hq : q.Prime) (hpq : p ≠ q)
    (hed : e * d ≡ 1 [MOD (p * q).totient]) {m : ℕ} (hm : m < p * q) :
    (m ^ e % (p * q)) ^ d % (p * q) = m := by
  have hcop : p.Coprime q := (Nat.coprime_primes hp hq).2 hpq
  rw [Nat.totient_mul hcop, Nat.totient_prime hp, Nat.totient_prime hq] at hed
  have hp2 := hp.two_le
  have hq2 := hq.two_le
  have hpos : 1 ≤ e * d := by
    by_contra h0
    have h0 : e * d = 0 := by omega
    rw [h0] at hed
    have h1 := Nat.dvd_one.1 ((Nat.modEq_zero_iff_dvd).1 hed.symm)
    have h2 := Nat.eq_one_of_mul_eq_one_right h1
    have h3 := Nat.eq_one_of_mul_eq_one_left h1
    omega
  obtain ⟨k, hk⟩ : ∃ k, e * d = k + 1 := ⟨e * d - 1, by omega⟩
  have hdvd : (p - 1) * (q - 1) ∣ k := by
    have := (Nat.modEq_iff_dvd' hpos).1 hed.symm
    rwa [hk, Nat.add_sub_cancel] at this
  have h : m ^ (e * d) ≡ m [MOD p * q] := by
    rw [hk]
    exact (Nat.modEq_and_modEq_iff_modEq_mul hcop).1
      ⟨pow_modEq_of_prime hp ((dvd_mul_right _ _).trans hdvd) m,
        pow_modEq_of_prime hq ((dvd_mul_left _ _).trans hdvd) m⟩
  rw [← Nat.pow_mod, ← pow_mul]
  exact h.trans (Nat.ModEq.refl m) |>.trans rfl |> fun h => by
    rw [Nat.ModEq, Nat.mod_eq_of_lt hm] at h; exact h

/-- Each encryption exponent coprime to `φ (p * q)` has a decryption exponent. -/
theorem rsa_exists_key {p q e : ℕ} (hp : p.Prime) (hq : q.Prime)
    (he : e.Coprime (p * q).totient) : ∃ d, e * d ≡ 1 [MOD (p * q).totient] := by
  have : NeZero (p * q).totient :=
    ⟨(Nat.totient_pos.2 (Nat.mul_pos hp.pos hq.pos)).ne'⟩
  refine ⟨((e : ZMod (p * q).totient)⁻¹).val, ?_⟩
  rw [← ZMod.natCast_eq_natCast_iff]
  push_cast
  rw [ZMod.natCast_zmod_val, ZMod.coe_mul_inv_eq_one e he]

/-! ### Perfect secrecy -/

/-- The uniform distribution on a nonempty finite set. -/
noncomputable def uniform {α : Type*} [DecidableEq α] (s : Finset α) (hs : s.Nonempty) : PMF α :=
  PMF.ofFinset (fun a => if a ∈ s then (s.card : ℝ≥0∞)⁻¹ else 0) s
    (by
      rw [Finset.sum_congr rfl fun a ha => if_pos ha, Finset.sum_const, nsmul_eq_mul]
      exact ENNReal.mul_inv_cancel (by exact_mod_cast hs.card_pos.ne') (ENNReal.natCast_ne_top _))
    fun a ha => if_neg ha

theorem uniform_apply {α : Type*} [DecidableEq α] {s : Finset α} (hs : s.Nonempty) {a : α}
    (ha : a ∈ s) : uniform s hs a = (s.card : ℝ≥0∞)⁻¹ := by
  rw [uniform, PMF.ofFinset_apply, if_pos ha]

/-- A symmetric encryption scheme with key space `K`, messages `M` and ciphertexts `C`: a distribution of
keys, a possibly randomised encryption, and a decryption that always recovers the message. -/
structure Scheme (K M C : Type*) where
  /-- key generation -/
  keys : PMF K
  /-- encryption -/
  enc : K → M → PMF C
  /-- decryption -/
  dec : K → C → M
  /-- decryption inverts encryption -/
  correct : ∀ k ∈ keys.support, ∀ m, ∀ c ∈ (enc k m).support, dec k c = m

namespace Scheme

variable {K M C : Type*} (S : Scheme K M C)

/-- The distribution of the ciphertext of the message `m`, over the choice of the key. -/
noncomputable def cipher (m : M) : PMF C := S.keys.bind fun k => S.enc k m

/-- The joint distribution of message and ciphertext, when the message is drawn from `μ` independently
of the key. -/
noncomputable def joint (μ : PMF M) : PMF (M × C) := μ.bind fun m => (S.cipher m).map (Prod.mk m)

/-- **Perfect secrecy** in the sense of Shannon: for every distribution `μ` of messages, every message
`m`, and every ciphertext `c` of positive probability, the conditional probability of `m` given `c` is
the prior probability of `m`. -/
def PerfectSecrecy : Prop :=
  ∀ (μ : PMF M) (m : M) (c : C), (S.joint μ).map Prod.snd c ≠ 0 →
    S.joint μ (m, c) / (S.joint μ).map Prod.snd c = μ m

theorem joint_apply (μ : PMF M) (m : M) (c : C) : S.joint μ (m, c) = μ m * S.cipher m c := by
  classical
  rw [joint, PMF.bind_apply, tsum_eq_single m]
  · congr 1
    rw [PMF.map_apply, tsum_eq_single c]
    · simp
    · intro c' hc'; simp [Ne.symm hc']
  · intro m' hm'
    rw [PMF.map_apply]
    simp [Ne.symm hm']

theorem marginal_apply (μ : PMF M) (c : C) :
    (S.joint μ).map Prod.snd c = ∑' m, μ m * S.cipher m c := by
  rw [joint, PMF.map_bind, PMF.bind_apply]
  refine tsum_congr fun m => ?_
  rw [PMF.map_comp]
  congr 1
  exact DFunLike.congr_fun (PMF.map_id _) c

/-- Entry 78, **Shannon's bound**: in a scheme with perfect secrecy there are at least as many keys of
positive probability as messages. -/
theorem PerfectSecrecy.exists_embedding {S : Scheme K M C} (h : S.PerfectSecrecy) :
    Nonempty (M ↪ S.keys.support) := by
  classical
  rcases isEmpty_or_nonempty M with hM | ⟨⟨m₀⟩⟩
  · exact ⟨Function.Embedding.ofIsEmpty⟩
  obtain ⟨c, hc⟩ := (S.cipher m₀).support_nonempty
  have key : ∀ m, ∃ k ∈ S.keys.support, c ∈ (S.enc k m).support := by
    intro m
    let μ : PMF M := uniform {m₀, m} (Finset.insert_nonempty _ _)
    have hμ : ∀ x ∈ ({m₀, m} : Finset M), μ x ≠ 0 := fun x hx => by
      change uniform _ _ x ≠ 0
      rw [uniform_apply _ hx]
      exact ENNReal.inv_ne_zero.2 (ENNReal.natCast_ne_top _)
    have h1 : (S.joint μ).map Prod.snd c ≠ 0 := by
      rw [marginal_apply]
      intro h0
      have := ENNReal.tsum_eq_zero.1 h0 m₀
      rcases mul_eq_zero.1 this with h2 | h2
      exacts [hμ m₀ (by simp) h2, hc h2]
    have h2 : S.joint μ (m, c) ≠ 0 := by
      intro h0
      have := h μ m c h1
      rw [h0, ENNReal.zero_div] at this
      exact hμ m (by simp) this.symm
    rw [joint_apply] at h2
    have h3 : c ∈ (S.cipher m).support := right_ne_zero_of_mul h2
    rw [cipher, PMF.mem_support_bind_iff] at h3
    exact h3
  choose k hk hkc using key
  exact ⟨⟨fun m => ⟨k m, hk m⟩, fun m m' e => by
    have e : k m = k m' := congrArg Subtype.val e
    rw [← S.correct _ (hk m) m c (hkc m), ← S.correct _ (hk m') m' c (hkc m'), e]⟩⟩

/-- Entry 78, **perfect secrecy needs as many keys as messages**, for finite key spaces. -/
theorem PerfectSecrecy.card_le [Finite K] {S : Scheme K M C} (h : S.PerfectSecrecy) :
    Finite M ∧ Nat.card M ≤ Nat.card K := by
  obtain ⟨f⟩ := h.exists_embedding
  let g : M ↪ K := f.trans (Function.Embedding.subtype _)
  exact ⟨Finite.of_injective g g.injective, Nat.card_le_card_of_injective g g.injective⟩

end Scheme

open Classical in
/-- The **one-time pad** on a finite group: the key is uniform and is added to the message. For bit
strings of length `n` take `G = Fin n → ZMod 2`; addition is then bitwise exclusive or. -/
noncomputable def oneTimePad (G : Type*) [AddGroup G] [Fintype G] : Scheme G G G where
  keys := uniform Finset.univ (@Finset.univ_nonempty G _ ⟨0⟩)
  enc k m := PMF.pure (m + k)
  dec k c := c - k
  correct k _ m c hc := by
    rw [PMF.support_pure, Set.mem_singleton_iff] at hc
    rw [hc, add_sub_cancel_right]

theorem oneTimePad_cipher (G : Type*) [AddGroup G] [Fintype G] (m c : G) :
    (oneTimePad G).cipher m c = (Fintype.card G : ℝ≥0∞)⁻¹ := by
  classical
  rw [Scheme.cipher, PMF.bind_apply, tsum_eq_single (-m + c)]
  · simp [oneTimePad, uniform_apply _ (Finset.mem_univ (-m + c))]
  · intro k hk
    have : c ≠ m + k := fun e => hk (by rw [e, neg_add_cancel_left])
    simp [oneTimePad, this]

/-- Entry 78, **the one-time pad has perfect secrecy**. -/
theorem oneTimePad_perfectSecrecy (G : Type*) [AddGroup G] [Fintype G] :
    (oneTimePad G).PerfectSecrecy := by
  intro μ m c hc
  rw [Scheme.marginal_apply] at hc ⊢
  simp only [Scheme.joint_apply, oneTimePad_cipher, ENNReal.tsum_mul_right, PMF.tsum_coe, one_mul]
  have h0 : (Fintype.card G : ℝ≥0∞) ≠ 0 := by
    have : Nonempty G := ⟨0⟩
    exact_mod_cast Fintype.card_ne_zero
  rw [div_eq_mul_inv, inv_inv, mul_assoc, ENNReal.inv_mul_cancel h0 (ENNReal.natCast_ne_top _), mul_one]

/-- Entry 78, the one-time pad on bit strings of length `n`. -/
theorem oneTimePad_bits (n : ℕ) : (oneTimePad (Fin n → ZMod 2)).PerfectSecrecy :=
  oneTimePad_perfectSecrecy _

end Discipline.Crypto
