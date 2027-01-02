import Undergrad.GeometryQuadrics

/-! # The type of a quadric surface is unique (complement to entry 42) -/

open Module

namespace Undergrad.QuadricTypes

open Undergrad.Quadrics

/-- The fifteen types of zero sets of polynomial functions of degree two on a three-dimensional space. -/
inductive QuadricKind
  | ellipsoid | hyperboloidOneSheet | hyperboloidTwoSheets | cone | ellipticParaboloid
  | hyperbolicParaboloid | ellipticCylinder | hyperbolicCylinder | parabolicCylinder | point | line
  | crossingPlanes | parallelPlanes | doublePlane | empty

/-- The reduced equations of each type (the same as in `Undergrad.Quadrics.ReducedQuadric`, see
`reducedQuadric_iff`). -/
def QuadricKind.Equation : QuadricKind → (ℝ → ℝ → ℝ → Prop) → Prop
  | ellipsoid, F => ∃ a b c : ℝ, 0 < a ∧ 0 < b ∧ 0 < c ∧
      F = fun x y z => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 + z ^ 2 / c ^ 2 = 1
  | hyperboloidOneSheet, F => ∃ a b c : ℝ, 0 < a ∧ 0 < b ∧ 0 < c ∧
      F = fun x y z => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 - z ^ 2 / c ^ 2 = 1
  | hyperboloidTwoSheets, F => ∃ a b c : ℝ, 0 < a ∧ 0 < b ∧ 0 < c ∧
      F = fun x y z => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 - z ^ 2 / c ^ 2 = -1
  | cone, F => ∃ a b c : ℝ, 0 < a ∧ 0 < b ∧ 0 < c ∧
      F = fun x y z => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 - z ^ 2 / c ^ 2 = 0
  | ellipticParaboloid, F => ∃ a b : ℝ, 0 < a ∧ 0 < b ∧ F = fun x y z => z = x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2
  | hyperbolicParaboloid, F => ∃ a b : ℝ, 0 < a ∧ 0 < b ∧ F = fun x y z => z = x ^ 2 / a ^ 2 - y ^ 2 / b ^ 2
  | ellipticCylinder, F => ∃ a b : ℝ, 0 < a ∧ 0 < b ∧ F = fun x y _ => x ^ 2 / a ^ 2 + y ^ 2 / b ^ 2 = 1
  | hyperbolicCylinder, F => ∃ a b : ℝ, 0 < a ∧ 0 < b ∧ F = fun x y _ => x ^ 2 / a ^ 2 - y ^ 2 / b ^ 2 = 1
  | parabolicCylinder, F => ∃ p : ℝ, 0 < p ∧ F = fun x _ z => x ^ 2 = 2 * p * z
  | point, F => F = fun x y z => x = 0 ∧ y = 0 ∧ z = 0
  | line, F => F = fun x y _ => x = 0 ∧ y = 0
  | crossingPlanes, F => ∃ a b : ℝ, 0 < a ∧ 0 < b ∧ F = fun x y _ => x ^ 2 / a ^ 2 - y ^ 2 / b ^ 2 = 0
  | parallelPlanes, F => ∃ a : ℝ, 0 < a ∧ F = fun x _ _ => x ^ 2 = a ^ 2
  | doublePlane, F => F = fun x _ _ => x = 0
  | empty, F => F = fun _ _ _ => False

theorem reducedQuadric_iff (F : ℝ → ℝ → ℝ → Prop) :
    ReducedQuadric F ↔ ∃ κ : QuadricKind, κ.Equation F := by
  constructor
  · rintro (⟨a, b, c, ha, hb, hc⟩ | ⟨a, b, c, ha, hb, hc⟩ | ⟨a, b, c, ha, hb, hc⟩ | ⟨a, b, c, ha, hb, hc⟩ |
      ⟨a, b, ha, hb⟩ | ⟨a, b, ha, hb⟩ | ⟨a, b, ha, hb⟩ | ⟨a, b, ha, hb⟩ | ⟨p, hp⟩ | _ | _ | ⟨a, b, ha, hb⟩ |
      ⟨a, ha⟩ | _ | _)
    · exact ⟨.ellipsoid, a, b, c, ha, hb, hc, rfl⟩
    · exact ⟨.hyperboloidOneSheet, a, b, c, ha, hb, hc, rfl⟩
    · exact ⟨.hyperboloidTwoSheets, a, b, c, ha, hb, hc, rfl⟩
    · exact ⟨.cone, a, b, c, ha, hb, hc, rfl⟩
    · exact ⟨.ellipticParaboloid, a, b, ha, hb, rfl⟩
    · exact ⟨.hyperbolicParaboloid, a, b, ha, hb, rfl⟩
    · exact ⟨.ellipticCylinder, a, b, ha, hb, rfl⟩
    · exact ⟨.hyperbolicCylinder, a, b, ha, hb, rfl⟩
    · exact ⟨.parabolicCylinder, p, hp, rfl⟩
    · exact ⟨.point, rfl⟩
    · exact ⟨.line, rfl⟩
    · exact ⟨.crossingPlanes, a, b, ha, hb, rfl⟩
    · exact ⟨.parallelPlanes, a, ha, rfl⟩
    · exact ⟨.doublePlane, rfl⟩
    · exact ⟨.empty, rfl⟩
  · rintro ⟨κ, h⟩
    cases κ
    · obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := h; exact .ellipsoid a b c ha hb hc
    · obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := h; exact .hyperboloidOneSheet a b c ha hb hc
    · obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := h; exact .hyperboloidTwoSheets a b c ha hb hc
    · obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := h; exact .cone a b c ha hb hc
    · obtain ⟨a, b, ha, hb, rfl⟩ := h; exact .ellipticParaboloid a b ha hb
    · obtain ⟨a, b, ha, hb, rfl⟩ := h; exact .hyperbolicParaboloid a b ha hb
    · obtain ⟨a, b, ha, hb, rfl⟩ := h; exact .ellipticCylinder a b ha hb
    · obtain ⟨a, b, ha, hb, rfl⟩ := h; exact .hyperbolicCylinder a b ha hb
    · obtain ⟨p, hp, rfl⟩ := h; exact .parabolicCylinder p hp
    · obtain rfl := h; exact .point
    · obtain rfl := h; exact .line
    · obtain ⟨a, b, ha, hb, rfl⟩ := h; exact .crossingPlanes a b ha hb
    · obtain ⟨a, ha, rfl⟩ := h; exact .parallelPlanes a ha
    · obtain rfl := h; exact .doublePlane
    · obtain rfl := h; exact .empty

/-! ### Affine normal forms and affine invariants -/

/-- The coordinate space. -/
abbrev R3 := Fin 3 → ℝ

/-- The affine normal form of each type. -/
def QuadricKind.std : QuadricKind → R3 → Prop
  | ellipsoid, v => v 0 ^ 2 + v 1 ^ 2 + v 2 ^ 2 = 1
  | hyperboloidOneSheet, v => v 0 ^ 2 + v 1 ^ 2 - v 2 ^ 2 = 1
  | hyperboloidTwoSheets, v => v 0 ^ 2 + v 1 ^ 2 - v 2 ^ 2 = -1
  | cone, v => v 0 ^ 2 + v 1 ^ 2 - v 2 ^ 2 = 0
  | ellipticParaboloid, v => v 2 = v 0 ^ 2 + v 1 ^ 2
  | hyperbolicParaboloid, v => v 2 = v 0 ^ 2 - v 1 ^ 2
  | ellipticCylinder, v => v 0 ^ 2 + v 1 ^ 2 = 1
  | hyperbolicCylinder, v => v 0 ^ 2 - v 1 ^ 2 = 1
  | parabolicCylinder, v => v 0 ^ 2 = v 2
  | point, v => v 0 = 0 ∧ v 1 = 0 ∧ v 2 = 0
  | line, v => v 0 = 0 ∧ v 1 = 0
  | crossingPlanes, v => v 0 ^ 2 - v 1 ^ 2 = 0
  | parallelPlanes, v => v 0 ^ 2 = 1
  | doublePlane, v => v 0 = 0
  | empty, _ => False

/-- Nonempty. -/
def NE (A : R3 → Prop) : Prop := ∃ x, A x
/-- Stable under midpoints. -/
def Mid (A : R3 → Prop) : Prop := ∀ x y, A x → A y → A ((1 / 2 : ℝ) • (x + y))
/-- Contains a line. -/
def Ln (A : R3 → Prop) : Prop := ∃ p w : R3, w ≠ 0 ∧ ∀ s : ℝ, A (p + s • w)
/-- Contains a plane. -/
def Pl (A : R3 → Prop) : Prop := ∃ p u v : R3, (∀ a b : ℝ, a • u + b • v = 0 → a = 0 ∧ b = 0) ∧
  ∀ s t : ℝ, A (p + (s • u + t • v))
/-- Union of lines of a fixed direction. -/
def Cyl (A : R3 → Prop) : Prop := ∃ w : R3, w ≠ 0 ∧ ∀ x, A x → ∀ s : ℝ, A (x + s • w)
/-- Has a centre of symmetry. -/
def Cen (A : R3 → Prop) : Prop := ∃ c : R3, ∀ x, A x → A ((2 : ℝ) • c - x)
/-- Has a centre of symmetry belonging to it. -/
def CenIn (A : R3 → Prop) : Prop := ∃ c : R3, A c ∧ ∀ x, A x → A ((2 : ℝ) • c - x)
/-- Some nonzero linear form is bounded on it. -/
def Bd (A : R3 → Prop) : Prop := ∃ l : R3 →ₗ[ℝ] ℝ, l ≠ 0 ∧ ∃ M : ℝ, ∀ x, A x → |l x| ≤ M

section Transfer

variable {A B : R3 → Prop} (ψ : R3 ≃ᵃ[ℝ] R3)

theorem ψ_eq (x : R3) : ψ x = ψ.linear x + ψ 0 := by
  have := ψ.map_vadd 0 x
  simpa using this

theorem transfer (h : ∀ x, A x ↔ B (ψ x)) :
    (NE A → NE B) ∧ (Mid A → Mid B) ∧ (Ln A → Ln B) ∧ (Pl A → Pl B) ∧ (Cyl A → Cyl B) ∧
      (Cen A → Cen B) ∧ (CenIn A → CenIn B) ∧ (Bd A → Bd B) := by
  have hcen : ∀ c x : R3, ψ ((2 : ℝ) • c - x) = (2 : ℝ) • ψ c - ψ x := fun c x => by
    rw [ψ_eq, ψ_eq ψ c, ψ_eq ψ x, map_sub, map_smul]; module
  have hl0 : ∀ w : R3, w ≠ 0 → ψ.linear w ≠ 0 := fun w hw h => hw (ψ.linear.map_eq_zero_iff.1 h)
  have hadd : ∀ p w : R3, ψ (p + w) = ψ p + ψ.linear w := fun p w => by
    rw [ψ_eq, ψ_eq ψ p, map_add]; abel
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · rintro ⟨x, hx⟩; exact ⟨ψ x, (h x).1 hx⟩
  · intro hm x y hx hy
    obtain ⟨x, rfl⟩ := ψ.surjective x
    obtain ⟨y, rfl⟩ := ψ.surjective y
    have h1 := (h _).1 (hm x y ((h x).2 hx) ((h y).2 hy))
    convert h1 using 1
    rw [ψ_eq ψ ((1 / 2 : ℝ) • (x + y)), ψ_eq ψ x, ψ_eq ψ y, map_smul, map_add]; module
  · rintro ⟨p, w, hw, hs⟩
    refine ⟨ψ p, ψ.linear w, hl0 w hw, fun s => ?_⟩
    have := (h _).1 (hs s)
    rwa [hadd, map_smul] at this
  · rintro ⟨p, u, v, hi, hs⟩
    refine ⟨ψ p, ψ.linear u, ψ.linear v, fun a b hab => hi a b ?_, fun s t => ?_⟩
    · rw [← map_smul, ← map_smul, ← map_add] at hab
      exact ψ.linear.map_eq_zero_iff.1 hab
    · have := (h _).1 (hs s t)
      rwa [hadd, map_add, map_smul, map_smul] at this
  · rintro ⟨w, hw, hs⟩
    refine ⟨ψ.linear w, hl0 w hw, fun x hx s => ?_⟩
    obtain ⟨x, rfl⟩ := ψ.surjective x
    have := (h _).1 (hs x ((h x).2 hx) s)
    rwa [hadd, map_smul] at this
  · rintro ⟨c, hc⟩
    refine ⟨ψ c, fun x hx => ?_⟩
    obtain ⟨x, rfl⟩ := ψ.surjective x
    rw [← hcen]; exact (h _).1 (hc x ((h x).2 hx))
  · rintro ⟨c, hcA, hc⟩
    refine ⟨ψ c, (h c).1 hcA, fun x hx => ?_⟩
    obtain ⟨x, rfl⟩ := ψ.surjective x
    rw [← hcen]; exact (h _).1 (hc x ((h x).2 hx))
  · rintro ⟨l, hl, M, hM⟩
    refine ⟨l ∘ₗ (ψ.linear.symm : R3 →ₗ[ℝ] R3), fun h0 => hl ?_, M + |l (ψ.linear.symm (ψ 0))|,
      fun x hx => ?_⟩
    · ext1 i; ext
      have := congrArg (fun f : R3 →ₗ[ℝ] ℝ => f (ψ.linear (Pi.single i 1))) h0
      simpa using this
    · obtain ⟨x, rfl⟩ := ψ.surjective x
      have h1 := hM x ((h x).2 hx)
      have h2 : (l ∘ₗ (ψ.linear.symm : R3 →ₗ[ℝ] R3)) (ψ x) = l x + l (ψ.linear.symm (ψ 0)) := by
        rw [LinearMap.comp_apply, ψ_eq, LinearEquiv.coe_coe, map_add, LinearEquiv.symm_apply_apply, map_add]
      rw [h2]
      exact (abs_add_le _ _).trans (by linarith)

end Transfer

/-! ### Values of the invariants -/

/-- A polynomial of degree two vanishing everywhere has zero coefficients. -/
theorem poly_zero {a b c : ℝ} (h : ∀ s : ℝ, a * s ^ 2 + b * s + c = 0) : a = 0 ∧ b = 0 ∧ c = 0 := by
  have h0 := h 0
  have h1 := h 1
  have h2 := h (-1)
  norm_num at h0 h1 h2
  exact ⟨by linarith, by linarith, h0⟩

theorem ne_zero_iff (w : R3) : w ≠ 0 ↔ ¬ (w 0 = 0 ∧ w 1 = 0 ∧ w 2 = 0) := by
  rw [not_iff_not]
  constructor
  · rintro rfl; simp
  · rintro ⟨h0, h1, h2⟩; ext i; fin_cases i <;> assumption

/-- If `α t + β / t` is bounded for `t > 0`, then `α = β = 0`. -/
theorem bounded_aux {α β M : ℝ} (h : ∀ t : ℝ, 0 < t → |α * t + β * t⁻¹| ≤ M) : α = 0 ∧ β = 0 := by
  have key : ∀ {α β : ℝ}, (∀ t : ℝ, 0 < t → |α * t + β * t⁻¹| ≤ M) → α = 0 := by
    intro α β h
    by_contra hα
    have hα' : 0 < |α| := abs_pos.2 hα
    have hM : 0 ≤ M := (abs_nonneg _).trans (h 1 one_pos)
    set t := (M + |β| + 1) / |α| + 1 with ht
    have h0 : 0 ≤ (M + |β| + 1) / |α| := by positivity
    have ht1 : 1 ≤ t := by linarith
    have ht0 : 0 < t := by linarith
    have h1 := h t ht0
    have h2 : |α * t| ≤ |α * t + β * t⁻¹| + |β * t⁻¹| := by
      have := abs_sub (α * t + β * t⁻¹) (β * t⁻¹)
      simpa using this
    have h3 : |β * t⁻¹| ≤ |β| := by
      rw [abs_mul, abs_of_pos (inv_pos.2 ht0)]
      exact mul_le_of_le_one_right (abs_nonneg _) (inv_le_one_of_one_le₀ ht1)
    have h4 : |α * t| = M + |β| + 1 + |α| := by
      rw [abs_mul, abs_of_pos ht0, ht]; field_simp
    linarith
  refine ⟨key h, key (β := α) fun t ht => ?_⟩
  have := h t⁻¹ (inv_pos.2 ht)
  rwa [inv_inv, add_comm] at this

theorem linear_apply (l : R3 →ₗ[ℝ] ℝ) (x y z : ℝ) :
    l ![x, y, z] = x * l ![1, 0, 0] + y * l ![0, 1, 0] + z * l ![0, 0, 1] := by
  have : (![x, y, z] : R3) = x • ![1, 0, 0] + y • ![0, 1, 0] + z • ![0, 0, 1] := by
    ext i; fin_cases i <;> simp
  conv_lhs => rw [this]
  simp only [map_add, map_smul, smul_eq_mul]

theorem linear_zero {l : R3 →ₗ[ℝ] ℝ} (h0 : l ![1, 0, 0] = 0) (h1 : l ![0, 1, 0] = 0)
    (h2 : l ![0, 0, 1] = 0) : l = 0 := by
  ext1 i; ext
  fin_cases i
  · simpa [show (Pi.single 0 1 : R3) = ![1, 0, 0] by ext i; fin_cases i <;> simp] using h0
  · simpa [show (Pi.single 1 1 : R3) = ![0, 1, 0] by ext i; fin_cases i <;> simp] using h1
  · simpa [show (Pi.single 2 1 : R3) = ![0, 0, 1] by ext i; fin_cases i <;> simp] using h2

open QuadricKind

theorem ne_all (κ : QuadricKind) (h : κ ≠ empty) : NE κ.std := by
  cases κ
  · exact ⟨![1, 0, 0], by simp [std]⟩
  · exact ⟨![1, 0, 0], by simp [std]⟩
  · exact ⟨![0, 0, 1], by simp [std]⟩
  · exact ⟨![0, 0, 0], by simp [std]⟩
  · exact ⟨![0, 0, 0], by simp [std]⟩
  · exact ⟨![0, 0, 0], by simp [std]⟩
  · exact ⟨![1, 0, 0], by simp [std]⟩
  · exact ⟨![1, 0, 0], by simp [std]⟩
  · exact ⟨![0, 0, 0], by simp [std]⟩
  · exact ⟨![0, 0, 0], by simp [std]⟩
  · exact ⟨![0, 0, 0], by simp [std]⟩
  · exact ⟨![0, 0, 0], by simp [std]⟩
  · exact ⟨![1, 0, 0], by simp [std]⟩
  · exact ⟨![0, 0, 0], by simp [std]⟩
  · exact absurd rfl h

theorem not_ne_empty : ¬ NE empty.std := fun ⟨_, h⟩ => h

theorem mid_yes : Mid point.std ∧ Mid line.std ∧ Mid doublePlane.std := by
  refine ⟨?_, ?_, ?_⟩ <;> intro x y hx hy <;>
    simp only [std, Pi.smul_apply, Pi.add_apply, smul_eq_mul] at hx hy ⊢
  · obtain ⟨h1, h2, h3⟩ := hx; obtain ⟨g1, g2, g3⟩ := hy
    rw [h1, h2, h3, g1, g2, g3]; norm_num
  · obtain ⟨h1, h2⟩ := hx; obtain ⟨g1, g2⟩ := hy
    rw [h1, h2, g1, g2]; norm_num
  · rw [hx, hy]; norm_num

theorem not_mid {A : R3 → Prop} (x y : R3) (hx : A x) (hy : A y) (h : ¬ A ((1 / 2 : ℝ) • (x + y))) :
    ¬ Mid A := fun hm => h (hm x y hx hy)

theorem mid_no (κ : QuadricKind) (h1 : κ ≠ point) (h2 : κ ≠ line) (h3 : κ ≠ doublePlane)
    (h4 : κ ≠ empty) : ¬ Mid κ.std := by
  cases κ
  · exact not_mid ![1, 0, 0] ![-1, 0, 0] (by simp [std]) (by simp [std]) (by simp [std])
  · exact not_mid ![1, 0, 0] ![-1, 0, 0] (by simp [std]) (by simp [std]) (by simp [std])
  · exact not_mid ![0, 0, 1] ![0, 0, -1] (by simp [std]) (by simp [std]) (by simp [std])
  · exact not_mid ![1, 0, 1] ![-1, 0, 1] (by simp [std]) (by simp [std]) (by simp [std])
  · exact not_mid ![1, 0, 1] ![-1, 0, 1] (by simp [std]) (by simp [std]) (by simp [std])
  · exact not_mid ![1, 0, 1] ![-1, 0, 1] (by simp [std]) (by simp [std]) (by simp [std])
  · exact not_mid ![1, 0, 0] ![-1, 0, 0] (by simp [std]) (by simp [std]) (by simp [std])
  · exact not_mid ![1, 0, 0] ![-1, 0, 0] (by simp [std]) (by simp [std]) (by simp [std])
  · exact not_mid ![1, 0, 1] ![-1, 0, 1] (by simp [std]) (by simp [std]) (by simp [std])
  · exact absurd rfl h1
  · exact absurd rfl h2
  · exact not_mid ![1, 1, 0] ![-1, 1, 0] (by simp [std]) (by simp [std]) (by simp [std])
  · exact not_mid ![1, 0, 0] ![-1, 0, 0] (by simp [std]) (by simp [std]) (by simp [std])
  · exact absurd rfl h3
  · exact absurd rfl h4

theorem ln_yes : Ln line.std ∧ Ln hyperboloidOneSheet.std ∧ Ln hyperbolicParaboloid.std := by
  refine ⟨⟨0, ![0, 0, 1], ?_, fun s => ?_⟩, ⟨![1, 0, 0], ![0, 1, 1], ?_, fun s => ?_⟩,
    ⟨0, ![1, 1, 0], ?_, fun s => ?_⟩⟩
  · rw [ne_zero_iff]; simp
  · simp [std]
  · rw [ne_zero_iff]; simp
  · simp [std]
  · rw [ne_zero_iff]; simp
  · simp [std]

theorem ln_no : ¬ Ln point.std ∧ ¬ Ln ellipsoid.std ∧ ¬ Ln hyperboloidTwoSheets.std ∧
    ¬ Ln ellipticParaboloid.std := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> rintro ⟨p, w, hw, h⟩ <;> rw [ne_zero_iff] at hw <;> apply hw <;>
    simp only [std, Pi.add_apply, Pi.smul_apply, smul_eq_mul] at h
  · have h0 := h 0
    have h1 := h 1
    norm_num at h0 h1
    exact ⟨by linarith [h0.1, h1.1], by linarith [h0.2.1, h1.2.1], by linarith [h0.2.2, h1.2.2]⟩
  · obtain ⟨h1, -, -⟩ := poly_zero (a := w 0 ^ 2 + w 1 ^ 2 + w 2 ^ 2)
      (b := 2 * (p 0 * w 0 + p 1 * w 1 + p 2 * w 2)) (c := p 0 ^ 2 + p 1 ^ 2 + p 2 ^ 2 - 1)
      (fun s => by linear_combination h s)
    refine ⟨?_, ?_, ?_⟩ <;> nlinarith [sq_nonneg (w 0), sq_nonneg (w 1), sq_nonneg (w 2)]
  · obtain ⟨h1, h2, h3⟩ := poly_zero (a := w 0 ^ 2 + w 1 ^ 2 - w 2 ^ 2)
      (b := 2 * (p 0 * w 0 + p 1 * w 1 - p 2 * w 2)) (c := p 0 ^ 2 + p 1 ^ 2 - p 2 ^ 2 + 1)
      (fun s => by linear_combination h s)
    have h4 : w 2 ^ 2 + (p 0 * w 1 - p 1 * w 0) ^ 2 = 0 := by
      have h2' : p 0 * w 0 + p 1 * w 1 = p 2 * w 2 := by linarith
      linear_combination (-(p 0 ^ 2 + p 1 ^ 2)) * -h1 + w 2 ^ 2 * h3 -
        (p 0 * w 0 + p 1 * w 1 + p 2 * w 2) * h2'
    have h5 : w 2 = 0 := by nlinarith [sq_nonneg (w 2), sq_nonneg (p 0 * w 1 - p 1 * w 0)]
    rw [h5] at h1
    refine ⟨?_, ?_, h5⟩ <;> nlinarith [sq_nonneg (w 0), sq_nonneg (w 1)]
  · obtain ⟨h1, h2, h3⟩ := poly_zero (a := w 0 ^ 2 + w 1 ^ 2)
      (b := 2 * (p 0 * w 0 + p 1 * w 1) - w 2) (c := p 0 ^ 2 + p 1 ^ 2 - p 2)
      (fun s => by linear_combination -h s)
    have h4 : w 0 = 0 := by nlinarith [sq_nonneg (w 0), sq_nonneg (w 1)]
    have h5 : w 1 = 0 := by nlinarith [sq_nonneg (w 0), sq_nonneg (w 1)]
    refine ⟨h4, h5, ?_⟩
    rw [h4, h5] at h2; linarith

theorem cyl_ln {A : R3 → Prop} (hA : NE A) : Cyl A → Ln A := fun ⟨w, hw, h⟩ =>
  hA.elim fun x hx => ⟨x, w, hw, h x hx⟩

theorem cyl_yes (κ : QuadricKind) (h : κ = ellipticCylinder ∨ κ = hyperbolicCylinder ∨
    κ = parabolicCylinder ∨ κ = crossingPlanes ∨ κ = parallelPlanes) : Cyl κ.std := by
  rcases h with rfl | rfl | rfl | rfl | rfl
  · exact ⟨![0, 0, 1], by rw [ne_zero_iff]; simp, fun x hx s => by simpa [std] using hx⟩
  · exact ⟨![0, 0, 1], by rw [ne_zero_iff]; simp, fun x hx s => by simpa [std] using hx⟩
  · exact ⟨![0, 1, 0], by rw [ne_zero_iff]; simp, fun x hx s => by simpa [std] using hx⟩
  · exact ⟨![0, 0, 1], by rw [ne_zero_iff]; simp, fun x hx s => by simpa [std] using hx⟩
  · exact ⟨![0, 0, 1], by rw [ne_zero_iff]; simp, fun x hx s => by simpa [std] using hx⟩

theorem cyl_no (κ : QuadricKind) (h : κ = ellipsoid ∨ κ = hyperboloidOneSheet ∨
    κ = hyperboloidTwoSheets ∨ κ = cone ∨ κ = ellipticParaboloid ∨ κ = hyperbolicParaboloid) :
    ¬ Cyl κ.std := by
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl
  · exact fun h => ln_no.2.1 (cyl_ln (ne_all _ (by simp)) h)
  · rintro ⟨w, hw, h⟩
    rw [ne_zero_iff] at hw; apply hw
    have h1 := h ![1, 0, 0] (by simp [std])
    have h2 := h ![0, 1, 0] (by simp [std])
    simp [std] at h1 h2
    obtain ⟨a1, a2, -⟩ := poly_zero (a := w 0 ^ 2 + w 1 ^ 2 - w 2 ^ 2) (b := 2 * w 0) (c := 0)
      (fun s => by linear_combination h1 s)
    obtain ⟨-, b2, -⟩ := poly_zero (a := w 0 ^ 2 + w 1 ^ 2 - w 2 ^ 2) (b := 2 * w 1) (c := 0)
      (fun s => by linear_combination h2 s)
    have a3 : w 0 = 0 := by linarith
    have b3 : w 1 = 0 := by linarith
    rw [a3, b3] at a1
    exact ⟨a3, b3, by nlinarith [sq_nonneg (w 2)]⟩
  · exact fun h => ln_no.2.2.1 (cyl_ln (ne_all _ (by simp)) h)
  · rintro ⟨w, hw, h⟩
    rw [ne_zero_iff] at hw; apply hw
    have h1 := h ![1, 0, 1] (by simp [std])
    have h2 := h ![-1, 0, 1] (by simp [std])
    simp [std] at h1 h2
    obtain ⟨a1, a2, -⟩ := poly_zero (a := w 0 ^ 2 + w 1 ^ 2 - w 2 ^ 2) (b := 2 * (w 0 - w 2)) (c := 0)
      (fun s => by linear_combination h1 s)
    obtain ⟨-, b2, -⟩ := poly_zero (a := w 0 ^ 2 + w 1 ^ 2 - w 2 ^ 2) (b := 2 * (-w 0 - w 2)) (c := 0)
      (fun s => by linear_combination h2 s)
    have a3 : w 0 = 0 := by linarith
    have b3 : w 2 = 0 := by linarith
    rw [a3, b3] at a1
    exact ⟨a3, by nlinarith [sq_nonneg (w 1)], b3⟩
  · exact fun h => ln_no.2.2.2 (cyl_ln (ne_all _ (by simp)) h)
  · rintro ⟨w, hw, h⟩
    rw [ne_zero_iff] at hw; apply hw
    have h1 := h ![0, 0, 0] (by simp [std])
    have h2 := h ![1, 0, 1] (by simp [std])
    simp [std] at h1 h2
    obtain ⟨a1, a2, -⟩ := poly_zero (a := w 0 ^ 2 - w 1 ^ 2) (b := -w 2) (c := 0)
      (fun s => by linear_combination -h1 s)
    obtain ⟨-, b2, -⟩ := poly_zero (a := w 0 ^ 2 - w 1 ^ 2) (b := 2 * w 0 - w 2) (c := 0)
      (fun s => by linear_combination -h2 s)
    have a3 : w 2 = 0 := by linarith
    have b3 : w 0 = 0 := by linarith
    rw [b3] at a1
    exact ⟨b3, by nlinarith [sq_nonneg (w 1)], a3⟩

theorem cen_yes (κ : QuadricKind) (h : κ = ellipsoid ∨ κ = hyperboloidOneSheet ∨
    κ = hyperboloidTwoSheets ∨ κ = cone ∨ κ = ellipticCylinder ∨ κ = hyperbolicCylinder ∨
    κ = crossingPlanes ∨ κ = parallelPlanes) : Cen κ.std := by
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    exact ⟨0, fun x hx => by simpa [std] using hx⟩

theorem cen_no : ¬ Cen ellipticParaboloid.std ∧ ¬ Cen hyperbolicParaboloid.std ∧
    ¬ Cen parabolicCylinder.std := by
  refine ⟨?_, ?_, ?_⟩ <;> rintro ⟨c, h⟩ <;> have h0 := h ![0, 0, 0] (by simp [std]) <;>
    have h1 := h ![1, 0, 1] (by simp [std]) <;> have h2 := h ![-1, 0, 1] (by simp [std]) <;>
    simp [std] at h0 h1 h2 <;> linarith

theorem cenIn_yes : CenIn cone.std ∧ CenIn crossingPlanes.std :=
  ⟨⟨0, by simp [std], fun x hx => by simpa [std] using hx⟩,
    ⟨0, by simp [std], fun x hx => by simpa [std] using hx⟩⟩

theorem cenIn_no (κ : QuadricKind) (h : κ = ellipsoid ∨ κ = hyperboloidOneSheet ∨
    κ = hyperboloidTwoSheets ∨ κ = ellipticCylinder ∨ κ = hyperbolicCylinder ∨
    κ = parallelPlanes) : ¬ CenIn κ.std := by
  rintro ⟨c, hc, h'⟩
  have h1 := h' (-c) (by rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> simpa [std] using hc)
  rcases h with rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [std, Pi.sub_apply, Pi.smul_apply,
    Pi.neg_apply, smul_eq_mul] at h1 hc <;> nlinarith

theorem pl_yes : Pl doublePlane.std ∧ Pl parallelPlanes.std := by
  have hi : ∀ a b : ℝ, a • (![0, 1, 0] : R3) + b • (![0, 0, 1] : R3) = 0 → a = 0 ∧ b = 0 := by
    intro a b h
    exact ⟨by simpa using congrFun h 1, by simpa using congrFun h 2⟩
  exact ⟨⟨0, _, _, hi, fun s t => by simp [std]⟩, ⟨![1, 0, 0], _, _, hi, fun s t => by simp [std]⟩⟩

/-- If all the lines contained in `A` are parallel to the third axis, `A` contains no plane. -/
theorem not_pl {A : R3 → Prop} (h : ∀ p w : R3, (∀ s : ℝ, A (p + s • w)) → w 0 = 0 ∧ w 1 = 0) : ¬ Pl A := by
  rintro ⟨p, u, v, hi, hs⟩
  obtain ⟨hu0, hu1⟩ := h p u fun s => by simpa using hs s 0
  obtain ⟨hv0, hv1⟩ := h p v fun s => by simpa using hs 0 s
  have h1 := hi (v 2) (-u 2) (by
    ext i; fin_cases i
    · simp [hu0, hv0]
    · simp [hu1, hv1]
    · simp; ring)
  have h2 := hi 1 0 (by
    ext i; fin_cases i
    · simp [hu0]
    · simp [hu1]
    · simpa using h1.2)
  exact one_ne_zero h2.1

theorem pl_no : ¬ Pl line.std ∧ ¬ Pl ellipticCylinder.std ∧ ¬ Pl hyperbolicCylinder.std := by
  refine ⟨not_pl ?_, not_pl ?_, not_pl ?_⟩ <;> intro p w h <;>
    simp only [std, Pi.add_apply, Pi.smul_apply, smul_eq_mul] at h
  · have h0 := h 0
    have h1 := h 1
    norm_num at h0 h1
    exact ⟨by linarith [h0.1, h1.1], by linarith [h0.2, h1.2]⟩
  · obtain ⟨h1, -, -⟩ := poly_zero (a := w 0 ^ 2 + w 1 ^ 2) (b := 2 * (p 0 * w 0 + p 1 * w 1))
      (c := p 0 ^ 2 + p 1 ^ 2 - 1) (fun s => by linear_combination h s)
    constructor <;> nlinarith [sq_nonneg (w 0), sq_nonneg (w 1)]
  · obtain ⟨h1, h2, h3⟩ := poly_zero (a := w 0 ^ 2 - w 1 ^ 2) (b := 2 * (p 0 * w 0 - p 1 * w 1))
      (c := p 0 ^ 2 - p 1 ^ 2 - 1) (fun s => by linear_combination h s)
    have h4 : w 0 ^ 2 = 0 := by
      have h2' : p 0 * w 0 - p 1 * w 1 = 0 := by linarith
      linear_combination (-(p 1 ^ 2)) * h1 - w 0 ^ 2 * h3 + (p 0 * w 0 + p 1 * w 1) * h2'
    rw [h4] at h1
    exact ⟨by simpa using h4, by simpa using h1⟩

theorem bd_yes : Bd ellipsoid.std ∧ Bd ellipticCylinder.std := by
  have h0 : (LinearMap.proj 0 : R3 →ₗ[ℝ] ℝ) ≠ 0 := fun h => by
    have := congrArg (fun f : R3 →ₗ[ℝ] ℝ => f ![1, 0, 0]) h
    simp at this
  refine ⟨⟨LinearMap.proj 0, h0, 1, fun x hx => ?_⟩, ⟨LinearMap.proj 0, h0, 1, fun x hx => ?_⟩⟩ <;>
    rw [← sq_le_one_iff_abs_le_one, LinearMap.proj_apply] <;> simp only [std] at hx <;>
    nlinarith [sq_nonneg (x 1), sq_nonneg (x 2)]

theorem bd_no : ¬ Bd hyperboloidTwoSheets.std ∧ ¬ Bd hyperbolicCylinder.std := by
  constructor
  · rintro ⟨l, hl, M, hM⟩
    have h1 := bounded_aux (α := (l ![1, 0, 0] + l ![0, 0, 1]) / 2)
      (β := (-l ![1, 0, 0] + l ![0, 0, 1]) / 2) (M := M) fun t ht => by
        have := hM ![(t - t⁻¹) / 2, 0, (t + t⁻¹) / 2] (by simp [std]; field_simp; ring)
        rw [linear_apply] at this
        convert this using 2; ring
    have h2 := bounded_aux (α := (l ![0, 1, 0] + l ![0, 0, 1]) / 2)
      (β := (-l ![0, 1, 0] + l ![0, 0, 1]) / 2) (M := M) fun t ht => by
        have := hM ![0, (t - t⁻¹) / 2, (t + t⁻¹) / 2] (by simp [std]; field_simp; ring)
        rw [linear_apply] at this
        convert this using 2; ring
    exact hl (linear_zero (by linarith [h1.1, h1.2]) (by linarith [h2.1, h2.2]) (by linarith [h1.1, h1.2]))
  · rintro ⟨l, hl, M, hM⟩
    have h1 := bounded_aux (α := (l ![1, 0, 0] + l ![0, 1, 0]) / 2)
      (β := (l ![1, 0, 0] - l ![0, 1, 0]) / 2) (M := M) fun t ht => by
        have := hM ![(t + t⁻¹) / 2, (t - t⁻¹) / 2, 0] (by simp [std]; field_simp; ring)
        rw [linear_apply] at this
        convert this using 2; ring
    have h10 : l ![1, 0, 0] = 0 := by linarith [h1.1, h1.2]
    have h2 := bounded_aux (α := l ![0, 0, 1]) (β := 0) (M := M) fun t ht => by
        have := hM ![1, 0, t] (by simp [std])
        rw [linear_apply, h10] at this
        convert this using 2; ring
    exact hl (linear_zero h10 (by linarith [h1.1, h1.2]) h2.1)

open Classical in
/-- The type read off from the truth values of the affine invariants. -/
noncomputable def decode (n m l p y c i b : Prop) : QuadricKind :=
  if ¬ n then empty
  else if m then (if ¬ l then point else if p then doublePlane else line)
  else if y then
    (if ¬ c then parabolicCylinder else if i then crossingPlanes
      else if p then parallelPlanes else if b then ellipticCylinder else hyperbolicCylinder)
  else if ¬ c then (if l then hyperbolicParaboloid else ellipticParaboloid)
  else if i then cone else if l then hyperboloidOneSheet
  else if b then ellipsoid else hyperboloidTwoSheets

/-- The type of a set, read off from its affine invariants. -/
noncomputable def code (A : R3 → Prop) : QuadricKind :=
  decode (NE A) (Mid A) (Ln A) (Pl A) (Cyl A) (Cen A) (CenIn A) (Bd A)

theorem code_std (κ : QuadricKind) : code κ.std = κ := by
  have hdl : Ln doublePlane.std := ⟨0, ![0, 1, 0], by rw [ne_zero_iff]; simp, fun s => by simp [std]⟩
  cases κ
  · simp [code, decode, ne_all ellipsoid, mid_no ellipsoid, cyl_no ellipsoid, cen_yes ellipsoid,
      cenIn_no ellipsoid, ln_no, bd_yes]
  · simp [code, decode, ne_all hyperboloidOneSheet, mid_no hyperboloidOneSheet, cyl_no hyperboloidOneSheet,
      cen_yes hyperboloidOneSheet, cenIn_no hyperboloidOneSheet, ln_yes]
  · simp [code, decode, ne_all hyperboloidTwoSheets, mid_no hyperboloidTwoSheets, cyl_no hyperboloidTwoSheets,
      cen_yes hyperboloidTwoSheets, cenIn_no hyperboloidTwoSheets, ln_no, bd_no]
  · simp [code, decode, ne_all cone, mid_no cone, cyl_no cone, cen_yes cone, cenIn_yes]
  · simp [code, decode, ne_all ellipticParaboloid, mid_no ellipticParaboloid, cyl_no ellipticParaboloid, cen_no,
      ln_no]
  · simp [code, decode, ne_all hyperbolicParaboloid, mid_no hyperbolicParaboloid, cyl_no hyperbolicParaboloid,
      cen_no, ln_yes]
  · simp [code, decode, ne_all ellipticCylinder, mid_no ellipticCylinder, cyl_yes ellipticCylinder,
      cen_yes ellipticCylinder, cenIn_no ellipticCylinder, pl_no, bd_yes]
  · simp [code, decode, ne_all hyperbolicCylinder, mid_no hyperbolicCylinder, cyl_yes hyperbolicCylinder,
      cen_yes hyperbolicCylinder, cenIn_no hyperbolicCylinder, pl_no, bd_no]
  · simp [code, decode, ne_all parabolicCylinder, mid_no parabolicCylinder, cyl_yes parabolicCylinder, cen_no]
  · simp [code, decode, ne_all point, mid_yes, ln_no]
  · simp [code, decode, ne_all line, mid_yes, ln_yes, pl_no]
  · simp [code, decode, ne_all crossingPlanes, mid_no crossingPlanes, cyl_yes crossingPlanes,
      cen_yes crossingPlanes, cenIn_yes]
  · simp [code, decode, ne_all parallelPlanes, mid_no parallelPlanes, cyl_yes parallelPlanes,
      cen_yes parallelPlanes, cenIn_no parallelPlanes, pl_yes]
  · simp [code, decode, ne_all doublePlane, mid_yes, hdl, pl_yes]
  · simp [code, decode, not_ne_empty]

/-- The affine normal forms of two different types are not affinely equivalent. -/
theorem std_unique {κ κ' : QuadricKind} (ψ : R3 ≃ᵃ[ℝ] R3) (h : ∀ x, κ.std x ↔ κ'.std (ψ x)) : κ = κ' := by
  have hs : ∀ x, κ'.std x ↔ κ.std (ψ.symm x) := fun x => by rw [h, ψ.apply_symm_apply]
  obtain ⟨n1, m1, l1, p1, y1, c1, i1, b1⟩ := transfer ψ h
  obtain ⟨n2, m2, l2, p2, y2, c2, i2, b2⟩ := transfer ψ.symm hs
  rw [← code_std κ, ← code_std κ']
  rw [code, code, propext (Iff.intro n1 n2), propext (Iff.intro m1 m2), propext (Iff.intro l1 l2),
    propext (Iff.intro p1 p2), propext (Iff.intro y1 y2), propext (Iff.intro c1 c2),
    propext (Iff.intro i1 i2), propext (Iff.intro b1 b2)]

/-! ### Conclusion -/

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P]
  [NormedAddTorsor V P]

/-- The set `S` has type `κ`: in some orthonormal frame it has a reduced equation of type `κ`. -/
def HasKind (S : Set P) (κ : QuadricKind) : Prop :=
  ∃ (O : P) (b : OrthonormalBasis (Fin 3) ℝ V) (F : ℝ → ℝ → ℝ → Prop), κ.Equation F ∧
    ∀ p, p ∈ S ↔ F (coord O b p 0) (coord O b p 1) (coord O b p 2)

/-- Rescaled coordinates are affine coordinates. -/
theorem exists_affine (O : P) (b : OrthonormalBasis (Fin 3) ℝ V) (k : Fin 3 → ℝ) (hk : ∀ i, k i ≠ 0) :
    ∃ φ : P ≃ᵃ[ℝ] R3, ∀ p i, φ p i = k i * coord O b p i :=
  ⟨(AffineEquiv.vaddConst ℝ O).symm.trans
    ((b.repr.toLinearEquiv.trans (WithLp.linearEquiv 2 ℝ (Fin 3 → ℝ))).trans
      (LinearEquiv.piCongrRight fun i => LinearEquiv.smulOfNeZero ℝ ℝ (k i) (hk i))).toAffineEquiv,
    fun _ _ => rfl⟩

/-- A set of type `κ` is the image of the normal form of type `κ` in affine coordinates. -/
theorem HasKind.exists_std {S : Set P} {κ : QuadricKind} (h : HasKind (V := V) S κ) :
    ∃ φ : P ≃ᵃ[ℝ] R3, ∀ p, p ∈ S ↔ κ.std (φ p) := by
  obtain ⟨O, b, F, hF, h⟩ := h
  have key : ∀ k : Fin 3 → ℝ, (∀ i, k i ≠ 0) →
      (∀ v : R3, F (v 0) (v 1) (v 2) ↔ κ.std fun i => k i * v i) →
      ∃ φ : P ≃ᵃ[ℝ] R3, ∀ p, p ∈ S ↔ κ.std (φ p) := by
    intro k hk hv
    obtain ⟨φ, hφ⟩ := exists_affine O b k hk
    refine ⟨φ, fun p => ?_⟩
    rw [h, hv (coord O b p), show φ p = fun i => k i * coord O b p i from funext (hφ p)]
  have k3 : ∀ {a b c : ℝ}, a ≠ 0 → b ≠ 0 → c ≠ 0 → ∀ i, (![a, b, c] : R3) i ≠ 0 := by
    intro a b c ha hb hc i; fin_cases i <;> assumption
  cases κ
  · obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := hF
    exact key ![a⁻¹, b⁻¹, c⁻¹] (k3 (by positivity) (by positivity) (by positivity)) fun v => by
      simp [std, mul_pow, div_eq_inv_mul]
  · obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := hF
    exact key ![a⁻¹, b⁻¹, c⁻¹] (k3 (by positivity) (by positivity) (by positivity)) fun v => by
      simp [std, mul_pow, div_eq_inv_mul]
  · obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := hF
    exact key ![a⁻¹, b⁻¹, c⁻¹] (k3 (by positivity) (by positivity) (by positivity)) fun v => by
      simp [std, mul_pow, div_eq_inv_mul]
  · obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := hF
    exact key ![a⁻¹, b⁻¹, c⁻¹] (k3 (by positivity) (by positivity) (by positivity)) fun v => by
      simp [std, mul_pow, div_eq_inv_mul]
  · obtain ⟨a, b, ha, hb, rfl⟩ := hF
    exact key ![a⁻¹, b⁻¹, 1] (k3 (by positivity) (by positivity) one_ne_zero) fun v => by
      simp [std, mul_pow, div_eq_inv_mul]
  · obtain ⟨a, b, ha, hb, rfl⟩ := hF
    exact key ![a⁻¹, b⁻¹, 1] (k3 (by positivity) (by positivity) one_ne_zero) fun v => by
      simp [std, mul_pow, div_eq_inv_mul]
  · obtain ⟨a, b, ha, hb, rfl⟩ := hF
    exact key ![a⁻¹, b⁻¹, 1] (k3 (by positivity) (by positivity) one_ne_zero) fun v => by
      simp [std, mul_pow, div_eq_inv_mul]
  · obtain ⟨a, b, ha, hb, rfl⟩ := hF
    exact key ![a⁻¹, b⁻¹, 1] (k3 (by positivity) (by positivity) one_ne_zero) fun v => by
      simp [std, mul_pow, div_eq_inv_mul]
  · obtain ⟨p, hp, rfl⟩ := hF
    exact key ![1, 1, 2 * p] (k3 one_ne_zero one_ne_zero (by positivity)) fun v => by simp [std]
  · obtain rfl := hF
    exact key ![1, 1, 1] (k3 one_ne_zero one_ne_zero one_ne_zero) fun v => by simp [std]
  · obtain rfl := hF
    exact key ![1, 1, 1] (k3 one_ne_zero one_ne_zero one_ne_zero) fun v => by simp [std]
  · obtain ⟨a, b, ha, hb, rfl⟩ := hF
    exact key ![a⁻¹, b⁻¹, 1] (k3 (by positivity) (by positivity) one_ne_zero) fun v => by
      simp [std, mul_pow, div_eq_inv_mul]
  · obtain ⟨a, ha, rfl⟩ := hF
    refine key ![a⁻¹, 1, 1] (k3 (by positivity) one_ne_zero one_ne_zero) fun v => ?_
    change v 0 ^ 2 = a ^ 2 ↔ (a⁻¹ * v 0) ^ 2 = 1
    rw [mul_pow, inv_pow, inv_mul_eq_iff_eq_mul₀ (by positivity), mul_one]
  · obtain rfl := hF
    exact key ![1, 1, 1] (k3 one_ne_zero one_ne_zero one_ne_zero) fun v => by simp [std]
  · obtain rfl := hF
    exact key ![1, 1, 1] (k3 one_ne_zero one_ne_zero one_ne_zero) fun v => by simp [std]

/-- **Entry 42, the type is an affine invariant.** If two sets correspond under an affine bijection of
the space and have reduced equations of types `κ` and `κ'`, possibly in different orthonormal frames,
then `κ = κ'`. In particular (with the identity) no set has two types. -/
theorem HasKind.unique_of_affineEquiv {S S' : Set P} {κ κ' : QuadricKind} (h : HasKind (V := V) S κ)
    (h' : HasKind (V := V) S' κ') (ψ : P ≃ᵃ[ℝ] P) (hS : ψ '' S = S') : κ = κ' := by
  obtain ⟨φ, hφ⟩ := h.exists_std
  obtain ⟨φ', hφ'⟩ := h'.exists_std
  refine std_unique ((φ.symm.trans ψ).trans φ') fun x => ?_
  have h1 : κ.std x ↔ φ.symm x ∈ S := by rw [hφ, φ.apply_symm_apply]
  have h2 : κ'.std (((φ.symm.trans ψ).trans φ') x) ↔ ψ (φ.symm x) ∈ S' := (hφ' _).symm
  rw [h1, h2, ← hS]
  exact (ψ.injective.mem_set_image).symm

/-- **Entry 42, quadric surfaces, with exclusive types.** The zero set of a polynomial function of degree
two on a three-dimensional Euclidean affine space has exactly one of the fifteen types of `QuadricKind`:
ellipsoid, hyperboloid of one or of two sheets, cone, elliptic or hyperbolic paraboloid, elliptic,
hyperbolic or parabolic cylinder, or one of the degenerate types (point, line, two crossing planes, two
parallel planes, one plane, empty). -/
theorem existsUnique_kind [FiniteDimensional ℝ V] (hV : finrank ℝ V = 3) {f : P → ℝ}
    (hf : IsQuadratic (V := V) f) : ∃! κ, HasKind (V := V) {p | f p = 0} κ := by
  refine existsUnique_of_exists_of_unique ?_ fun κ κ' h h' =>
    h.unique_of_affineEquiv h' (AffineEquiv.refl ℝ P) (Set.image_id _)
  obtain ⟨O, b, F, hF, h⟩ := classification_quadrics hV hf
  obtain ⟨κ, hκ⟩ := (reducedQuadric_iff F).1 hF
  exact ⟨κ, O, b, F, hκ, h⟩

end Undergrad.QuadricTypes
