import Mathlib

/-! # Non-abelian groups of order at most eight (complement to entry 17) -/

namespace Undergrad.NonabelianSmallGroups

variable {G : Type*} [Group G]

/-- `a ^ i` for a class `i` modulo `n`. -/
def pw {n : ℕ} (a : G) (i : ZMod n) : G := a ^ i.val

section

variable {n : ℕ} [NeZero n] {a b : G}

theorem pow_mod_eq (ha : a ^ n = 1) (k : ℕ) : a ^ (k % n) = a ^ k := by
  conv_rhs => rw [← Nat.div_add_mod k n, pow_add, pow_mul, ha, one_pow, one_mul]

theorem pw_natCast (ha : a ^ n = 1) (k : ℕ) : pw a (k : ZMod n) = a ^ k := by
  rw [pw, ZMod.val_natCast, pow_mod_eq ha]

theorem pw_add (ha : a ^ n = 1) (i j : ZMod n) : pw a (i + j) = pw a i * pw a j := by
  rw [pw, ZMod.val_add, pow_mod_eq ha, pow_add]; rfl

theorem pw_zero : pw a (0 : ZMod n) = 1 := by simp [pw]

theorem pw_neg (ha : a ^ n = 1) (i : ZMod n) : pw a (-i) = (pw a i)⁻¹ := by
  rw [eq_inv_iff_mul_eq_one, ← pw_add ha, neg_add_cancel, pw_zero]

theorem pw_mul (ha : a ^ n = 1) (hab : b * a * b⁻¹ = a⁻¹) (i : ZMod n) :
    pw a i * b = b * pw a (-i) := by
  rw [pw_neg ha]
  have h : b * pw a i * b⁻¹ = (pw a i)⁻¹ := by rw [pw, ← conj_pow, hab, inv_pow]
  have h2 : b * (pw a i)⁻¹ * b⁻¹ = pw a i := by
    rw [← conj_inv, h, inv_inv]
  exact (mul_inv_eq_iff_eq_mul.1 h2).symm

theorem pw_injective (ha : orderOf a = n) : Function.Injective (pw a : ZMod n → G) := by
  intro i j h
  refine ZMod.val_injective n (pow_injOn_Iio_orderOf ?_ ?_ h) <;>
    simpa [ha] using ZMod.val_lt _

theorem pw_mem (i : ZMod n) : pw a i ∈ Subgroup.zpowers a := Subgroup.npow_mem_zpowers a _

/-- Recognition of dihedral groups. -/
theorem dihedral_of (ha : orderOf a = n) (hb : b ∉ Subgroup.zpowers a) (hb2 : b ^ 2 = 1)
    (hab : b * a * b⁻¹ = a⁻¹) (hc : Nat.card G = 2 * n) : Nonempty (G ≃* DihedralGroup n) := by
  have han : a ^ n = 1 := ha ▸ pow_orderOf_eq_one a
  have hbb : b * b = 1 := by rw [← sq, hb2]
  have hfin : Finite G := Nat.finite_of_card_ne_zero (by rw [hc]; have := NeZero.ne n; omega)
  let f : DihedralGroup n →* G :=
    { toFun := fun g => match g with
        | .r i => pw a i
        | .sr i => b * pw a i
      map_one' := pw_zero
      map_mul' := by
        rintro (i | i) (j | j)
        · exact pw_add han i j
        · change b * pw a (j - i) = pw a i * (b * pw a j)
          rw [← mul_assoc, pw_mul han hab, mul_assoc, ← pw_add han, sub_eq_neg_add]
        · change b * pw a (i + j) = b * pw a i * pw a j
          rw [pw_add han, mul_assoc]
        · change pw a (j - i) = b * pw a i * (b * pw a j)
          rw [mul_assoc, ← mul_assoc (pw a i), pw_mul han hab, mul_assoc b, ← mul_assoc b, hbb, one_mul,
            ← pw_add han, sub_eq_neg_add] }
  have hne : ∀ i j : ZMod n, pw a i ≠ b * pw a j := fun i j h => hb (by
    rw [eq_mul_inv_of_mul_eq h.symm]
    exact mul_mem (pw_mem i) (inv_mem (pw_mem j)))
  have hf : Function.Injective f := by
    rintro (i | i) (j | j) h
    · exact congrArg _ (pw_injective ha h)
    · exact absurd h (hne i j)
    · exact absurd h.symm (hne j i)
    · exact congrArg _ (pw_injective ha (mul_left_cancel h))
  exact ⟨(MulEquiv.ofBijective f (hf.bijective_of_nat_card_le (by
    rw [hc, DihedralGroup.nat_card]))).symm⟩

end

/-- Recognition of generalized quaternion groups. -/
theorem quaternion_of {n : ℕ} [NeZero n] {a b : G} (ha : orderOf a = 2 * n)
    (hb : b ∉ Subgroup.zpowers a) (hb2 : b ^ 2 = a ^ n)
    (hab : b * a * b⁻¹ = a⁻¹) (hc : Nat.card G = 4 * n) : Nonempty (G ≃* QuaternionGroup n) := by
  have : NeZero (2 * n) := ⟨mul_ne_zero two_ne_zero (NeZero.ne n)⟩
  have han : a ^ (2 * n) = 1 := ha ▸ pow_orderOf_eq_one a
  have hbb : b * b = pw a (n : ZMod (2 * n)) := by rw [← sq, hb2, pw_natCast han]
  have hfin : Finite G := Nat.finite_of_card_ne_zero (by rw [hc]; have := NeZero.ne n; omega)
  let f : QuaternionGroup n →* G :=
    { toFun := fun g => match g with
        | .a i => pw a i
        | .xa i => b * pw a i
      map_one' := pw_zero
      map_mul' := by
        rintro (i | i) (j | j)
        · exact pw_add han i j
        · change b * pw a (j - i) = pw a i * (b * pw a j)
          rw [← mul_assoc, pw_mul han hab, mul_assoc, ← pw_add han, sub_eq_neg_add]
        · change b * pw a (i + j) = b * pw a i * pw a j
          rw [pw_add han, mul_assoc]
        · change pw a ((n : ZMod (2 * n)) + j - i) = b * pw a i * (b * pw a j)
          rw [mul_assoc, ← mul_assoc (pw a i), pw_mul han hab, mul_assoc b, ← mul_assoc b, hbb,
            ← pw_add han, ← pw_add han]
          congr 1; ring }
  have hne : ∀ i j : ZMod (2 * n), pw a i ≠ b * pw a j := fun i j h => hb (by
    rw [eq_mul_inv_of_mul_eq h.symm]
    exact mul_mem (pw_mem i) (inv_mem (pw_mem j)))
  have hf : Function.Injective f := by
    rintro (i | i) (j | j) h
    · exact congrArg _ (pw_injective ha h)
    · exact absurd h (hne i j)
    · exact absurd h.symm (hne j i)
    · exact congrArg _ (pw_injective ha (mul_left_cancel h))
  exact ⟨(MulEquiv.ofBijective f (hf.bijective_of_nat_card_le (by
    rw [hc, Nat.card_eq_fintype_card, QuaternionGroup.card]))).symm⟩

/-- If `a`, `b` commute, `b ∉ ⟨a⟩` and `⟨a⟩` has index two, the group is abelian. -/
theorem comm_of_index_two {a b : G} (hi : (Subgroup.zpowers a).index = 2)
    (hb : b ∉ Subgroup.zpowers a) (hab : Commute a b) (x y : G) : x * y = y * x := by
  have h1 : ∀ x ∈ Subgroup.zpowers a, Commute x a ∧ Commute x b := by
    rintro _ ⟨k, rfl⟩
    exact ⟨(Commute.refl a).zpow_left k, hab.zpow_left k⟩
  have h2 : ∀ x : G, Commute x a ∧ Commute x b := by
    intro x
    by_cases hx : x ∈ Subgroup.zpowers a
    · exact h1 x hx
    · have h3 : x * b⁻¹ ∈ Subgroup.zpowers a := by
        rw [Subgroup.mul_mem_iff_of_index_two hi, inv_mem_iff]; tauto
      have h4 := h1 _ h3
      have e : x = x * b⁻¹ * b := by group
      rw [e]
      exact ⟨h4.1.mul_left hab.symm, h4.2.mul_left (Commute.refl b)⟩
  by_cases hx : x ∈ Subgroup.zpowers a
  · obtain ⟨k, rfl⟩ := hx
    exact ((h2 y).1.zpow_right k).symm
  · have h3 : x * b⁻¹ ∈ Subgroup.zpowers a := by
      rw [Subgroup.mul_mem_iff_of_index_two hi, inv_mem_iff]; tauto
    obtain ⟨k, hk⟩ := h3
    have e : x = a ^ k * b := by rw [show a ^ k = x * b⁻¹ from hk]; group
    rw [e]
    exact (((h2 y).1.zpow_right k).mul_right (h2 y).2).symm

theorem index_zpowers {a : G} {n : ℕ} (hn : n ≠ 0) (ha : orderOf a = n) (hc : Nat.card G = 2 * n) :
    (Subgroup.zpowers a).index = 2 := by
  have h := (Subgroup.zpowers a).card_mul_index
  rw [Nat.card_zpowers, ha, hc, mul_comm 2] at h
  exact Nat.eq_of_mul_eq_mul_left (Nat.pos_of_ne_zero hn) h

theorem conj_mem {a b : G} (hi : (Subgroup.zpowers a).index = 2) :
    b * a * b⁻¹ ∈ Subgroup.zpowers a :=
  (Subgroup.normal_of_index_eq_two hi).conj_mem _ (Subgroup.mem_zpowers a) b

/-- A non-abelian group of order `6` is dihedral. -/
theorem order_six (hc : Nat.card G = 6) (h : ¬ ∀ x y : G, x * y = y * x) :
    Nonempty (G ≃* DihedralGroup 3) := by
  classical
  have hfin : Finite G := Nat.finite_of_card_ne_zero (by rw [hc]; norm_num)
  have : Fact (Nat.Prime 3) := ⟨by norm_num⟩
  have : Fact (Nat.Prime 2) := ⟨by norm_num⟩
  obtain ⟨a, ha⟩ := exists_prime_orderOf_dvd_card' (G := G) 3 (by rw [hc]; norm_num)
  obtain ⟨b, hb⟩ := exists_prime_orderOf_dvd_card' (G := G) 2 (by rw [hc]; norm_num)
  have hi := index_zpowers (by norm_num) ha (by rw [hc])
  have hba : b ∉ Subgroup.zpowers a := fun hm => by
    have := orderOf_dvd_of_mem_zpowers hm
    rw [ha, hb] at this; norm_num at this
  have ha3 : a ^ 3 = 1 := ha ▸ pow_orderOf_eq_one a
  refine dihedral_of ha hba (hb ▸ pow_orderOf_eq_one b) ?_ (by rw [hc])
  obtain ⟨k, hk, hk'⟩ := (mem_zpowers_iff_mem_range_orderOf.1 (conj_mem (b := b) hi) |> Finset.mem_image.1)
  rw [ha, Finset.mem_range] at hk
  interval_cases k
  · have : a = 1 := by
      rw [pow_zero] at hk'
      have := hk'.symm
      rwa [conj_eq_one_iff] at this
    rw [this, orderOf_one] at ha; norm_num at ha
  · refine absurd (comm_of_index_two hi hba ?_) h
    rw [pow_one, eq_mul_inv_iff_mul_eq] at hk'
    exact hk'
  · rw [← hk', eq_inv_iff_mul_eq_one, ← pow_succ, ha3]

/-- A non-abelian group of order `8` is isomorphic to `D₄` or to the quaternion group `Q₈`. -/
theorem order_eight (hc : Nat.card G = 8) (h : ¬ ∀ x y : G, x * y = y * x) :
    Nonempty (G ≃* DihedralGroup 4) ∨ Nonempty (G ≃* QuaternionGroup 2) := by
  classical
  have hfin : Finite G := Nat.finite_of_card_ne_zero (by rw [hc]; norm_num)
  have h8 : ∀ x : G, orderOf x ≠ 8 := fun x hx => h (by
    have : IsCyclic G := isCyclic_of_orderOf_eq_card x (by rw [hx, hc])
    exact fun x y => mul_comm' x y)
  have hord : ∀ x : G, orderOf x = 1 ∨ orderOf x = 2 ∨ orderOf x = 4 := fun x => by
    have h1 : orderOf x ∣ 8 := hc ▸ orderOf_dvd_natCard x
    have h2 := Nat.le_of_dvd (by norm_num) h1
    have h3 := h8 x
    interval_cases orderOf x <;> first | omega | simp_all
  obtain ⟨a, ha⟩ : ∃ a : G, orderOf a = 4 := by
    by_contra hne
    push Not at hne
    refine h fun x y => ?_
    have hsq : ∀ x : G, x * x = 1 := fun x => by
      rw [← sq]
      refine orderOf_dvd_iff_pow_eq_one.1 ?_
      rcases hord x with h1 | h1 | h1
      · rw [h1]; norm_num
      · rw [h1]
      · exact absurd h1 (hne x)
    have hinv : ∀ x : G, x⁻¹ = x := fun x => inv_eq_of_mul_eq_one_left (hsq x)
    rw [← hinv (x * y), mul_inv_rev, hinv, hinv]
  have hi := index_zpowers (by norm_num) ha (by rw [hc])
  have ha4 : a ^ 4 = 1 := ha ▸ pow_orderOf_eq_one a
  obtain ⟨b, hba⟩ : ∃ b, b ∉ Subgroup.zpowers a := by
    by_contra hne
    push Not at hne
    rw [(Subgroup.eq_top_iff' _).2 hne, Subgroup.index_top] at hi
    norm_num at hi
  have hnc : b * a * b⁻¹ ≠ a := fun hk => by
    refine h (comm_of_index_two hi hba ?_)
    rw [mul_inv_eq_iff_eq_mul] at hk
    exact hk.symm
  have hab : b * a * b⁻¹ = a⁻¹ := by
    obtain ⟨k, hk, hk'⟩ := (mem_zpowers_iff_mem_range_orderOf.1 (conj_mem (b := b) hi) |> Finset.mem_image.1)
    rw [ha, Finset.mem_range] at hk
    have ho : orderOf (b * a * b⁻¹) = 4 := by
      rw [← ha]; exact orderOf_injective (MulAut.conj b).toMonoidHom (MulAut.conj b).injective a
    interval_cases k
    · rw [← hk', pow_zero, orderOf_one] at ho; norm_num at ho
    · exact absurd (by rw [← hk', pow_one]) hnc
    · rw [← hk'] at ho
      have : orderOf (a ^ 2) ∣ 2 := orderOf_dvd_of_pow_eq_one (by rw [← pow_mul, ha4])
      rw [ho] at this; norm_num at this
    · rw [← hk', eq_inv_iff_mul_eq_one, ← pow_succ, ha4]
  have hb2 : b ^ 2 ∈ Subgroup.zpowers a := Subgroup.sq_mem_of_index_two hi b
  obtain ⟨k, hk, hk'⟩ := (mem_zpowers_iff_mem_range_orderOf.1 hb2 |> Finset.mem_image.1)
  rw [ha, Finset.mem_range] at hk
  have hk' : a ^ k = b ^ 2 := hk'
  -- `b` commutes with `b ^ 2 = a ^ k`, hence `a ^ (2 k) = 1`
  have h2k : a ^ (2 * k) = 1 := by
    have h1 : b * a ^ k * b⁻¹ = a ^ k := by rw [hk']; group
    rw [← conj_pow, hab, inv_pow, inv_eq_iff_mul_eq_one, ← pow_add, ← two_mul] at h1
    exact h1
  have hdvd : 4 ∣ 2 * k := ha ▸ orderOf_dvd_of_pow_eq_one h2k
  interval_cases k
  · exact .inl (dihedral_of ha hba (by rw [← hk', pow_zero]) hab (by rw [hc]))
  · norm_num at hdvd
  · exact .inr (quaternion_of (n := 2) ha hba hk'.symm hab (by rw [hc]))
  · norm_num at hdvd

/-- `S₃` is the dihedral group of order `6`. -/
theorem perm_three : Nonempty (Equiv.Perm (Fin 3) ≃* DihedralGroup 3) :=
  order_six (by rw [Nat.card_eq_fintype_card]; decide) (by decide)

/-- **Entry 17, non-abelian groups of order at most `8`.** Every non-abelian finite group of order at most
`8` is isomorphic to `S₃`, to the dihedral group `D₄` of order `8` or to the quaternion group `Q₈`. So
the character tables of `Undergrad.SmallGroups` cover all the non-abelian groups of order at most `8`. -/
theorem nonabelian_order_le_eight [Finite G] (hc : Nat.card G ≤ 8) (h : ¬ ∀ x y : G, x * y = y * x) :
    Nonempty (G ≃* Equiv.Perm (Fin 3)) ∨ Nonempty (G ≃* DihedralGroup 4) ∨
      Nonempty (G ≃* QuaternionGroup 2) := by
  have hp : ∀ p : ℕ, p.Prime → Nat.card G ≠ p := fun p hp hc => h (by
    have : Fact p.Prime := ⟨hp⟩
    have : IsCyclic G := isCyclic_of_prime_card hc
    exact fun x y => mul_comm' x y)
  have h1 : Nat.card G ≠ 1 := fun h1 => h fun x y => by
    have := (Nat.card_eq_one_iff_unique.1 h1).1
    exact Subsingleton.elim _ _
  have h4 : Nat.card G ≠ 4 := fun h4 => h (by
    have : Fact (Nat.Prime 2) := ⟨by norm_num⟩
    exact fun x y => by
      have := IsPGroup.isMulCommutative_of_card_eq_prime_sq (p := 2) (G := G) (by rw [h4]; norm_num)
      exact mul_comm' x y)
  have h0 : Nat.card G ≠ 0 := Nat.card_pos.ne'
  have h2 := hp 2 (by norm_num)
  have h3 := hp 3 (by norm_num)
  have h5 := hp 5 (by norm_num)
  have h7 := hp 7 (by norm_num)
  have : Nat.card G = 6 ∨ Nat.card G = 8 := by omega
  rcases this with h6 | h8
  · obtain ⟨e⟩ := order_six h6 h
    obtain ⟨e'⟩ := perm_three
    exact .inl ⟨e.trans e'.symm⟩
  · exact .inr (order_eight h8 h)

/-- **Entry 17.** The three groups are non-abelian and pairwise non-isomorphic. -/
theorem three_groups_distinct :
    (¬ ∀ x y : Equiv.Perm (Fin 3), x * y = y * x) ∧ (¬ ∀ x y : DihedralGroup 4, x * y = y * x) ∧
    (¬ ∀ x y : QuaternionGroup 2, x * y = y * x) ∧
    IsEmpty (Equiv.Perm (Fin 3) ≃* DihedralGroup 4) ∧
    IsEmpty (Equiv.Perm (Fin 3) ≃* QuaternionGroup 2) ∧
    IsEmpty (DihedralGroup 4 ≃* QuaternionGroup 2) := by
  refine ⟨by decide, by decide, by decide, ⟨fun e => ?_⟩, ⟨fun e => ?_⟩, ⟨fun e => ?_⟩⟩
  · have := Fintype.card_congr e.toEquiv
    revert this; decide
  · have := Fintype.card_congr e.toEquiv
    revert this; decide
  · -- in `Q₈` the elements of square one are central, not in `D₄`
    have h1 : ∀ x y : QuaternionGroup 2, x * x = 1 → x * y = y * x := by decide
    have h2 : ¬ ∀ x y : DihedralGroup 4, x * x = 1 → x * y = y * x := by decide
    refine h2 fun x y hx => e.injective ?_
    rw [map_mul, map_mul]
    exact h1 _ _ (by rw [← map_mul, hx, map_one])

end Undergrad.NonabelianSmallGroups
