import Defs

namespace Emergence

open Finset

variable {n : ℕ}

theorem transMatrix_mul (f g : Fin n → Fin n) :
    transMatrix f * transMatrix g = transMatrix (g ∘ f) := by
  ext x z
  simp only [Matrix.mul_apply, transMatrix]
  rw [Finset.sum_eq_single (f x)]
  · simp
  · intro b _ hb; simp [Ne.symm hb]
  · simp

theorem transMatrix_id : transMatrix (id : Fin n → Fin n) = 1 := by
  ext x y
  simp [transMatrix, Matrix.one_apply]

/-- Rank deficiency of the transition matrix is the same as `f` not being a bijection. -/
theorem clearEmergent_iff (f : Fin n → Fin n) :
    ClearEmergent f ↔ ¬ Function.Bijective f := by
  unfold ClearEmergent
  constructor
  · intro h hb
    obtain ⟨g, hgf, hfg⟩ := Function.bijective_iff_has_inverse.mp hb
    have h1 : transMatrix f * transMatrix g = 1 := by
      rw [transMatrix_mul, ← transMatrix_id]; congr 1; exact funext hgf
    have h2 : transMatrix g * transMatrix f = 1 := mul_eq_one_comm.mp h1
    have hu : IsUnit (transMatrix f) := ⟨⟨_, _, h1, h2⟩, rfl⟩
    have := Matrix.rank_of_isUnit _ hu
    simp at this
    omega
  · intro hb
    have hs : ¬ Function.Surjective f := fun hs =>
      hb ⟨Finite.injective_iff_surjective.mpr hs, hs⟩
    simp only [Function.Surjective, not_forall, not_exists] at hs
    obtain ⟨y₀, hy₀⟩ := hs
    let w : Fin n → ℚ := fun y => if y = y₀ then 0 else 1
    have hfac : transMatrix f = transMatrix f * Matrix.diagonal w := by
      ext x y
      simp only [Matrix.mul_diagonal, transMatrix, w]
      by_cases hy : y = y₀
      · subst hy; simp [hy₀ x]
      · simp [hy]
    rw [hfac]
    refine lt_of_le_of_lt (Matrix.rank_mul_le_right _ _) ?_
    rw [Matrix.rank_diagonal]
    have : Fintype.card {i // w i ≠ 0} < Fintype.card (Fin n) := by
      apply Fintype.card_subtype_lt (x := y₀)
      simp [w]
    simpa using this

theorem card_bijective (n : ℕ) :
    #(univ.filter fun f : Fin n → Fin n => Function.Bijective f) = n.factorial := by
  classical
  rw [← Fintype.card_subtype]
  have e : {f : Fin n → Fin n // Function.Bijective f} ≃ Equiv.Perm (Fin n) :=
    { toFun := fun f => Equiv.ofBijective f.1 f.2
      invFun := fun e => ⟨e, e.bijective⟩
      left_inv := fun f => by ext; simp
      right_inv := fun e => by ext; simp }
  rw [Fintype.card_congr e, Fintype.card_perm, Fintype.card_fin]

theorem clearCount_proof : ClearCountStatement := by
  classical
  intro n
  unfold count
  have h := Finset.card_filter_add_card_filter_not
    (s := (univ : Finset (Fin n → Fin n))) (p := fun f => Function.Bijective f)
  rw [card_bijective] at h
  have hc : (univ : Finset (Fin n → Fin n)).card = n ^ n := by simp
  rw [hc] at h
  have : (univ.filter ClearEmergent : Finset (Fin n → Fin n)) =
      univ.filter fun f => ¬ Function.Bijective f := by
    ext f; simp [clearEmergent_iff]
  rw [this]
  omega

end Emergence
