/-! # 业与相续

业种的熏习与成熟是一串事件，藏识是尚未成熟的种子的多重集（以列表表示）。
果报只能来自库存。“善因乐果”等价值对应不在模型内。 -/
namespace Buddhism.Karma

variable {S : Type} [DecidableEq S]

inductive Event (S : Type) | plant (s : S) | ripen (s : S)
  deriving DecidableEq
open Event

/-- 从库存 `st` 出发执行事件；要成熟而库存中没有该种子时，执行失败。 -/
def run : List S → List (Event S) → Option (List S)
  | st, [] => some st
  | st, plant s :: es => run (s :: st) es
  | st, ripen s :: es => if s ∈ st then run (st.erase s) es else none

theorem ledger_from (s : S) : ∀ (es : List (Event S)) (st st' : List S), run st es = some st' →
    st.count s + es.count (plant s) = es.count (ripen s) + st'.count s := by
  intro es
  induction es with
  | nil => intro st st' h; simp [run] at h; simp [h]
  | cons e es ih =>
    intro st st' h
    cases e with
    | plant a =>
      have := ih _ _ h
      by_cases ha : a = s
      · subst ha; simp at this ⊢; omega
      · simp [ha] at this ⊢; omega
    | ripen a =>
      unfold run at h
      split at h
      · next hm =>
        have := ih _ _ h
        by_cases ha : a = s
        · subst ha
          have hp : 0 < st.count a := List.count_pos_iff.2 hm
          simp at this ⊢; omega
        · have ha' : ¬ s = a := fun e => ha e.symm
          simp [List.count_erase_of_ne ha', ha] at this ⊢; omega
      · cases h

/-- **业的守恒**：每种业，所造 = 已熟 + 库存。 -/
theorem ledger {es : List (Event S)} {st : List S} (h : run [] es = some st) (s : S) :
    es.count (plant s) = es.count (ripen s) + st.count s := by
  simpa using ledger_from s es [] st h

/-- 已作不失：所造多于已熟，则种子仍在。 -/
theorem deed_not_lost {es : List (Event S)} {st : List S} (h : run [] es = some st) {s : S}
    (hs : es.count (ripen s) < es.count (plant s)) : s ∈ st := by
  have := ledger h s
  exact List.count_pos_iff.1 (by omega)

theorem run_append (es fs : List (Event S)) : ∀ st : List S,
    run st (es ++ fs) = (run st es).bind fun st' => run st' fs := by
  induction es with
  | nil => intro st; rfl
  | cons e es ih =>
    intro st
    cases e with
    | plant a => exact ih _
    | ripen a => simp only [List.cons_append, run]; split <;> simp [ih]

/-- 未作不得：凡成熟的果，此前必造过其业。 -/
theorem no_fruit_without_deed {es : List (Event S)} {s : S} {st : List S}
    (h : run [] (es ++ [ripen s]) = some st) : plant s ∈ es := by
  rw [run_append] at h
  cases h1 : run [] es with
  | none => simp [h1] at h
  | some m =>
    simp only [h1, Option.bind_some, run] at h
    split at h
    · next hm =>
      have := ledger h1 s
      have hp : 0 < m.count s := List.count_pos_iff.2 hm
      exact List.count_pos_iff.1 (by omega)
    · cases h

/-- 诸业皆熟则藏识空。 -/
theorem exhausted {es : List (Event S)} {st : List S} (h : run [] es = some st)
    (hs : ∀ s, es.count (plant s) = es.count (ripen s)) : st = [] := by
  cases st with
  | nil => rfl
  | cons a l =>
    have := ledger h a
    have := hs a
    have hp : 0 < (a :: l).count a := List.count_pos_iff.2 List.mem_cons_self
    omega

/-- **不一不异**：无我与轮回相容。存在一条相续，其任何两刻都不相同（不一），
却前后因果相连（不异）；而它与另一条相续之间没有因果联系。 -/
theorem neither_same_nor_other :
    ∃ (T : Type) (step : T → T → Prop) (x y : Nat → T),
      (∀ i j, i < j → x i ≠ x j ∧ Relation.TransGen step (x i) (x j)) ∧
      (∀ i j, ¬ Relation.TransGen step (x i) (y j)) := by
  refine ⟨Bool × Nat, fun a b => b = (a.1, a.2 + 1), fun n => (true, n), fun n => (false, n),
    ?_, ?_⟩
  · intro i j hij
    refine ⟨fun e => by injection e; omega, ?_⟩
    induction j with
    | zero => omega
    | succ j ih =>
      by_cases h : i = j
      · subst h; exact .single rfl
      · exact .tail (ih (by omega)) rfl
  · intro i j h
    have inv : ∀ a b : Bool × Nat, Relation.TransGen (fun a b => b = (a.1, a.2 + 1)) a b →
        b.1 = a.1 := by
      intro a b h
      induction h with
      | single h => rw [h]
      | tail _ h ih => rw [h]; exact ih
    exact nomatch inv _ _ h

end Buddhism.Karma
