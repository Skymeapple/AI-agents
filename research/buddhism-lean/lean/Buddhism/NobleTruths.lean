/-! # 苦与取

`w t x`：时刻 `t` 事物 `x` 现有。`c x`：心执取 `x`，要求它常在。
苦 = 所执取者不在。这里只刻画由执取而来的苦，不含身体的痛受。 -/
namespace Buddhism.NobleTruths

variable {X : Type}

def Dukkha (w : Nat → X → Prop) (c : Nat → X → Prop) (t : Nat) : Prop := ∃ x, c t x ∧ ¬ w t x
/-- 诸行无常：每个事物在任何时刻之后都还会不在。 -/
def WorldImpermanent (w : Nat → X → Prop) : Prop := ∀ x t, ∃ t', t ≤ t' ∧ ¬ w t' x

/-- 无常故苦：在无常的世界里，持续的执取必然反复致苦。 -/
theorem clinging_brings_dukkha {w : Nat → X → Prop} (hw : WorldImpermanent w)
    {c : X → Prop} (hc : ∃ x, c x) (T : Nat) : ∃ t, T ≤ t ∧ Dukkha w (fun _ => c) t := by
  have ⟨x, hx⟩ := hc
  have ⟨t, ht, hn⟩ := hw x T
  exact ⟨t, ht, x, hx, hn⟩

/-- 不执取，则无论世界如何都无苦。 -/
theorem no_clinging_no_dukkha (w : Nat → X → Prop) {c : X → Prop} (hc : ∀ x, ¬ c x) (t : Nat) :
    ¬ Dukkha w (fun _ => c) t := fun ⟨x, hx, _⟩ => hc x hx

/-- **灭谛**：在无常的世界里，对持续的执取而言，苦永息当且仅当无所执取。 -/
theorem cessation_iff {w : Nat → X → Prop} (hw : WorldImpermanent w) (c : X → Prop) :
    (∃ T, ∀ t, T ≤ t → ¬ Dukkha w (fun _ => c) t) ↔ ∀ x, ¬ c x := by
  constructor
  · intro ⟨T, hT⟩ x hx
    have ⟨t, ht, hd⟩ := clinging_brings_dukkha hw ⟨x, hx⟩ T
    exact hT t ht hd
  · exact fun hc => ⟨0, fun t _ => no_clinging_no_dukkha w hc t⟩

/-- 无常这个前提不可少：在常住的世界里，执取不致苦。 -/
theorem permanence_would_permit_clinging :
    ∃ (w : Nat → Unit → Prop) (c : Unit → Prop),
      (∃ x, c x) ∧ ∀ t, ¬ Dukkha w (fun _ => c) t :=
  ⟨fun _ _ => True, fun _ => True, ⟨(), trivial⟩, fun _ ⟨_, _, h⟩ => h trivial⟩

/-- **缺口**：若执取能随时改换对象，只抓当下现有之物，则世界虽无常，此义之苦也不生。
因此集谛需要“执取具有持续性”这一前提。 -/
theorem chasing_escapes :
    ∃ (w c : Nat → Bool → Prop), WorldImpermanent w ∧ (∀ t, ∃ x, c t x) ∧
      ∀ t, ¬ Dukkha w c t := by
  refine ⟨fun t x => (t % 2 == 0) = x, fun t x => (t % 2 == 0) = x, ?_, fun t => ⟨_, rfl⟩,
    fun t ⟨x, h, hn⟩ => hn h⟩
  intro x t
  by_cases h : (t % 2 == 0) = x
  · refine ⟨t + 1, by omega, ?_⟩
    rcases Nat.mod_two_eq_zero_or_one t with h' | h'
    · have : (t + 1) % 2 = 1 := by omega
      simp [h'] at h; simp [this, ← h]
    · have : (t + 1) % 2 = 0 := by omega
      simp [h'] at h; simp [this, ← h]
  · exact ⟨t, Nat.le_refl t, h⟩

end Buddhism.NobleTruths
