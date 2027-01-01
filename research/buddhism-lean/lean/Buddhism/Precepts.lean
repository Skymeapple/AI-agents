/-! # 戒律

一套戒 = 所禁行为的集合；持戒 = 所行不落入其中。 -/
namespace Buddhism.Precepts

/-! ## 五戒、八戒、十戒 -/

inductive Act
  | kill | steal | sexualMisconduct | anySex | lie | intoxicant
  | lateMeal | entertainment | adornment | highBed | money | harmless
  deriving DecidableEq, Repr
open Act

def five : List Act := [kill, steal, sexualMisconduct, lie, intoxicant]
/-- 八戒把“不邪淫”加严为“不淫”，并加上过午不食、歌舞香鬘、高广大床。 -/
def eight : List Act := five ++ [anySex, lateMeal, entertainment, adornment, highBed]
/-- 沙弥十戒再加不持金银。 -/
def ten : List Act := eight ++ [money]

/-- `conduct` 是某人实际所行。 -/
def Keeps {A : Type} (rules : A → Prop) (conduct : A → Prop) : Prop := ∀ a, conduct a → ¬ rules a

/-- 戒愈多，持之愈严：持多者必持少者。 -/
theorem keeps_antitone {A : Type} {r r' c : A → Prop} (h : ∀ a, r a → r' a) (hk : Keeps r' c) :
    Keeps r c := fun a ha hr => hk a ha (h a hr)

/-- 三级戒逐级包含，且逐级严格加严。 -/
theorem precepts_nested :
    (∀ a ∈ five, a ∈ eight) ∧ (∀ a ∈ eight, a ∈ ten) ∧
    (∃ a ∈ eight, a ∉ five) ∧ (∃ a ∈ ten, a ∉ eight) :=
  ⟨by decide, by decide, ⟨anySex, by decide, by decide⟩, ⟨money, by decide, by decide⟩⟩

/-! ## 止持与作持 -/

/-- 作持：有些情境必须行其中某事。 -/
def Fulfils {A : Type} (duty : A → Prop) (conduct : A → Prop) : Prop := ∃ a, conduct a ∧ duty a

/-- **止持永不自相冲突**：无论禁戒多少，总可同时全持（不作即是）。 -/
theorem prohibitions_always_satisfiable {A : Type} (r : A → Prop) : ∃ c, Keeps r c :=
  ⟨fun _ => False, fun _ h => h.elim⟩

/-- **止作相违的条件**：禁戒与义务能两全，当且仅当有某个尽责之行不在禁列。 -/
theorem compatible_iff {A : Type} (r duty : A → Prop) :
    (∃ c, Keeps r c ∧ Fulfils duty c) ↔ ∃ a, duty a ∧ ¬ r a :=
  ⟨fun ⟨_, hk, a, ha, hd⟩ => ⟨a, hd, hk a ha⟩,
   fun ⟨a, hd, hr⟩ => ⟨(· = a), fun _ e => e ▸ hr, a, rfl, hd⟩⟩

/-- 故饶益有情可与律仪相违：唯有妄语能救人时，二者不可两全。 -/
theorem rescue_dilemma : ¬ ∃ c, Keeps (· ∈ five) c ∧ Fulfils (· = lie) c := by
  rw [compatible_iff]
  exact fun ⟨a, ha, hn⟩ => hn (ha ▸ by decide)

/-- 开遮：只在两难时为义务开许所需之行，平时照旧遮止。 -/
def Dispensed {A : Type} (r duty : A → Prop) (a : A) : Prop :=
  r a ∧ ¬ (duty a ∧ ∀ b, duty b → r b)

/-- 有开遮则义务总可尽；而不在两难之中时，禁戒丝毫未减。 -/
theorem dispensation_resolves {A : Type} (r duty : A → Prop) (hd : ∃ a, duty a) :
    (∃ c, Keeps (Dispensed r duty) c ∧ Fulfils duty c) ∧
    ((∃ a, duty a ∧ ¬ r a) → ∀ a, Dispensed r duty a ↔ r a) := by
  constructor
  · rw [compatible_iff]
    by_cases h : ∃ a, duty a ∧ ¬ r a
    · have ⟨a, ha, hr⟩ := h
      exact ⟨a, ha, fun hx => hr hx.1⟩
    · have ⟨a, ha⟩ := hd
      exact ⟨a, ha, fun hx => hx.2 ⟨ha, fun b hb =>
        Classical.byContradiction fun hn => h ⟨b, hb, hn⟩⟩⟩
  · exact fun ⟨b, hb, hr⟩ a => ⟨fun h => h.1, fun h => ⟨h, fun hx => hr (hx.2 b hb)⟩⟩

/-! ## 具缘成犯 -/

/-- 杀戒五缘：是有情、知是有情、有杀心、起方便、命断。 -/
inductive Factor | being | perception | intention | effort | death
  deriving DecidableEq, Repr

def FullOffence (present : Factor → Prop) : Prop := ∀ f, present f

/-- **缺一不成**：五缘中每一缘都不可少，也都不能由其余四缘推出。 -/
theorem each_factor_needed (f : Factor) :
    ∃ p : Factor → Prop, (∀ g, g ≠ f → p g) ∧ ¬ FullOffence p :=
  ⟨(· ≠ f), fun _ h => h, fun h => h f rfl⟩

/-- 无心不犯：同样的外在行为与后果，可以一犯一不犯，差别只在心。 -/
theorem intention_decides :
    ∃ p q : Factor → Prop, (∀ f, f ≠ .intention → (p f ↔ q f)) ∧
      FullOffence p ∧ ¬ FullOffence q :=
  ⟨fun _ => True, (· ≠ .intention), fun _ h => ⟨fun _ => h, fun _ => trivial⟩,
    fun _ => trivial, fun h => h .intention rfl⟩

/-! ## 僧团羯磨 -/

/-- 羯磨成就：至少四人，且无人异议。 -/
def Passes (assembly : List Bool) : Prop := 4 ≤ assembly.length ∧ ∀ v ∈ assembly, v = true

/-- 和合：任何一人异议即不成；而两众各自成就，合为一众仍成就。 -/
theorem sangha_concord :
    (∀ l, false ∈ l → ¬ Passes l) ∧ (∀ l m, Passes l → Passes m → Passes (l ++ m)) := by
  refine ⟨fun l h hp => (nomatch hp.2 false h), fun l m hl hm => ⟨?_, ?_⟩⟩
  · have := hl.1; simp; omega
  · intro v hv
    exact (List.mem_append.1 hv).elim (hl.2 v) (hm.2 v)

/-! ## 戒条数目
依次为：波罗夷、僧残、不定、舍堕、单堕、悔过、众学、灭诤。 -/

theorem rule_totals :
    [4, 13, 2, 30, 92, 4, 75, 7].sum = 227 ∧     -- 巴利律比丘
    [8, 17, 0, 30, 166, 8, 75, 7].sum = 311 ∧    -- 巴利律比丘尼
    [4, 13, 2, 30, 90, 4, 100, 7].sum = 250 ∧    -- 四分律比丘
    [8, 17, 0, 30, 178, 8, 100, 7].sum = 348 := by decide  -- 四分律比丘尼

end Buddhism.Precepts
