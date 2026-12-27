/-! # 十二因缘

十二支排成一环，时间离散。一支在下一刻现起，当且仅当它的前一支此刻现起
（“此有故彼有，此无故彼无”），并且它没有被修行截断。 -/
namespace Buddhism.Causation

/-- 十二支：无明、行、识、名色、六入、触、受、爱、取、有、生、老死。 -/
inductive Link
  | ignorance | formations | consciousness | nameForm | senses | contact
  | feeling | craving | grasping | becoming | birth | agingDeath
  deriving DecidableEq, Repr
open Link

def pos : Link → Nat
  | ignorance => 0 | formations => 1 | consciousness => 2 | nameForm => 3
  | senses => 4 | contact => 5 | feeling => 6 | craving => 7
  | grasping => 8 | becoming => 9 | birth => 10 | agingDeath => 11

/-- 前一支。无明之前是老死：这是“轮”回。 -/
def prev : Link → Link
  | ignorance => agingDeath | formations => ignorance | consciousness => formations
  | nameForm => consciousness | senses => nameForm | contact => senses
  | feeling => contact | craving => feeling | grasping => craving
  | becoming => grasping | birth => becoming | agingDeath => birth

def back : Nat → Link → Link
  | 0, n => n
  | i + 1, n => back i (prev n)

/-- 单向链：无明是外部输入，其余各支由前一支决定。 -/
def Chain (p : Nat → Link → Prop) : Prop :=
  ∀ t n, n ≠ ignorance → (p (t + 1) n ↔ p t (prev n))

/-- 环：`cut` 是被截断的支。 -/
def Ring (cut : Link → Prop) (p : Nat → Link → Prop) : Prop :=
  ∀ t n, p (t + 1) n ↔ p t (prev n) ∧ ¬ cut n

/-- 第 `k` 支恰好晚 `k` 步反映无明的有无。 -/
theorem chain_delay {p} (h : Chain p) (t : Nat) (n : Link) :
    p (t + pos n) n ↔ p t ignorance := by
  have key : ∀ m, m ≠ ignorance → (p (t + pos (prev m)) (prev m) ↔ p t ignorance) →
      (p (t + pos m) m ↔ p t ignorance) := by
    intro m hm ih
    have e : t + pos m = (t + pos (prev m)) + 1 := by
      cases m <;> first | exact absurd rfl hm | rfl
    rw [e, h _ _ hm]; exact ih
  have h0 : p (t + pos ignorance) ignorance ↔ p t ignorance := Iff.rfl
  have h1 := key formations (by decide) h0
  have h2 := key consciousness (by decide) h1
  have h3 := key nameForm (by decide) h2
  have h4 := key senses (by decide) h3
  have h5 := key contact (by decide) h4
  have h6 := key feeling (by decide) h5
  have h7 := key craving (by decide) h6
  have h8 := key grasping (by decide) h7
  have h9 := key becoming (by decide) h8
  have h10 := key birth (by decide) h9
  have h11 := key agingDeath (by decide) h10
  cases n <;> assumption

/-- 流转门：无明一直在，则各支依次一直在。 -/
theorem arising {p} (h : Chain p) {T} (hi : ∀ t, T ≤ t → p t ignorance) (n : Link) :
    ∀ t, T + pos n ≤ t → p t n := by
  intro t ht
  have := (chain_delay h (t - pos n) n).2 (hi _ (by omega))
  rwa [Nat.sub_add_cancel (by omega)] at this

/-- 还灭门：无明灭，则各支依次灭。 -/
theorem ceasing {p} (h : Chain p) {T} (hi : ∀ t, T ≤ t → ¬ p t ignorance) (n : Link) :
    ∀ t, T + pos n ≤ t → ¬ p t n := by
  intro t ht hp
  apply hi (t - pos n) (by omega)
  apply (chain_delay h (t - pos n) n).1
  rwa [Nat.sub_add_cancel (by omega)]

theorem ring_back {cut p} (h : Ring cut p) :
    ∀ i t n, p (t + i) n → p t (back i n) ∧ ∀ j, j < i → ¬ cut (back j n) := by
  intro i
  induction i with
  | zero => intro t n hp; exact ⟨hp, fun j hj => absurd hj (Nat.not_lt_zero j)⟩
  | succ i ih =>
    intro t n hp
    have ⟨h1, h2⟩ := (h (t + i) n).1 hp
    have ⟨h3, h4⟩ := ih t (prev n) h1
    refine ⟨h3, ?_⟩
    intro j hj
    cases j with
    | zero => exact h2
    | succ j => exact h4 j (by omega)

/-- 从任一支往回走，十二步之内必经过每一支。 -/
theorem visits_all (n k : Link) : ∃ j, j < 12 ∧ back j n = k := by
  have ⟨j, hj⟩ : ∃ j : Fin 12, back j.val n = k := by cases n <;> cases k <;> decide
  exact ⟨j.val, j.isLt, hj⟩

/-- **断一支则全轮止**：截断任意一支，十二步后各支全灭，不再复起。 -/
theorem cut_one_ends_all {cut p} (h : Ring cut p) {k} (hk : cut k) :
    ∀ t, 12 ≤ t → ∀ n, ¬ p t n := by
  intro t ht n hp
  have e : t = (t - 12) + 12 := by omega
  rw [e] at hp
  have ⟨_, h2⟩ := ring_back h 12 _ n hp
  have ⟨j, hj, hb⟩ := visits_all n k
  exact h2 j hj (hb ▸ hk)

/-- 十二步这个界不能再小：存在截断无明后第 11 步老死仍在的环。 -/
theorem twelve_is_tight :
    ∃ p, Ring (· = ignorance) p ∧ p 11 agingDeath := by
  refine ⟨fun t n => t ≤ pos n, ?_, Nat.le_refl 11⟩
  intro t n
  cases n <;> simp [pos, prev]

/-- 不截断则状态以十二为周期重复。 -/
theorem uncut_periodic {p} (h : Ring (fun _ => False) p) (t : Nat) (n : Link) :
    p (t + 12) n ↔ p t n := by
  have step : ∀ t n, p (t + 1) n ↔ p t (prev n) := fun t n => by simp [h t n]
  have e : t + 12 = t+1+1+1+1+1+1+1+1+1+1+1+1 := rfl
  rw [e]; simp only [step]
  cases n <;> exact Iff.rfl

/-- **轮回无尽**：不截断，只要曾有一支现起，就永远有一支现起。 -/
theorem uncut_endless {p} (h : Ring (fun _ => False) p) (h0 : ∃ n, p 0 n) :
    ∀ t, ∃ n, p t n := by
  intro t
  induction t with
  | zero => exact h0
  | succ t ih =>
    have ⟨m, hm⟩ := ih
    have ⟨n, hn⟩ : ∃ n, prev n = m := by
      cases m
      case ignorance => exact ⟨formations, rfl⟩
      case formations => exact ⟨consciousness, rfl⟩
      case consciousness => exact ⟨nameForm, rfl⟩
      case nameForm => exact ⟨senses, rfl⟩
      case senses => exact ⟨contact, rfl⟩
      case contact => exact ⟨feeling, rfl⟩
      case feeling => exact ⟨craving, rfl⟩
      case craving => exact ⟨grasping, rfl⟩
      case grasping => exact ⟨becoming, rfl⟩
      case becoming => exact ⟨birth, rfl⟩
      case birth => exact ⟨agingDeath, rfl⟩
      case agingDeath => exact ⟨ignorance, rfl⟩
    exact ⟨n, (h t n).2 ⟨hn ▸ hm, id⟩⟩

end Buddhism.Causation
