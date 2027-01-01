import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.NumberTheory.SumFourSquares
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.Combinatorics.Enumerative.DoubleCounting
import Mathlib.Tactic

/-! # The Bruck–Chowla–Ryser theorem -/

namespace Thousand.Designs

open Finset Module

/-! ### Elimination of variables -/

/-- Let `y i` and `t` be linear forms with no common zero, one fewer `y i` than the dimension. For any forms `L i` there is a
vector with `L i = ± y i` for all `i` and `t ≠ 0`. -/
theorem eliminate (m : ℕ) : ∀ {E : Type} [AddCommGroup E] [Module ℚ E] [FiniteDimensional ℚ E]
    (L y : Fin m → E →ₗ[ℚ] ℚ) (t : E →ₗ[ℚ] ℚ), m + 1 ≤ finrank ℚ E → (∀ e, (∀ i, y i e = 0) → t e = 0 → e = 0) →
    ∃ e, t e ≠ 0 ∧ ∀ i, (L i e) ^ 2 = (y i e) ^ 2 := by
  induction m with
  | zero =>
    intro E _ _ _ L y t hE hinj
    have : Nontrivial E := (finrank_pos_iff (R := ℚ)).1 (by omega)
    obtain ⟨e, he⟩ := exists_ne (0 : E)
    exact ⟨e, fun h => he (hinj e (fun i => i.elim0) h), fun i => i.elim0⟩
  | succ m ih =>
    intro E _ _ _ L y t hE hinj
    -- a vector `w ≠ 0` where `y 1, …, y m` and `t` vanish
    obtain ⟨w, hw0, hw, hwt⟩ : ∃ w ≠ 0, (∀ i : Fin m, y i.succ w = 0) ∧ t w = 0 := by
      have hk : LinearMap.ker ((LinearMap.pi fun i : Fin m => y i.succ).prod t) ≠ ⊥ :=
        LinearMap.ker_ne_bot_of_finrank_lt (by rw [finrank_prod, finrank_fin_fun, finrank_self]; omega)
      obtain ⟨w, hw, hw0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hk
      rw [LinearMap.mem_ker, LinearMap.prod_apply, Prod.mk_eq_zero] at hw
      exact ⟨w, hw0, fun i => congrFun hw.1 i, hw.2⟩
    have hy0 : y 0 w ≠ 0 := fun h => hw0 (hinj w (fun i => Fin.cases h hw i) hwt)
    obtain ⟨ε, hε, hLε⟩ : ∃ ε : ℚ, ε ^ 2 = 1 ∧ L 0 w - ε * y 0 w ≠ 0 := by
      by_cases h : L 0 w - 1 * y 0 w = 0
      · exact ⟨-1, by norm_num, fun h' => hy0 (by linarith)⟩
      · exact ⟨1, by norm_num, h⟩
    let g : E →ₗ[ℚ] ℚ := L 0 - ε • y 0
    have hg : ∀ e, g e = L 0 e - ε * y 0 e := fun e => rfl
    let K := LinearMap.ker g
    have hK : m + 1 ≤ finrank ℚ K := by
      have h1 := g.finrank_range_add_finrank_ker
      have h2 : finrank ℚ (LinearMap.range g) ≤ 1 := by
        simpa using Submodule.finrank_le (LinearMap.range g)
      change m + 1 ≤ finrank ℚ (LinearMap.ker g)
      omega
    obtain ⟨e, het, he⟩ := ih (E := K) (fun i => (L i.succ).comp K.subtype) (fun i => (y i.succ).comp K.subtype)
      (t.comp K.subtype) hK (by
        rintro ⟨e, he⟩ h1 h2
        have h1 : ∀ i : Fin m, y i.succ e = 0 := h1
        have h2 : t e = 0 := h2
        have h3 : y 0 w • e - y 0 e • w = 0 := by
          refine hinj _ (fun i => Fin.cases ?_ (fun i => ?_) i) ?_
          · rw [map_sub, map_smul, map_smul, h2, hwt]; simp
          · rw [map_sub, map_smul, map_smul, smul_eq_mul, smul_eq_mul]; ring
          · rw [map_sub, map_smul, map_smul, h1, hw]; simp
        have h4 : g (y 0 w • e - y 0 e • w) = 0 := by rw [h3, map_zero]
        rw [map_sub, map_smul, map_smul, show g e = 0 from he, smul_zero, zero_sub, neg_eq_zero, smul_eq_mul] at h4
        have h5 : y 0 e = 0 := (mul_eq_zero.1 h4).resolve_right hLε
        exact Subtype.ext (hinj e (fun i => Fin.cases h5 h1 i) h2))
    refine ⟨e, het, fun i => Fin.cases ?_ he i⟩
    have : L 0 e - ε * y 0 e = 0 := e.2
    rw [show L 0 e = ε * y 0 e by linarith, mul_pow, hε, one_mul]

theorem eliminate' {ι E : Type} [Fintype ι] [AddCommGroup E] [Module ℚ E] [FiniteDimensional ℚ E]
    (L y : ι → E →ₗ[ℚ] ℚ) (t : E →ₗ[ℚ] ℚ) (hE : Fintype.card ι + 1 ≤ finrank ℚ E)
    (hinj : ∀ e, (∀ i, y i e = 0) → t e = 0 → e = 0) : ∃ e, t e ≠ 0 ∧ ∀ i, (L i e) ^ 2 = (y i e) ^ 2 := by
  let f := Fintype.equivFin ι
  obtain ⟨e, h1, h2⟩ := eliminate _ (L ∘ f.symm) (y ∘ f.symm) t hE fun e h h' =>
    hinj e (fun i => by simpa using h (f i)) h'
  exact ⟨e, h1, fun i => by simpa using h2 (f i)⟩

/-! ### Four squares -/

/-- Euler's substitution: `∑ (euler a b c d x i)² = (a² + b² + c² + d²) ∑ (x i)²`. -/
def euler (a b c d : ℚ) (x : Fin 4 → ℚ) : Fin 4 → ℚ :=
  ![a * x 0 + b * x 1 + c * x 2 + d * x 3, -b * x 0 + a * x 1 - d * x 2 + c * x 3,
    -c * x 0 + d * x 1 + a * x 2 - b * x 3, -d * x 0 - c * x 1 + b * x 2 + a * x 3]

theorem euler_sq (a b c d : ℚ) (x : Fin 4 → ℚ) :
    ∑ i, euler a b c d x i ^ 2 = (a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2) * ∑ i, x i ^ 2 := by
  simp [euler, Fin.sum_univ_four]; ring

/-- The substitution applied to groups of four variables. -/
def block {κ : Type} (a b c d : ℚ) (i : κ × Fin 4) : (κ × Fin 4 → ℚ) →ₗ[ℚ] ℚ where
  toFun x := euler a b c d (fun j => x (i.1, j)) i.2
  map_add' x y := by
    obtain ⟨q, j⟩ := i; fin_cases j <;> simp [euler] <;> ring
  map_smul' r x := by
    obtain ⟨q, j⟩ := i; fin_cases j <;> simp [euler] <;> ring

theorem block_sq {κ : Type} [Fintype κ] (a b c d : ℚ) (x : κ × Fin 4 → ℚ) :
    ∑ i, block a b c d i x ^ 2 = (a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2) * ∑ i, x i ^ 2 := by
  rw [Fintype.sum_prod_type, Fintype.sum_prod_type, mul_sum]
  exact sum_congr rfl fun q _ => euler_sq a b c d fun j => x (q, j)

/-- A nontrivial rational solution gives a nontrivial integral solution. -/
theorem clear_denominators {n l : ℤ} {X Y Z : ℚ} (h : X ^ 2 = n * Y ^ 2 + l * Z ^ 2) (h0 : X ≠ 0 ∨ Y ≠ 0) :
    ∃ x y z : ℤ, (x ≠ 0 ∨ y ≠ 0 ∨ z ≠ 0) ∧ x ^ 2 = n * y ^ 2 + l * z ^ 2 := by
  have hX := Rat.num_div_den X
  have hY := Rat.num_div_den Y
  have hZ := Rat.num_div_den Z
  have dX : (X.den : ℚ) ≠ 0 := by exact_mod_cast X.den_nz
  have dY : (Y.den : ℚ) ≠ 0 := by exact_mod_cast Y.den_nz
  have dZ : (Z.den : ℚ) ≠ 0 := by exact_mod_cast Z.den_nz
  refine ⟨X.num * Y.den * Z.den, Y.num * X.den * Z.den, Z.num * X.den * Y.den, ?_, ?_⟩
  · rcases h0 with h0 | h0
    · left; exact mul_ne_zero (mul_ne_zero (Rat.num_ne_zero.2 h0) (by exact_mod_cast Y.den_nz)) (by exact_mod_cast Z.den_nz)
    · right; left
      exact mul_ne_zero (mul_ne_zero (Rat.num_ne_zero.2 h0) (by exact_mod_cast X.den_nz)) (by exact_mod_cast Z.den_nz)
  · have : ((X.num * Y.den * Z.den : ℤ) : ℚ) ^ 2 =
        n * ((Y.num * X.den * Z.den : ℤ) : ℚ) ^ 2 + l * ((Z.num * X.den * Y.den : ℤ) : ℚ) ^ 2 := by
      rw [← hX, ← hY, ← hZ] at h
      push_cast
      field_simp at h
      linear_combination h
    exact_mod_cast this

/-! ### Symmetric designs -/

/-- A symmetric `(v, k, l)` design: a set `P` of `v` points and a family of `v` blocks (`I p b` means that the point `p` is
in the block `b`), with `k` points in each block, such that every two different points are together in exactly `l`
blocks; `2 ≤ k < v`. -/
structure SymmetricDesign (P B : Type) [Fintype P] [Fintype B] (I : P → B → Prop) [DecidableRel I] (v k l : ℕ) :
    Prop where
  card_points : Fintype.card P = v
  card_blocks : Fintype.card B = v
  card_block : ∀ b, #{p | I p b} = k
  pair : ∀ p q, p ≠ q → #{b | I p b ∧ I q b} = l
  two_le : 2 ≤ k
  lt : k < v

variable {P B : Type} [Fintype P] [Fintype B] {I : P → B → Prop} [DecidableRel I] {v k l : ℕ}

/-- The Fano plane is a symmetric `(7, 3, 1)` design. -/
example : SymmetricDesign (Fin 7) (Fin 7) (fun p b => p = b ∨ p = b + 1 ∨ p = b + 3) 7 3 1 :=
  ⟨rfl, rfl, by decide, by decide, by norm_num, by norm_num⟩

theorem SymmetricDesign.basic (h : SymmetricDesign P B I v k l) :
    (∀ p, #{b | I p b} = k) ∧ k * (k - 1) = l * (v - 1) ∧ l < k := by
  classical
  have hr : ∀ p, #{b | I p b} * (k - 1) = l * (v - 1) := by
    intro p
    have h1 : ∑ b ∈ univ.filter (I p), #{q ∈ univ.erase p | I q b} =
        ∑ q ∈ univ.erase p, #{b ∈ univ.filter (I p) | I q b} := by
      have := sum_card_bipartiteAbove_eq_sum_card_bipartiteBelow (s := univ.filter (I p)) (t := univ.erase p)
        (fun b q => I q b)
      simpa only [bipartiteAbove, bipartiteBelow] using this
    rw [sum_congr rfl (fun b hb => (?_ : _ = k - 1)), sum_const, smul_eq_mul,
      sum_congr rfl (fun q hq => (?_ : _ = l)), sum_const, smul_eq_mul, card_erase_of_mem (mem_univ p), card_univ,
      h.card_points] at h1
    · rw [h1, mul_comm]
    · rw [filter_filter]; exact h.pair p q (ne_of_mem_erase hq).symm
    · rw [← h.card_block b, ← card_erase_of_mem (by simpa using (mem_filter.1 hb).2), filter_erase]
  have hv := h.lt
  have hk := h.two_le
  have hsum : ∑ p, #{b | I p b} = v * k := by
    have := sum_card_bipartiteAbove_eq_sum_card_bipartiteBelow (s := (univ : Finset P)) (t := (univ : Finset B)) I
    simp only [bipartiteAbove, bipartiteBelow, h.card_block, sum_const, card_univ, h.card_blocks, smul_eq_mul] at this
    exact this
  have hconst : ∀ p, #{b | I p b} = k := by
    intro p
    have e : ∀ q, #{b | I q b} = #{b | I p b} := fun q =>
      Nat.eq_of_mul_eq_mul_right (show 0 < k - 1 by omega) ((hr q).trans (hr p).symm)
    simp only [e, sum_const, card_univ, h.card_points, smul_eq_mul] at hsum
    exact Nat.eq_of_mul_eq_mul_left (by omega) hsum
  have hP : Nonempty P := Fintype.card_pos_iff.1 (by rw [h.card_points]; omega)
  have hkl : k * (k - 1) = l * (v - 1) := by rw [← hr hP.some, hconst]
  refine ⟨hconst, hkl, ?_⟩
  by_contra hcon
  have : k * (k - 1) < l * (v - 1) := Nat.mul_lt_mul_of_le_of_lt (not_lt.1 hcon) (by omega) (by omega)
  omega

/-- The determinant of `a + l J`, with `J` the matrix of ones. -/
theorem det_add_ones [DecidableEq P] {a l : ℚ} (ha : a ≠ 0) :
    (Matrix.of fun p q : P => (if p = q then a else 0) + l).det =
      a ^ Fintype.card P * (1 + l * Fintype.card P / a) := by
  have h : (Matrix.of fun p q : P => (if p = q then a else 0) + l) =
      a • (1 + Matrix.replicateCol Unit (fun _ : P => l / a) * Matrix.replicateRow Unit fun _ : P => (1 : ℚ)) := by
    ext p q
    simp only [Matrix.of_apply, Matrix.smul_apply, Matrix.add_apply, Matrix.one_apply, Matrix.mul_apply,
      Matrix.replicateCol_apply, Matrix.replicateRow_apply, smul_eq_mul, univ_unique, sum_const, card_singleton, one_smul]
    split_ifs <;> field_simp <;> ring
  rw [h, Matrix.det_smul, Matrix.det_one_add_replicateCol_mul_replicateRow]
  congr 2
  simp [dotProduct]; ring

open Classical in
/-- Sum of the squares of the sums over the blocks. -/
theorem SymmetricDesign.sum_sq (h : SymmetricDesign P B I v k l) (x : P → ℚ) :
    ∑ b, (∑ p, if I p b then x p else 0) ^ 2 = (k - l) * ∑ p, x p ^ 2 + l * (∑ p, x p) ^ 2 := by
  have h1 : ∀ b, (∑ p, if I p b then x p else 0) ^ 2 = ∑ p, ∑ q, if I p b ∧ I q b then x p * x q else 0 := by
    intro b; rw [sq, sum_mul_sum]
    refine sum_congr rfl fun p _ => sum_congr rfl fun q _ => ?_
    split_ifs <;> simp_all
  simp only [h1]
  rw [sum_comm]
  have h2 : ∀ p q, (∑ b, if I p b ∧ I q b then x p * x q else 0) = l * (x p * x q) + if q = p then (k - l) * x p ^ 2 else 0 := by
    intro p q
    rw [← sum_filter, sum_const, nsmul_eq_mul]
    split_ifs with hpq
    · subst hpq; simp only [and_self]; rw [h.basic.1]; ring
    · rw [h.pair p q (Ne.symm hpq)]; ring
  have h3 : ∀ p, (∑ b, ∑ q, if I p b ∧ I q b then x p * x q else 0) = l * (x p * ∑ q, x q) + (k - l) * x p ^ 2 := by
    intro p; rw [sum_comm]; simp only [h2, sum_add_distrib, ← mul_sum]; simp
  simp only [h3, sum_add_distrib, ← mul_sum, ← sum_mul]; ring

/-- Q2226624, **Bruck–Chowla–Ryser theorem**: if there is a symmetric `(v, k, l)` design then
* for even `v`, the number `k - l` is a square;
* for odd `v`, the equation `x² = (k - l) y² + (-1)^((v-1)/2) l z²` has a solution in integers other than `(0, 0, 0)`. -/
theorem bruck_chowla_ryser (h : SymmetricDesign P B I v k l) :
    (Even v → IsSquare ((k : ℤ) - l)) ∧
      (Odd v → ∃ x y z : ℤ, (x ≠ 0 ∨ y ≠ 0 ∨ z ≠ 0) ∧
        x ^ 2 = ((k : ℤ) - l) * y ^ 2 + ((-1) ^ ((v - 1) / 2) * l) * z ^ 2) := by
  classical
  obtain ⟨hr, hkl, hlk⟩ := h.basic
  have hk := h.two_le
  have hkv := h.lt
  constructor
  · intro hv
    have hn0 : (0 : ℚ) < k - l := by rw [sub_pos]; exact_mod_cast hlk
    let e : P ≃ B := Fintype.equivOfCardEq (by rw [h.card_points, h.card_blocks])
    let N : Matrix P P ℤ := .of fun p q => if I p (e q) then 1 else 0
    have hNN : (N * N.transpose).map (Int.cast : ℤ → ℚ) = .of fun p q : P => (if p = q then ((k : ℚ) - l) else 0) + l := by
      ext p q
      have h1 : ∀ r, (if I p (e r) then (1 : ℤ) else 0) * (if I q (e r) then 1 else 0) =
          if I p (e r) ∧ I q (e r) then 1 else 0 := fun r => by split_ifs <;> simp_all
      simp only [Matrix.map_apply, Matrix.mul_apply, Matrix.transpose_apply, N, Matrix.of_apply, h1]
      rw [e.sum_comp (fun b => if I p b ∧ I q b then (1 : ℤ) else 0), sum_boole]
      split_ifs with hpq
      · subst hpq; simp only [and_self]; rw [hr]; simp
      · rw [h.pair p q hpq]; simp
    have hdet : ((N.det : ℤ) : ℚ) ^ 2 = (k - l) ^ v * (1 + l * v / (k - l)) := by
      rw [← h.card_points, ← det_add_ones hn0.ne', ← hNN, ← Int.cast_det, Matrix.det_mul, Matrix.det_transpose]
      push_cast; ring
    obtain ⟨m, hm⟩ := hv
    have hkl' : (k : ℚ) * (k - 1) = l * (v - 1) := by
      have := congrArg (Nat.cast : ℕ → ℚ) hkl
      rwa [Nat.cast_mul, Nat.cast_mul, Nat.cast_sub (by omega), Nat.cast_sub (by omega), Nat.cast_one] at this
    have hdet2 : (N.det) ^ 2 = ((k : ℤ) - l) * (((k : ℤ) - l) ^ (m - 1) * k) ^ 2 := by
      have hm1 : v = 2 * (m - 1) + 1 + 1 := by omega
      have : ((N.det : ℤ) : ℚ) ^ 2 = ((k : ℚ) - l) * (((k : ℚ) - l) ^ (m - 1) * k) ^ 2 := by
        rw [hdet, show ((k : ℚ) - l) ^ v = ((k - l) ^ (m - 1)) ^ 2 * (k - l) * (k - l) by
          rw [← pow_mul, ← pow_succ, ← pow_succ]; congr 1; omega]
        field_simp
        linear_combination -hkl'
      exact_mod_cast this
    have hn0' : (k : ℤ) - l ≠ 0 := by have : (l : ℤ) < k := by exact_mod_cast hlk
                                      omega
    have hz : ((k : ℤ) - l) ^ (m - 1) * k ≠ 0 := mul_ne_zero (pow_ne_zero _ hn0') (by exact_mod_cast (by omega : k ≠ 0))
    obtain ⟨c, hc⟩ : ((k : ℤ) - l) ^ (m - 1) * k ∣ N.det :=
      (Int.pow_dvd_pow_iff two_ne_zero).1 ⟨_, by rw [hdet2, mul_comm]⟩
    rw [hc, mul_pow, mul_comm] at hdet2
    exact ⟨c, by rw [← sq]; exact (mul_right_cancel₀ (pow_ne_zero 2 hz) hdet2).symm⟩
  · intro hv
    obtain ⟨a, b, c, d, habcd⟩ := Nat.sum_four_squares (k - l)
    have hn : (a : ℚ) ^ 2 + b ^ 2 + c ^ 2 + d ^ 2 = k - l := by
      rw [← Nat.cast_sub hlk.le, ← habcd]; push_cast; ring
    have hn0 : (0 : ℚ) < k - l := by rw [sub_pos]; exact_mod_cast hlk
    have vanish : ∀ {κ : Type} [Fintype κ] (x : κ × Fin 4 → ℚ), (∀ i, block (a : ℚ) b c d i x = 0) → x = 0 := by
      intro κ _ x hx
      have := block_sq (a : ℚ) b c d x
      simp only [hx, hn] at this
      have h0 : ∑ i, x i ^ 2 = 0 := by
        have : ((k : ℚ) - l) * ∑ i, x i ^ 2 = 0 := by rw [← this]; simp
        exact (mul_eq_zero.1 this).resolve_left hn0.ne'
      ext i
      exact pow_eq_zero_iff two_ne_zero |>.1 ((sum_eq_zero_iff_of_nonneg fun i _ => sq_nonneg _).1 h0 i (mem_univ i))
    rcases (show v % 4 = 1 ∨ v % 4 = 3 by obtain ⟨m, hm⟩ := hv; omega) with h4 | h4
    · have e4 : v = (v / 4) * 4 + 1 := by omega
      let f : Option (Fin (v / 4) × Fin 4) ≃ P := Fintype.equivOfCardEq (by simp [h.card_points, ← e4])
      let g : Option (Fin (v / 4) × Fin 4) ≃ B := Fintype.equivOfCardEq (by simp [h.card_blocks, ← e4])
      let L : B → (P → ℚ) →ₗ[ℚ] ℚ := fun b => ∑ p, if I p b then LinearMap.proj p else 0
      have hL : ∀ b x, L b x = ∑ p, if I p b then x p else 0 := by
        intro b x; rw [LinearMap.sum_apply]
        exact sum_congr rfl fun p _ => by split_ifs <;> rfl
      obtain ⟨x, hx0, hx⟩ := eliminate' (ι := Fin (v / 4) × Fin 4) (fun i => L (g (some i)))
        (fun i => (block (a : ℚ) b c d i).comp (LinearMap.funLeft ℚ ℚ fun i => f (some i))) (LinearMap.proj (f none))
        (by simp [h.card_points, ← e4]) (by
          intro x h1 h2
          have h3 := vanish (fun i => x (f (some i))) h1
          ext p
          obtain ⟨o, rfl⟩ := f.surjective p
          rcases o with _ | i
          · exact h2
          · exact congrFun h3 i)
      have h1 := h.sum_sq x
      simp only [← hL] at h1
      rw [← g.sum_comp, ← f.sum_comp, Fintype.sum_option, Fintype.sum_option, sum_congr rfl fun i _ => hx i] at h1
      have h2 := block_sq (a : ℚ) b c d fun i => x (f (some i))
      rw [hn] at h2
      have h3 : ∑ i, ((block (a : ℚ) b c d i).comp (LinearMap.funLeft ℚ ℚ fun i => f (some i))) x ^ 2 =
        ((k : ℚ) - l) * ∑ i, x (f (some i)) ^ 2 := h2
      rw [h3] at h1
      have hsign : ((-1 : ℤ)) ^ ((v - 1) / 2) = 1 := Even.neg_one_pow ⟨v / 4, by omega⟩
      rw [hsign, one_mul]
      refine clear_denominators (X := L (g none) x) (Y := x (f none)) (Z := ∑ p, x p) ?_ (.inr hx0)
      push_cast
      linear_combination h1
    · have e4 : v + 1 = (v / 4 + 1) * 4 := by omega
      let f : Option P ≃ Fin (v / 4 + 1) × Fin 4 := Fintype.equivOfCardEq (by simp [h.card_points, ← e4])
      let g : Option B ≃ Fin (v / 4 + 1) × Fin 4 := Fintype.equivOfCardEq (by simp [h.card_blocks, ← e4])
      let L : B → (Option P → ℚ) →ₗ[ℚ] ℚ := fun b => ∑ p, if I p b then LinearMap.proj (some p) else 0
      have hL : ∀ b x, L b x = ∑ p, if I p b then x (some p) else 0 := by
        intro b x; rw [LinearMap.sum_apply]
        exact sum_congr rfl fun p _ => by split_ifs <;> rfl
      let y : Option B → (Option P → ℚ) →ₗ[ℚ] ℚ := fun o =>
        (block (a : ℚ) b c d (g o)).comp (LinearMap.funLeft ℚ ℚ f.symm)
      obtain ⟨x, hx0, hx⟩ := eliminate' L (fun i => y (some i)) (y none)
        (by simp [h.card_points, h.card_blocks]) (by
          intro x h1 h2
          have h3 := vanish (fun i => x (f.symm i)) (fun i => by
            obtain ⟨o, rfl⟩ := g.surjective i
            rcases o with _ | i
            · exact h2
            · exact h1 i)
          ext p
          have := congrFun h3 (f p)
          simpa using this)
      have h1 := h.sum_sq fun p => x (some p)
      simp only [← hL] at h1
      rw [sum_congr rfl fun i _ => hx i] at h1
      have h2 : ∑ o, y o x ^ 2 = ((k : ℚ) - l) * ∑ o, x o ^ 2 := by
        rw [← hn, ← f.symm.sum_comp, ← block_sq (a : ℚ) b c d, ← g.sum_comp]; rfl
      rw [Fintype.sum_option, Fintype.sum_option, mul_add] at h2
      have hsign : ((-1 : ℤ)) ^ ((v - 1) / 2) = -1 := Odd.neg_one_pow ⟨v / 4, by omega⟩
      rw [hsign]
      refine clear_denominators (X := y none x) (Y := x none) (Z := ∑ p, x (some p)) ?_ (.inl hx0)
      push_cast
      linear_combination h2 - h1

end Thousand.Designs
