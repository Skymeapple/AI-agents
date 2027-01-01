import Mathlib

/-! # Fast Fourier transform (167) -/

namespace Undergrad.FFT

open Finset

variable {R M : Type*} [CommRing R] [AddCommGroup M] [Module R M]

/-- Entry 167, the radix-2 **fast Fourier transform** of the vector `f 0, …, f (2^k - 1)`:
transform the even and the odd entries with `ω²`, then combine them by butterflies. -/
def fft : ℕ → R → (ℕ → M) → ℕ → M
  | 0, _, f => f
  | k + 1, ω, f => fun j =>
    if j < 2 ^ k then
      fft k (ω ^ 2) (fun i => f (2 * i)) j + ω ^ j • fft k (ω ^ 2) (fun i => f (2 * i + 1)) j
    else
      fft k (ω ^ 2) (fun i => f (2 * i)) (j - 2 ^ k) -
        ω ^ (j - 2 ^ k) • fft k (ω ^ 2) (fun i => f (2 * i + 1)) (j - 2 ^ k)

theorem sum_even_odd (g : ℕ → M) (m : ℕ) :
    ∑ i ∈ range (2 * m), g i = ∑ i ∈ range m, g (2 * i) + ∑ i ∈ range m, g (2 * i + 1) := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [show 2 * (m + 1) = 2 * m + 1 + 1 by ring, sum_range_succ, sum_range_succ, ih,
      sum_range_succ, sum_range_succ]
    abel

/-- Entry 167, **correctness of the FFT**: if `ω ^ 2 ^ (k - 1) = -1` (for `k ≥ 1`), as holds for a
primitive `2 ^ k`-th root of unity in a domain, the algorithm returns the discrete Fourier
transform `∑ i, ω ^ (i j) f i`. -/
theorem fft_eq (k : ℕ) : ∀ (ω : R) (f : ℕ → M) (_ : ∀ m, k = m + 1 → ω ^ 2 ^ m = -1) (j : ℕ)
    (_ : j < 2 ^ k), fft k ω f j = ∑ i ∈ range (2 ^ k), ω ^ (i * j) • f i := by
  induction k with
  | zero => intro ω f _ j hj; simp at hj; simp [fft, hj]
  | succ k ih =>
    intro ω f hω j hj
    have hω' : ω ^ 2 ^ k = -1 := hω k rfl
    have hsq : ∀ m, k = m + 1 → (ω ^ 2) ^ 2 ^ m = -1 := fun m hm => by
      rw [← pow_mul, ← pow_succ', ← hm, hω']
    have hsplit : ∑ i ∈ range (2 ^ (k + 1)), ω ^ (i * j) • f i =
        ∑ i ∈ range (2 ^ k), (ω ^ 2) ^ (i * j) • f (2 * i) +
          ω ^ j • ∑ i ∈ range (2 ^ k), (ω ^ 2) ^ (i * j) • f (2 * i + 1) := by
      rw [pow_succ', sum_even_odd, smul_sum]
      congr 1 <;> refine sum_congr rfl fun i _ => ?_
      · rw [← pow_mul]; congr 2; ring
      · rw [smul_smul, ← pow_mul, ← pow_add]; congr 2; ring
    rw [hsplit]
    simp only [fft]
    split_ifs with h
    · rw [ih _ _ hsq j h, ih _ _ hsq j h]
    · have hj' : j - 2 ^ k < 2 ^ k := by rw [pow_succ] at hj; omega
      obtain ⟨l, rfl⟩ : ∃ l, j = l + 2 ^ k := ⟨j - 2 ^ k, by omega⟩
      rw [Nat.add_sub_cancel] at hj' ⊢
      rw [ih _ _ hsq l hj', ih _ _ hsq l hj']
      have hper : ∀ i, (ω ^ 2) ^ (i * (l + 2 ^ k)) = (ω ^ 2) ^ (i * l) := fun i => by
        have h1 : (ω ^ 2) ^ 2 ^ k = 1 := by rw [← pow_mul, mul_comm, pow_mul, hω', neg_one_sq]
        rw [mul_add, pow_add, mul_comm i (2 ^ k), pow_mul (ω ^ 2) (2 ^ k), h1, one_pow, mul_one]
      simp only [hper]
      rw [pow_add, hω', mul_neg_one, neg_smul, sub_eq_add_neg]

/-- `Reach c S T`: starting from the vectors in `S`, at most `c` arithmetic operations (sum,
difference, or product by a constant of `R`) suffice to have all vectors in `T` available. -/
inductive Reach (R : Type*) {M : Type*} [CommRing R] [AddCommGroup M] [Module R M] :
    ℕ → Set M → Set M → Prop
  | refl (S : Set M) : Reach R 0 S S
  | add {c S T x y} : Reach R c S T → x ∈ T → y ∈ T → Reach R (c + 1) S (insert (x + y) T)
  | sub {c S T x y} : Reach R c S T → x ∈ T → y ∈ T → Reach R (c + 1) S (insert (x - y) T)
  | smul {c S T x} (a : R) : Reach R c S T → x ∈ T → Reach R (c + 1) S (insert (a • x) T)

theorem Reach.subset {c : ℕ} {S T : Set M} (h : Reach R c S T) : S ⊆ T := by
  induction h with
  | refl => exact subset_rfl
  | add _ _ _ ih => exact ih.trans (Set.subset_insert _ _)
  | sub _ _ _ ih => exact ih.trans (Set.subset_insert _ _)
  | smul _ _ _ ih => exact ih.trans (Set.subset_insert _ _)

theorem Reach.trans {c d : ℕ} {S T U : Set M} (h₁ : Reach R c S T) (h₂ : Reach R d T U) :
    Reach R (c + d) S U := by
  induction h₂ with
  | refl => exact h₁
  | add _ hx hy ih => exact (ih h₁).add hx hy
  | sub _ hx hy ih => exact (ih h₁).sub hx hy
  | smul a _ hx ih => exact (ih h₁).smul a hx

/-- `m` butterflies cost `3 m` operations. -/
theorem butterflies (w : ℕ → R) (e o : ℕ → M) (S : Set M) (m : ℕ) (he : ∀ j < m, e j ∈ S)
    (ho : ∀ j < m, o j ∈ S) :
    ∃ T, Reach R (3 * m) S T ∧ ∀ j < m, e j + w j • o j ∈ T ∧ e j - w j • o j ∈ T := by
  induction m with
  | zero => exact ⟨S, .refl S, by simp⟩
  | succ m ih =>
    obtain ⟨T, hT, h⟩ := ih (fun j hj => he j (by omega)) (fun j hj => ho j (by omega))
    have h1 := hT.smul (w m) (hT.subset (ho m (by omega)))
    have h2 := h1.add (Set.mem_insert_of_mem _ (hT.subset (he m (by omega))))
      (Set.mem_insert _ _)
    have h3 := h2.sub
      (Set.mem_insert_of_mem _ (Set.mem_insert_of_mem _ (hT.subset (he m (by omega)))))
      (Set.mem_insert_of_mem _ (Set.mem_insert _ _))
    refine ⟨_, h3, fun j hj => ?_⟩
    rcases Nat.lt_succ_iff_lt_or_eq.1 hj with hj | rfl
    · exact ⟨by simp [(h j hj).1], by simp [(h j hj).2]⟩
    · exact ⟨by simp, by simp⟩

/-- Entry 167, **cost of the FFT**: all `n = 2 ^ k` outputs are obtained from the `n` inputs with
`3 k 2 ^ k / 2 = (3 / 2) n log₂ n` arithmetic operations. Applied in the module `M = Rⁿ` to
the coordinate vectors, this bounds the number of operations of a program valid for all inputs. -/
theorem fft_cost (k : ℕ) : ∀ (ω : R) (f : ℕ → M) (S : Set M) (_ : ∀ i < 2 ^ k, f i ∈ S),
    ∃ c T, 2 * c = 3 * k * 2 ^ k ∧ Reach R c S T ∧ ∀ j < 2 ^ k, fft k ω f j ∈ T := by
  induction k with
  | zero => exact fun ω f S h => ⟨0, S, by simp, .refl S, by simpa [fft] using h⟩
  | succ k ih =>
    intro ω f S h
    obtain ⟨c₁, T₁, hc₁, h₁, he⟩ := ih (ω ^ 2) (fun i => f (2 * i)) S
      (fun i hi => h _ (by rw [pow_succ]; omega))
    obtain ⟨c₂, T₂, hc₂, h₂, ho⟩ := ih (ω ^ 2) (fun i => f (2 * i + 1)) T₁
      (fun i hi => h₁.subset (h _ (by rw [pow_succ]; omega)))
    obtain ⟨T, hT, hb⟩ := butterflies (fun j => ω ^ j) _ _ T₂ (2 ^ k)
      (fun j hj => h₂.subset (he j hj)) ho
    refine ⟨c₁ + c₂ + 3 * 2 ^ k, T, ?_, (h₁.trans h₂).trans hT, fun j hj => ?_⟩
    · rw [pow_succ, mul_add, mul_add, hc₁, hc₂]; ring
    · simp only [fft]
      split_ifs with hjk
      · exact (hb j hjk).1
      · exact (hb (j - 2 ^ k) (by rw [pow_succ] at hj; omega)).2

/-- Entry 167, over `ℂ` with `ω = exp(-2πi / 2ᵏ)` the FFT computes Mathlib's discrete Fourier
transform `ZMod.dft` on `ℤ / 2ᵏ`. -/
theorem fft_eq_dft (k : ℕ) (f : ZMod (2 ^ k) → ℂ) (j : ℕ) (hj : j < 2 ^ k) :
    fft k (Complex.exp (-(2 * Real.pi * Complex.I / (2 ^ k : ℕ)))) (fun i => f i) j =
      ZMod.dft f (j : ZMod (2 ^ k)) := by
  have hroot : ∀ m, k = m + 1 →
      Complex.exp (-(2 * Real.pi * Complex.I / (2 ^ k : ℕ))) ^ 2 ^ m = -1 := by
    rintro m rfl
    rw [← Complex.exp_nat_mul]
    have : ((2 ^ m : ℕ) : ℂ) * -(2 * Real.pi * Complex.I / (2 ^ (m + 1) : ℕ)) =
        -(Real.pi * Complex.I) := by push_cast; rw [pow_succ]; field_simp
    rw [this, Complex.exp_neg, Complex.exp_pi_mul_I]; norm_num
  rw [fft_eq k _ _ hroot j hj, ZMod.dft_apply]
  have hsum : ∀ g : ZMod (2 ^ k) → ℂ, ∑ i ∈ range (2 ^ k), g i = ∑ i, g i := fun g => by
    refine sum_bij (fun i _ => (i : ZMod (2 ^ k))) (fun _ _ => mem_univ _) ?_ ?_ (fun _ _ => rfl)
    · intro a ha b hb hab
      have := congrArg ZMod.val hab
      rwa [ZMod.val_natCast_of_lt (mem_range.1 ha), ZMod.val_natCast_of_lt (mem_range.1 hb)] at this
    · exact fun b _ => ⟨b.val, mem_range.2 b.val_lt, ZMod.natCast_zmod_val b⟩
  rw [← hsum]
  refine sum_congr rfl fun i _ => ?_
  congr 1
  have : -((i : ZMod (2 ^ k)) * (j : ZMod (2 ^ k))) = ((-(i * j : ℤ) : ℤ) : ZMod (2 ^ k)) := by
    push_cast; ring
  rw [this, ZMod.stdAddChar_coe, ← Complex.exp_nat_mul]
  congr 1; push_cast; ring

/-- Entry 167, cost of the FFT for all inputs at once. In `Rⁿ`, `n = 2 ^ k`, the coordinate vectors
stand for the unknown inputs, and the vectors `(ω ^ (i j))ᵢ` for the linear forms giving the outputs.
At most `3 k 2 ^ k / 2` sums, differences and products by constants lead from the former to
the latter. The constants, powers of `ω`, are taken as known. -/
theorem dft_circuit (k : ℕ) (ω : R) (hω : ∀ m, k = m + 1 → ω ^ 2 ^ m = -1) :
    ∃ c T, 2 * c = 3 * k * 2 ^ k ∧
      Reach R c (Set.range fun i : Fin (2 ^ k) => (Pi.single i 1 : Fin (2 ^ k) → R)) T ∧
      ∀ j < 2 ^ k, (fun i : Fin (2 ^ k) => ω ^ ((i : ℕ) * j)) ∈ T := by
  let e : ℕ → Fin (2 ^ k) → R := fun i => if h : i < 2 ^ k then Pi.single ⟨i, h⟩ 1 else 0
  obtain ⟨c, T, hc, hT, h⟩ := fft_cost k ω e
    (Set.range fun i : Fin (2 ^ k) => (Pi.single i 1 : Fin (2 ^ k) → R))
    (fun i hi => ⟨⟨i, hi⟩, by simp [e, hi]⟩)
  refine ⟨c, T, hc, hT, fun j hj => ?_⟩
  have h1 := h j hj
  rw [fft_eq k ω e hω j hj] at h1
  convert h1 using 1
  rw [← Fin.sum_univ_eq_sum_range (fun i => ω ^ (i * j) • e i) (2 ^ k)]
  funext l
  rw [Finset.sum_apply, Finset.sum_eq_single l]
  · simp [e]
  · intro b _ hb
    simp [e, Pi.single_eq_of_ne hb.symm]
  · simp

/-! ## The discrete Fourier transform on a finite abelian group (166) -/

section Dual

variable {G : Type*} [AddCommGroup G] [Fintype G]

/-- Entry 166, the Fourier transform of `f : G → ℂ` at a character `χ` of `G`. -/
noncomputable def dftG (f : G → ℂ) (χ : AddChar G ℂ) : ℂ := ∑ x, (starRingEnd ℂ) (χ x) * f x

/-- Entry 166, **Fourier inversion** on a finite abelian group. -/
theorem dftG_inversion (f : G → ℂ) (x : G) :
    f x = (Fintype.card G : ℂ)⁻¹ * ∑ χ : AddChar G ℂ, dftG f χ * χ x := by
  classical
  have hcard : (Fintype.card G : ℂ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  have h1 : ∑ χ : AddChar G ℂ, dftG f χ * χ x =
      ∑ y, f y * ∑ χ : AddChar G ℂ, χ (x - y) := by
    simp only [dftG, Finset.sum_mul, Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun y _ => Finset.sum_congr rfl fun χ _ => ?_
    rw [sub_eq_add_neg, AddChar.map_add_eq_mul, AddChar.map_neg_eq_conj]; ring
  rw [h1]
  simp only [AddChar.sum_apply_eq_ite, sub_eq_zero]
  rw [Finset.sum_eq_single x]
  · rw [if_pos rfl]; field_simp
  · intro y _ hy; rw [if_neg hy.symm, mul_zero]
  · simp

/-- Entry 166, **Parseval's identity** on a finite abelian group. -/
theorem dftG_parseval (f g : G → ℂ) :
    ∑ χ : AddChar G ℂ, (starRingEnd ℂ) (dftG f χ) * dftG g χ =
      Fintype.card G * ∑ x, (starRingEnd ℂ) (f x) * g x := by
  have hcard : (Fintype.card G : ℂ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  have h1 : ∀ x, (starRingEnd ℂ) (f x) * g x = (Fintype.card G : ℂ)⁻¹ *
      ∑ χ : AddChar G ℂ, (starRingEnd ℂ) (dftG f χ) * ((starRingEnd ℂ) (χ x) * g x) := fun x => by
    conv_lhs => rw [dftG_inversion f x]
    simp only [map_mul, map_inv₀, map_natCast, map_sum, Finset.sum_mul, mul_assoc]
  simp only [h1]
  rw [← Finset.mul_sum, ← mul_assoc, mul_inv_cancel₀ hcard, one_mul, Finset.sum_comm]
  simp only [dftG, Finset.mul_sum]

end Dual

end Undergrad.FFT
