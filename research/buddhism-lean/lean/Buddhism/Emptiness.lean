/-! # 空与自性（中观）

`dep d c`：法 `d` 依待 `c`。自性 = 无所依待；空 = 有所依待。 -/
namespace Buddhism.Emptiness

variable {D : Type}

def Svabhava (dep : D → D → Prop) (d : D) : Prop := ∀ c, ¬ dep d c
def Empty (dep : D → D → Prop) (d : D) : Prop := ∃ c, dep d c

theorem empty_iff_no_svabhava (dep : D → D → Prop) (d : D) :
    Empty dep d ↔ ¬ Svabhava dep d := by
  simp [Empty, Svabhava]

/-- 有自性则不依他，故不能是缘所生。 -/
theorem no_inherent_production {dep : D → D → Prop} {d c : D} (h : Svabhava dep d) :
    ¬ dep d c := h c

/-- **有根基则有自性**：依待关系若是良基的（追溯必有尽头），则必有不空之法。 -/
theorem foundation_gives_svabhava [Nonempty D] {dep : D → D → Prop}
    (wf : WellFounded fun c d => dep d c) : ∃ d, Svabhava dep d := by
  have ⟨d⟩ := ‹Nonempty D›
  induction d using wf.induction with
  | _ d ih =>
    by_cases h : ∃ c, dep d c
    · have ⟨c, hc⟩ := h; exact ih c hc
    · exact ⟨d, fun c hc => h ⟨c, hc⟩⟩

/-- **一切皆空则无终极根基**。 -/
theorem all_empty_no_foundation [Nonempty D] {dep : D → D → Prop} (h : ∀ d, Empty dep d) :
    ¬ WellFounded fun c d => dep d c := by
  intro wf
  have ⟨d, hd⟩ := foundation_gives_svabhava wf
  have ⟨c, hc⟩ := h d
  exact hd c hc

/-- 一切皆空，则从任何法出发都有无尽的依待序列。 -/
theorem all_empty_regress {dep : D → D → Prop} (h : ∀ d, Empty dep d) (d : D) :
    ∃ f : Nat → D, f 0 = d ∧ ∀ n, dep (f n) (f (n + 1)) :=
  ⟨fun n => Nat.rec d (fun _ x => Classical.choose (h x)) n, rfl,
    fun _ => Classical.choose_spec (h _)⟩

/-- 鸽笼原理。 -/
theorem pigeonhole : ∀ (l : List D) (f : Nat → D), (∀ i, f i ∈ l) → ∃ i j, i < j ∧ f i = f j := by
  intro l
  induction l with
  | nil => intro f h; exact absurd (h 0) List.not_mem_nil
  | cons a l ih =>
    intro f h
    by_cases ha : ∃ i, f i = a
    · have ⟨i, hi⟩ := ha
      by_cases hb : ∃ j, i < j ∧ f j = a
      · have ⟨j, hij, hj⟩ := hb; exact ⟨i, j, hij, hi.trans hj.symm⟩
      · have ⟨m, n, hmn, e⟩ := ih (fun k => f (i + 1 + k)) (fun k =>
          (List.mem_cons.1 (h (i + 1 + k))).resolve_left
            fun hk => hb ⟨i + 1 + k, by omega, hk⟩)
        exact ⟨i + 1 + m, i + 1 + n, by omega, e⟩
    · exact ih f fun i => (List.mem_cons.1 (h i)).resolve_left fun hi => ha ⟨i, hi⟩

theorem chain_trans {dep : D → D → Prop} {f : Nat → D} (h : ∀ n, dep (f n) (f (n + 1))) (i : Nat) :
    ∀ k, Relation.TransGen dep (f i) (f (i + k + 1)) := by
  intro k
  induction k with
  | zero => exact .single (h i)
  | succ k ih => exact .tail ih (h (i + k + 1))

/-- **有限而皆空，则必有互为缘起**：某法经若干步依待于自身。 -/
theorem finite_empty_mutual [Nonempty D] {dep : D → D → Prop} (l : List D) (hl : ∀ d, d ∈ l)
    (h : ∀ d, Empty dep d) : ∃ d, Relation.TransGen dep d d := by
  have ⟨d⟩ := ‹Nonempty D›
  have ⟨f, _, hf⟩ := all_empty_regress h d
  have ⟨i, j, hij, e⟩ := pigeonhole l f fun i => hl _
  have := chain_trans hf i (j - i - 1)
  rw [show i + (j - i - 1) + 1 = j by omega, ← e] at this
  exact ⟨f i, this⟩

/-- 空空：若“某法之空”本身也是法，且依待该法，则任意多重的空也都是空的。 -/
theorem emptiness_of_emptiness {dep : D → D → Prop} (E : D → D) (hE : ∀ d, dep (E d) d) (d : D) :
    ∀ n : Nat, Empty dep (Nat.rec (E d) (fun _ x => E x) n : D) := by
  intro n
  cases n with
  | zero => exact ⟨d, hE d⟩
  | succ n => exact ⟨_, hE _⟩

/-! ## 四门不生：自生、他生、共生、无因生 -/

def FromSelf (C : D → Prop) (d : D) : Prop := C d ∧ ∀ c, C c → c = d
def FromOther (C : D → Prop) (d : D) : Prop := (∃ c, C c) ∧ ∀ c, C c → c ≠ d
def FromBoth (C : D → Prop) (d : D) : Prop := C d ∧ ∃ c, C c ∧ c ≠ d
def FromNone (C : D → Prop) : Prop := ∀ c, ¬ C c

/-- 四门穷尽一切可能，所以“四门皆不成立”确实足以否定生。
每一门为何不成立是另外的前提，这里没有证明。 -/
theorem four_modes_exhaustive (C : D → Prop) (d : D) :
    FromSelf C d ∨ FromOther C d ∨ FromBoth C d ∨ FromNone C := by
  by_cases hd : C d
  · by_cases ho : ∃ c, C c ∧ c ≠ d
    · exact .inr (.inr (.inl ⟨hd, ho⟩))
    · exact .inl ⟨hd, fun c hc => Classical.byContradiction fun hn => ho ⟨c, hc, hn⟩⟩
  · by_cases he : ∃ c, C c
    · exact .inr (.inl ⟨he, fun c hc e => hd (e ▸ hc)⟩)
    · exact .inr (.inr (.inr fun c hc => he ⟨c, hc⟩))

/-! ## 空与变化 -/

/-- 此缘性：一法下一刻现起，当且仅当其诸缘此刻俱足。 -/
def Conditionality (dep : D → D → Prop) (present : Nat → D → Prop) : Prop :=
  ∀ t d, present (t + 1) d ↔ ∀ c, dep d c → present t c

/-- “若一切不空，则无有生灭”：有自性之法恒在，不会灭。 -/
theorem svabhava_never_ceases {dep : D → D → Prop} {present} (h : Conditionality dep present)
    {d} (hd : Svabhava dep d) (t : Nat) : present (t + 1) d :=
  (h t d).2 fun c hc => absurd hc (hd c)

/-- **以有空义故，一切法得成**：会灭的法必是空的。 -/
theorem ceasing_implies_empty {dep : D → D → Prop} {present} (h : Conditionality dep present)
    {d t} (hn : ¬ present (t + 1) d) : Empty dep d :=
  (empty_iff_no_svabhava dep d).2 fun hd => hn (svabhava_never_ceases h hd t)

/-- **缺口**：缘起与空推不出无常。两法互相支撑、恒常并存，满足此缘性且皆空。 -/
theorem conditionality_not_impermanence :
    ∃ (dep : Bool → Bool → Prop) (present : Nat → Bool → Prop),
      Conditionality dep present ∧ (∀ d, Empty dep d) ∧ ∀ t d, present t d :=
  ⟨fun a b => a ≠ b, fun _ _ => True, fun _ _ => by simp, fun d => ⟨!d, by cases d <;> decide⟩,
    fun _ _ => trivial⟩

end Buddhism.Emptiness
