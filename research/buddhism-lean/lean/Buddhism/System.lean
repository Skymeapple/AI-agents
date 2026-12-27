import Buddhism.Emptiness
import Buddhism.NobleTruths
import Buddhism.Path
/-! # 总体系

把缘起、无常、执取、修行放进同一个结构，由其公理推出四谛与空，
再给出满足全部公理的具体模型。 -/
namespace Buddhism.System
open Emptiness NobleTruths Path

structure World where
  Dharma : Type
  dep : Dharma → Dharma → Prop
  present : Nat → Dharma → Prop
  /-- 余惑：尚存无明的量 -/
  ignorance : Nat → Nat
  clinging : Nat → Dharma → Prop
  practice : Nat → Prop

/-- 六条公理。每条都是教义主张，Lean 不证明它们在现实中为真。
“诸法皆空”不在其中：它是定理，见 `all_empty`。 -/
structure Axioms (W : World) : Prop where
  /-- 一 此缘性：此有故彼有，此无故彼无 -/
  conditionality : Conditionality W.dep W.present
  /-- 二 诸行无常 -/
  impermanent : WorldImpermanent W.present
  /-- 三 执取缘于无明 -/
  clingingNeedsIgnorance : ∀ t x, W.clinging (t + 1) x → W.ignorance t ≠ 0
  /-- 四 无明未尽，已有之执取持续 -/
  clingingPersists : ∀ t x, W.ignorance t ≠ 0 → W.clinging t x → W.clinging (t + 1) x
  /-- 五 不退 -/
  noBacksliding : NoBacksliding W.ignorance
  /-- 六 修必有功 -/
  effective : Effective W.practice W.ignorance

def World.Suffers (W : World) (t : Nat) : Prop := Dukkha W.present W.clinging t
/-- 涅槃：苦永息。 -/
def World.Nirvana (W : World) : Prop := ∃ T, ∀ t, T ≤ t → ¬ W.Suffers t

variable {W : World}

/-- **诸行无常，故一切法空**：由此缘性与无常推出，不必另立为公理。
反方向不成立，见 `Emptiness.conditionality_not_impermanence`。 -/
theorem all_empty (A : Axioms W) (d : W.Dharma) : Empty W.dep d := by
  have ⟨t, ht, hn⟩ := A.impermanent d 1
  rw [show t = (t - 1) + 1 by omega] at hn
  exact ceasing_implies_empty A.conditionality hn

/-- 苦谛：无明不尽而有所执取，则苦无尽期。 -/
theorem first_truth (A : Axioms W) (hi : ∀ t, W.ignorance t ≠ 0) (hc : ∃ x, W.clinging 0 x)
    (T : Nat) : ∃ t, T ≤ t ∧ W.Suffers t := by
  have ⟨x, hx⟩ := hc
  have all : ∀ t, W.clinging t x := by
    intro t
    induction t with
    | zero => exact hx
    | succ t ih => exact A.clingingPersists t x (hi t) ih
  have ⟨t, ht, hn⟩ := A.impermanent x T
  exact ⟨t, ht, x, all t, hn⟩

/-- 集谛：凡苦皆以无明为前缘。 -/
theorem second_truth (A : Axioms W) {t} (h : W.Suffers (t + 1)) : W.ignorance t ≠ 0 := by
  have ⟨x, hx, _⟩ := h
  exact A.clingingNeedsIgnorance t x hx

/-- 灭谛：无明一尽，此后永无苦。 -/
theorem third_truth (A : Axioms W) {T} (h : W.ignorance T = 0) :
    ∀ t, T < t → ¬ W.Suffers t := by
  intro t ht hs
  have e : t = (t - 1) + 1 := by omega
  rw [e] at hs
  apply second_truth A hs
  have := antitone A.noBacksliding (show T ≤ t - 1 by omega)
  omega

/-- 道谛：一再修行，必得涅槃。 -/
theorem fourth_truth (A : Axioms W) (hp : ∀ T, ∃ t, T ≤ t ∧ W.practice t) : W.Nirvana := by
  have ⟨T, hT⟩ := recurrent_practice_completes A.noBacksliding A.effective hp
  exact ⟨T + 1, fun t ht => third_truth A (hT T (Nat.le_refl T)) t (by omega)⟩

/-- **涅槃当且仅当无明尽**（对有所执取的有情）。 -/
theorem nirvana_iff (A : Axioms W) (hc : ∃ x, W.clinging 0 x) :
    W.Nirvana ↔ ∃ T, W.ignorance T = 0 := by
  constructor
  · intro ⟨T, hT⟩
    apply Classical.byContradiction
    intro hn
    have ⟨t, ht, hs⟩ := first_truth A (fun t h => hn ⟨t, h⟩) hc T
    exact hT t ht hs
  · exact fun ⟨T, h⟩ => ⟨T + 1, fun t ht => third_truth A h t (by omega)⟩

/-- 诸法无自性，无常住之法，也无终极根基。 -/
theorem no_self_no_ground (A : Axioms W) [Nonempty W.Dharma] :
    (∀ d, ¬ Svabhava W.dep d) ∧ (¬ ∃ d, ∀ t, W.present t d) ∧
    ¬ WellFounded fun c d => W.dep d c :=
  ⟨fun d => (empty_iff_no_svabhava W.dep d).1 (all_empty A d),
   fun ⟨d, hd⟩ => have ⟨t, _, hn⟩ := A.impermanent d 0; hn (hd t),
   all_empty_no_foundation (all_empty A)⟩

/-! ## 模型 -/

/-- 两法交替生灭、互为缘起的世界；`ign`、`cl`、`pr` 是其中有情的无明、执取与修行。 -/
def twoWorld (ign : Nat → Nat) (cl : Nat → Prop) (pr : Nat → Prop) : World where
  Dharma := Bool
  dep a b := a ≠ b
  present t d := (t % 2 == 0) = d
  ignorance := ign
  clinging t _ := cl t
  practice := pr

theorem two_conditionality :
    Conditionality (fun a b : Bool => a ≠ b) (fun t d => (t % 2 == 0) = d) := by
  intro t d
  rcases Nat.mod_two_eq_zero_or_one t with h | h
  · have h' : (t + 1) % 2 = 1 := by omega
    cases d <;> simp [h, h']
  · have h' : (t + 1) % 2 = 0 := by omega
    cases d <;> simp [h, h']

theorem two_impermanent : WorldImpermanent (fun t (d : Bool) => (t % 2 == 0) = d) := by
  intro d t
  cases d
  · exact ⟨2 * t, by omega, by simp⟩
  · exact ⟨2 * t + 1, by omega, by simp⟩

/-- 修行者：三步断尽无明。 -/
def practitioner : World := twoWorld (fun t => 3 - t) (fun t => t ≤ 3) (fun _ => True)
/-- 凡夫：从不修行。 -/
def ordinary : World := twoWorld (fun _ => 1) (fun _ => True) (fun _ => False)

theorem practitioner_axioms : Axioms practitioner where
  conditionality := two_conditionality
  impermanent := two_impermanent
  clingingNeedsIgnorance t _ h := by
    have h : t + 1 ≤ 3 := h
    show 3 - t ≠ 0; omega
  clingingPersists t _ h _ := by
    have h : 3 - t ≠ 0 := h
    show t + 1 ≤ 3; omega
  noBacksliding t := by show 3 - (t + 1) ≤ 3 - t; omega
  effective t _ h := by
    have h : 3 - t ≠ 0 := h
    show 3 - (t + 1) < 3 - t; omega

theorem ordinary_axioms : Axioms ordinary where
  conditionality := two_conditionality
  impermanent := two_impermanent
  clingingNeedsIgnorance _ _ _ := Nat.one_ne_zero
  clingingPersists _ _ _ _ := trivial
  noBacksliding _ := Nat.le_refl 1
  effective _ h _ := h.elim

/-- **相容性**：六条公理有模型，因此不自相矛盾；修行者确曾受苦，而后得涅槃。 -/
theorem consistent : ∃ W, Axioms W ∧ (∃ t, W.Suffers t) ∧ W.Nirvana :=
  ⟨practitioner, practitioner_axioms,
    ⟨0, false, Nat.zero_le 3, by show ¬ (0 % 2 == 0) = false; decide⟩,
    fourth_truth practitioner_axioms fun T => ⟨T, Nat.le_refl T, trivial⟩⟩

/-- **解脱并非必然**：同样六条公理也容许从不修行、永不解脱的世界。 -/
theorem liberation_not_automatic : ∃ W, Axioms W ∧ ¬ W.Nirvana := by
  refine ⟨ordinary, ordinary_axioms, fun h => ?_⟩
  have ⟨_, h0⟩ := (nirvana_iff ordinary_axioms ⟨true, trivial⟩).1 h
  exact Nat.one_ne_zero h0

/-! ## 公理的独立性 -/

/-- 六条公理逐条编号。 -/
def Axiom (W : World) : Fin 6 → Prop
  | 0 => Conditionality W.dep W.present
  | 1 => WorldImpermanent W.present
  | 2 => ∀ t x, W.clinging (t + 1) x → W.ignorance t ≠ 0
  | 3 => ∀ t x, W.ignorance t ≠ 0 → W.clinging t x → W.clinging (t + 1) x
  | 4 => NoBacksliding W.ignorance
  | 5 => Effective W.practice W.ignorance

theorem axioms_iff (W : World) : Axioms W ↔ ∀ i, Axiom W i := by
  constructor
  · intro A i
    match i with
    | 0 => exact A.1
    | 1 => exact A.2
    | 2 => exact A.3
    | 3 => exact A.4
    | 4 => exact A.5
    | 5 => exact A.6
  · exact fun h => ⟨h 0, h 1, h 2, h 3, h 4, h 5⟩

/-- **六条公理相互独立**：任取一条，都有满足其余五条而违反它的世界。 -/
theorem independent (i : Fin 6) : ∃ W, (∀ j, j ≠ i → Axiom W j) ∧ ¬ Axiom W i := by
  have O := (axioms_iff ordinary).1 ordinary_axioms
  match i with
  | 0 =>
    refine ⟨{ ordinary with dep := fun _ _ => False, present := fun _ _ => False }, ?_, ?_⟩
    · intro j hj
      match j with
      | 0 => exact absurd rfl hj
      | 1 => exact fun _ t => ⟨t, Nat.le_refl t, id⟩
      | 2 => exact O 2
      | 3 => exact O 3
      | 4 => exact O 4
      | 5 => exact O 5
    · exact fun h => (h 0 true).2 fun _ h => h.elim
  | 1 =>
    refine ⟨{ ordinary with present := fun _ _ => True }, ?_, ?_⟩
    · intro j hj
      match j with
      | 0 => exact fun _ _ => ⟨fun _ _ _ => trivial, fun _ => trivial⟩
      | 1 => exact absurd rfl hj
      | 2 => exact O 2
      | 3 => exact O 3
      | 4 => exact O 4
      | 5 => exact O 5
    · exact fun h => have ⟨_, _, hn⟩ := h true 0; hn trivial
  | 2 =>
    refine ⟨twoWorld (fun _ => 0) (fun _ => True) (fun _ => False), ?_, ?_⟩
    · intro j hj
      match j with
      | 0 => exact O 0
      | 1 => exact O 1
      | 2 => exact absurd rfl hj
      | 3 => exact fun _ _ _ _ => trivial
      | 4 => exact fun _ => Nat.le_refl 0
      | 5 => exact fun _ h _ => h.elim
    · exact fun h => h 0 true trivial rfl
  | 3 =>
    refine ⟨twoWorld (fun _ => 1) (fun t => t = 0) (fun _ => False), ?_, ?_⟩
    · intro j hj
      match j with
      | 0 => exact O 0
      | 1 => exact O 1
      | 2 => exact fun _ _ _ => Nat.one_ne_zero
      | 3 => exact absurd rfl hj
      | 4 => exact O 4
      | 5 => exact O 5
    · exact fun h => Nat.one_ne_zero (h 0 true Nat.one_ne_zero rfl)
  | 4 =>
    refine ⟨twoWorld (fun t => t + 1) (fun _ => True) (fun _ => False), ?_, ?_⟩
    · intro j hj
      match j with
      | 0 => exact O 0
      | 1 => exact O 1
      | 2 => exact fun t _ _ => Nat.succ_ne_zero t
      | 3 => exact fun _ _ _ _ => trivial
      | 4 => exact absurd rfl hj
      | 5 => exact fun _ h _ => h.elim
    · exact fun h => absurd (h 0) (by decide)
  | 5 =>
    refine ⟨twoWorld (fun _ => 1) (fun _ => True) (fun _ => True), ?_, ?_⟩
    · intro j hj
      match j with
      | 0 => exact O 0
      | 1 => exact O 1
      | 2 => exact O 2
      | 3 => exact O 3
      | 4 => exact O 4
      | 5 => exact absurd rfl hj
    · exact fun h => Nat.lt_irrefl 1 (h 0 trivial Nat.one_ne_zero)

end Buddhism.System
