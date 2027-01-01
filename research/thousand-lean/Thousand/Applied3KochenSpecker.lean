import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Symmetric
import Mathlib.Data.Matrix.Mul
import Mathlib.Tactic

/-! # The Kochen–Specker theorem

A finite set of integer vectors in dimension three has no valuation (`ks_integer`, a short case distinction that was found by a
computer search); this carries over to all real and complex inner product spaces of dimension at least three. -/

namespace Thousand.KochenSpecker

/-- Exactly one of three statements is true. -/
structure ExactlyOne (a b c : Prop) : Prop where
  n12 : a → ¬ b
  n13 : a → ¬ c
  n23 : b → ¬ c
  one : a ∨ b ∨ c

namespace ExactlyOne

variable {a b c : Prop} (h : ExactlyOne a b c)
include h

theorem n21 : b → ¬ a := fun hb ha => h.n12 ha hb
theorem n31 : c → ¬ a := fun hc ha => h.n13 ha hc
theorem n32 : c → ¬ b := fun hc hb => h.n23 hb hc
theorem y1 (hb : ¬ b) (hc : ¬ c) : a := h.one.resolve_right (not_or.2 ⟨hb, hc⟩)
theorem y2 (ha : ¬ a) (hc : ¬ c) : b := (h.one.resolve_left ha).resolve_right hc
theorem y3 (ha : ¬ a) (hb : ¬ b) : c := (h.one.resolve_left ha).resolve_left hb
theorem no (ha : ¬ a) (hb : ¬ b) (hc : ¬ c) : False := hc (h.y3 ha hb)

end ExactlyOne

/-- The finite configuration: there is no valuation on the following 81 integer vectors. -/
theorem ks_integer (g : (Fin 3 → ℤ) → Prop)
    (H : ∀ u v w : Fin 3 → ℤ, u ≠ 0 → v ≠ 0 → w ≠ 0 → dotProduct u v = 0 → dotProduct u w = 0 → dotProduct v w = 0 →
      ExactlyOne (g u) (g v) (g w)) : False := by
  have t0 := H ![0, 0, 1] ![0, 1, 0] ![1, 0, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t1 := H ![0, 0, 1] ![1, -2, 0] ![2, 1, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t2 := H ![0, 0, 1] ![1, -1, 0] ![1, 1, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t3 := H ![0, 0, 1] ![1, 2, 0] ![2, -1, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t4 := H ![0, 1, -2] ![0, 2, 1] ![1, 0, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t6 := H ![0, 1, -2] ![1, 2, 1] ![5, -2, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t7 := H ![0, 1, -2] ![2, -2, -1] ![5, 4, 2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t8 := H ![0, 1, -2] ![2, 2, 1] ![5, -4, -2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t9 := H ![0, 1, -1] ![0, 1, 1] ![1, 0, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t10 := H ![0, 1, -1] ![1, -2, -2] ![4, 1, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t11 := H ![0, 1, -1] ![1, -1, -1] ![2, 1, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t12 := H ![0, 1, -1] ![1, 1, 1] ![2, -1, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t14 := H ![0, 1, 0] ![1, 0, -2] ![2, 0, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t15 := H ![0, 1, 0] ![1, 0, -1] ![1, 0, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t16 := H ![0, 1, 0] ![1, 0, 2] ![2, 0, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t17 := H ![0, 1, 1] ![1, -2, 2] ![4, 1, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t18 := H ![0, 1, 1] ![1, -1, 1] ![2, 1, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t19 := H ![0, 1, 1] ![1, 1, -1] ![2, -1, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t20 := H ![0, 1, 1] ![1, 2, -2] ![4, -1, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t21 := H ![0, 1, 2] ![0, 2, -1] ![1, 0, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t22 := H ![0, 1, 2] ![1, -2, 1] ![5, 2, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t25 := H ![0, 1, 2] ![2, 2, -1] ![5, -4, 2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t27 := H ![0, 2, -1] ![1, 1, 2] ![5, -1, -2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t28 := H ![0, 2, -1] ![2, -1, -2] ![5, 2, 4] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t29 := H ![0, 2, -1] ![2, 1, 2] ![5, -2, -4] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t31 := H ![0, 2, 1] ![1, 1, -2] ![5, -1, 2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t32 := H ![0, 2, 1] ![2, -1, 2] ![5, 2, -4] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t34 := H ![1, -5, -2] ![1, 1, -2] ![2, 0, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t35 := H ![1, -5, 2] ![1, 1, 2] ![2, 0, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t37 := H ![1, -4, 1] ![1, 0, -1] ![2, 1, 2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t40 := H ![1, -2, -2] ![2, -1, 2] ![2, 2, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t41 := H ![1, -2, -2] ![2, 0, 1] ![2, 5, -4] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t42 := H ![1, -2, -1] ![1, -2, 5] ![2, 1, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t43 := H ![1, -2, -1] ![1, 0, 1] ![1, 1, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t44 := H ![1, -2, 0] ![2, 1, -5] ![2, 1, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t48 := H ![1, -2, 1] ![1, 0, -1] ![1, 1, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t50 := H ![1, -2, 2] ![2, -1, -2] ![2, 2, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t51 := H ![1, -2, 2] ![2, 0, -1] ![2, 5, 4] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t53 := H ![1, -1, -2] ![1, -1, 1] ![1, 1, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t54 := H ![1, -1, -2] ![1, 5, -2] ![2, 0, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t55 := H ![1, -1, -1] ![1, -1, 2] ![1, 1, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t56 := H ![1, -1, -1] ![1, 0, 1] ![1, 2, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t57 := H ![1, -1, 0] ![1, 1, -4] ![2, 2, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t58 := H ![1, -1, 0] ![1, 1, -2] ![1, 1, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t59 := H ![1, -1, 0] ![1, 1, -1] ![1, 1, 2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t60 := H ![1, -1, 0] ![1, 1, 4] ![2, 2, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t61 := H ![1, -1, 1] ![1, 0, -1] ![1, 2, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t64 := H ![1, 0, -2] ![2, -5, 1] ![2, 1, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t66 := H ![1, 0, -2] ![2, -1, 1] ![2, 5, 1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t68 := H ![1, 0, -1] ![1, 4, 1] ![2, -1, 2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t69 := H ![1, 0, 1] ![1, 4, -1] ![2, -1, -2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t70 := H ![1, 0, 2] ![2, -5, -1] ![2, 1, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t71 := H ![1, 0, 2] ![2, -2, -1] ![4, 5, -2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t72 := H ![1, 0, 2] ![2, -1, -1] ![2, 5, -1] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t73 := H ![1, 0, 2] ![2, 2, -1] ![4, -5, -2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t74 := H ![1, 2, -5] ![1, 2, 1] ![2, -1, 0] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t76 := H ![1, 2, -2] ![2, -2, -1] ![2, 1, 2] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t77 := H ![1, 2, -2] ![2, -1, 0] ![2, 4, 5] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t80 := H ![1, 2, 0] ![2, -1, -2] ![4, -2, 5] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  have t82 := H ![1, 2, 0] ![2, -1, 2] ![4, -2, -5] (by decide) (by decide) (by decide) (by decide) (by decide) (by decide)
  generalize g ![0, 0, 1] = v0 at *
  generalize g ![0, 1, -2] = v1 at *
  generalize g ![0, 1, -1] = v2 at *
  generalize g ![0, 1, 0] = v3 at *
  generalize g ![0, 1, 1] = v4 at *
  generalize g ![0, 1, 2] = v5 at *
  generalize g ![0, 2, -1] = v6 at *
  generalize g ![0, 2, 1] = v7 at *
  generalize g ![1, -5, -2] = v8 at *
  generalize g ![1, -5, 2] = v9 at *
  generalize g ![1, -4, 1] = v11 at *
  generalize g ![1, -2, -2] = v13 at *
  generalize g ![1, -2, -1] = v14 at *
  generalize g ![1, -2, 0] = v15 at *
  generalize g ![1, -2, 1] = v16 at *
  generalize g ![1, -2, 2] = v17 at *
  generalize g ![1, -2, 5] = v18 at *
  generalize g ![1, -1, -2] = v20 at *
  generalize g ![1, -1, -1] = v21 at *
  generalize g ![1, -1, 0] = v22 at *
  generalize g ![1, -1, 1] = v23 at *
  generalize g ![1, -1, 2] = v24 at *
  generalize g ![1, 0, -2] = v26 at *
  generalize g ![1, 0, -1] = v27 at *
  generalize g ![1, 0, 0] = v28 at *
  generalize g ![1, 0, 1] = v29 at *
  generalize g ![1, 0, 2] = v30 at *
  generalize g ![1, 1, -4] = v31 at *
  generalize g ![1, 1, -2] = v32 at *
  generalize g ![1, 1, -1] = v33 at *
  generalize g ![1, 1, 0] = v34 at *
  generalize g ![1, 1, 1] = v35 at *
  generalize g ![1, 1, 2] = v36 at *
  generalize g ![1, 1, 4] = v37 at *
  generalize g ![1, 2, -5] = v38 at *
  generalize g ![1, 2, -2] = v39 at *
  generalize g ![1, 2, -1] = v40 at *
  generalize g ![1, 2, 0] = v41 at *
  generalize g ![1, 2, 1] = v42 at *
  generalize g ![1, 4, -1] = v45 at *
  generalize g ![1, 4, 1] = v46 at *
  generalize g ![1, 5, -2] = v47 at *
  generalize g ![2, -5, -1] = v50 at *
  generalize g ![2, -5, 1] = v51 at *
  generalize g ![2, -2, -1] = v55 at *
  generalize g ![2, -1, -2] = v58 at *
  generalize g ![2, -1, -1] = v59 at *
  generalize g ![2, -1, 0] = v60 at *
  generalize g ![2, -1, 1] = v61 at *
  generalize g ![2, -1, 2] = v62 at *
  generalize g ![2, 0, -1] = v64 at *
  generalize g ![2, 0, 1] = v65 at *
  generalize g ![2, 1, -5] = v66 at *
  generalize g ![2, 1, -1] = v68 at *
  generalize g ![2, 1, 0] = v69 at *
  generalize g ![2, 1, 1] = v70 at *
  generalize g ![2, 1, 2] = v71 at *
  generalize g ![2, 2, -1] = v73 at *
  generalize g ![2, 2, 1] = v74 at *
  generalize g ![2, 4, 5] = v76 at *
  generalize g ![2, 5, -4] = v77 at *
  generalize g ![2, 5, -1] = v78 at *
  generalize g ![2, 5, 1] = v79 at *
  generalize g ![2, 5, 4] = v80 at *
  generalize g ![4, -5, -2] = v81 at *
  generalize g ![4, -2, -5] = v83 at *
  generalize g ![4, -2, 5] = v84 at *
  generalize g ![4, -1, 1] = v86 at *
  generalize g ![4, 1, -1] = v87 at *
  generalize g ![4, 1, 1] = v88 at *
  generalize g ![4, 5, -2] = v91 at *
  generalize g ![5, -4, -2] = v93 at *
  generalize g ![5, -4, 2] = v94 at *
  generalize g ![5, -2, -4] = v95 at *
  generalize g ![5, -2, -1] = v96 at *
  generalize g ![5, -1, -2] = v99 at *
  generalize g ![5, -1, 2] = v100 at *
  generalize g ![5, 2, -4] = v103 at *
  generalize g ![5, 2, -1] = v104 at *
  generalize g ![5, 2, 4] = v106 at *
  generalize g ![5, 4, 2] = v108 at *
  clear H
  rcases Classical.em (v2) with h2 | h2
  · have h28 := t9.n13 h2
    have h13 := t10.n12 h2
    have h35 := t12.n12 h2
    rcases Classical.em (v62) with h62 | h62
    · have h41 := t82.n21 h62
      have h7 := t32.n21 h62
      have h1 := t4.y1 h7 h28
      have h55 := t7.n12 h1
      have h27 := t68.n31 h62
      have h16 := t48.y1 h27 h35
      have h5 := t22.n21 h16
      have h6 := t21.y2 h5 h28
      have h71 := t29.n12 h6
      have h39 := t76.y1 h55 h71
      have h60 := t77.n12 h39
      have h0 := t3.y1 h41 h60
      have h3 := t0.n12 h0
      have h29 := t15.y3 h3 h27
      have h22 := t2.n12 h0
      have h36 := t27.n12 h6
      have h33 := t59.y2 h22 h36
      exact t43.n23 h29 h33
    · have h73 := t40.y3 h13 h62
      have h30 := t73.n21 h73
      have h5 := t25.n21 h73
      have h6 := t21.y2 h5 h28
      have h58 := t28.n12 h6
      have h22 := t60.n31 h73
      have h32 := t58.y2 h22 h35
      have h7 := t31.n21 h32
      have h1 := t4.y1 h7 h28
      have h74 := t8.n12 h1
      have h17 := t50.y1 h58 h74
      have h64 := t51.n12 h17
      have h3 := t16.y1 h30 h64
      have h27 := t15.n12 h3
      have h42 := t6.n12 h1
      have h23 := t61.y1 h27 h42
      have h0 := t0.n21 h3
      have h34 := t2.y3 h0 h22
      exact t53.n32 h34 h23
  · rcases Classical.em (v0) with h0 | h0
    · have h3 := t0.n12 h0
      have h28 := t0.n13 h0
      have h4 := t9.y2 h2 h28
      have h39 := t20.n12 h4
      have h22 := t2.n12 h0
      have h33 := t19.n12 h4
      have h36 := t59.y3 h22 h33
      have h64 := t35.n23 h36
      have h30 := t16.y2 h3 h64
      have h55 := t71.n12 h30
      have h71 := t76.y3 h39 h55
      have h27 := t37.n32 h71
      have h23 := t18.n12 h4
      have h34 := t2.n13 h0
      have h20 := t53.y1 h23 h34
      have h65 := t54.n13 h20
      have h26 := t14.y2 h3 h65
      have h70 := t64.n13 h26
      have h21 := t11.y2 h2 h70
      have h29 := t56.n12 h21
      exact t15.no h3 h27 h29
    · rcases Classical.em (v3) with h3 | h3
      · have h28 := t0.n23 h3
        have h4 := t9.y2 h2 h28
        have h17 := t17.n12 h4
        have h23 := t18.n12 h4
        have h27 := t15.n12 h3
        have h42 := t61.y3 h23 h27
        have h60 := t74.n23 h42
        have h41 := t3.y2 h0 h60
        have h58 := t80.n12 h41
        have h74 := t50.y3 h17 h58
        have h22 := t57.n31 h74
        have h29 := t15.n13 h3
        have h33 := t19.n12 h4
        have h14 := t43.y1 h29 h33
        have h69 := t42.n13 h14
        have h15 := t1.y2 h0 h69
        have h70 := t44.n13 h15
        have h21 := t11.y2 h2 h70
        have h34 := t55.n13 h21
        exact t2.no h0 h22 h34
      · have h28 := t0.y3 h0 h3
        have h4 := t9.n32 h28
        rcases Classical.em (v22) with h22 | h22
        · have h33 := t59.n12 h22
          have h61 := t19.y3 h4 h33
          have h26 := t66.n21 h61
          have h65 := t14.y3 h3 h26
          have h13 := t41.n21 h65
          have h73 := t60.n13 h22
          have h62 := t40.y2 h13 h73
          have h27 := t68.n31 h62
          have h35 := t58.n13 h22
          have h59 := t12.y3 h2 h35
          have h30 := t72.n21 h59
          have h64 := t16.y3 h3 h30
          have h17 := t51.n21 h64
          have h74 := t57.n13 h22
          have h58 := t50.y2 h17 h74
          have h29 := t69.n31 h58
          exact t15.no h3 h27 h29
        · have h34 := t2.y3 h0 h22
          have h21 := t55.n31 h34
          have h70 := t11.y3 h2 h21
          have h26 := t64.n31 h70
          have h65 := t14.y3 h3 h26
          have h32 := t34.n32 h65
          have h35 := t58.y3 h22 h32
          have h27 := t48.n32 h35
          have h23 := t53.n32 h34
          have h68 := t18.y3 h4 h23
          have h30 := t70.n31 h68
          have h64 := t16.y3 h3 h30
          have h36 := t35.n32 h64
          have h33 := t59.y2 h22 h36
          have h29 := t43.n32 h33
          exact t15.no h3 h27 h29

open Module

variable {𝕜 V : Type*} [RCLike 𝕜] [NormedAddCommGroup V] [InnerProductSpace 𝕜 V]

local notation "⟪" x ", " y "⟫" => inner 𝕜 x y

/-- The combination of three vectors with integer coefficients. -/
def combo (e : Fin 3 → V) (u : Fin 3 → ℤ) : V := ∑ s, (u s : 𝕜) • e s

theorem inner_combo {e : Fin 3 → V} (he : Orthonormal 𝕜 e) (u v : Fin 3 → ℤ) :
    ⟪combo (𝕜 := 𝕜) e u, combo (𝕜 := 𝕜) e v⟫ = ((dotProduct u v : ℤ) : 𝕜) := by
  rw [combo, combo, he.inner_sum]
  simp [dotProduct]

theorem inner_combo_left {e : Fin 3 → V} {w : V} (h : ∀ s, ⟪e s, w⟫ = 0) (u : Fin 3 → ℤ) : ⟪combo (𝕜 := 𝕜) e u, w⟫ = 0 := by
  rw [combo, sum_inner]; exact Finset.sum_eq_zero fun s _ => by rw [inner_smul_left, h, mul_zero]

theorem combo_ne {e : Fin 3 → V} (he : Orthonormal 𝕜 e) {u : Fin 3 → ℤ} (hu : u ≠ 0) : combo (𝕜 := 𝕜) e u ≠ 0 := by
  intro h
  have h1 := inner_combo he u u
  rw [h, inner_zero_left] at h1
  have h2 : dotProduct u u = 0 := by exact_mod_cast h1.symm
  exact hu (dotProduct_self_eq_zero.1 h2)

/-- The unit vector in the direction of `x`. -/
noncomputable def unit (x : V) : V := ((‖x‖⁻¹ : ℝ) : 𝕜) • x

theorem norm_unit {x : V} (h : x ≠ 0) : ‖unit (𝕜 := 𝕜) x‖ = 1 := by
  rw [unit, norm_smul, RCLike.norm_ofReal, abs_inv, abs_norm, inv_mul_cancel₀ (norm_ne_zero_iff.2 h)]

theorem inner_unit {x y : V} (h : ⟪x, y⟫ = 0) : ⟪unit (𝕜 := 𝕜) x, unit (𝕜 := 𝕜) y⟫ = 0 := by
  rw [unit, unit, inner_smul_left, inner_smul_right, h, mul_zero, mul_zero]

/-- Q528955, **Kochen–Specker theorem**: in a real or complex inner product space of finite dimension `n ≥ 3` it is not possible to give
every unit vector a truth value such that in every orthonormal basis exactly one vector is true. -/
theorem kochen_specker {n : ℕ} (hn : 3 ≤ n) (hV : finrank 𝕜 V = n) :
    ¬ ∃ v : V → Prop, ∀ b : OrthonormalBasis (Fin n) 𝕜 V, ∃! i, v (b i) := by
  rintro ⟨v, hv⟩
  have : FiniteDimensional 𝕜 V := finite_of_finrank_pos (by omega)
  -- an orthonormal basis whose first vector is true
  obtain ⟨b, hb⟩ : ∃ b : OrthonormalBasis (Fin n) 𝕜 V, v (b ⟨0, by omega⟩) := by
    let b₀ : OrthonormalBasis (Fin n) 𝕜 V := (stdOrthonormalBasis 𝕜 V).reindex (finCongr hV)
    obtain ⟨i, hi, -⟩ := hv b₀
    refine ⟨b₀.reindex (Equiv.swap i ⟨0, by omega⟩), ?_⟩
    rw [OrthonormalBasis.reindex_apply, Equiv.symm_swap, Equiv.swap_apply_right]; exact hi
  have hbl : ∀ l, l ≠ ⟨0, by omega⟩ → ¬ v (b l) := fun l hl h => hl ((hv b).unique h hb)
  let e : Fin 3 → V := fun s => b (Fin.castLE hn s)
  have he : Orthonormal 𝕜 e := b.orthonormal.comp _ (Fin.castLE_injective hn)
  -- exactly one vector of an orthonormal triple in the span of the first three basis vectors is true
  have key : ∀ X : Fin 3 → V, Orthonormal 𝕜 X → (∀ t (l : Fin n), 3 ≤ l.val → ⟪X t, b l⟫ = 0) →
      ExactlyOne (v (X 0)) (v (X 1)) (v (X 2)) := by
    intro X hX hXb
    let f : Fin n → V := fun l => if h : l.val < 3 then X ⟨l, h⟩ else b l
    have f1 : ∀ t : Fin 3, f (Fin.castLE hn t) = X t := fun t => by simp [f]
    have f2 : ∀ l : Fin n, ¬ l.val < 3 → f l = b l := fun l h => by simp [f, h]
    have hf : Orthonormal 𝕜 f := by
      rw [orthonormal_iff_ite]
      intro i j
      by_cases hi : i.val < 3 <;> by_cases hj : j.val < 3
      · have hi' : i = Fin.castLE hn ⟨i, hi⟩ := rfl
        have hj' : j = Fin.castLE hn ⟨j, hj⟩ := rfl
        rw [hi', hj', f1, f1, orthonormal_iff_ite.1 hX]; simp [Fin.ext_iff]
      · have hi' : i = Fin.castLE hn ⟨i, hi⟩ := rfl
        rw [hi', f1, f2 j hj, hXb _ _ (by omega), if_neg]
        intro h; rw [← h] at hj; exact hj hi
      · have hj' : j = Fin.castLE hn ⟨j, hj⟩ := rfl
        rw [hj', f1, f2 i hi, ← inner_conj_symm, hXb _ _ (by omega), map_zero, if_neg]
        intro h; rw [h] at hi; exact hi hj
      · rw [f2 i hi, f2 j hj, orthonormal_iff_ite.1 b.orthonormal]
    obtain ⟨b', hb'⟩ := Orthonormal.exists_orthonormalBasis_extension_of_card_eq (ι := Fin n) (by rw [hV, Fintype.card_fin])
      (v := f) (s := Set.univ) (hf.comp _ Subtype.val_injective)
    have hb' : ∀ l, b' l = f l := fun l => hb' l trivial
    have hu := hv b'
    simp only [hb'] at hu
    have ne : ∀ s t : Fin 3, s ≠ t → v (X s) → ¬ v (X t) := by
      intro s t hst h1 h2
      rw [← f1] at h1 h2
      exact hst (Fin.castLE_injective hn (hu.unique h1 h2))
    refine ⟨ne 0 1 (by decide), ne 0 2 (by decide), ne 1 2 (by decide), ?_⟩
    obtain ⟨l, hl, -⟩ := hu
    by_cases h3 : l.val < 3
    · have hl' : l = Fin.castLE hn ⟨l, h3⟩ := rfl
      rw [hl', f1] at hl
      generalize (⟨l, h3⟩ : Fin 3) = t at hl
      fin_cases t
      · exact .inl hl
      · exact .inr (.inl hl)
      · exact .inr (.inr hl)
    · simp only [f2 l h3] at hl
      exact absurd hl (hbl l fun h => h3 (by rw [h]; norm_num))
  refine ks_integer (fun u => v (unit (𝕜 := 𝕜) (combo (𝕜 := 𝕜) e u))) fun x y z hx hy hz hxy hxz hyz => ?_
  have o : ∀ {p q : Fin 3 → ℤ}, dotProduct p q = 0 → ⟪combo (𝕜 := 𝕜) e p, combo (𝕜 := 𝕜) e q⟫ = 0 := fun h => by
    rw [inner_combo he, h, Int.cast_zero]
  have o' : ∀ {p q : V}, ⟪p, q⟫ = 0 → ⟪q, p⟫ = 0 := fun h => by rw [← inner_conj_symm, h, map_zero]
  refine key ![unit (𝕜 := 𝕜) (combo (𝕜 := 𝕜) e x), unit (𝕜 := 𝕜) (combo (𝕜 := 𝕜) e y), unit (𝕜 := 𝕜) (combo (𝕜 := 𝕜) e z)] ⟨?_, ?_⟩ ?_
  · intro i
    fin_cases i
    · exact norm_unit (combo_ne he hx)
    · exact norm_unit (combo_ne he hy)
    · exact norm_unit (combo_ne he hz)
  · intro i j hij
    fin_cases i <;> fin_cases j <;> first | exact absurd rfl hij | skip
    · exact inner_unit (o hxy)
    · exact inner_unit (o hxz)
    · exact o' (inner_unit (o hxy))
    · exact inner_unit (o hyz)
    · exact o' (inner_unit (o hxz))
    · exact o' (inner_unit (o hyz))
  · intro t l hl
    have h0 : ∀ u, ⟪unit (𝕜 := 𝕜) (combo (𝕜 := 𝕜) e u), b l⟫ = 0 := by
      intro u
      rw [unit, inner_smul_left, inner_combo_left, mul_zero]
      intro s
      refine b.orthonormal.2 fun h => ?_
      have := congrArg Fin.val h
      simp only [Fin.val_castLE] at this; omega
    fin_cases t
    · exact h0 x
    · exact h0 y
    · exact h0 z

/-- The projection onto the line of a unit vector. -/
def proj (x : V) : V →ₗ[𝕜] V where
  toFun y := ⟪x, y⟫ • x
  map_add' y z := by rw [inner_add_right, add_smul]
  map_smul' c y := by rw [inner_smul_right, mul_smul]; rfl

/-- The **Kochen–Specker theorem** for observables: in finite dimension `n ≥ 3` there is no assignment `v` of values to the symmetric
operators with `v 1 = 1` that is additive and multiplicative on commuting operators. -/
theorem no_valuation {n : ℕ} (hn : 3 ≤ n) (hV : finrank 𝕜 V = n) :
    ¬ ∃ v : (V →ₗ[𝕜] V) → ℝ, v 1 = 1 ∧ ∀ A B : V →ₗ[𝕜] V, A.IsSymmetric → B.IsSymmetric → A * B = B * A →
      v (A + B) = v A + v B ∧ v (A * B) = v A * v B := by
  rintro ⟨v, h1, h2⟩
  have sP : ∀ x : V, (proj (𝕜 := 𝕜) x).IsSymmetric := by
    intro x y z
    change ⟪⟪x, y⟫ • x, z⟫ = ⟪y, ⟪x, z⟫ • x⟫
    rw [inner_smul_left, inner_smul_right, inner_conj_symm, mul_comm]
  have h0 : v 0 = 0 := by
    have := (h2 0 0 LinearMap.IsSymmetric.zero LinearMap.IsSymmetric.zero rfl).1
    rw [add_zero] at this; linarith
  refine kochen_specker (𝕜 := 𝕜) hn hV ⟨fun x => v (proj (𝕜 := 𝕜) x) = 1, fun b => ?_⟩
  have on := orthonormal_iff_ite.1 b.orthonormal
  have mul : ∀ i j, proj (𝕜 := 𝕜) (b i) * proj (𝕜 := 𝕜) (b j) = if i = j then proj (𝕜 := 𝕜) (b i) else 0 := by
    intro i j
    refine LinearMap.ext fun y => ?_
    change ⟪b i, ⟪b j, y⟫ • b j⟫ • b i = _
    rw [inner_smul_right, on]
    split_ifs with h
    · subst h; rw [mul_one]; rfl
    · rw [mul_zero, zero_smul]; rfl
  have comm : ∀ i j, proj (𝕜 := 𝕜) (b i) * proj (𝕜 := 𝕜) (b j) = proj (𝕜 := 𝕜) (b j) * proj (𝕜 := 𝕜) (b i) := by
    intro i j; rw [mul, mul]
    by_cases h : i = j
    · subst h; rfl
    · rw [if_neg h, if_neg (Ne.symm h)]
  have sum : ∀ s : Finset (Fin n), v (∑ i ∈ s, proj (𝕜 := 𝕜) (b i)) = ∑ i ∈ s, v (proj (𝕜 := 𝕜) (b i)) := by
    intro s
    induction s using Finset.induction_on with
    | empty => simpa using h0
    | insert i s hi ih =>
      rw [Finset.sum_insert hi, Finset.sum_insert hi, ← ih]
      refine (h2 _ _ (sP _) ?_ ?_).1
      · intro y z
        simp only [LinearMap.sum_apply, sum_inner, inner_sum]
        exact Finset.sum_congr rfl fun j _ => sP _ y z
      · rw [Finset.mul_sum, Finset.sum_mul]; exact Finset.sum_congr rfl fun j _ => comm i j
  have tot : ∑ i, proj (𝕜 := 𝕜) (b i) = 1 := by
    refine LinearMap.ext fun y => ?_
    rw [LinearMap.sum_apply]; exact b.sum_repr' y
  have hs := sum Finset.univ
  rw [tot, h1] at hs
  have h01 : ∀ i, v (proj (𝕜 := 𝕜) (b i)) = 0 ∨ v (proj (𝕜 := 𝕜) (b i)) = 1 := by
    intro i
    have := (h2 _ _ (sP (b i)) (sP (b i)) rfl).2
    rw [mul, if_pos rfl] at this
    rcases mul_eq_zero.1 (show v (proj (𝕜 := 𝕜) (b i)) * (v (proj (𝕜 := 𝕜) (b i)) - 1) = 0 by linarith) with h | h
    · exact .inl h
    · exact .inr (by linarith)
  obtain ⟨i, hi⟩ : ∃ i, v (proj (𝕜 := 𝕜) (b i)) = 1 := by
    by_contra hc
    rw [Finset.sum_eq_zero fun i _ => (h01 i).resolve_right fun h => hc ⟨i, h⟩] at hs
    exact one_ne_zero hs
  refine ⟨i, hi, fun j hj => ?_⟩
  by_contra hij
  have h3 := (h2 _ _ (sP (b j)) (sP (b i)) (comm j i)).2
  simp only at hj
  rw [mul, if_neg hij, h0, hi, hj] at h3
  norm_num at h3

end Thousand.KochenSpecker
