import Undergrad.GeometryIsometries

/-! # The types of plane and space isometries exclude each other (complement to entry 34) -/

open Module

namespace Undergrad.IsometryTypes

open Undergrad.Isometries

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P]
  [NormedAddTorsor V P]

/-- The coordinates of `p` in the orthonormal frame `(O, b)`. -/
def coords {n : ℕ} (O : P) (b : OrthonormalBasis (Fin n) ℝ V) (p : P) : Fin n → ℝ :=
  WithLp.ofLp (b.repr (p -ᵥ O))

/-- The types of isometries of a plane. -/
inductive PlaneType
  | identity | translation | rotation | reflection | glideReflection

/-- The types of isometries of space. -/
inductive SpaceType
  | identity | translation | rotation | screw | reflection | glideReflection | rotationReflection

/-- The coordinate expressions of each type of plane isometry, with nondegenerate parameters: a
translation has a nonzero vector, a rotation has an angle which is not a multiple of `2 π`, a glide
reflection has a nonzero translation part. -/
def PlaneType.Form : PlaneType → ((Fin 2 → ℝ) → Fin 2 → ℝ) → Prop
  | identity, g => ∀ v, g v = v
  | translation, g => ∃ t : ℝ, t ≠ 0 ∧ ∀ v, g v = ![v 0 + t, v 1]
  | rotation, g => ∃ θ : ℝ, Real.cos θ ≠ 1 ∧ ∀ v, g v =
      ![Real.cos θ * v 0 - Real.sin θ * v 1, Real.sin θ * v 0 + Real.cos θ * v 1]
  | reflection, g => ∀ v, g v = ![v 0, -v 1]
  | glideReflection, g => ∃ t : ℝ, t ≠ 0 ∧ ∀ v, g v = ![v 0 + t, -v 1]

/-- The coordinate expressions of each type of isometry of space, with nondegenerate parameters. A screw
motion is a rotation of angle not a multiple of `2 π` followed by a nonzero translation along the axis; a
rotation-reflection is a rotation of angle not a multiple of `2 π` followed by the reflection in a plane
orthogonal to the axis (the point reflection is the angle `π`). -/
def SpaceType.Form : SpaceType → ((Fin 3 → ℝ) → Fin 3 → ℝ) → Prop
  | identity, g => ∀ v, g v = v
  | translation, g => ∃ t : ℝ, t ≠ 0 ∧ ∀ v, g v = ![v 0 + t, v 1, v 2]
  | rotation, g => ∃ θ : ℝ, Real.cos θ ≠ 1 ∧ ∀ v, g v =
      ![v 0, Real.cos θ * v 1 - Real.sin θ * v 2, Real.sin θ * v 1 + Real.cos θ * v 2]
  | screw, g => ∃ t θ : ℝ, t ≠ 0 ∧ Real.cos θ ≠ 1 ∧ ∀ v, g v =
      ![v 0 + t, Real.cos θ * v 1 - Real.sin θ * v 2, Real.sin θ * v 1 + Real.cos θ * v 2]
  | reflection, g => ∀ v, g v = ![-v 0, v 1, v 2]
  | glideReflection, g => ∃ t : ℝ, t ≠ 0 ∧ ∀ v, g v = ![-v 0, v 1 + t, v 2]
  | rotationReflection, g => ∃ θ : ℝ, Real.cos θ ≠ 1 ∧ ∀ v, g v =
      ![-v 0, Real.cos θ * v 1 - Real.sin θ * v 2, Real.sin θ * v 1 + Real.cos θ * v 2]

/-- The isometry `f` of a plane has type `k`: in some orthonormal frame its expression is of the form
`k`. -/
def IsOfPlaneType (f : P ≃ᵃⁱ[ℝ] P) (k : PlaneType) : Prop :=
  ∃ (O : P) (b : OrthonormalBasis (Fin 2) ℝ V) (g : (Fin 2 → ℝ) → Fin 2 → ℝ), k.Form g ∧
    ∀ p, coords O b (f p) = g (coords O b p)

/-- The isometry `f` of space has type `k`: in some orthonormal frame its expression is of the form
`k`. -/
def IsOfSpaceType (f : P ≃ᵃⁱ[ℝ] P) (k : SpaceType) : Prop :=
  ∃ (O : P) (b : OrthonormalBasis (Fin 3) ℝ V) (g : (Fin 3 → ℝ) → Fin 3 → ℝ), k.Form g ∧
    ∀ p, coords O b (f p) = g (coords O b p)

/-! ### Invariants -/

theorem coords_bijective {n : ℕ} (O : P) (b : OrthonormalBasis (Fin n) ℝ V) :
    Function.Bijective (coords O b) := by
  constructor
  · intro p q h
    exact vsub_left_injective O (b.repr.injective (WithLp.ofLp_injective 2 h))
  · intro c
    exact ⟨b.repr.symm (WithLp.toLp 2 c) +ᵥ O, by simp [coords]⟩

theorem coords_sub {n : ℕ} (O : P) (b : OrthonormalBasis (Fin n) ℝ V) (p q : P) :
    coords O b p - coords O b q = WithLp.ofLp (b.repr (p -ᵥ q)) := by
  rw [← vsub_sub_vsub_cancel_right p q O, map_sub]; rfl

/-- `f` moves all the points by the same vector. -/
def Transl (f : P → P) : Prop := ∀ p q, f p -ᵥ f q = (p -ᵥ q : V)

theorem transl_iff {n : ℕ} {O : P} {b : OrthonormalBasis (Fin n) ℝ V} {f : P → P}
    {g : (Fin n → ℝ) → Fin n → ℝ} (h : ∀ p, coords O b (f p) = g (coords O b p)) :
    Transl (V := V) f ↔ ∀ v w, g v - g w = v - w := by
  have key : ∀ p q, f p -ᵥ f q = (p -ᵥ q : V) ↔
      g (coords O b p) - g (coords O b q) = coords O b p - coords O b q := fun p q => by
    rw [← h, ← h, coords_sub, coords_sub]
    exact ⟨fun h => by rw [h], fun h => b.repr.injective (WithLp.ofLp_injective 2 h)⟩
  constructor
  · intro hf v w
    obtain ⟨p, rfl⟩ := (coords_bijective O b).2 v
    obtain ⟨q, rfl⟩ := (coords_bijective O b).2 w
    exact (key p q).1 (hf p q)
  · exact fun hg p q => (key p q).2 (hg _ _)

theorem fix_iff {n : ℕ} {O : P} {b : OrthonormalBasis (Fin n) ℝ V} {f : P → P}
    {g : (Fin n → ℝ) → Fin n → ℝ} (h : ∀ p, coords O b (f p) = g (coords O b p)) :
    (∃ p, f p = p) ↔ ∃ v, g v = v := by
  constructor
  · rintro ⟨p, hp⟩
    exact ⟨coords O b p, by rw [← h, hp]⟩
  · rintro ⟨v, hv⟩
    obtain ⟨p, rfl⟩ := (coords_bijective O b).2 v
    exact ⟨p, (coords_bijective O b).1 (by rw [h, hv])⟩

theorem fix_two_iff {n : ℕ} {O : P} {b : OrthonormalBasis (Fin n) ℝ V} {f : P → P}
    {g : (Fin n → ℝ) → Fin n → ℝ} (h : ∀ p, coords O b (f p) = g (coords O b p)) :
    (∃ p q, p ≠ q ∧ f p = p ∧ f q = q) ↔ ∃ v w, v ≠ w ∧ g v = v ∧ g w = w := by
  constructor
  · rintro ⟨p, q, hpq, hp, hq⟩
    exact ⟨coords O b p, coords O b q, fun e => hpq ((coords_bijective O b).1 e), by rw [← h, hp],
      by rw [← h, hq]⟩
  · rintro ⟨v, w, hvw, hv, hw⟩
    obtain ⟨p, rfl⟩ := (coords_bijective O b).2 v
    obtain ⟨q, rfl⟩ := (coords_bijective O b).2 w
    exact ⟨p, q, fun e => hvw (by rw [e]), (coords_bijective O b).1 (by rw [h, hv]),
      (coords_bijective O b).1 (by rw [h, hw])⟩

theorem det_of_matrix {n : ℕ} {O : P} {b : OrthonormalBasis (Fin n) ℝ V} {f : P ≃ᵃⁱ[ℝ] P}
    {g : (Fin n → ℝ) → Fin n → ℝ} (h : ∀ p, coords O b (f p) = g (coords O b p))
    (N : Matrix (Fin n) (Fin n) ℝ) (w : Fin n → ℝ) (hg : ∀ v, g v = N.mulVec v + w) :
    detHom V P f = N.det :=
  (IsExpr.det_eq (f := f) (O := O) (b := b) (N := N) (w := w) fun p => (h p).trans (hg _)).symm

theorem rot_fix {θ x y : ℝ} (hθ : Real.cos θ ≠ 1) (h1 : Real.cos θ * x - Real.sin θ * y = x)
    (h2 : Real.sin θ * x + Real.cos θ * y = y) : x = 0 ∧ y = 0 := by
  have hs := Real.sin_sq_add_cos_sq θ
  have h3 : 2 * (1 - Real.cos θ) ≠ 0 := mul_ne_zero two_ne_zero (sub_ne_zero.2 (Ne.symm hθ))
  constructor
  · refine (mul_eq_zero.1 (?_ : 2 * (1 - Real.cos θ) * x = 0)).resolve_left h3
    linear_combination (Real.cos θ - 1) * h1 + Real.sin θ * h2 - x * hs
  · refine (mul_eq_zero.1 (?_ : 2 * (1 - Real.cos θ) * y = 0)).resolve_left h3
    linear_combination (Real.cos θ - 1) * h2 - Real.sin θ * h1 - y * hs

/-! ### The plane -/

/-- The values of the four invariants (determinant one, translation, a fixed point, two fixed points) on
each type of plane isometry. -/
def PlaneType.inv : PlaneType → Bool × Bool × Bool × Bool
  | identity => (true, true, true, true)
  | translation => (true, true, false, false)
  | rotation => (true, false, true, false)
  | reflection => (false, false, true, true)
  | glideReflection => (false, false, false, false)

theorem PlaneType.inv_injective : Function.Injective PlaneType.inv := by
  intro k k' h
  cases k <;> cases k' <;> first | rfl | (simp [inv] at h)

theorem plane_inv {f : P ≃ᵃⁱ[ℝ] P} {k : PlaneType} (h : IsOfPlaneType f k) :
    (detHom V P f = 1 ↔ k.inv.1 = true) ∧ (Transl (V := V) f ↔ k.inv.2.1 = true) ∧
    ((∃ p, f p = p) ↔ k.inv.2.2.1 = true) ∧
    ((∃ p q, p ≠ q ∧ f p = p ∧ f q = q) ↔ k.inv.2.2.2 = true) := by
  obtain ⟨O, b, g, hg, h⟩ := h
  rw [transl_iff h, fix_iff h, fix_two_iff h]
  have e01 : (![0, 0] : Fin 2 → ℝ) ≠ ![1, 0] := fun e => by simpa using congrFun e 0
  cases k
  · have hd := det_of_matrix h 1 0 (fun v => by rw [hg]; simp)
    rw [Matrix.det_one] at hd
    simp only [PlaneType.inv, iff_true]
    exact ⟨hd, fun v w => by rw [hg, hg], ⟨0, hg 0⟩, _, _, e01, hg _, hg _⟩
  · obtain ⟨t, ht, hg⟩ := hg
    have hd := det_of_matrix h 1 ![t, 0] (fun v => by rw [hg]; ext i; fin_cases i <;> simp)
    rw [Matrix.det_one] at hd
    have hno : ¬ ∃ v, g v = v := fun ⟨v, hv⟩ => by
      have := congrFun hv 0
      rw [hg] at this
      exact ht (by simpa using this)
    simp only [PlaneType.inv, iff_true, Bool.false_eq_true, iff_false]
    refine ⟨hd, fun v w => ?_, hno, fun ⟨v, _, _, hv, _⟩ => hno ⟨v, hv⟩⟩
    rw [hg, hg]; ext i; fin_cases i <;> simp
  · obtain ⟨θ, hθ, hg⟩ := hg
    have hd := det_of_matrix h !![Real.cos θ, -Real.sin θ; Real.sin θ, Real.cos θ] 0 (fun v => by
      rw [hg]; ext i; fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two] <;> ring)
    have hd1 : detHom V P f = 1 := by
      rw [hd, Matrix.det_fin_two_of]; linear_combination Real.sin_sq_add_cos_sq θ
    have h0 : ∀ v, g v = v → v = 0 := fun v hv => by
      rw [hg] at hv
      obtain ⟨h1, h2⟩ := rot_fix hθ (by simpa using congrFun hv 0) (by simpa using congrFun hv 1)
      ext i; fin_cases i <;> assumption
    simp only [PlaneType.inv, iff_true, Bool.false_eq_true, iff_false]
    refine ⟨hd1, fun ht => hθ ?_, ⟨0, ?_⟩, fun ⟨v, w, hvw, hv, hw⟩ => hvw (by rw [h0 v hv, h0 w hw])⟩
    · have := congrFun (ht ![1, 0] 0) 0
      rw [hg, hg] at this; simpa using this
    · rw [hg]; ext i; fin_cases i <;> simp
  · have hd := det_of_matrix h !![1, 0; 0, -1] 0 (fun v => by
      rw [hg]; ext i; fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two])
    have hd1 : detHom V P f ≠ 1 := by rw [hd, Matrix.det_fin_two_of]; norm_num
    have hf0 : g ![0, 0] = ![0, 0] := by rw [hg]; simp
    have hf1 : g ![1, 0] = ![1, 0] := by rw [hg]; simp
    simp only [PlaneType.inv, iff_true, Bool.false_eq_true, iff_false]
    refine ⟨hd1, fun ht => ?_, ⟨_, hf0⟩, _, _, e01, hf0, hf1⟩
    have := congrFun (ht ![0, 1] 0) 1
    rw [hg, hg] at this; norm_num at this
  · obtain ⟨t, ht, hg⟩ := hg
    have hd := det_of_matrix h !![1, 0; 0, -1] ![t, 0] (fun v => by
      rw [hg]; ext i; fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two])
    have hd1 : detHom V P f ≠ 1 := by rw [hd, Matrix.det_fin_two_of]; norm_num
    have hno : ¬ ∃ v, g v = v := fun ⟨v, hv⟩ => by
      have := congrFun hv 0
      rw [hg] at this
      exact ht (by simpa using this)
    simp only [PlaneType.inv, Bool.false_eq_true, iff_false]
    refine ⟨hd1, fun ht => ?_, hno, fun ⟨v, _, _, hv, _⟩ => hno ⟨v, hv⟩⟩
    have := congrFun (ht ![0, 1] 0) 1
    rw [hg, hg] at this; norm_num at this

theorem sin_of_cos {θ : ℝ} (h : Real.cos θ = 1) : Real.sin θ = 0 := by
  have := Real.sin_sq_add_cos_sq θ
  rw [h] at this
  exact pow_eq_zero_iff two_ne_zero |>.1 (by linarith)

/-- **Entry 34, dimension two, with exclusive types.** Every isometry of a Euclidean affine plane is of
exactly one of the following types: identity, translation (of nonzero vector), rotation (of angle not a
multiple of `2 π`), reflection in a line, glide reflection (with nonzero translation part). -/
theorem existsUnique_planeType (hV : finrank ℝ V = 2) (f : P ≃ᵃⁱ[ℝ] P) : ∃! k, IsOfPlaneType f k := by
  refine existsUnique_of_exists_of_unique ?_ fun k k' h h' => PlaneType.inv_injective ?_
  · obtain ⟨O, b, ⟨-, t, h⟩ | ⟨-, θ, h⟩ | ⟨-, t, h⟩⟩ := classification_dim_two hV f
    · by_cases ht : t = 0
      · refine ⟨.identity, O, b, id, fun _ => rfl, fun p => ?_⟩
        ext i; fin_cases i
        · exact (h p).1.trans (by rw [ht, add_zero]; rfl)
        · exact (h p).2
      · refine ⟨.translation, O, b, _, ⟨t, ht, fun _ => rfl⟩, fun p => ?_⟩
        ext i; fin_cases i
        · exact (h p).1
        · exact (h p).2
    · by_cases hθ : Real.cos θ = 1
      · refine ⟨.identity, O, b, id, fun _ => rfl, fun p => ?_⟩
        have h1 := h p
        rw [hθ, sin_of_cos hθ] at h1
        ext i; fin_cases i
        · exact h1.1.trans (by rw [one_mul, zero_mul, sub_zero]; rfl)
        · exact h1.2.trans (by rw [one_mul, zero_mul, zero_add]; rfl)
      · refine ⟨.rotation, O, b, _, ⟨θ, hθ, fun _ => rfl⟩, fun p => ?_⟩
        ext i; fin_cases i
        · exact (h p).1
        · exact (h p).2
    · by_cases ht : t = 0
      · refine ⟨.reflection, O, b, _, fun _ => rfl, fun p => ?_⟩
        ext i; fin_cases i
        · exact (h p).1.trans (by rw [ht, add_zero]; rfl)
        · exact (h p).2
      · refine ⟨.glideReflection, O, b, _, ⟨t, ht, fun _ => rfl⟩, fun p => ?_⟩
        ext i; fin_cases i
        · exact (h p).1
        · exact (h p).2
  · obtain ⟨a1, a2, a3, a4⟩ := plane_inv h
    obtain ⟨b1, b2, b3, b4⟩ := plane_inv h'
    exact Prod.ext (Bool.eq_iff_iff.2 (a1.symm.trans b1)) (Prod.ext (Bool.eq_iff_iff.2 (a2.symm.trans b2))
      (Prod.ext (Bool.eq_iff_iff.2 (a3.symm.trans b3)) (Bool.eq_iff_iff.2 (a4.symm.trans b4))))

/-! ### Space -/

/-- The values of the four invariants (determinant one, translation, a fixed point, two fixed points) on
each type of isometry of space. -/
def SpaceType.inv : SpaceType → Bool × Bool × Bool × Bool
  | identity => (true, true, true, true)
  | translation => (true, true, false, false)
  | rotation => (true, false, true, true)
  | screw => (true, false, false, false)
  | reflection => (false, false, true, true)
  | glideReflection => (false, false, false, false)
  | rotationReflection => (false, false, true, false)

theorem SpaceType.inv_injective : Function.Injective SpaceType.inv := by
  intro k k' h
  cases k <;> cases k' <;> first | rfl | (simp [inv] at h)

theorem space_inv {f : P ≃ᵃⁱ[ℝ] P} {k : SpaceType} (h : IsOfSpaceType f k) :
    (detHom V P f = 1 ↔ k.inv.1 = true) ∧ (Transl (V := V) f ↔ k.inv.2.1 = true) ∧
    ((∃ p, f p = p) ↔ k.inv.2.2.1 = true) ∧
    ((∃ p q, p ≠ q ∧ f p = p ∧ f q = q) ↔ k.inv.2.2.2 = true) := by
  obtain ⟨O, b, g, hg, h⟩ := h
  rw [transl_iff h, fix_iff h, fix_two_iff h]
  have e01 : (![0, 0, 0] : Fin 3 → ℝ) ≠ ![1, 0, 0] := fun e => by simpa using congrFun e 0
  have e02 : (![0, 0, 0] : Fin 3 → ℝ) ≠ ![0, 1, 0] := fun e => by simpa using congrFun e 1
  cases k
  · have hd := det_of_matrix h 1 0 (fun v => by rw [hg]; simp)
    rw [Matrix.det_one] at hd
    simp only [SpaceType.inv, iff_true]
    exact ⟨hd, fun v w => by rw [hg, hg], ⟨0, hg 0⟩, _, _, e01, hg _, hg _⟩
  · obtain ⟨t, ht, hg⟩ := hg
    have hd := det_of_matrix h 1 ![t, 0, 0] (fun v => by rw [hg]; ext i; fin_cases i <;> simp)
    rw [Matrix.det_one] at hd
    have hno : ¬ ∃ v, g v = v := fun ⟨v, hv⟩ => by
      have := congrFun hv 0
      rw [hg] at this
      exact ht (by simpa using this)
    simp only [SpaceType.inv, iff_true, Bool.false_eq_true, iff_false]
    refine ⟨hd, fun v w => ?_, hno, fun ⟨v, _, _, hv, _⟩ => hno ⟨v, hv⟩⟩
    rw [hg, hg]; ext i; fin_cases i <;> simp
  · obtain ⟨θ, hθ, hg⟩ := hg
    have hd := det_of_matrix h !![1, 0, 0; 0, Real.cos θ, -Real.sin θ; 0, Real.sin θ, Real.cos θ] 0
      (fun v => by
        rw [hg]; ext i; fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_three] <;> ring)
    have hd1 : detHom V P f = 1 := by
      rw [hd, Matrix.det_fin_three]; simp; linear_combination Real.sin_sq_add_cos_sq θ
    have hf0 : g ![0, 0, 0] = ![0, 0, 0] := by rw [hg]; simp
    have hf1 : g ![1, 0, 0] = ![1, 0, 0] := by rw [hg]; simp
    simp only [SpaceType.inv, iff_true, Bool.false_eq_true, iff_false]
    refine ⟨hd1, fun ht => hθ ?_, ⟨_, hf0⟩, _, _, e01, hf0, hf1⟩
    have := congrFun (ht ![0, 1, 0] 0) 1
    rw [hg, hg] at this; simpa using this
  · obtain ⟨t, θ, ht, hθ, hg⟩ := hg
    have hd := det_of_matrix h !![1, 0, 0; 0, Real.cos θ, -Real.sin θ; 0, Real.sin θ, Real.cos θ]
      ![t, 0, 0] (fun v => by
        rw [hg]; ext i; fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_three] <;> ring)
    have hd1 : detHom V P f = 1 := by
      rw [hd, Matrix.det_fin_three]; simp; linear_combination Real.sin_sq_add_cos_sq θ
    have hno : ¬ ∃ v, g v = v := fun ⟨v, hv⟩ => by
      have := congrFun hv 0
      rw [hg] at this
      exact ht (by simpa using this)
    simp only [SpaceType.inv, iff_true, Bool.false_eq_true, iff_false]
    refine ⟨hd1, fun ht => hθ ?_, hno, fun ⟨v, _, _, hv, _⟩ => hno ⟨v, hv⟩⟩
    have := congrFun (ht ![0, 1, 0] 0) 1
    rw [hg, hg] at this; simpa using this
  · have hd := det_of_matrix h !![-1, 0, 0; 0, 1, 0; 0, 0, 1] 0 (fun v => by
      rw [hg]; ext i; fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_three])
    have hd1 : detHom V P f ≠ 1 := by rw [hd, Matrix.det_fin_three]; norm_num
    have hf0 : g ![0, 0, 0] = ![0, 0, 0] := by rw [hg]; simp
    have hf1 : g ![0, 1, 0] = ![0, 1, 0] := by rw [hg]; simp
    simp only [SpaceType.inv, iff_true, Bool.false_eq_true, iff_false]
    refine ⟨hd1, fun ht => ?_, ⟨_, hf0⟩, _, _, e02, hf0, hf1⟩
    have := congrFun (ht ![1, 0, 0] 0) 0
    rw [hg, hg] at this; norm_num at this
  · obtain ⟨t, ht, hg⟩ := hg
    have hd := det_of_matrix h !![-1, 0, 0; 0, 1, 0; 0, 0, 1] ![0, t, 0] (fun v => by
      rw [hg]; ext i; fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_three])
    have hd1 : detHom V P f ≠ 1 := by rw [hd, Matrix.det_fin_three]; norm_num
    have hno : ¬ ∃ v, g v = v := fun ⟨v, hv⟩ => by
      have := congrFun hv 1
      rw [hg] at this
      exact ht (by simpa using this)
    simp only [SpaceType.inv, Bool.false_eq_true, iff_false]
    refine ⟨hd1, fun ht => ?_, hno, fun ⟨v, _, _, hv, _⟩ => hno ⟨v, hv⟩⟩
    have := congrFun (ht ![1, 0, 0] 0) 0
    rw [hg, hg] at this; norm_num at this
  · obtain ⟨θ, hθ, hg⟩ := hg
    have hd := det_of_matrix h !![-1, 0, 0; 0, Real.cos θ, -Real.sin θ; 0, Real.sin θ, Real.cos θ] 0
      (fun v => by
        rw [hg]; ext i; fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_three] <;> ring)
    have hd1 : detHom V P f = -1 := by
      rw [hd, Matrix.det_fin_three]; simp; linear_combination -Real.sin_sq_add_cos_sq θ
    have h0 : ∀ v, g v = v → v = 0 := fun v hv => by
      rw [hg] at hv
      obtain ⟨h1, h2⟩ := rot_fix hθ (by simpa using congrFun hv 1) (by simpa using congrFun hv 2)
      have h3 : -v 0 = v 0 := by simpa using congrFun hv 0
      have h4 : v 0 = 0 := by linarith
      ext i; fin_cases i <;> assumption
    simp only [SpaceType.inv, iff_true, Bool.false_eq_true, iff_false]
    refine ⟨by rw [hd1]; norm_num, fun ht => hθ ?_, ⟨0, ?_⟩,
      fun ⟨v, w, hvw, hv, hw⟩ => hvw (by rw [h0 v hv, h0 w hw])⟩
    · have := congrFun (ht ![0, 1, 0] 0) 1
      rw [hg, hg] at this; simpa using this
    · rw [hg]; ext i; fin_cases i <;> simp

/-- **Entry 34, dimension three, with exclusive types.** Every isometry of a Euclidean affine space of
dimension three is of exactly one of the following types: identity, translation (of nonzero vector),
rotation about an axis (of angle not a multiple of `2 π`), screw motion (such a rotation followed by a
nonzero translation along the axis), reflection in a plane, glide reflection (with nonzero translation
part), rotation-reflection (a rotation of angle not a multiple of `2 π` followed by the reflection in a
plane orthogonal to the axis; this contains the point reflections). -/
theorem existsUnique_spaceType (hV : finrank ℝ V = 3) (f : P ≃ᵃⁱ[ℝ] P) : ∃! k, IsOfSpaceType f k := by
  refine existsUnique_of_exists_of_unique ?_ fun k k' h h' => SpaceType.inv_injective ?_
  · obtain ⟨O, b, ⟨-, t, θ, h⟩ | ⟨-, θ, h⟩ | ⟨-, t, h⟩⟩ := classification_dim_three hV f
    · by_cases hθ : Real.cos θ = 1
      · have h1 := h
        simp only [hθ, sin_of_cos hθ, one_mul, zero_mul, sub_zero, zero_add] at h1
        by_cases ht : t = 0
        · refine ⟨.identity, O, b, id, fun _ => rfl, fun p => ?_⟩
          ext i; fin_cases i
          · exact (h1 p).1.trans (by rw [ht, add_zero]; rfl)
          · exact (h1 p).2.1
          · exact (h1 p).2.2
        · refine ⟨.translation, O, b, _, ⟨t, ht, fun _ => rfl⟩, fun p => ?_⟩
          ext i; fin_cases i
          · exact (h1 p).1
          · exact (h1 p).2.1
          · exact (h1 p).2.2
      · by_cases ht : t = 0
        · refine ⟨.rotation, O, b, _, ⟨θ, hθ, fun _ => rfl⟩, fun p => ?_⟩
          ext i; fin_cases i
          · exact (h p).1.trans (by rw [ht, add_zero]; rfl)
          · exact (h p).2.1
          · exact (h p).2.2
        · refine ⟨.screw, O, b, _, ⟨t, θ, ht, hθ, fun _ => rfl⟩, fun p => ?_⟩
          ext i; fin_cases i
          · exact (h p).1
          · exact (h p).2.1
          · exact (h p).2.2
    · by_cases hθ : Real.cos θ = 1
      · simp only [hθ, sin_of_cos hθ, one_mul, zero_mul, sub_zero, zero_add] at h
        refine ⟨.reflection, O, b, _, fun _ => rfl, fun p => ?_⟩
        ext i; fin_cases i
        · exact (h p).1
        · exact (h p).2.1
        · exact (h p).2.2
      · refine ⟨.rotationReflection, O, b, _, ⟨θ, hθ, fun _ => rfl⟩, fun p => ?_⟩
        ext i; fin_cases i
        · exact (h p).1
        · exact (h p).2.1
        · exact (h p).2.2
    · by_cases ht : t = 0
      · refine ⟨.reflection, O, b, _, fun _ => rfl, fun p => ?_⟩
        ext i; fin_cases i
        · exact (h p).1
        · exact (h p).2.1.trans (by rw [ht, add_zero]; rfl)
        · exact (h p).2.2
      · refine ⟨.glideReflection, O, b, _, ⟨t, ht, fun _ => rfl⟩, fun p => ?_⟩
        ext i; fin_cases i
        · exact (h p).1
        · exact (h p).2.1
        · exact (h p).2.2
  · obtain ⟨a1, a2, a3, a4⟩ := space_inv h
    obtain ⟨b1, b2, b3, b4⟩ := space_inv h'
    exact Prod.ext (Bool.eq_iff_iff.2 (a1.symm.trans b1)) (Prod.ext (Bool.eq_iff_iff.2 (a2.symm.trans b2))
      (Prod.ext (Bool.eq_iff_iff.2 (a3.symm.trans b3)) (Bool.eq_iff_iff.2 (a4.symm.trans b4))))

end Undergrad.IsometryTypes
