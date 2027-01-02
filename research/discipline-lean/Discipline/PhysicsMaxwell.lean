import Discipline.PhysicsFields

/-! # Maxwell's equations: wave equation in vacuum, conservation of charge -/

namespace Discipline.Maxwell

open Discipline.Fields

/-- Space-time `ℝ × ℝ³`, points are `(t, x)`. -/
abbrev ST := ℝ × (Fin 3 → ℝ)

/-- The time derivative `∂f/∂t`. -/
noncomputable abbrev dt (f : ST → ℝ) : ST → ℝ := D (1, 0) f

/-- The space derivative `∂f/∂x_i`. -/
noncomputable abbrev dx (i : Fin 3) (f : ST → ℝ) : ST → ℝ := D (0, Pi.single i 1) f

/-- Divergence (in space) of a time dependent vector field given by its components. -/
noncomputable def div (F : Fin 3 → ST → ℝ) (p : ST) : ℝ := dx 0 (F 0) p + dx 1 (F 1) p + dx 2 (F 2) p

/-- Curl (in space) of a time dependent vector field given by its components. -/
noncomputable def curl (F : Fin 3 → ST → ℝ) : Fin 3 → ST → ℝ :=
  ![fun p => dx 1 (F 2) p - dx 2 (F 1) p, fun p => dx 2 (F 0) p - dx 0 (F 2) p,
    fun p => dx 0 (F 1) p - dx 1 (F 0) p]

/-- Laplacian in space. -/
noncomputable def laplacian (f : ST → ℝ) (p : ST) : ℝ :=
  dx 0 (dx 0 f) p + dx 1 (dx 1 f) p + dx 2 (dx 2 f) p

/-- Maxwell's equations with charge density `ρ` and current density `J` (SI units). -/
structure Maxwell (ε₀ μ₀ : ℝ) (ρ : ST → ℝ) (J E B : Fin 3 → ST → ℝ) : Prop where
  gauss : ∀ p, div E p = ρ p / ε₀
  gaussB : ∀ p, div B p = 0
  faraday : ∀ i p, curl E i p = -dt (B i) p
  ampere : ∀ i p, curl B i p = μ₀ * J i p + μ₀ * ε₀ * dt (E i) p

/-- The identity `curl (curl F) = grad (div F) - Δ F`. -/
theorem curl_curl {F : Fin 3 → ST → ℝ} (hF : ∀ i, ContDiff ℝ 2 (F i)) (i : Fin 3) (p : ST) :
    curl (curl F) i p = dx i (div F) p - laplacian (F i) p := by
  have hd : ∀ i j, Differentiable ℝ (dx i (F j)) := fun i j => differentiable_D (hF j) _
  have hdiv : dx i (div F) p = dx i (dx 0 (F 0)) p + dx i (dx 1 (F 1)) p + dx i (dx 2 (F 2)) p := by
    have e : div F = fun p => dx 0 (F 0) p + dx 1 (F 1) p + dx 2 (F 2) p := rfl
    rw [e, dx, D_add3 (hd 0 0) (hd 1 1) (hd 2 2)]
  have hc : ∀ (k i j : Fin 3) (a b : Fin 3), dx k (fun p => dx i (F a) p - dx j (F b) p) =
      fun p => dx k (dx i (F a)) p - dx k (dx j (F b)) p := fun k i j a b => D_sub (hd i a) (hd j b) _
  have hs : ∀ (a i j : Fin 3), dx i (dx j (F a)) p = dx j (dx i (F a)) p := fun a i j =>
    congrFun (D_comm (hF a) _ _) p
  rw [hdiv]
  fin_cases i
  · simp only [curl, laplacian, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, Fin.zero_eta,
      hc]
    rw [hs 1 1 0, hs 2 2 0]; ring
  · simp only [curl, laplacian, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, Fin.mk_one,
      hc]
    rw [hs 0 0 1, hs 2 2 1]; ring
  · simp only [curl, laplacian, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, Fin.reduceFinMk,
      hc]
    rw [hs 0 0 2, hs 1 1 2]; ring

/-- Time derivative and curl commute. -/
theorem curl_dt {F : Fin 3 → ST → ℝ} (hF : ∀ i, ContDiff ℝ 2 (F i)) (i : Fin 3) (p : ST) :
    curl (fun j => dt (F j)) i p = dt (curl F i) p := by
  have hd : ∀ i j, Differentiable ℝ (dx i (F j)) := fun i j => differentiable_D (hF j) _
  have hs : ∀ (a i : Fin 3), dx i (dt (F a)) p = dt (dx i (F a)) p := fun a i =>
    congrFun (D_comm (hF a) _ _) p
  have hc : ∀ (i j a b : Fin 3), dt (fun p => dx i (F a) p - dx j (F b) p) =
      fun p => dt (dx i (F a)) p - dt (dx j (F b)) p := fun i j a b => D_sub (hd i a) (hd j b) _
  fin_cases i <;> simp [curl, hs, hc]

theorem curl_const_mul {F : Fin 3 → ST → ℝ} (hF : ∀ i, Differentiable ℝ (F i)) (c : ℝ) (i : Fin 3)
    (p : ST) : curl (fun j q => c * F j q) i p = c * curl F i p := by
  have h : ∀ i j, dx i (fun q => c * F j q) = fun q => c * dx i (F j) q := fun i j =>
    D_const_mul (hF j) c _
  fin_cases i <;> simp [curl, h] <;> ring

/-- Entry 13, **wave equation from Maxwell's equations in vacuum**: if `E` and `B` are `C²` and solve
Maxwell's equations without charges and currents, then every component of `E` and of `B` satisfies
`∂²f/∂t² = c² Δf` with `c² = 1 / (μ₀ ε₀)`. -/
theorem wave_equation {ε₀ μ₀ : ℝ} (hε : 0 < ε₀) (hμ : 0 < μ₀) {E B : Fin 3 → ST → ℝ}
    (hE : ∀ i, ContDiff ℝ 2 (E i)) (hB : ∀ i, ContDiff ℝ 2 (B i))
    (h : Maxwell ε₀ μ₀ (fun _ => 0) (fun _ _ => 0) E B) (i : Fin 3) (p : ST) :
    dt (dt (E i)) p = 1 / (μ₀ * ε₀) * laplacian (E i) p ∧
      dt (dt (B i)) p = 1 / (μ₀ * ε₀) * laplacian (B i) p := by
  have hE1 : ∀ i, Differentiable ℝ (E i) := fun i => (hE i).differentiable (by norm_num)
  have hB1 : ∀ i, Differentiable ℝ (B i) := fun i => (hB i).differentiable (by norm_num)
  have hdE : div E = fun _ => 0 := funext fun p => by simpa using h.gauss p
  have hdB : div B = fun _ => 0 := funext h.gaussB
  have cE : curl E = fun j q => -1 * dt (B j) q := by
    funext j q; rw [h.faraday]; ring
  have cB : curl B = fun j q => μ₀ * ε₀ * dt (E j) q := by
    funext j q; rw [h.ampere]; ring
  constructor
  · have h1 := curl_curl hE i p
    rw [cE, curl_const_mul (fun j => differentiable_D (hB j) _), curl_dt hB, hdE, cB, dt,
      D_const_mul (differentiable_D (hE i) _)] at h1
    simp only [dx, D_zero] at h1
    field_simp
    linarith
  · have h1 := curl_curl hB i p
    rw [cB, curl_const_mul (fun j => differentiable_D (hE j) _), curl_dt hE, hdB, cE, dt,
      D_const_mul (differentiable_D (hB i) _)] at h1
    simp only [dx, D_zero] at h1
    field_simp
    linarith

/-- The divergence of a curl vanishes. -/
theorem div_curl {F : Fin 3 → ST → ℝ} (hF : ∀ i, ContDiff ℝ 2 (F i)) (p : ST) :
    div (curl F) p = 0 := by
  have hd : ∀ i j, Differentiable ℝ (dx i (F j)) := fun i j => differentiable_D (hF j) _
  have hc : ∀ (k i j : Fin 3) (a b : Fin 3), dx k (fun p => dx i (F a) p - dx j (F b) p) =
      fun p => dx k (dx i (F a)) p - dx k (dx j (F b)) p := fun k i j a b => D_sub (hd i a) (hd j b) _
  have hs : ∀ (a i j : Fin 3), dx i (dx j (F a)) p = dx j (dx i (F a)) p := fun a i j =>
    congrFun (D_comm (hF a) _ _) p
  simp only [div, curl, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, hc]
  rw [hs 2 0 1, hs 1 0 2, hs 0 1 2]; ring

/-- Entry 13, **conservation of charge**: if `E` and `B` are `C²` and solve Maxwell's equations with
sources `ρ` and `J`, then `∂ρ/∂t + div J = 0`. -/
theorem charge_conservation {ε₀ μ₀ : ℝ} (hε : 0 < ε₀) (hμ : 0 < μ₀) {ρ : ST → ℝ}
    {J E B : Fin 3 → ST → ℝ} (hE : ∀ i, ContDiff ℝ 2 (E i)) (hB : ∀ i, ContDiff ℝ 2 (B i))
    (h : Maxwell ε₀ μ₀ ρ J E B) (p : ST) : dt ρ p + div J p = 0 := by
  have hdE : ∀ i j, Differentiable ℝ (dx i (E j)) := fun i j => differentiable_D (hE j) _
  have hdB : ∀ i j, Differentiable ℝ (dx i (B j)) := fun i j => differentiable_D (hB j) _
  have hcB : ∀ j, Differentiable ℝ (curl B j) := fun j => by
    fin_cases j
    exacts [(hdB 1 2).sub (hdB 2 1), (hdB 2 0).sub (hdB 0 2), (hdB 0 1).sub (hdB 1 0)]
  have hρ : ρ = fun q => ε₀ * (dx 0 (E 0) q + dx 1 (E 1) q + dx 2 (E 2) q) := by
    funext q
    have := h.gauss q
    rw [div] at this; rw [this]; field_simp
  have hJ : J = fun j q => 1 / μ₀ * curl B j q - ε₀ * dt (E j) q := by
    funext j q; rw [h.ampere]; field_simp; ring
  have hdJ : ∀ j, dx j (J j) p = 1 / μ₀ * dx j (curl B j) p - ε₀ * dt (dx j (E j)) p := fun j => by
    rw [hJ, dx, D_sub ((hcB j).const_mul _) ((differentiable_D (hE j) _).const_mul _),
      D_const_mul (hcB j), D_const_mul (differentiable_D (hE j) _), D_comm (hE j)]
  have h0 := div_curl hB p
  rw [hρ, dt, D_const_mul (((hdE 0 0).fun_add (hdE 1 1)).fun_add (hdE 2 2)),
    D_add3 (hdE 0 0) (hdE 1 1) (hdE 2 2), div, hdJ, hdJ, hdJ]
  rw [div] at h0
  linear_combination 1 / μ₀ * h0

end Discipline.Maxwell
