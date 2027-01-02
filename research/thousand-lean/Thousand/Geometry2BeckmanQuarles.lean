import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.InnerProductSpace.Projection.Reflection
import Mathlib.Analysis.Convex.StrictConvexBetween
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic

/-! # The Beckman–Quarles theorem -/

namespace Thousand.BeckmanQuarles

open Finset Module

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

local notation "⟪" x ", " y "⟫" => @inner ℝ _ _ x y

/-! ### Regular simplices -/

/-- The points `b i` have the mutual distance `a`. -/
def Regular {m : ℕ} (b : Fin m → E) (a : ℝ) : Prop := ∀ i j, i ≠ j → dist (b i) (b j) = a

theorem Regular.inner_sub {m : ℕ} {b : Fin m → E} {a ρ : ℝ} (hb : Regular b a) {u : E} (hu : ∀ i, dist u (b i) = ρ)
    {i j : Fin m} (hij : i ≠ j) : ⟪b i - u, b j - u⟫ = ρ ^ 2 - a ^ 2 / 2 := by
  have h1 := hb i j hij
  have h2 := hu i
  have h3 := hu j
  rw [dist_eq_norm] at h1
  rw [dist_comm, dist_eq_norm] at h2 h3
  have h4 := norm_sub_sq_real (b i - u) (b j - u)
  rw [sub_sub_sub_cancel_right, h1, h2, h3] at h4
  linarith

/-- The distance from a point `u` at distance `ρ` from the points of a regular simplex to the centre. -/
theorem Regular.norm_centre {m : ℕ} (hm : 0 < m) {b : Fin m → E} {a ρ : ℝ} (hb : Regular b a) {u : E}
    (hu : ∀ i, dist u (b i) = ρ) : ‖u - (m : ℝ)⁻¹ • ∑ i, b i‖ ^ 2 = ρ ^ 2 - a ^ 2 * (m - 1) / (2 * m) := by
  have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  have h1 : u - (m : ℝ)⁻¹ • ∑ i, b i = -((m : ℝ)⁻¹ • ∑ i, (b i - u)) := by
    rw [sum_sub_distrib, smul_sub, sum_const, card_univ, Fintype.card_fin, ← Nat.cast_smul_eq_nsmul ℝ, smul_smul,
      inv_mul_cancel₀ hm', one_smul]; abel
  have h2 : ‖∑ i, (b i - u)‖ ^ 2 = m * ρ ^ 2 + m * (m - 1) * (ρ ^ 2 - a ^ 2 / 2) := by
    rw [← real_inner_self_eq_norm_sq, sum_inner]
    have : ∀ i, ⟪b i - u, ∑ j, (b j - u)⟫ = ρ ^ 2 + (m - 1) * (ρ ^ 2 - a ^ 2 / 2) := by
      intro i
      rw [inner_sum, ← add_sum_erase _ _ (mem_univ i), real_inner_self_eq_norm_sq, ← dist_eq_norm, dist_comm, hu,
        sum_congr rfl fun j hj => hb.inner_sub hu (ne_of_mem_erase hj).symm, sum_const, card_erase_of_mem (mem_univ i),
        card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_sub hm, Nat.cast_one]
    simp only [this, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]; ring
  rw [h1, norm_neg, norm_smul, mul_pow, h2, Real.norm_eq_abs, sq_abs]
  field_simp; ring

/-- The vertices of a regular simplex with centre 0. -/
theorem Regular.norm_vertex {m : ℕ} (hm : 0 < m) {b : Fin m → E} {a : ℝ} (hb : Regular b a) (h0 : ∑ i, b i = 0)
    (i : Fin m) : ‖b i‖ ^ 2 = a ^ 2 * (m - 1) / (2 * m) := by
  have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  have h1 : ∀ i, m * ‖b i‖ ^ 2 + ∑ j, ‖b j‖ ^ 2 = (m - 1) * a ^ 2 := by
    intro i
    have h2 : ∑ j, ‖b i - b j‖ ^ 2 = (m - 1) * a ^ 2 := by
      rw [← add_sum_erase _ _ (mem_univ i), sub_self, norm_zero,
        sum_congr rfl fun j hj => by rw [← dist_eq_norm, hb i j (ne_of_mem_erase hj).symm], sum_const,
        card_erase_of_mem (mem_univ i), card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_sub hm, Nat.cast_one]
      ring
    simp only [norm_sub_sq_real, sum_add_distrib, sum_sub_distrib, ← mul_sum, ← inner_sum, h0, inner_zero_right, sum_const,
      card_univ, Fintype.card_fin, nsmul_eq_mul] at h2
    linarith
  have h3 : ∀ j, ‖b j‖ ^ 2 = ‖b i‖ ^ 2 := fun j => by
    have := h1 i; have := h1 j
    exact mul_left_cancel₀ hm' (by linarith)
  have h4 := h1 i
  simp only [h3, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul] at h4
  field_simp; linarith

/-- A space of dimension `m - 1` contains a regular simplex with `m` vertices. -/
theorem exists_regular [FiniteDimensional ℝ E] {m : ℕ} (hm : finrank ℝ E + 1 = m) {a : ℝ} (ha : 0 ≤ a) :
    ∃ b : Fin m → E, Regular b a ∧ ∑ i, b i = 0 := by
  have hm0 : (m : ℝ) ≠ 0 := by exact_mod_cast (by omega : m ≠ 0)
  let e : Fin m → EuclideanSpace ℝ (Fin m) := fun i => EuclideanSpace.single i 1
  let o : EuclideanSpace ℝ (Fin m) := ∑ i, e i
  have hoe : ∀ i, ⟪o, e i⟫ = 1 := by intro i; simp [o, e, sum_inner, EuclideanSpace.inner_single_left]
  have hoo : ⟪o, o⟫ = m := by
    change ⟪o, ∑ i, e i⟫ = m
    rw [inner_sum]; simp [hoe]
  have ho : o ≠ 0 := by rintro h; rw [h, inner_zero_left] at hoo; exact hm0 hoo.symm
  let K := (Submodule.span ℝ {o})ᗮ
  have hK : finrank ℝ K = finrank ℝ E := by
    have : Fact (finrank ℝ (EuclideanSpace ℝ (Fin m)) = finrank ℝ E + 1) := ⟨by simp [hm]⟩
    exact Submodule.finrank_orthogonal_span_singleton ho
  let φ := (stdOrthonormalBasis ℝ K).equiv (stdOrthonormalBasis ℝ E) (finCongr hK)
  let w : Fin m → K := fun i => ⟨(a / √2) • (e i - (m : ℝ)⁻¹ • o), by
    rw [Submodule.mem_orthogonal_singleton_iff_inner_right, inner_smul_right, inner_sub_right, inner_smul_right, hoe, hoo,
      inv_mul_cancel₀ hm0]; simp⟩
  refine ⟨fun i => φ (w i), fun i j hij => ?_, ?_⟩
  · rw [φ.dist_map, Subtype.dist_eq, dist_eq_norm]
    have : ((w i : EuclideanSpace ℝ (Fin m)) - w j) = (a / √2) • (e i - e j) := by
      change (a / √2) • (e i - (m : ℝ)⁻¹ • o) - (a / √2) • (e j - (m : ℝ)⁻¹ • o) = _
      rw [← smul_sub, sub_sub_sub_cancel_right]
    have h3 : ‖e i - e j‖ = √2 := by
      rw [eq_comm, Real.sqrt_eq_iff_eq_sq (by norm_num) (norm_nonneg _), norm_sub_sq_real]
      have h4 : ⟪e i, e j⟫ = 0 := by simp [e, EuclideanSpace.inner_single_left, hij]
      rw [h4]; simp [e]; norm_num
    rw [this, norm_smul, h3, Real.norm_of_nonneg (by positivity)]
    have h2 : √(2 : ℝ) ≠ 0 := by positivity
    field_simp
  · rw [← map_sum]
    have : ∑ i, w i = 0 := by
      apply Subtype.ext
      rw [Submodule.coe_sum]
      change ∑ i, (a / √2) • (e i - (m : ℝ)⁻¹ • o) = 0
      rw [← smul_sum, sum_sub_distrib, sum_const, card_univ, Fintype.card_fin, ← Nat.cast_smul_eq_nsmul ℝ, smul_smul,
        mul_inv_cancel₀ hm0, one_smul, sub_self, smul_zero]
    rw [this, map_zero]

/-- Two points at the same distance from the vertices of a regular simplex of `n` points in dimension `n` are equal or
symmetric to each other. -/
theorem Regular.eq_or_symm [FiniteDimensional ℝ E] {n : ℕ} (hn : finrank ℝ E = n + 1) {b : Fin (n + 1) → E} {a ρ : ℝ}
    (ha : 0 < a) (hb : Regular b a) {u v : E} (hu : ∀ i, dist u (b i) = ρ) (hv : ∀ i, dist v (b i) = ρ) :
    u = v ∨ u + v = (2 / (n + 1) : ℝ) • ∑ i, b i := by
  by_cases huv : u = v
  · exact .inl huv
  right
  let d : Fin n → E := fun i => b i.succ - b 0
  have hd : ∀ i j, ⟪d i, d j⟫ = a ^ 2 / 2 + if i = j then a ^ 2 / 2 else 0 := by
    intro i j
    split_ifs with h
    · subst h; rw [real_inner_self_eq_norm_sq, ← dist_eq_norm, hb _ _ (Fin.succ_ne_zero i)]; ring
    · have h1 := norm_sub_sq_real (d i) (d j)
      rw [show d i - d j = b i.succ - b j.succ by simp [d], ← dist_eq_norm, hb _ _ (by simpa using h)] at h1
      rw [← dist_eq_norm, ← dist_eq_norm, hb _ _ (Fin.succ_ne_zero i), hb _ _ (Fin.succ_ne_zero j)] at h1
      linarith
  have hli : LinearIndependent ℝ d := by
    rw [Fintype.linearIndependent_iff]
    intro g hg
    have h1 : ∀ j, (∑ i, g i) + g j = 0 := by
      intro j
      have h2 : ⟪∑ i, g i • d i, d j⟫ = 0 := by rw [hg, inner_zero_left]
      simp only [sum_inner, inner_smul_left, hd, mul_add, sum_add_distrib, ← sum_mul, mul_ite, mul_zero, sum_ite_eq',
        mem_univ, if_true] at h2
      simp only [conj_trivial] at h2
      have h3 : a ^ 2 / 2 ≠ 0 := by positivity
      exact mul_right_cancel₀ h3 (by linarith)
    have h4 : ((n : ℝ) + 1) * ∑ i, g i = 0 := by
      have := sum_congr rfl fun j (_ : j ∈ univ) => h1 j
      simp only [sum_add_distrib, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul] at this
      simp only [mul_zero] at this
      linarith
    have h5 : ∑ i, g i = 0 := (mul_eq_zero.1 h4).resolve_left (by positivity)
    intro j; have := h1 j; rw [h5, zero_add] at this; exact this
  let W := Submodule.span ℝ (Set.range d)
  have hW : finrank ℝ W = n := by simpa using finrank_span_eq_card hli
  have hWo : finrank ℝ Wᗮ = 1 := by
    have := W.finrank_add_finrank_orthogonal; omega
  have hmem : ∀ z : E, (∀ i, ⟪d i, z⟫ = 0) → z ∈ Wᗮ := by
    intro z hz
    rw [Submodule.mem_orthogonal]
    intro x hx
    induction hx using Submodule.span_induction with
    | mem x h => obtain ⟨i, rfl⟩ := h; exact hz i
    | zero => exact inner_zero_left _
    | add x y _ _ h1 h2 => rw [inner_add_left, h1, h2, add_zero]
    | smul c x _ h => rw [inner_smul_left, h, mul_zero]
  let g := ((n : ℝ) + 1)⁻¹ • ∑ i, b i
  have hn1 : ((n : ℝ) + 1) ≠ 0 := by positivity
  have hdg : ∀ u : E, (∀ i, dist u (b i) = ρ) → ∀ i, ⟪d i, u - g⟫ = 0 := by
    intro u hu i
    have h1 : ∀ i, ⟪b i - u, ∑ j, (b j - u)⟫ = ρ ^ 2 + n * (ρ ^ 2 - a ^ 2 / 2) := by
      intro i
      rw [inner_sum, ← add_sum_erase _ _ (mem_univ i), real_inner_self_eq_norm_sq, ← dist_eq_norm, dist_comm, hu,
        sum_congr rfl fun j hj => hb.inner_sub hu (ne_of_mem_erase hj).symm, sum_const, card_erase_of_mem (mem_univ i),
        card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.add_sub_cancel]
    have h2 : u - g = -(((n : ℝ) + 1)⁻¹ • ∑ j, (b j - u)) := by
      rw [sum_sub_distrib, smul_sub, sum_const, card_univ, Fintype.card_fin, ← Nat.cast_smul_eq_nsmul ℝ, smul_smul,
        Nat.cast_add, Nat.cast_one, inv_mul_cancel₀ hn1, one_smul]; simp [g]
    have h3 : d i = (b i.succ - u) - (b 0 - u) := by simp [d]
    rw [h2, inner_neg_right, inner_smul_right, h3, inner_sub_left, h1, h1, sub_self, mul_zero, neg_zero]
  have hnc : ‖u - g‖ ^ 2 = ‖v - g‖ ^ 2 := by
    have h1 := hb.norm_centre n.succ_pos hu
    have h2 := hb.norm_centre n.succ_pos hv
    push_cast at h1 h2
    rw [show u - g = u - ((n : ℝ) + 1)⁻¹ • ∑ i, b i from rfl, show v - g = v - ((n : ℝ) + 1)⁻¹ • ∑ i, b i from rfl, h1, h2]
  have hp : (u - g) - (v - g) ∈ Wᗮ := hmem _ fun i => by rw [inner_sub_right, hdg u hu, hdg v hv, sub_zero]
  have hq : (u - g) + (v - g) ∈ Wᗮ := hmem _ fun i => by rw [inner_add_right, hdg u hu, hdg v hv, add_zero]
  have hp0 : (⟨_, hp⟩ : Wᗮ) ≠ 0 := by
    intro h
    have := congrArg Subtype.val h
    simp only [Submodule.coe_zero, sub_sub_sub_cancel_right] at this
    exact huv (sub_eq_zero.1 this)
  obtain ⟨c, hc⟩ := (finrank_eq_one_iff_of_nonzero' _ hp0).1 hWo ⟨_, hq⟩
  have hc := congrArg Subtype.val hc
  simp only [Submodule.coe_smul] at hc
  have h1 : ⟪(u - g) - (v - g), (u - g) + (v - g)⟫ = 0 := by
    rw [inner_sub_left, inner_add_right, inner_add_right, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, hnc,
      real_inner_comm]; ring
  rw [← hc, inner_smul_right, real_inner_self_eq_norm_sq] at h1
  have h2 : ‖(u - g) - (v - g)‖ ^ 2 ≠ 0 := by
    rw [sub_sub_sub_cancel_right]; exact pow_ne_zero 2 (norm_ne_zero_iff.2 (sub_ne_zero.2 huv))
  rw [(mul_eq_zero.1 h1).resolve_right h2, zero_smul] at hc
  have h3 : u + v = (2 : ℝ) • g := by rw [two_smul, ← sub_eq_zero, hc]; abel
  rw [h3, smul_smul]; rfl

/-! ### Configurations -/

variable [FiniteDimensional ℝ E] {n : ℕ}

/-- Triangles. -/
theorem exists_triangle (hn : finrank ℝ E = n + 2) {x y : E} {d p q : ℝ} (hd : dist x y = d) (hd0 : 0 < d) (hp : 0 ≤ p)
    (hq : 0 ≤ q) (h1 : d ≤ p + q) (h2 : |p - q| ≤ d) : ∃ z, dist x z = p ∧ dist y z = q := by
  have hxy : y - x ≠ 0 := sub_ne_zero.2 fun h => by rw [h, dist_self] at hd; exact hd0.ne hd
  obtain ⟨w, hw1, hw2⟩ : ∃ w : E, ‖w‖ = 1 ∧ ⟪y - x, w⟫ = 0 := by
    have : Fact (finrank ℝ E = (n + 1) + 1) := ⟨hn⟩
    have h := Submodule.finrank_orthogonal_span_singleton (𝕜 := ℝ) (n := n + 1) hxy
    have : Nontrivial (Submodule.span ℝ {y - x})ᗮ := finrank_pos_iff (R := ℝ).1 (by omega)
    obtain ⟨w, hw⟩ := exists_norm_eq (Submodule.span ℝ {y - x})ᗮ (zero_le_one' ℝ)
    exact ⟨w, hw, Submodule.mem_orthogonal_singleton_iff_inner_right.1 w.2⟩
  have hn2 : ‖y - x‖ ^ 2 = d ^ 2 := by rw [← dist_eq_norm, dist_comm, hd]
  -- the foot of the altitude and its length
  let c := (p ^ 2 - q ^ 2 + d ^ 2) / (2 * d ^ 2)
  have hh : 0 ≤ p ^ 2 - c ^ 2 * d ^ 2 := by
    have h3 := abs_le.1 h2
    have e : p ^ 2 - c ^ 2 * d ^ 2 = ((p + q) ^ 2 - d ^ 2) * (d ^ 2 - (p - q) ^ 2) / (4 * d ^ 2) := by
      simp only [c]; field_simp; ring
    rw [e]
    refine div_nonneg (mul_nonneg ?_ ?_) (by positivity)
    · nlinarith
    · nlinarith
  refine ⟨x + (c • (y - x) + √(p ^ 2 - c ^ 2 * d ^ 2) • w), ?_, ?_⟩
  · rw [dist_eq_norm, sub_add_cancel_left, norm_neg, ← sq_eq_sq₀ (norm_nonneg _) hp, norm_add_sq_real, norm_smul, norm_smul,
      mul_pow, mul_pow, hn2, hw1, inner_smul_left, inner_smul_right, hw2, Real.norm_eq_abs, Real.norm_eq_abs, sq_abs, sq_abs,
      Real.sq_sqrt hh]
    ring
  · have e : y - (x + (c • (y - x) + √(p ^ 2 - c ^ 2 * d ^ 2) • w)) =
        (1 - c) • (y - x) + (-√(p ^ 2 - c ^ 2 * d ^ 2)) • w := by module
    rw [dist_eq_norm, e, ← sq_eq_sq₀ (norm_nonneg _) hq, norm_add_sq_real, norm_smul, norm_smul,
      mul_pow, mul_pow, hn2, hw1, inner_smul_left, inner_smul_right, hw2, Real.norm_eq_abs, Real.norm_eq_abs, sq_abs, sq_abs,
      neg_sq, Real.sq_sqrt hh]
    simp only [c]; field_simp; ring

/-- Two points at a suitable distance are at the distance `r` from the vertices of a regular simplex with `n` points and
edges `a`. -/
theorem exists_base (hn : finrank ℝ E = n + 1) {x y : E} {d a r : ℝ} (hd : dist x y = d) (hd0 : 0 < d) (ha : 0 ≤ a)
    (hr : 0 ≤ r) (h : d ^ 2 = 4 * r ^ 2 - 2 * n / (n + 1) * a ^ 2) :
    ∃ b : Fin (n + 1) → E, Regular b a ∧ (∀ i, dist x (b i) = r) ∧ ∀ i, dist y (b i) = r := by
  have hxy : y - x ≠ 0 := sub_ne_zero.2 fun h => by rw [h, dist_self] at hd; exact hd0.ne hd
  have : Fact (finrank ℝ E = n + 1) := ⟨hn⟩
  have hF := Submodule.finrank_orthogonal_span_singleton (𝕜 := ℝ) (n := n) hxy
  obtain ⟨w, hw, hw0⟩ := exists_regular (E := (Submodule.span ℝ {y - x})ᗮ) (m := n + 1) (by rw [hF]) ha
  have hnorm : ∀ i, ‖(w i : E)‖ ^ 2 = a ^ 2 * n / (2 * (n + 1)) := fun i => by
    have := hw.norm_vertex n.succ_pos hw0 i
    push_cast at this; rw [add_sub_cancel_right] at this; exact this
  have horth : ∀ i, ⟪y - x, (w i : E)⟫ = 0 := fun i => Submodule.mem_orthogonal_singleton_iff_inner_right.1 (w i).2
  have hn2 : ‖y - x‖ ^ 2 = d ^ 2 := by rw [← dist_eq_norm, dist_comm, hd]
  have hn1 : ((n : ℝ) + 1) ≠ 0 := by positivity
  have hr2 : d ^ 2 / 4 + a ^ 2 * n / (2 * (n + 1)) = r ^ 2 := by rw [h]; field_simp; ring
  refine ⟨fun i => x + ((1 / 2 : ℝ) • (y - x) + w i), fun i j hij => ?_, fun i => ?_, fun i => ?_⟩
  · rw [dist_add_left, dist_add_left]; exact hw i j hij
  · rw [dist_eq_norm, sub_add_cancel_left, norm_neg, ← sq_eq_sq₀ (norm_nonneg _) hr, norm_add_sq_real, norm_smul,
      mul_pow, hn2, inner_smul_left, horth, hnorm, ← hr2]
    norm_num; ring
  · have e : y - (x + ((1 / 2 : ℝ) • (y - x) + (w i : E))) = (1 / 2 : ℝ) • (y - x) - w i := by module
    rw [dist_eq_norm, e, ← sq_eq_sq₀ (norm_nonneg _) hr, norm_sub_sq_real, norm_smul,
      mul_pow, hn2, inner_smul_left, horth, hnorm, ← hr2]
    norm_num; ring

/-! ### Preserved distances -/

/-- The map `f` preserves the distance `d`. -/
def Pres (f : E → E) (d : ℝ) : Prop := ∀ x y, dist x y = d → dist (f x) (f y) = d

theorem Pres.eq_or (hn : finrank ℝ E = n + 1) {f : E → E} {a r d : ℝ} (ha : 0 < a) (hr : 0 ≤ r) (hfa : Pres f a)
    (hfr : Pres f r) (hd0 : 0 < d) (h : d ^ 2 = 4 * r ^ 2 - 2 * n / (n + 1) * a ^ 2) {x y : E} (hxy : dist x y = d) :
    f x = f y ∨ dist (f x) (f y) = d := by
  obtain ⟨b, hb, hx, hy⟩ := exists_base hn hxy hd0 ha.le hr h
  have hb' : Regular (f ∘ b) a := fun i j hij => hfa _ _ (hb i j hij)
  have hx' : ∀ i, dist (f x) ((f ∘ b) i) = r := fun i => hfr _ _ (hx i)
  have hy' : ∀ i, dist (f y) ((f ∘ b) i) = r := fun i => hfr _ _ (hy i)
  refine (hb'.eq_or_symm hn ha hx' hy').imp_right fun h1 => ?_
  have h2 := hb'.norm_centre n.succ_pos hx'
  have h3 : f x - f y = (2 : ℝ) • (f x - ((n + 1 : ℕ) : ℝ)⁻¹ • ∑ i, (f ∘ b) i) := by
    rw [smul_sub, smul_smul, two_smul, ← div_eq_mul_inv]; push_cast; rw [← h1]; abel
  rw [dist_eq_norm, ← sq_eq_sq₀ (norm_nonneg _) hd0.le, h3, norm_smul, mul_pow, h2, h]
  have hn1 : ((n : ℝ) + 1) ≠ 0 := by positivity
  push_cast; norm_num; field_simp; ring

/-- The distance `√(2 (n+2) / (n+1))` between the two regular simplices with a common facet. -/
theorem pres_alpha (hn : finrank ℝ E = n + 2) {f : E → E} (h1 : Pres f 1) : Pres f √(2 * (n + 3) / (n + 2)) := by
  set α := √(2 * ((n : ℝ) + 3) / (n + 2)) with hα
  have hα2 : α ^ 2 = 2 * (n + 3) / (n + 2) := Real.sq_sqrt (by positivity)
  have hα0 : 0 < α := Real.sqrt_pos.2 (by positivity)
  have hα1 : 1 < α := by
    rw [hα, Real.lt_sqrt (by norm_num), lt_div_iff₀ (by positivity)]; linarith
  have hk : ∀ x y, dist x y = α → f x = f y ∨ dist (f x) (f y) = α := fun x y hxy =>
    Pres.eq_or (n := n + 1) hn one_pos zero_le_one h1 h1 hα0 (by rw [hα2]; push_cast; field_simp; ring) hxy
  intro x y hxy
  refine (hk x y hxy).resolve_left fun h => ?_
  obtain ⟨z, hz1, hz2⟩ := exists_triangle hn hxy hα0 hα0.le zero_le_one (by linarith) (by rw [abs_le]; constructor <;> linarith)
  have h3 := h1 y z hz2
  rw [← h] at h3
  rcases hk x z hz1 with h4 | h4
  · rw [h4, dist_self] at h3; exact zero_ne_one h3
  · linarith

/-- The distance `1 + 2 / (n+2)`. -/
theorem pres_beta (hn : finrank ℝ E = n + 2) {f : E → E} (h1 : Pres f 1) : Pres f (1 + 2 / (n + 2)) := by
  intro x y hxy
  have hn2 : ((n : ℝ) + 2) ≠ 0 := by positivity
  have hn3 : ((n : ℝ) + 3) ≠ 0 := by positivity
  set β : ℝ := 1 + 2 / (n + 2) with hβ
  have hβ0 : 0 < β := by positivity
  obtain ⟨p, hp, hp0⟩ := exists_regular (E := E) (m := n + 3) (by rw [hn]) zero_le_one
  have hnorm : ∀ i, ‖p i‖ ^ 2 = (n + 2) / (2 * (n + 3)) := fun i => by
    have := hp.norm_vertex (by omega) hp0 i
    push_cast at this; rw [this]; ring
  have hinner : ∀ i j, i ≠ j → ⟪p i, p j⟫ = -1 / (2 * (n + 3)) := fun i j hij => by
    have h2 := norm_sub_sq_real (p i) (p j)
    rw [← dist_eq_norm, hp i j hij, hnorm, hnorm] at h2
    field_simp at h2 ⊢; linarith
  -- turn the simplex
  have hE : ‖p 1 - p 0‖ = ‖β⁻¹ • (x - y)‖ := by
    rw [← dist_eq_norm, hp 1 0 (by simp), norm_smul, ← dist_eq_norm, hxy, norm_inv, Real.norm_of_nonneg hβ0.le,
      inv_mul_cancel₀ hβ0.ne']
  obtain ⟨T, hT⟩ : ∃ T : E ≃ₗᵢ[ℝ] E, T (p 1 - p 0) = β⁻¹ • (x - y) := ⟨_, Submodule.reflection_sub hE⟩
  let c := x + β • T (p 0)
  let P : Fin (n + 3) → E := fun i => c + T (p i)
  have hP : Regular P 1 := fun i j hij => by
    change dist (c + T (p i)) (c + T (p j)) = 1
    rw [dist_add_left, T.dist_map]; exact hp i j hij
  -- the reflected vertices
  let Q : Fin (n + 3) → E := fun i => c - β • T (p i)
  have hQ0 : Q 0 = x := by simp [Q, c]
  have hQ1 : Q 1 = y := by
    have : Q 1 = x - β • T (p 1 - p 0) := by simp only [Q, c, map_sub, smul_sub]; abel
    rw [this, hT, smul_smul, mul_inv_cancel₀ hβ0.ne', one_smul]; abel
  have hQP : ∀ i j, i ≠ j → dist (Q i) (P j) = 1 := fun i j hij => by
    have e : Q i - P j = -T (β • p i + p j) := by simp only [Q, P, map_add, map_smul]; abel
    rw [dist_eq_norm, e, norm_neg, T.norm_map, ← sq_eq_sq₀ (norm_nonneg _) zero_le_one, norm_add_sq_real, norm_smul, mul_pow,
      hnorm, hnorm, inner_smul_left, hinner i j hij, Real.norm_eq_abs, sq_abs, hβ]
    simp only [conj_trivial]; field_simp; ring
  have hQQ : ∀ i, dist (Q i) (P i) = √(2 * (n + 3) / (n + 2)) := fun i => by
    have e : Q i - P i = -T ((β + 1) • p i) := by
      simp only [Q, P, add_smul, one_smul, map_add, map_smul]; abel
    rw [dist_eq_norm, e, norm_neg, T.norm_map, eq_comm, Real.sqrt_eq_iff_eq_sq (by positivity) (norm_nonneg _), norm_smul, mul_pow,
      hnorm, Real.norm_eq_abs, sq_abs, hβ]
    field_simp; ring
  have hα := pres_alpha hn h1
  have key : ∀ i, f (Q i) + f (P i) = (2 / ((n : ℝ) + 2)) • (∑ j, f (P j) - f (P i)) := by
    intro i
    have hreg : Regular (fun j : Fin (n + 2) => f (P (i.succAbove j))) 1 := fun j j' hj =>
      h1 _ _ (hP _ _ fun h => hj (Fin.succAbove_right_injective h))
    have := hreg.eq_or_symm (n := n + 1) hn one_pos (u := f (Q i)) (v := f (P i)) (ρ := 1)
      (fun j => h1 _ _ (hQP _ _ (Fin.succAbove_ne i j).symm)) (fun j => h1 _ _ (hP _ _ (Fin.succAbove_ne i j).symm))
    rcases this with h | h
    · have h2 := hα _ _ (hQQ i)
      rw [h, dist_self] at h2
      exact absurd h2.symm (Real.sqrt_pos.2 (by positivity)).ne'
    · rw [h, Fin.sum_univ_succAbove _ i, add_sub_cancel_left]; push_cast; congr 2; ring
  have h2 : f x - f y = β • (f (P 1) - f (P 0)) := by
    have k0 := key 0
    have k1 := key 1
    rw [hQ0] at k0; rw [hQ1] at k1
    rw [hβ]
    linear_combination (norm := module) k0 - k1
  rw [dist_eq_norm, h2, norm_smul, ← dist_eq_norm, h1 _ _ (hP 1 0 (by simp)), mul_one, Real.norm_of_nonneg hβ0.le]

/-- Multiplication of distances. -/
theorem pres_mul {c : ℝ} (hc : ∀ f : E → E, Pres f 1 → Pres f c) {f : E → E} {s : ℝ} (hs : 0 < s) (hf : Pres f s) :
    Pres f (s * c) := by
  have h1 : Pres (fun x => s⁻¹ • f (s • x)) 1 := by
    intro x y hxy
    rw [dist_smul₀, hf _ _ (by rw [dist_smul₀, hxy, mul_one, Real.norm_of_nonneg hs.le]), norm_inv, Real.norm_of_nonneg hs.le,
      inv_mul_cancel₀ hs.ne']
  intro x y hxy
  have h2 := hc _ h1 (s⁻¹ • x) (s⁻¹ • y) (by
    rw [dist_smul₀, hxy, norm_inv, Real.norm_of_nonneg hs.le, ← mul_assoc, inv_mul_cancel₀ hs.ne', one_mul])
  simp only [smul_smul, mul_inv_cancel₀ hs.ne', one_smul] at h2
  rw [dist_smul₀, norm_inv, Real.norm_of_nonneg hs.le] at h2
  rw [← h2, ← mul_assoc, mul_inv_cancel₀ hs.ne', one_mul]

/-- A distance less than 1 is preserved. -/
theorem exists_small (hn : finrank ℝ E = n + 2) : ∃ c : ℝ, 0 < c ∧ c < 1 ∧ ∀ f : E → E, Pres f 1 → Pres f c := by
  rcases Nat.eq_zero_or_pos n with rfl | h0
  · refine ⟨1 / 2, by norm_num, by norm_num, fun f h1 x y hxy => ?_⟩
    have h2 : Pres f 2 := by have := pres_beta hn h1; norm_num at this; exact this
    obtain ⟨o, hx, hy⟩ := exists_triangle hn hxy (by norm_num) zero_le_one zero_le_one (by norm_num) (by norm_num)
    have mid : ∀ x : E, dist x o = 1 → f x = midpoint ℝ (f o) (f (o + (2 : ℝ) • (x - o))) := by
      intro x hx
      have e1 : dist o (o + (2 : ℝ) • (x - o)) = 2 := by
        rw [dist_self_add_right, norm_smul, ← dist_eq_norm, hx]; norm_num
      have e2 : dist x (o + (2 : ℝ) • (x - o)) = 1 := by
        rw [dist_eq_norm, show x - (o + (2 : ℝ) • (x - o)) = -(x - o) by module, norm_neg, ← dist_eq_norm, hx]
      refine eq_midpoint_of_dist_eq_half ?_ ?_
      · rw [h2 _ _ e1, h1 _ _ (by rw [dist_comm]; exact hx)]; norm_num
      · rw [h2 _ _ e1, h1 _ _ e2]; norm_num
    have e3 : dist (o + (2 : ℝ) • (x - o)) (o + (2 : ℝ) • (y - o)) = 1 := by
      rw [dist_add_left, dist_smul₀, dist_sub_right, hxy]; norm_num
    have h3 := h1 _ _ e3
    rw [mid x hx, mid y hy, dist_eq_norm, midpoint_eq_smul_add, midpoint_eq_smul_add, ← smul_sub, add_sub_add_left_eq_sub,
      norm_smul, ← dist_eq_norm, h3]
    norm_num
  · have hn0 : (0 : ℝ) < n := by exact_mod_cast h0
    have hn2 : ((n : ℝ) + 2) ≠ 0 := by positivity
    have hd0 : 0 < 2 / ((n : ℝ) + 2) := by positivity
    refine ⟨2 / (n + 2), hd0, by rw [div_lt_one (by positivity)]; linarith, fun f h1 x y hxy => ?_⟩
    have hα0 : 0 < √(2 * ((n : ℝ) + 3) / (n + 2)) := Real.sqrt_pos.2 (by positivity)
    have h2 := Pres.eq_or (n := n + 1) hn hα0 zero_le_one (pres_alpha hn h1) h1 hd0 (by
      rw [Real.sq_sqrt (by positivity)]; push_cast; field_simp; ring) hxy
    refine h2.resolve_left fun h => ?_
    -- a point on the line
    let z := y + ((n + 2) / 2 : ℝ) • (y - x)
    have hyx : ‖y - x‖ = 2 / (n + 2) := by rw [← dist_eq_norm, dist_comm, hxy]
    have e1 : dist y z = 1 := by
      rw [dist_self_add_right, norm_smul, hyx, Real.norm_of_nonneg (by positivity)]; field_simp
    have e2 : dist x z = 1 + 2 / (n + 2) := by
      rw [dist_comm, dist_eq_norm, show z - x = (1 + (n + 2) / 2 : ℝ) • (y - x) by simp only [z]; module, norm_smul, hyx,
        Real.norm_of_nonneg (by positivity)]
      field_simp; ring
    have h3 := pres_beta hn h1 _ _ e2
    rw [h, h1 _ _ e1] at h3
    linarith

/-! ### The theorem -/

theorem le_mul {f : E → E} {ε : ℝ} (hf : Pres f ε) (hε : 0 < ε) (N : ℕ) {x y : E} (h : dist x y = N * ε) :
    dist (f x) (f y) ≤ N * ε := by
  induction N generalizing x with
  | zero => rw [Nat.cast_zero, zero_mul] at h ⊢; rw [dist_eq_zero.1 h, dist_self]
  | succ N ih =>
    push_cast at h ⊢
    have hN : (0 : ℝ) < N + 1 := by positivity
    let z := x + ((N : ℝ) + 1)⁻¹ • (y - x)
    have hyx : ‖y - x‖ = (N + 1) * ε := by rw [← dist_eq_norm, dist_comm, h]
    have h1 : dist x z = ε := by
      rw [dist_self_add_right, norm_smul, hyx, norm_inv, Real.norm_of_nonneg hN.le]; field_simp
    have h2 : dist z y = N * ε := by
      have e : y - z = (1 - ((N : ℝ) + 1)⁻¹) • (y - x) := by simp only [z]; module
      have e' : 1 - ((N : ℝ) + 1)⁻¹ = N / (N + 1) := by field_simp; ring
      rw [dist_comm, dist_eq_norm, e, e', norm_smul, hyx, Real.norm_of_nonneg (by positivity)]; field_simp
    have h3 := hf _ _ h1
    have := dist_triangle (f x) (f z) (f y)
    have := ih h2
    linarith

theorem lipschitz (hn : finrank ℝ E = n + 2) {f : E → E} (h1 : Pres f 1) (x y : E) : dist (f x) (f y) ≤ dist x y := by
  rcases eq_or_ne x y with rfl | hxy
  · simp
  have hr : 0 < dist x y := dist_pos.2 hxy
  obtain ⟨c, hc0, hc1, hc⟩ := exists_small (E := E) hn
  have hpow : ∀ k : ℕ, Pres f (c ^ k) := by
    intro k
    induction k with
    | zero => simpa using h1
    | succ k ih => rw [pow_succ]; exact pres_mul hc (pow_pos hc0 k) ih
  refine le_of_forall_pos_le_add fun δ hδ => ?_
  obtain ⟨k, hk⟩ := exists_pow_lt_of_lt_one (show 0 < δ / 2 by positivity) hc1
  set ε := c ^ k
  have hε : 0 < ε := pow_pos hc0 k
  let N := ⌈dist x y / (2 * ε)⌉₊
  have hN1 : dist x y ≤ 2 * (N * ε) := by
    have := Nat.le_ceil (dist x y / (2 * ε))
    rw [div_le_iff₀ (by positivity)] at this; linarith
  have hN2 : 2 * (N * ε) ≤ dist x y + 2 * ε := by
    have := Nat.ceil_lt_add_one (show 0 ≤ dist x y / (2 * ε) by positivity)
    have h2 : (N : ℝ) * (2 * ε) ≤ (dist x y / (2 * ε) + 1) * (2 * ε) := mul_le_mul_of_nonneg_right this.le (by positivity)
    rw [add_mul, div_mul_cancel₀ _ (by positivity)] at h2; linarith
  obtain ⟨z, hz1, hz2⟩ := exists_triangle hn rfl hr (show 0 ≤ N * ε by positivity) (show 0 ≤ N * ε by positivity)
    (by linarith) (by rw [sub_self, abs_zero]; exact hr.le)
  have h3 := le_mul (hpow k) hε N hz1
  have h4 := le_mul (hpow k) hε N hz2
  have h5 := dist_triangle_right (f x) (f y) (f z)
  linarith

theorem local_isometry (hn : finrank ℝ E = n + 2) {f : E → E} (h1 : Pres f 1) {x y : E} (h : dist x y ≤ 1) :
    dist (f x) (f y) = dist x y := by
  rcases eq_or_ne x y with rfl | hxy
  · simp
  have hr : 0 < dist x y := dist_pos.2 hxy
  have hyx : ‖y - x‖ = dist x y := by rw [← dist_eq_norm, dist_comm]
  let z := x + (dist x y)⁻¹ • (y - x)
  have e1 : dist x z = 1 := by
    rw [dist_self_add_right, norm_smul, hyx, norm_inv, Real.norm_of_nonneg hr.le, inv_mul_cancel₀ hr.ne']
  have e2 : dist y z = 1 - dist x y := by
    have : z - y = ((dist x y)⁻¹ - 1) • (y - x) := by simp only [z]; module
    have h2 : 0 ≤ (dist x y)⁻¹ - 1 := sub_nonneg.2 ((one_le_inv₀ hr).2 h)
    rw [dist_comm, dist_eq_norm, this, norm_smul, hyx, Real.norm_of_nonneg h2, sub_mul, inv_mul_cancel₀ hr.ne', one_mul]
  refine le_antisymm (lipschitz hn h1 x y) ?_
  have h3 := dist_triangle (f x) (f y) (f z)
  rw [h1 _ _ e1] at h3
  have h4 := lipschitz hn h1 y z
  linarith

theorem isometry_of_pres (hn : finrank ℝ E = n + 2) {f : E → E} (h1 : Pres f 1) : Isometry f := by
  refine Isometry.of_dist_eq fun x y => ?_
  let N := ⌈2 * dist x y⌉₊ + 1
  have hN : (0 : ℝ) < N := by positivity
  have hN' : 2 * dist x y ≤ N := by
    have := Nat.le_ceil (2 * dist x y); simp only [N]; push_cast; linarith
  let v := (N : ℝ)⁻¹ • (y - x)
  have hv : ‖v‖ ≤ 1 / 2 := by
    rw [norm_smul, ← dist_eq_norm, dist_comm, norm_inv, Real.norm_of_nonneg hN.le, inv_mul_le_iff₀ hN]; linarith
  have hstep : ∀ z : E, dist (f z) (f (z + v)) = ‖v‖ := fun z => by
    rw [local_isometry hn h1 (by rw [dist_self_add_right]; linarith), dist_self_add_right]
  have hmid : ∀ z : E, f (z + v + v) - f (z + v) = f (z + v) - f z := by
    intro z
    have e1 : dist (f z) (f (z + v + v)) = 2 * ‖v‖ := by
      have : dist z (z + v + v) = 2 * ‖v‖ := by
        rw [add_assoc, dist_self_add_right, ← two_smul ℝ v, norm_smul]; norm_num
      rw [local_isometry hn h1 (by rw [this]; linarith), this]
    have := eq_midpoint_of_dist_eq_half (x := f z) (y := f (z + v)) (z := f (z + v + v)) (by rw [e1, hstep]; ring)
      (by rw [e1, hstep]; ring)
    rw [midpoint_eq_smul_add] at this
    have h2 : (2 : ℝ) • f (z + v) = f z + f (z + v + v) := by rw [this, smul_smul]; norm_num
    linear_combination (norm := module) -h2
  have hline : ∀ k : ℕ, f (x + (k : ℝ) • v) = f x + (k : ℝ) • (f (x + v) - f x) ∧
      f (x + (k : ℝ) • v + v) - f (x + (k : ℝ) • v) = f (x + v) - f x := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have e : x + ((k + 1 : ℕ) : ℝ) • v = x + (k : ℝ) • v + v := by push_cast; module
      rw [e]
      refine ⟨?_, (hmid _).trans ih.2⟩
      have h2 := ih.2
      rw [ih.1] at h2
      push_cast
      linear_combination (norm := module) h2
  have hy : x + (N : ℝ) • v = y := by simp only [v]; rw [smul_smul, mul_inv_cancel₀ hN.ne', one_smul]; abel
  have h2 := (hline N).1
  rw [hy] at h2
  rw [dist_comm, dist_eq_norm, h2, add_sub_cancel_left, norm_smul, ← dist_eq_norm, dist_comm, hstep, ← norm_smul, ← hy]
  rw [dist_self_add_right]

/-- Q2226606, **Beckman–Quarles theorem**: let `n ≥ 2`. If a map from the `n`-dimensional Euclidean space to itself sends
any two points at distance 1 to two points at distance 1, then it is an isometry. (No continuity is assumed.) -/
theorem beckman_quarles {n : ℕ} (hn : 2 ≤ n) (f : EuclideanSpace ℝ (Fin n) → EuclideanSpace ℝ (Fin n))
    (hf : ∀ x y, dist x y = 1 → dist (f x) (f y) = 1) : Isometry f := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 2 := ⟨n - 2, by omega⟩
  exact isometry_of_pres (n := m) (by simp) hf

end Thousand.BeckmanQuarles
