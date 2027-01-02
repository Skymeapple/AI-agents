/-! # 三法印中的无常与无我

一个法建模为随离散时间变化的过程 `Nat → V`。 -/
namespace Buddhism.Marks

/-- 常。 -/
def Permanent {V : Type} (x : Nat → V) : Prop := ∀ t, x t = x 0
/-- 无常：任何时刻的状态，以后总会改变。 -/
def Impermanent {V : Type} (x : Nat → V) : Prop := ∀ t, ∃ t', t < t' ∧ x t' ≠ x t
/-- 刹那灭：每一刻都改变。 -/
def Momentary {V : Type} (x : Nat → V) : Prop := ∀ t, x (t + 1) ≠ x t

/-- 五蕴：色、受、想、行、识。 -/
inductive Skandha | form | feeling | perception | formations | consciousness
  deriving DecidableEq, Repr

theorem impermanent_not_permanent {V : Type} {x : Nat → V} (h : Impermanent x) :
    ¬ Permanent x := by
  intro hp
  have ⟨t', _, hne⟩ := h 0
  exact hne (hp t')

/-- **蕴中无常我**：五蕴皆无常，则没有一蕴是常住的我。 -/
theorem no_self_in_aggregates {V : Type} {p : Nat → Skandha → V}
    (h : ∀ k, Impermanent fun t => p t k) : ¬ ∃ k, Permanent fun t => p t k :=
  fun ⟨k, hk⟩ => impermanent_not_permanent (h k) hk

/-- **缺口**：五蕴皆无常，仍可有一个随五蕴而定、且不平凡的量保持不变。
所以仅凭“诸行无常”推不出“没有任何常住者”。 -/
theorem impermanent_parts_allow_invariant :
    ∃ (p : Nat → Skandha → Bool) (f : (Skandha → Bool) → Bool),
      (∀ k, Impermanent fun t => p t k) ∧ (∃ a b, f a ≠ f b) ∧
      Permanent fun t => f (p t) := by
  refine ⟨fun t k => if k = .form then t % 2 == 0 else !(t % 2 == 0),
    fun s => s .form != s .feeling, ?_, ⟨fun _ => true, fun k => k == .form, by decide⟩, ?_⟩
  · intro k t
    refine ⟨t + 1, by omega, ?_⟩
    rcases Nat.mod_two_eq_zero_or_one t with h | h
    · have h' : (t + 1) % 2 = 1 := by omega
      by_cases hk : k = .form <;> simp [h, h', hk]
    · have h' : (t + 1) % 2 = 0 := by omega
      by_cases hk : k = .form <;> simp [h, h', hk]
  · intro t
    rcases Nat.mod_two_eq_zero_or_one t with h | h <;> simp [h]

/-- 主宰义的我：下一刻的状态总等于所愿，与其他条件无关。
`step c w` 是在条件 `c` 下、意愿为 `w` 时的下一状态。 -/
def Sovereign {C V : Type} (step : C → V → V) : Prop := ∀ c w, step c w = w

/-- 《无我相经》的论证：结果若受条件左右，就不是主宰者。 -/
theorem conditioned_not_sovereign {C V : Type} {step : C → V → V}
    (h : ∃ c c' w, step c w ≠ step c' w) : ¬ Sovereign step := by
  intro hs
  have ⟨c, c', w, hne⟩ := h
  exact hne ((hs c w).trans (hs c' w).symm)

/-- 愿其不变而仍然变，就不是主宰者。这补上了从无常到无我的一步。 -/
theorem impermanent_not_sovereign {C V : Type} {step : C → V → V} {x : Nat → V}
    {c : Nat → C} {w : V} (hx : ∀ t, x (t + 1) = step (c t) w) (h : Impermanent x) :
    ¬ Sovereign step := by
  intro hs
  have ⟨t', ht, hne⟩ := h 1
  have e : ∀ t, x (t + 1) = w := fun t => (hx t).trans (hs _ _)
  apply hne
  have : t' = (t' - 1) + 1 := by omega
  rw [this, e, e 0]

theorem momentary_impermanent {V : Type} {x : Nat → V} (h : Momentary x) : Impermanent x :=
  fun t => ⟨t + 1, Nat.lt_succ_self t, h t⟩

/-- **无常推不出刹那灭**：刹那灭是更强的部派主张。 -/
theorem impermanent_not_momentary :
    ∃ x : Nat → Nat, Impermanent x ∧ ¬ Momentary x :=
  ⟨fun t => t / 2, fun t => ⟨t + 2, by omega, by show (t + 2) / 2 ≠ t / 2; omega⟩,
    fun h => h 0 rfl⟩

/-- 法称式论证：常住且不待他缘者，或恒时生果，或永不生果。 -/
theorem permanent_all_or_nothing {V : Type} {x : Nat → V} (h : Permanent x)
    (produces : V → Prop) : (∀ t, produces (x t)) ∨ (∀ t, ¬ produces (x t)) := by
  by_cases h0 : produces (x 0)
  · exact .inl fun t => h t ▸ h0
  · exact .inr fun t ht => h0 (h t ▸ ht)

/-- 若允许助缘，上述论证失效：常住者可以时而生果、时而不生。 -/
theorem auxiliaries_defeat_argument :
    ∃ (x : Nat → Unit) (aux : Nat → Bool) (produces : Unit → Bool → Prop),
      Permanent x ∧ (∃ t, produces (x t) (aux t)) ∧ (∃ t, ¬ produces (x t) (aux t)) :=
  ⟨fun _ => (), fun t => t == 0, fun _ b => b = true, fun _ => rfl, ⟨0, rfl⟩, ⟨1, by decide⟩⟩

end Buddhism.Marks
