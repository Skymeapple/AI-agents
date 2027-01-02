import Mathlib

/-! # Classification of the elements of `O(2, ℝ)` and `O(3, ℝ)` (entries 26 and 27) -/

open Matrix Real

namespace Undergrad.OrthogonalGroups

/-- The rotation matrix of angle `θ`. -/
noncomputable def rot (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ := !![cos θ, -sin θ; sin θ, cos θ]

/-- The matrix of the orthogonal reflection in the line of angle `θ / 2`. -/
noncomputable def refl (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ := !![cos θ, sin θ; sin θ, -cos θ]

theorem exists_angle {a c : ℝ} (h : a ^ 2 + c ^ 2 = 1) : ∃ θ, a = cos θ ∧ c = sin θ := by
  have hn : ‖(⟨a, c⟩ : ℂ)‖ = 1 := by
    rw [Complex.norm_def, Complex.normSq_mk, show a * a + c * c = 1 by nlinarith, sqrt_one]
  have h0 : (⟨a, c⟩ : ℂ) ≠ 0 := by intro h1; rw [h1] at hn; simp at hn
  refine ⟨Complex.arg ⟨a, c⟩, ?_, ?_⟩
  · rw [Complex.cos_arg h0, hn, div_one]
  · rw [Complex.sin_arg, hn, div_one]

theorem rot_mem (θ : ℝ) : rot θ ∈ orthogonalGroup (Fin 2) ℝ ∧ (rot θ).det = 1 := by
  have h := sin_sq_add_cos_sq θ
  constructor
  · rw [mem_orthogonalGroup_iff]
    ext i j
    fin_cases i <;> fin_cases j <;> simp [rot, Matrix.mul_apply, Fin.sum_univ_two, star_eq_conjTranspose] <;> nlinarith
  · simp [rot, det_fin_two]; nlinarith

theorem refl_mem (θ : ℝ) : refl θ ∈ orthogonalGroup (Fin 2) ℝ ∧ (refl θ).det = -1 := by
  have h := sin_sq_add_cos_sq θ
  constructor
  · rw [mem_orthogonalGroup_iff]
    ext i j
    fin_cases i <;> fin_cases j <;> simp [refl, Matrix.mul_apply, Fin.sum_univ_two, star_eq_conjTranspose] <;> nlinarith
  · simp [refl, det_fin_two]; nlinarith

theorem det_eq_or {n : Type*} [Fintype n] [DecidableEq n] {A : Matrix n n ℝ}
    (hA : A ∈ orthogonalGroup n ℝ) : A.det = 1 ∨ A.det = -1 := by
  have h := congrArg Matrix.det ((mem_orthogonalGroup_iff _ _).1 hA)
  rw [det_mul, det_transpose, det_one] at h
  exact mul_self_eq_one_iff.1 h

/-- **Entry 26, classification of `O(2, ℝ)`.** A real `2 × 2` matrix is orthogonal of determinant `1`
iff it is a rotation matrix, and orthogonal of determinant `-1` iff it is the matrix `refl θ` of a
reflection in a line (see `refl_apply`); every element of `O(2, ℝ)` is of exactly one of these two
kinds. -/
theorem classification_O2 (A : Matrix (Fin 2) (Fin 2) ℝ) :
    ((A ∈ orthogonalGroup (Fin 2) ℝ ∧ A.det = 1) ↔ ∃ θ, A = rot θ) ∧
    ((A ∈ orthogonalGroup (Fin 2) ℝ ∧ A.det = -1) ↔ ∃ θ, A = refl θ) ∧
    (A ∈ orthogonalGroup (Fin 2) ℝ → Xor (∃ θ, A = rot θ) (∃ θ, A = refl θ)) := by
  have key : A ∈ orthogonalGroup (Fin 2) ℝ → A 0 0 ^ 2 + A 1 0 ^ 2 = 1 ∧
      A 0 0 * A 0 1 + A 1 0 * A 1 1 = 0 := fun h => by
    have h1 := (mem_orthogonalGroup_iff' _ _).1 h
    have h2 := congrFun (congrFun h1 0) 0
    have h3 := congrFun (congrFun h1 0) 1
    simp [Matrix.mul_apply, Fin.sum_univ_two, star_eq_conjTranspose] at h2 h3
    exact ⟨by nlinarith, by linarith⟩
  have e1 : (A ∈ orthogonalGroup (Fin 2) ℝ ∧ A.det = 1) ↔ ∃ θ, A = rot θ := by
    constructor
    · rintro ⟨h, hd⟩
      obtain ⟨h1, h2⟩ := key h
      rw [det_fin_two] at hd
      obtain ⟨θ, hc, hs⟩ := exists_angle h1
      have h4 : A 1 1 = A 0 0 := by linear_combination (-A 1 1) * h1 + A 1 0 * h2 + A 0 0 * hd
      have h5 : A 0 1 = -A 1 0 := by linear_combination (-A 0 1) * h1 + A 0 0 * h2 - A 1 0 * hd
      refine ⟨θ, ?_⟩
      ext i j
      fin_cases i <;> fin_cases j <;> simp [rot, h4, h5, ← hc, ← hs]
    · rintro ⟨θ, rfl⟩; exact rot_mem θ
  have e2 : (A ∈ orthogonalGroup (Fin 2) ℝ ∧ A.det = -1) ↔ ∃ θ, A = refl θ := by
    constructor
    · rintro ⟨h, hd⟩
      obtain ⟨h1, h2⟩ := key h
      rw [det_fin_two] at hd
      obtain ⟨θ, hc, hs⟩ := exists_angle h1
      have h4 : A 1 1 = -A 0 0 := by linear_combination (-A 1 1) * h1 + A 1 0 * h2 + A 0 0 * hd
      have h5 : A 0 1 = A 1 0 := by linear_combination (-A 0 1) * h1 + A 0 0 * h2 - A 1 0 * hd
      refine ⟨θ, ?_⟩
      ext i j
      fin_cases i <;> fin_cases j <;> simp [refl, h4, h5, ← hc, ← hs]
    · rintro ⟨θ, rfl⟩; exact refl_mem θ
  refine ⟨e1, e2, fun h => ?_⟩
  rcases det_eq_or h with hd | hd
  · exact .inl ⟨e1.1 ⟨h, hd⟩, fun h' => by have := (e2.2 h').2; rw [hd] at this; norm_num at this⟩
  · exact .inr ⟨e2.1 ⟨h, hd⟩, fun h' => by have := (e1.2 h').2; rw [hd] at this; norm_num at this⟩

/-- **Entry 26.** `refl θ` fixes the unit vector of angle `θ / 2` and negates the orthogonal unit
vector: it is the orthogonal reflection in the line of angle `θ / 2`. -/
theorem refl_apply (θ : ℝ) :
    refl θ *ᵥ ![cos (θ / 2), sin (θ / 2)] = ![cos (θ / 2), sin (θ / 2)] ∧
    refl θ *ᵥ ![-sin (θ / 2), cos (θ / 2)] = -![-sin (θ / 2), cos (θ / 2)] := by
  have hc : cos θ = cos (θ / 2) ^ 2 - sin (θ / 2) ^ 2 := by
    rw [← cos_two_mul']; congr 1; ring
  have hs : sin θ = 2 * sin (θ / 2) * cos (θ / 2) := by
    rw [← sin_two_mul]; congr 1; ring
  have h := sin_sq_add_cos_sq (θ / 2)
  constructor <;> ext i <;> fin_cases i <;>
    simp [refl, Matrix.mulVec, dotProduct, Fin.sum_univ_two, hc, hs]
  · linear_combination cos (θ / 2) * h
  · linear_combination sin (θ / 2) * h
  · linear_combination sin (θ / 2) * h
  · linear_combination (-cos (θ / 2)) * h

/-- **Entry 26.** Rotations compose by adding angles and are equal iff the angles agree modulo
`2π`. -/
theorem rot_mul_rot (θ φ : ℝ) : rot θ * rot φ = rot (θ + φ) ∧
    (rot θ = rot φ ↔ (θ : Real.Angle) = φ) := by
  constructor
  · ext i j
    fin_cases i <;> fin_cases j <;>
      simp [rot, Matrix.mul_apply, Fin.sum_univ_two, cos_add, sin_add] <;> ring
  · constructor
    · intro h
      have h1 := congrFun (congrFun h 0) 0
      have h2 := congrFun (congrFun h 1) 0
      simp [rot] at h1 h2
      exact Real.Angle.cos_sin_inj h1 h2
    · intro h
      have h1 : cos θ = cos φ := by simpa using congrArg Real.Angle.cos h
      have h2 : sin θ = sin φ := by simpa using congrArg Real.Angle.sin h
      simp [rot, h1, h2]

/-- The normal form `diag(ε, rot θ)`. For `ε = 1` this is the rotation of angle `θ` about the first
coordinate axis, for `ε = -1` the same rotation followed by the reflection in the orthogonal plane. -/
noncomputable def normalForm (ε θ : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![ε, 0, 0; 0, cos θ, -sin θ; 0, sin θ, cos θ]

theorem exists_orthogonal_first_column {v : Fin 3 → ℝ} (hv : v ≠ 0) :
    ∃ P ∈ orthogonalGroup (Fin 3) ℝ, ∃ c : ℝ, c ≠ 0 ∧ ∀ i, P i 0 = c * v i := by
  let w : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 v
  have hw : w ≠ 0 := fun h => hv (congrArg WithLp.ofLp h)
  have hn : ‖w‖ ≠ 0 := norm_ne_zero_iff.2 hw
  let f : Fin 3 → EuclideanSpace ℝ (Fin 3) := fun _ => ‖w‖⁻¹ • w
  have hf : Orthonormal ℝ (({0} : Set (Fin 3)).restrict f) := by
    constructor
    · intro i
      change ‖‖w‖⁻¹ • w‖ = 1
      simp [norm_smul, hn]
    · intro i j hij
      exact absurd (Subsingleton.elim i j) hij
  obtain ⟨b, hb⟩ := hf.exists_orthonormalBasis_extension_of_card_eq (by simp)
  refine ⟨Matrix.of fun i j => b j i, ?_, ‖w‖⁻¹, inv_ne_zero hn, fun i => ?_⟩
  · rw [mem_orthogonalGroup_iff']
    ext i j
    have h1 := b.inner_eq_ite i j
    rw [PiLp.inner_apply] at h1
    simp [Matrix.mul_apply, star_eq_conjTranspose, Matrix.one_apply, ← h1, mul_comm]
  · rw [Matrix.of_apply, hb 0 rfl]; rfl

theorem exists_fixed_vector {A : Matrix (Fin 3) (Fin 3) ℝ} (hA : A ∈ orthogonalGroup (Fin 3) ℝ)
    (hd : A.det = 1) : ∃ v ≠ 0, A *ᵥ v = v := by
  have h1 : (A - 1).det = 0 := by
    have h2 : A - 1 = A * (1 - A)ᵀ := by
      have h3 := (mem_orthogonalGroup_iff _ _).1 hA
      rw [transpose_sub, transpose_one, mul_sub, mul_one, h3]
    have h4 : (1 - A).det = -(A - 1).det := by
      rw [← neg_sub A 1, det_neg]; simp; norm_num
    have h5 := congrArg Matrix.det h2
    rw [det_mul, hd, one_mul, det_transpose, h4] at h5
    linarith
  obtain ⟨v, hv, h⟩ := exists_mulVec_eq_zero_iff.2 h1
  refine ⟨v, hv, ?_⟩
  rw [sub_mulVec, one_mulVec] at h
  exact sub_eq_zero.1 h

theorem normal_form_of_det_one {A : Matrix (Fin 3) (Fin 3) ℝ} (hA : A ∈ orthogonalGroup (Fin 3) ℝ)
    (hd : A.det = 1) : ∃ P ∈ orthogonalGroup (Fin 3) ℝ, ∃ θ, A = P * normalForm 1 θ * Pᵀ := by
  obtain ⟨v, hv, hAv⟩ := exists_fixed_vector hA hd
  obtain ⟨P, hP, c, hc, hPv⟩ := exists_orthogonal_first_column hv
  have hP1 : P * Pᵀ = 1 := by
    exact (mem_orthogonalGroup_iff _ _).1 hP
  have hP2 : Pᵀ * P = 1 := by
    exact (mem_orthogonalGroup_iff' _ _).1 hP
  have hA1 : Aᵀ * A = 1 := by
    exact (mem_orthogonalGroup_iff' _ _).1 hA
  have hA2 : A * Aᵀ = 1 := by
    exact (mem_orthogonalGroup_iff _ _).1 hA
  set B := Pᵀ * A * P with hB
  have hBA : A = P * B * Pᵀ := by
    rw [hB]
    calc A = (P * Pᵀ) * A * (P * Pᵀ) := by rw [hP1, one_mul, mul_one]
      _ = _ := by simp only [Matrix.mul_assoc]
  have hB2 : B * Bᵀ = 1 := by
    calc B * Bᵀ = Pᵀ * (A * (P * Pᵀ) * Aᵀ) * P := by
          rw [hB]; simp only [transpose_mul, transpose_transpose, Matrix.mul_assoc]
      _ = 1 := by rw [hP1, mul_one, hA2, mul_one, hP2]
  have hBd : B.det = 1 := by
    have h1 := congrArg Matrix.det hP2
    rw [det_mul, det_one] at h1
    rw [hB, det_mul, det_mul, hd, mul_one, h1]
  have hcol : ∀ i, B i 0 = (1 : Matrix (Fin 3) (Fin 3) ℝ) i 0 := by
    have h1 : P.col 0 = c • v := by ext i; exact hPv i
    have h2 : A *ᵥ P.col 0 = P.col 0 := by rw [h1, mulVec_smul, hAv]
    intro i
    have h3 : (A * P).col 0 = P.col 0 := h2
    rw [hB, Matrix.mul_assoc, ← hP2, Matrix.mul_apply, Matrix.mul_apply]
    exact Finset.sum_congr rfl fun k _ => by rw [show (A * P) k 0 = P k 0 from congrFun h3 k]
  have h00 : B 0 0 = 1 := by simpa using hcol 0
  have h10 : B 1 0 = 0 := by simpa using hcol 1
  have h20 : B 2 0 = 0 := by simpa using hcol 2
  have e := fun i j => congrFun (congrFun hB2 i) j
  simp only [Matrix.mul_apply, Fin.sum_univ_three, transpose_apply] at e
  have e00 := e 0 0
  have e11 := e 1 1
  have e12 := e 1 2
  have e22 := e 2 2
  rw [h00] at e00
  rw [h10] at e11 e12
  rw [h20] at e22 e12
  simp at e00 e11 e12 e22
  have h01 : B 0 1 = 0 := by nlinarith [sq_nonneg (B 0 1), sq_nonneg (B 0 2)]
  have h02 : B 0 2 = 0 := by nlinarith [sq_nonneg (B 0 1), sq_nonneg (B 0 2)]
  rw [det_fin_three, h00, h10, h20, h01, h02] at hBd
  simp at hBd
  have h3 : B 1 2 = -B 2 1 := by
    linear_combination (-B 1 2) * e22 + B 2 2 * e12 - B 2 1 * hBd
  have h4 : B 1 1 = B 2 2 := by
    linear_combination (-B 1 1) * e22 + B 2 1 * e12 + B 2 2 * hBd
  obtain ⟨θ, hθ1, hθ2⟩ := exists_angle (a := B 2 2) (c := B 2 1) (by linarith)
  refine ⟨P, hP, θ, ?_⟩
  have : B = normalForm 1 θ := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [normalForm, h00, h10, h20, h01, h02, h3, h4, ← hθ1, ← hθ2]
  rw [← this]; exact hBA

/-- **Entry 27, classification of `O(3, ℝ)`.** Every orthogonal `3 × 3` matrix `A` is conjugate, by a
rotation `P ∈ SO(3)`, to `diag(det A, rot θ)`, where `det A = ±1`. So for `det A = 1` it is the rotation
of some angle `θ` about the axis spanned by the first column of `P`, and for `det A = -1` it is such a
rotation composed with the reflection in the plane orthogonal to the axis (a reflection for `θ = 0`,
the central symmetry for `θ = π`). -/
theorem classification_O3 {A : Matrix (Fin 3) (Fin 3) ℝ} (hA : A ∈ orthogonalGroup (Fin 3) ℝ) :
    (A.det = 1 ∨ A.det = -1) ∧ ∃ P ∈ specialOrthogonalGroup (Fin 3) ℝ, ∃ θ,
      A = P * normalForm A.det θ * Pᵀ := by
  refine ⟨det_eq_or hA, ?_⟩
  suffices h : ∃ P ∈ orthogonalGroup (Fin 3) ℝ, ∃ θ, A = P * normalForm A.det θ * Pᵀ by
    obtain ⟨P, hP, θ, h⟩ := h
    rcases det_eq_or hP with hd | hd
    · exact ⟨P, mem_specialOrthogonalGroup_iff.2 ⟨hP, hd⟩, θ, h⟩
    · refine ⟨-P, mem_specialOrthogonalGroup_iff.2 ⟨?_, ?_⟩, θ, ?_⟩
      · rw [mem_orthogonalGroup_iff] at hP ⊢
        rw [transpose_neg, neg_mul_neg, hP]
      · rw [det_neg, hd]; simp; norm_num
      · rw [transpose_neg, neg_mul, neg_mul_neg]; exact h
  rcases det_eq_or hA with hd | hd
  · rw [hd]; exact normal_form_of_det_one hA hd
  · have h1 : -A ∈ orthogonalGroup (Fin 3) ℝ := by
      rw [mem_orthogonalGroup_iff] at hA ⊢
      rw [transpose_neg, neg_mul_neg, hA]
    have h2 : (-A).det = 1 := by rw [det_neg, hd]; simp; norm_num
    obtain ⟨P, hP, θ, h⟩ := normal_form_of_det_one h1 h2
    refine ⟨P, hP, θ + π, ?_⟩
    have h3 : normalForm A.det (θ + π) = -normalForm 1 θ := by
      rw [hd]
      ext i j
      fin_cases i <;> fin_cases j <;> simp [normalForm, cos_add_pi, sin_add_pi]
    rw [h3, mul_neg, neg_mul, ← h, neg_neg]

/-- **Entry 27, the angle is read on the trace.** If `A` is orthogonally conjugate to `diag(ε, rot θ)` then
`trace A = ε + 2 cos θ`; with `classification_O3`, `trace A = det A + 2 cos θ`. -/
theorem trace_eq {P : Matrix (Fin 3) (Fin 3) ℝ} (hP : P ∈ orthogonalGroup (Fin 3) ℝ) (ε θ : ℝ) :
    (P * normalForm ε θ * Pᵀ).trace = ε + 2 * cos θ := by
  rw [trace_mul_comm, ← Matrix.mul_assoc, (mem_orthogonalGroup_iff' _ _).1 hP, one_mul]
  simp [normalForm, trace_fin_three]; ring

/-- **Entry 27.** Conversely all these normal forms are orthogonal, with determinant `ε`. -/
theorem normalForm_mem {ε : ℝ} (hε : ε = 1 ∨ ε = -1) (θ : ℝ) :
    normalForm ε θ ∈ orthogonalGroup (Fin 3) ℝ ∧ (normalForm ε θ).det = ε := by
  have h := sin_sq_add_cos_sq θ
  constructor
  · rw [mem_orthogonalGroup_iff]
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [normalForm, Matrix.mul_apply, Fin.sum_univ_three, star_eq_conjTranspose] <;>
      first | nlinarith | (rcases hε with rfl | rfl <;> norm_num)
  · simp [normalForm, det_fin_three]; linear_combination ε * h

end Undergrad.OrthogonalGroups
