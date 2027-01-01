import Mathlib

/-! # Resistor networks (55) -/

namespace Discipline.Resistors

open Finset

variable {V : Type*} [Fintype V]

/-- A resistor network: a graph whose edges carry positive conductances (`0` where there is no edge). -/
structure Network (V : Type*) where
  G : SimpleGraph V
  c : V → V → ℝ
  symm : ∀ x y, c x y = c y x
  pos : ∀ x y, G.Adj x y → 0 < c x y
  zero : ∀ x y, ¬ G.Adj x y → c x y = 0

variable (N : Network V) (B : Set V) (g : V → ℝ)

/-- Kirchhoff's laws for the potential `v` and the currents `i x y` from `x` to `y`, when the potential is
held at `g` on the boundary nodes `B`. The voltage law is built in, since voltages are differences of a
potential. -/
structure Network.Kirchhoff (v : V → ℝ) (i : V → V → ℝ) : Prop where
  boundary : ∀ x ∈ B, v x = g x
  ohm : ∀ x y, i x y = N.c x y * (v x - v y)
  current : ∀ x ∉ B, ∑ y, i x y = 0

/-- The dissipated power of a potential: the sum over the edges of `c (v x - v y)²` (each edge occurs twice
in the double sum). -/
noncomputable def Network.power (v : V → ℝ) : ℝ := (∑ x, ∑ y, N.c x y * (v x - v y) ^ 2) / 2

variable {N B g}

theorem Network.c_nonneg (x y : V) : 0 ≤ N.c x y := by
  by_cases h : N.G.Adj x y
  · exact (N.pos x y h).le
  · exact (N.zero x y h).ge

/-- Summation by parts. -/
theorem parts (v h : V → ℝ) : ∑ x, ∑ y, N.c x y * ((v x - v y) * (h x - h y)) =
    2 * ∑ x, h x * ∑ y, N.c x y * (v x - v y) := by
  have h1 : ∑ x, ∑ y, N.c x y * ((v x - v y) * h y) = -∑ x, ∑ y, N.c x y * ((v x - v y) * h x) := by
    rw [sum_comm, ← sum_neg_distrib]
    refine sum_congr rfl fun x _ => ?_
    rw [← sum_neg_distrib]
    exact sum_congr rfl fun y _ => by rw [N.symm y x]; ring
  have h2 : ∑ x, h x * ∑ y, N.c x y * (v x - v y) = ∑ x, ∑ y, N.c x y * ((v x - v y) * h x) :=
    sum_congr rfl fun x _ => by rw [mul_sum]; exact sum_congr rfl fun y _ => by ring
  have h3 : ∑ x, ∑ y, N.c x y * ((v x - v y) * (h x - h y)) =
      ∑ x, ∑ y, N.c x y * ((v x - v y) * h x) - ∑ x, ∑ y, N.c x y * ((v x - v y) * h y) := by
    simp_rw [← sum_sub_distrib]
    exact sum_congr rfl fun x _ => sum_congr rfl fun y _ => by ring
  rw [h3, h2, h1]; ring

theorem power_nonneg (v : V → ℝ) : 0 ≤ N.power v :=
  div_nonneg (sum_nonneg fun x _ => sum_nonneg fun y _ => mul_nonneg (N.c_nonneg x y) (sq_nonneg _))
    zero_le_two

/-- On a connected network, zero power means a constant potential. -/
theorem const_of_power (hG : N.G.Connected) {v : V → ℝ} (h : N.power v = 0) (x y : V) : v x = v y := by
  have h0 : ∑ x, ∑ y, N.c x y * (v x - v y) ^ 2 = 0 := by
    unfold Network.power at h; linarith
  have hnn : ∀ x y, 0 ≤ N.c x y * (v x - v y) ^ 2 := fun x y =>
    mul_nonneg (N.c_nonneg x y) (sq_nonneg _)
  rw [sum_eq_zero_iff_of_nonneg fun x _ => sum_nonneg fun y _ => hnn x y] at h0
  have hadj : ∀ x y, N.G.Adj x y → v x = v y := fun x y hxy => by
    have h1 := (sum_eq_zero_iff_of_nonneg fun y _ => hnn x y).1 (h0 x (mem_univ _)) y (mem_univ _)
    have h2 := (mul_eq_zero.1 h1).resolve_left (N.pos x y hxy).ne'
    exact sub_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 h2)
  obtain ⟨p⟩ := hG.preconnected x y
  induction p with
  | nil => rfl
  | cons h _ ih => exact (hadj _ _ h).trans ih

/-- Changing a solution `v` by an `h` that vanishes on the boundary adds the power of `h`. -/
theorem power_add {v h : V → ℝ} (hv : ∀ x ∉ B, ∑ y, N.c x y * (v x - v y) = 0)
    (hh : ∀ x ∈ B, h x = 0) : N.power (v + h) = N.power v + N.power h := by
  have h1 : ∑ x, h x * ∑ y, N.c x y * (v x - v y) = 0 := sum_eq_zero fun x _ => by
    by_cases hx : x ∈ B
    · rw [hh x hx, zero_mul]
    · rw [hv x hx, mul_zero]
  have h2 := parts (N := N) v h
  rw [h1, mul_zero] at h2
  have h3 : ∑ x, ∑ y, N.c x y * ((v + h) x - (v + h) y) ^ 2 =
      ∑ x, ∑ y, N.c x y * (v x - v y) ^ 2 + ∑ x, ∑ y, N.c x y * (h x - h y) ^ 2 +
        2 * ∑ x, ∑ y, N.c x y * ((v x - v y) * (h x - h y)) := by
    simp_rw [mul_sum, ← sum_add_distrib]
    exact sum_congr rfl fun x _ => sum_congr rfl fun y _ => by simp only [Pi.add_apply]; ring
  unfold Network.power
  rw [h3, h2]; ring

/-- Entry 55, **resistor networks**: on a finite connected network whose potential is prescribed on a
nonempty set `B` of nodes, Kirchhoff's laws have exactly one solution. -/
theorem kirchhoff_unique (hG : N.G.Connected) (hB : B.Nonempty) (g : V → ℝ) :
    ∃! s : (V → ℝ) × (V → V → ℝ), N.Kirchhoff B g s.1 s.2 := by
  classical
  let T : (V → ℝ) →ₗ[ℝ] (V → ℝ) :=
    { toFun := fun v x => if x ∈ B then v x else ∑ y, N.c x y * (v x - v y)
      map_add' := fun v w => by
        funext x
        by_cases hx : x ∈ B
        · simp [hx]
        · simp only [hx, if_false, Pi.add_apply, ← sum_add_distrib]
          exact sum_congr rfl fun y _ => by ring
      map_smul' := fun a v => by
        funext x
        by_cases hx : x ∈ B
        · simp [hx]
        · simp only [hx, if_false, Pi.smul_apply, smul_eq_mul, RingHom.id_apply, mul_sum]
          exact sum_congr rfl fun y _ => by ring }
  have hT1 : ∀ v, ∀ x ∈ B, T v x = v x := fun v x hx => if_pos hx
  have hT2 : ∀ v, ∀ x ∉ B, T v x = ∑ y, N.c x y * (v x - v y) := fun v x hx => if_neg hx
  have hinj : Function.Injective T := by
    rw [← LinearMap.ker_eq_bot, LinearMap.ker_eq_bot']
    intro v hv
    have h1 : ∀ x ∈ B, v x = 0 := fun x hx => by rw [← hT1 v x hx, hv]; rfl
    have h2 : ∀ x ∉ B, ∑ y, N.c x y * (v x - v y) = 0 := fun x hx => by rw [← hT2 v x hx, hv]; rfl
    have h3 : N.power v = 0 := by
      have := power_add (N := N) (h := -v) h2 fun x hx => by simp [h1 x hx]
      have h4 : N.power (-v) = N.power v := by
        unfold Network.power; congr 1
        exact sum_congr rfl fun x _ => sum_congr rfl fun y _ => by simp only [Pi.neg_apply]; ring
      rw [add_neg_cancel, h4] at this
      have h5 : N.power 0 = 0 := by simp [Network.power]
      linarith
    obtain ⟨b, hb⟩ := hB
    funext x
    rw [const_of_power hG h3 x b, h1 b hb]; rfl
  obtain ⟨v, hv⟩ := LinearMap.injective_iff_surjective.1 hinj fun x => if x ∈ B then g x else 0
  refine ⟨(v, fun x y => N.c x y * (v x - v y)), ⟨fun x hx => ?_, fun _ _ => rfl, fun x hx => ?_⟩, ?_⟩
  · have := congrFun hv x
    rwa [hT1 v x hx, if_pos hx] at this
  · have := congrFun hv x
    rwa [hT2 v x hx, if_neg hx] at this
  · rintro ⟨v', i'⟩ ⟨h1, h2, h3⟩
    simp only at h1 h2 h3
    have hvv : v' = v := hinj (by
      rw [hv]
      funext x
      by_cases hx : x ∈ B
      · rw [hT1 _ x hx, if_pos hx, h1 x hx]
      · rw [hT2 _ x hx, if_neg hx, ← h3 x hx]
        exact sum_congr rfl fun y _ => (h2 x y).symm)
    subst hvv
    exact Prod.ext rfl (funext fun x => funext fun y => h2 x y)

/-- Entry 55, **least power**: among all potentials with the given boundary values, the solution of
Kirchhoff's laws dissipates the least power, and it is the only minimiser. -/
theorem least_power (hG : N.G.Connected) (hB : B.Nonempty) {v : V → ℝ} {i : V → V → ℝ}
    (h : N.Kirchhoff B g v i) {u : V → ℝ} (hu : ∀ x ∈ B, u x = g x) :
    N.power v ≤ N.power u ∧ (N.power u = N.power v → u = v) := by
  have h1 : ∀ x ∉ B, ∑ y, N.c x y * (v x - v y) = 0 := fun x hx => by
    rw [← h.current x hx]; exact sum_congr rfl fun y _ => (h.ohm x y).symm
  have h2 : ∀ x ∈ B, (u - v) x = 0 := fun x hx => by
    rw [Pi.sub_apply, hu x hx, h.boundary x hx, sub_self]
  have h3 := power_add h1 h2
  rw [add_sub_cancel] at h3
  refine ⟨by rw [h3]; exact le_add_of_nonneg_right (power_nonneg _), fun he => ?_⟩
  obtain ⟨b, hb⟩ := hB
  funext x
  have h4 := const_of_power hG (show N.power (u - v) = 0 by linarith) x b
  rw [h2 b hb] at h4
  exact sub_eq_zero.1 h4

end Discipline.Resistors
