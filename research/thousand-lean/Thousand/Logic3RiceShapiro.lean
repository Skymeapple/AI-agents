import Mathlib.Computability.Halting
import Mathlib.Tactic

/-! # The Rice–Shapiro theorem -/

open Nat.Partrec Nat.Partrec.Code Encodable

namespace Thousand.Logic3RiceShapiro

/-- A computable family of codes for a partial recursive function of two arguments. -/
theorem smn {G : Code → ℕ →. ℕ} (hG : Partrec₂ G) : ∃ h : Code → Code, Computable h ∧ ∀ c, eval (h c) = G c := by
  let g : ℕ →. ℕ := fun n => (Part.ofOption (decode (α := Code) n.unpair.1)).bind fun c => G c n.unpair.2
  have hg : Partrec g := by
    refine Partrec.bind (Computable.ofOption (Computable.decode.comp (Computable.fst.comp Computable.unpair))) ?_
    exact hG.comp Computable.snd (Computable.snd.comp (Computable.unpair.comp Computable.fst))
  obtain ⟨C, hC⟩ := exists_code.1 (Partrec.nat_iff.1 hg)
  refine ⟨fun c => curry C (encode c), ?_, fun c => ?_⟩
  · exact (primrec₂_curry.comp (Primrec.const C) Primrec.encode).to_comp
  · funext t
    rw [eval_curry, hC]
    simp [g]

/-- If the codes `h c` lie in a recursively enumerable set exactly if `c` does not halt on `0`, there is a
contradiction. -/
theorem contra {P : Code → Prop} (hP : REPred P) {G : Code → ℕ →. ℕ} (hG : Partrec₂ G)
    (h1 : ∀ c c', (eval c 0).Dom → eval c' = G c → ¬ P c') (h2 : ∀ c c', ¬ (eval c 0).Dom → eval c' = G c → P c') : False := by
  obtain ⟨h, hh, hG'⟩ := smn hG
  refine ComputablePred.halting_problem_not_re 0 ?_
  have h3 : REPred fun c => P (h c) := Partrec.comp hP hh
  refine h3.of_eq fun c => ⟨fun h4 h5 => h1 c (h c) h5 (hG' c) h4, fun h4 => h2 c (h c) h4 (hG' c)⟩

/-- Q7323144, **Rice–Shapiro theorem**: let `A` be a set of partial functions such that the set of the
programs that compute a function in `A` is recursively enumerable. A partial recursive function `f` is in `A` if
and only if there is a function `θ` with finite domain in `A` such that `f` extends `θ`. -/
theorem rice_shapiro (A : Set (ℕ →. ℕ)) (hA : REPred fun c : Code => eval c ∈ A) (f : ℕ →. ℕ) (hf : Nat.Partrec f) :
    f ∈ A ↔ ∃ θ ∈ A, {n | (θ n).Dom}.Finite ∧ ∀ n, ∀ m ∈ θ n, m ∈ f n := by
  have hf' : Partrec f := Partrec.nat_iff.2 hf
  constructor
  · intro hfA
    by_contra hno
    push Not at hno
    let G : Code → ℕ →. ℕ := fun c t => cond (evaln t c 0).isNone (f t) Part.none
    have hG : Partrec₂ G := by
      have h1 : Primrec₂ fun (c : Code) (t : ℕ) => (evaln t c 0).isNone := by
        have h2 : Primrec fun p : Code × ℕ => evaln p.2 p.1 0 :=
          primrec_evaln.comp ((Primrec.snd.pair Primrec.fst).pair (Primrec.const 0))
        have h3 : Primrec fun o : Option ℕ => o.isNone := by
          refine (Primrec.not.comp Primrec.option_isSome).of_eq fun o => ?_
          cases o <;> rfl
        exact h3.comp h2
      exact Partrec.cond h1.to_comp (hf'.comp Computable.snd) Partrec.none
    have hsub (c : Code) (t m : ℕ) (hm : m ∈ G c t) : m ∈ f t := by
      change m ∈ cond _ _ _ at hm
      cases h : (evaln t c 0).isNone <;> rw [h] at hm
      · exact absurd hm (Part.notMem_none m)
      · exact hm
    refine contra hA hG (fun c c' hc hc' hP => ?_) (fun c c' hc hc' => ?_)
    · rw [hc'] at hP
      refine absurd (hsub c) ?_
      obtain ⟨x, hx⟩ := Part.dom_iff_mem.1 hc
      obtain ⟨k, hk⟩ := evaln_complete.1 hx
      have hfin : {n | (G c n).Dom}.Finite := by
        refine (Set.finite_Iio k).subset fun t ht => ?_
        by_contra hkt
        have h1 := evaln_mono (not_lt.1 hkt) hk
        have h2 : G c t = Part.none := by
          change cond _ _ _ = _
          rw [Option.mem_def.1 h1]; rfl
        have h3 : (G c t).Dom := ht
        rw [h2] at h3; exact h3
      obtain ⟨n, m, h1, h2⟩ := hno _ hP hfin
      exact fun h => h2 (h n m h1)
    · have : eval c' = f := by
        rw [hc']
        funext t
        change cond _ _ _ = _
        have : evaln t c 0 = Option.none := by
          by_contra h
          obtain ⟨x, hx⟩ := Option.ne_none_iff_exists'.1 h
          exact hc (Part.dom_iff_mem.2 ⟨x, evaln_sound hx⟩)
        rw [this]; rfl
      rw [this]; exact hfA
  · rintro ⟨θ, hθ, hfin, hsub⟩
    by_contra hfA
    classical
    obtain ⟨N, hN⟩ := hfin.bddAbove
    let L : List Bool := (List.range (N + 1)).map fun t => decide (θ t).Dom
    have hL (t : ℕ) : L.getD t false = decide (θ t).Dom := by
      by_cases ht : t < N + 1
      · simp [L, List.getD, ht]
      · have h1 : ¬ (θ t).Dom := fun h => ht (Nat.lt_succ_of_le (hN h))
        simp [L, List.getD, ht, h1]
    let G : Code → ℕ →. ℕ := fun c t => cond (L.getD t false) (f t) ((eval c 0).bind fun _ => f t)
    have hG : Partrec₂ G := by
      refine Partrec.cond ?_ (hf'.comp Computable.snd) (Partrec.bind ?_ ?_)
      · exact ((Primrec.list_getD false).comp (Primrec.const L) Primrec.snd).to_comp
      · exact eval_part.comp Computable.fst (Computable.const 0)
      · exact hf'.comp (Computable.snd.comp Computable.fst)
    refine contra hA hG (fun c c' hc hc' hP => ?_) (fun c c' hc hc' => ?_)
    · have : eval c' = f := by
        rw [hc']
        funext t
        change cond _ _ _ = _
        cases L.getD t false
        · obtain ⟨x, hx⟩ := Part.dom_iff_mem.1 hc
          rw [Part.eq_some_iff.2 hx]; simp
        · rfl
      rw [this] at hP; exact hfA hP
    · have : eval c' = θ := by
        rw [hc']
        funext t
        change cond _ _ _ = _
        rw [hL]
        by_cases h : (θ t).Dom
        · rw [decide_eq_true h]
          obtain ⟨x, hx⟩ := Part.dom_iff_mem.1 h
          change f t = θ t
          rw [Part.eq_some_iff.2 hx, Part.eq_some_iff.2 (hsub t x hx)]
        · rw [decide_eq_false h]
          rw [cond_false, Part.eq_none_iff'.2 hc, Part.eq_none_iff'.2 h]; simp
      change eval c' ∈ A
      rw [this]; exact hθ

end Thousand.Logic3RiceShapiro
