import Buddhism.Path
import Buddhism.Mahayana
/-! # 净土

净土的存在与本愿的成就都是前提，不是定理。 -/
namespace Buddhism.PureLand
open Path Mahayana

variable {B : Type}

/-! ## 本愿 -/

/-- 第十八愿的形式：“若不生者，不取正觉”。`called` 是至心信乐、十念称名者。 -/
def Vow (called born : B → Prop) (enlightened : Prop) : Prop :=
  (∃ b, called b ∧ ¬ born b) → ¬ enlightened

/-- **本愿不虚**：法藏既已成佛，则凡称念者必得往生。 -/
theorem vow_guarantees {called born : B → Prop} {enlightened : Prop}
    (v : Vow called born enlightened) (h : enlightened) : ∀ b, called b → born b :=
  fun b hb => Classical.byContradiction fun hn => v ⟨b, hb, hn⟩ h

/-- 关键在“已成佛”：只有愿而未成佛，则保证不了任何人往生。 -/
theorem vow_alone_insufficient :
    ∃ (called born : Unit → Prop) (enlightened : Prop),
      Vow called born enlightened ∧ ∃ b, called b ∧ ¬ born b :=
  ⟨fun _ => True, fun _ => False, False, fun _ h => h, ⟨(), trivial, id⟩⟩

/-! ## “唯除五逆”与《观经》下品下生 -/

/-- 把“唯除”读作“必不得生”，则与《观经》五逆者亦得往生相矛盾。 -/
theorem exclusion_as_bar_inconsistent {called born grave : B → Prop}
    (bar : ∀ b, grave b → ¬ born b) (sutra : ∃ b, grave b ∧ called b ∧ born b) : False :=
  have ⟨b, hg, _, hb⟩ := sutra; bar b hg hb

/-- 读作“不在保证之列”，则两经相容：未造逆者必生，造逆者有生有不生。 -/
theorem exclusion_as_unguaranteed_consistent :
    ∃ (called born grave : Fin 3 → Prop),
      (∀ b, called b → ¬ grave b → born b) ∧ (∃ b, called b ∧ ¬ grave b) ∧
      (∃ b, grave b ∧ called b ∧ born b) ∧ (∃ b, grave b ∧ called b ∧ ¬ born b) :=
  ⟨fun _ => True, (· ≠ 2), (· ≠ 0), by decide, by decide, by decide, by decide⟩

/-! ## 往生不退，必至成佛

`m t` 是余惑。往生（时刻 `T`）之前可以进退不定；之后不退，且修必有功。 -/

structure Born (practice : Nat → Prop) (m : Nat → Nat) (T : Nat) : Prop where
  noBacksliding : ∀ t, T ≤ t → m (t + 1) ≤ m t
  effective : ∀ t, T ≤ t → practice t → m t ≠ 0 → m (t + 1) < m t

/-- **带业往生，必至成佛**：不论往生时余惑多少，往生后一再修行，余惑必尽。
与 `Path.backsliding_defeats_practice` 对照：净土补上的恰是“不退”。 -/
theorem birth_leads_to_buddhahood {practice m T} (h : Born practice m T)
    (hp : ∀ s, ∃ t, s ≤ t ∧ practice t) : ∃ N, ∀ t, N ≤ t → m t = 0 := by
  have ⟨N, hN⟩ := recurrent_practice_completes
    (practice := fun t => practice (T + t)) (m := fun t => m (T + t))
    (fun t => h.noBacksliding (T + t) (by omega))
    (fun t ht h0 => h.effective (T + t) (by omega) ht h0)
    (fun s => by
      have ⟨t, ht, hpt⟩ := hp (T + s)
      refine ⟨t - T, by omega, ?_⟩
      show practice (T + (t - T))
      rwa [show T + (t - T) = t by omega])
  refine ⟨T + N, fun t ht => ?_⟩
  have := hN (t - T) (by omega)
  rwa [show T + (t - T) = t by omega] at this

/-- 九品之别只在迟速：不间断修行，则至多再经“往生时的余惑量”那么多步。 -/
theorem grade_bounds_delay {practice m T} (h : Born practice m T) (hp : ∀ t, practice t) :
    m (T + m T) = 0 := by
  have := continuous_practice_bound (practice := fun _ => True) (m := fun t => m (T + t))
    (fun t => h.noBacksliding (T + t) (by omega))
    (fun t _ h0 => h.effective (T + t) (by omega) (hp _) h0) (fun _ => trivial)
  simpa using this

/-! ## 净土与佛性 -/

/-- 若人人可至净土，而净土中人人可至佛果，则一切众生悉有佛性。 -/
theorem open_pure_land_gives_buddha_nature {step : B → B → Prop} {buddha land : B → Prop}
    (enter : ∀ s, ∃ p, land p ∧ Reach step s p)
    (complete : ∀ p, land p → BuddhaNature step buddha p) :
    ∀ s, BuddhaNature step buddha s := by
  intro s
  have ⟨p, hp, hr⟩ := enter s
  have ⟨b, hb, hr'⟩ := complete p hp
  refine ⟨b, hb, ?_⟩
  clear hp enter complete
  induction hr with
  | refl => exact hr'
  | head hab _ ih => exact .head hab (ih hr')

/-! ## 回向与自作自受

两人（自、他）的功德账。回向把一份功德转给对方。 -/

inductive Deed | make (self : Bool) | enjoy (self : Bool) | dedicate (fromSelf : Bool)
  deriving DecidableEq
open Deed

/-- 账目 `(自, 他)`；没有功德时不能受用，也不能回向。 -/
def settle : Nat × Nat → List Deed → Option (Nat × Nat)
  | s, [] => some s
  | (a, b), make true :: l => settle (a + 1, b) l
  | (a, b), make false :: l => settle (a, b + 1) l
  | (a + 1, b), enjoy true :: l => settle (a, b) l
  | (a, b + 1), enjoy false :: l => settle (a, b) l
  | (a + 1, b), dedicate true :: l => settle (a, b + 1) l
  | (a, b + 1), dedicate false :: l => settle (a + 1, b) l
  | _, _ :: _ => none

/-- **缺口**：一有回向，个人层面的“未作不得”便不再成立：他人未作而得受用。 -/
theorem dedication_breaks_individual_ledger :
    ∃ l s, settle (0, 0) l = some s ∧ enjoy false ∈ l ∧ make false ∉ l :=
  ⟨[make true, dedicate true, enjoy false], (0, 0), rfl, by decide, by decide⟩

/-- **总量仍守恒**：两人合计，所作 = 所受 + 所余。 -/
theorem dedication_conserves_total : ∀ (l : List Deed) (a b a' b' : Nat),
    settle (a, b) l = some (a', b') →
    a + b + l.count (make true) + l.count (make false) =
      l.count (enjoy true) + l.count (enjoy false) + a' + b' := by
  intro l
  induction l with
  | nil => intro a b a' b' h; simp [settle] at h; simp [h.1, h.2]
  | cons d l ih =>
    intro a b a' b' h
    cases d with
    | make s => cases s <;> rw [settle] at h <;> have := ih _ _ _ _ h <;> simp <;> omega
    | enjoy s =>
      cases s
      · cases b with
        | zero => simp [settle] at h
        | succ b => rw [settle] at h; have := ih _ _ _ _ h; simp; omega
      · cases a with
        | zero => simp [settle] at h
        | succ a => rw [settle] at h; have := ih _ _ _ _ h; simp; omega
    | dedicate s =>
      cases s
      · cases b with
        | zero => simp [settle] at h
        | succ b => rw [settle] at h; have := ih _ _ _ _ h; simp; omega
      · cases a with
        | zero => simp [settle] at h
        | succ a => rw [settle] at h; have := ih _ _ _ _ h; simp; omega

end Buddhism.PureLand
