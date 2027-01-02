import Mathlib

/-! # Safety of single-decree Paxos (77)

Agents have local states and communicate only through a network, which may lose, duplicate and reorder
messages. The system is a transition system; agreement is proved for every reachable state. -/

namespace Discipline.Paxos

variable {A L V : Type*}

/-- Messages. Ballots are natural numbers; each ballot belongs to one proposer, so that a ballot number
also names the sender of `prepare` and `accept` and the receiver of `promise`. -/
inductive Msg (A V : Type*)
  /-- Phase 1a: the owner of ballot `b` asks for promises. -/
  | prepare (b : ℕ)
  /-- Phase 1b: acceptor `a` promises to ignore ballots below `b` and reports its last vote. -/
  | promise (b : ℕ) (a : A) (last : Option (ℕ × V))
  /-- Phase 2a: the owner of ballot `b` asks for votes for `v`. -/
  | accept (b : ℕ) (v : V)
  /-- Phase 2b: acceptor `a` has voted for `v` in ballot `b`. -/
  | accepted (b : ℕ) (a : A) (v : V)

/-- The global state: the local states of the agents and the messages in transit. -/
structure State (A L V : Type*) where
  /-- acceptor: the highest ballot it has taken part in -/
  promised : A → WithBot ℕ
  /-- acceptor: its last vote -/
  vote : A → Option (ℕ × V)
  /-- owner of a ballot: the promises received -/
  promises : ℕ → Set (A × Option (ℕ × V))
  /-- owner of a ballot: the value it has proposed -/
  proposed : ℕ → Option V
  /-- learner: the votes it has heard of -/
  heard : L → Set (ℕ × A × V)
  /-- learner: the values it has decided -/
  decided : L → Set V
  /-- messages in transit, with multiplicity and without order -/
  net : Multiset (Msg A V)

/-- Nothing has happened yet. -/
def init : State A L V where
  promised _ := ⊥
  vote _ := none
  promises _ := ∅
  proposed _ := none
  heard _ := ∅
  decided _ := ∅
  net := 0

/-- The rule by which the owner of a ballot chooses its value: the answers `rep` of a quorum `Q` contain
either no vote, and then `v` is arbitrary, or `v` is the value of a vote with the highest ballot. -/
def Choice (Q : Set A) (rep : A → Option (ℕ × V)) (v : V) : Prop :=
  (∀ a ∈ Q, rep a = none) ∨
    ∃ a ∈ Q, ∃ c, rep a = some (c, v) ∧ ∀ a' ∈ Q, ∀ c' v', rep a' = some (c', v') → c' ≤ c

open Classical in
/-- The transitions. `quorum` is the family of sets of acceptors that count as quorums. Receiving a
message removes one copy of it from the network. An agent that has crashed is one that takes no more
steps. -/
inductive Step (quorum : Set (Set A)) : State A L V → State A L V → Prop
  /-- The network loses a message. -/
  | lose (s : State A L V) (m : Msg A V) (n) (h : s.net = m ::ₘ n) : Step quorum s { s with net := n }
  /-- The network duplicates a message. -/
  | duplicate (s : State A L V) (m : Msg A V) (h : m ∈ s.net) : Step quorum s { s with net := m ::ₘ s.net }
  /-- Phase 1a; this may be repeated. -/
  | prepare (s : State A L V) (b : ℕ) : Step quorum s { s with net := .prepare b ::ₘ s.net }
  /-- Phase 1b: an acceptor answers a `prepare` above every ballot it has taken part in. -/
  | promise (s : State A L V) (a : A) (b : ℕ) (n) (h : s.net = .prepare b ::ₘ n) (hb : s.promised a < b) :
      Step quorum s { s with
        promised := Function.update s.promised a b
        net := .promise b a (s.vote a) ::ₘ n }
  /-- The owner of ballot `b` receives a promise. -/
  | collect (s : State A L V) (a : A) (b : ℕ) (l) (n) (h : s.net = .promise b a l ::ₘ n) :
      Step quorum s { s with
        promises := Function.update s.promises b (insert (a, l) (s.promises b))
        net := n }
  /-- Phase 2a: with promises from a quorum, the owner of ballot `b` proposes one value, once. -/
  | propose (s : State A L V) (b : ℕ) (v : V) (Q : Set A) (rep : A → Option (ℕ × V)) (hQ : Q ∈ quorum)
      (hnew : s.proposed b = none) (hrep : ∀ a ∈ Q, (a, rep a) ∈ s.promises b)
      (hv : Choice Q rep v) :
      Step quorum s { s with
        proposed := Function.update s.proposed b (some v)
        net := .accept b v ::ₘ s.net }
  /-- Phase 2b: an acceptor votes unless it has promised not to. -/
  | vote (s : State A L V) (a : A) (b : ℕ) (v : V) (n) (h : s.net = .accept b v ::ₘ n) (hb : s.promised a ≤ b) :
      Step quorum s { s with
        promised := Function.update s.promised a b
        vote := Function.update s.vote a (some (b, v))
        net := .accepted b a v ::ₘ n }
  /-- A learner receives a vote. -/
  | hear (s : State A L V) (l : L) (a : A) (b : ℕ) (v : V) (n) (h : s.net = .accepted b a v ::ₘ n) :
      Step quorum s { s with
        heard := Function.update s.heard l (insert (b, a, v) (s.heard l))
        net := n }
  /-- A learner that has heard of votes of a quorum for `v` in one ballot decides `v`. -/
  | decide (s : State A L V) (l : L) (b : ℕ) (v : V) (Q : Set A) (hQ : Q ∈ quorum)
      (h : ∀ a ∈ Q, (b, a, v) ∈ s.heard l) :
      Step quorum s { s with decided := Function.update s.decided l (insert v (s.decided l)) }

/-- The states that can occur in some execution. -/
def Reachable (quorum : Set (Set A)) (s : State A L V) : Prop :=
  Relation.ReflTransGen (Step quorum) init s

/-- Acceptor `a` has voted for `v` in ballot `b`, according to the set `H` of messages ever sent. -/
def Voted (H : Set (Msg A V)) (a : A) (b : ℕ) (v : V) : Prop := .accepted b a v ∈ H

/-- No value other than `v` can still win ballot `c`: some quorum consists of acceptors that voted for
`v` in ballot `c`, or have not voted in it and never will. -/
def SafeAt (quorum : Set (Set A)) (s : State A L V) (H : Set (Msg A V)) (c : ℕ) (v : V) : Prop :=
  ∃ Q ∈ quorum, ∀ a ∈ Q, Voted H a c v ∨ ((c : WithBot ℕ) < s.promised a ∧ ∀ v', ¬ Voted H a c v')

/-- The inductive invariant; `H` is the set of all messages ever sent, whatever became of them. -/
structure Inv (quorum : Set (Set A)) (s : State A L V) (H : Set (Msg A V)) : Prop where
  net : ∀ m ∈ s.net, m ∈ H
  promises : ∀ b a l, (a, l) ∈ s.promises b → .promise b a l ∈ H
  heard : ∀ l b a v, (b, a, v) ∈ s.heard l → Voted H a b v
  accept_iff : ∀ b v, .accept b v ∈ H ↔ s.proposed b = some v
  voted_accept : ∀ a b v, Voted H a b v → .accept b v ∈ H
  voted_le : ∀ a b v, Voted H a b v →
    (b : WithBot ℕ) ≤ s.promised a ∧ ∃ c w, s.vote a = some (c, w) ∧ b ≤ c
  vote_voted : ∀ a c w, s.vote a = some (c, w) → Voted H a c w
  promise_le : ∀ (b : ℕ) a l, .promise b a l ∈ H → (b : WithBot ℕ) ≤ s.promised a
  promise_last : ∀ b a l, .promise b a l ∈ H → ∀ c v, Voted H a c v → c < b →
    ∃ d w, l = some (d, w) ∧ c ≤ d
  promise_voted : ∀ b a d w, .promise b a (some (d, w)) ∈ H → Voted H a d w ∧ d < b
  safe : ∀ b v, .accept b v ∈ H → ∀ c < b, SafeAt quorum s H c v
  decided : ∀ l v, v ∈ s.decided l → ∃ b, ∃ Q ∈ quorum, ∀ a ∈ Q, Voted H a b v

theorem inv_init (quorum : Set (Set A)) : Inv quorum (init : State A L V) ∅ := by
  constructor <;> simp [init, Voted]

/-- Steps that send no new message and change neither acceptors nor proposals keep the invariant. -/
theorem Inv.passive {quorum : Set (Set A)} {s t : State A L V} {H : Set (Msg A V)}
    (h : Inv quorum s H) (e1 : t.promised = s.promised) (e2 : t.vote = s.vote)
    (e3 : t.proposed = s.proposed) (hn : ∀ m ∈ t.net, m ∈ H)
    (hp : ∀ b a l, (a, l) ∈ t.promises b → .promise b a l ∈ H)
    (hh : ∀ l b a v, (b, a, v) ∈ t.heard l → Voted H a b v)
    (hd : ∀ l v, v ∈ t.decided l → ∃ b, ∃ Q ∈ quorum, ∀ a ∈ Q, Voted H a b v) :
    Inv quorum t H where
  net := hn
  promises := hp
  heard := hh
  accept_iff := e3 ▸ h.accept_iff
  voted_accept := h.voted_accept
  voted_le := by rw [e1, e2]; exact h.voted_le
  vote_voted := e2 ▸ h.vote_voted
  promise_le := e1 ▸ h.promise_le
  promise_last := h.promise_last
  promise_voted := h.promise_voted
  safe := by unfold SafeAt; rw [e1]; exact h.safe
  decided := hd

theorem Inv.unique {quorum : Set (Set A)} {s : State A L V} {H : Set (Msg A V)}
    (h : Inv quorum s H) {a a' : A} {b : ℕ} {v v' : V} (h1 : Voted H a b v) (h2 : Voted H a' b v') :
    v = v' := by
  have e1 := (h.accept_iff b v).1 (h.voted_accept _ _ _ h1)
  have e2 := (h.accept_iff b v').1 (h.voted_accept _ _ _ h2)
  exact Option.some.inj (e1.symm.trans e2)

/-- The heart of the proof: the value chosen in phase 2a is safe at all lower ballots. -/
theorem Inv.safe_choice {quorum : Set (Set A)} {s : State A L V} {H : Set (Msg A V)}
    (h : Inv quorum s H) {b : ℕ} {v : V} {Q : Set A} {rep : A → Option (ℕ × V)} (hQ : Q ∈ quorum)
    (hrep : ∀ a ∈ Q, (a, rep a) ∈ s.promises b) (hv : Choice Q rep v) {c : ℕ} (hc : c < b) :
    SafeAt quorum s H c v := by
  have hsent : ∀ a ∈ Q, Msg.promise b a (rep a) ∈ H := fun a ha => h.promises _ _ _ (hrep a ha)
  have hlt : ∀ a ∈ Q, (c : WithBot ℕ) < s.promised a := fun a ha =>
    (WithBot.coe_lt_coe.2 hc).trans_le (h.promise_le b a (rep a) (hsent a ha))
  rcases hv with hv | ⟨a₀, ha₀, d, hd, hmax⟩
  · refine ⟨Q, hQ, fun a ha => .inr ⟨hlt a ha, fun v' hv' => ?_⟩⟩
    obtain ⟨d, w, e, -⟩ := h.promise_last _ _ _ (hsent a ha) _ _ hv' hc
    rw [hv a ha] at e
    cases e
  · have hv₀ := (h.promise_voted b a₀ d v (hd ▸ hsent a₀ ha₀)).1
    rcases lt_or_ge c d with hcd | hcd
    · exact h.safe d v (h.voted_accept _ _ _ hv₀) c hcd
    · refine ⟨Q, hQ, fun a ha => ?_⟩
      by_cases hex : ∃ v', Voted H a c v'
      · obtain ⟨v', hv'⟩ := hex
        obtain ⟨d', w, e, hle⟩ := h.promise_last _ _ _ (hsent a ha) _ _ hv' hc
        obtain rfl : c = d := le_antisymm (hle.trans (hmax a ha _ _ e)) hcd
        exact .inl (h.unique hv₀ hv' ▸ hv')
      · exact .inr ⟨hlt a ha, fun v' hv' => hex ⟨v', hv'⟩⟩

theorem Inv.step {quorum : Set (Set A)} {s t : State A L V} {H : Set (Msg A V)}
    (h : Inv quorum s H) (hst : Step quorum s t) : ∃ H', Inv quorum t H' := by
  classical
  cases hst with
  | lose m n hn =>
    exact ⟨H, h.passive rfl rfl rfl (fun m' hm' => h.net _ (hn ▸ Multiset.mem_cons_of_mem hm'))
      h.promises h.heard h.decided⟩
  | duplicate m hm =>
    refine ⟨H, h.passive rfl rfl rfl (fun m' hm' => ?_) h.promises h.heard h.decided⟩
    rcases Multiset.mem_cons.1 hm' with rfl | hm'
    exacts [h.net _ hm, h.net _ hm']
  | prepare b =>
    refine ⟨insert (.prepare b) H, ?_⟩
    have hV : ∀ a c v, Voted (insert (.prepare b) H) a c v ↔ Voted H a c v := by simp [Voted]
    constructor <;> simp only [hV, SafeAt, Set.mem_insert_iff, Multiset.mem_cons, reduceCtorEq, false_or]
    · rintro m (rfl | hm)
      exacts [.inl rfl, .inr (h.net _ hm)]
    exacts [h.promises, h.heard, h.accept_iff, h.voted_accept, h.voted_le, h.vote_voted, h.promise_le,
      h.promise_last, h.promise_voted, h.safe, h.decided]
  | promise a b n hn hb =>
    refine ⟨insert (.promise b a (s.vote a)) H, ?_⟩
    have hV : ∀ a' c v, Voted (insert (.promise b a (s.vote a)) H) a' c v ↔ Voted H a' c v := by
      simp [Voted]
    have hup : ∀ a', s.promised a' ≤ Function.update s.promised a (b : WithBot ℕ) a' := fun a' => by
      by_cases e : a' = a
      · subst e; simpa using hb.le
      · simp [e]
    constructor <;> simp only [hV, SafeAt, Set.mem_insert_iff, Multiset.mem_cons, reduceCtorEq,
      false_or, Msg.promise.injEq]
    · rintro m (rfl | hm)
      exacts [.inl rfl, .inr (h.net _ (hn ▸ Multiset.mem_cons_of_mem hm))]
    · exact fun b a l hl => .inr (h.promises b a l hl)
    · exact h.heard
    · exact h.accept_iff
    · exact h.voted_accept
    · exact fun a' c v hv => ⟨(h.voted_le a' c v hv).1.trans (hup a'), (h.voted_le a' c v hv).2⟩
    · exact h.vote_voted
    · rintro b' a' l (⟨rfl, rfl, rfl⟩ | hl)
      · simp
      · exact (h.promise_le _ _ _ hl).trans (hup a')
    · rintro b' a' l (⟨rfl, rfl, rfl⟩ | hl) c v hv hc
      · exact (h.voted_le _ _ _ hv).2
      · exact h.promise_last _ _ _ hl _ _ hv hc
    · rintro b' a' d w (⟨rfl, rfl, hl⟩ | hl)
      · have hd := h.vote_voted _ _ _ hl.symm
        exact ⟨hd, WithBot.coe_lt_coe.1 ((h.voted_le _ _ _ hd).1.trans_lt hb)⟩
      · exact h.promise_voted _ _ _ _ hl
    · intro b' v hv c hc
      obtain ⟨Q, hQ, hQ'⟩ := h.safe b' v hv c hc
      exact ⟨Q, hQ, fun a' ha' => (hQ' a' ha').imp_right fun x => ⟨x.1.trans_le (hup a'), x.2⟩⟩
    · exact h.decided
  | collect a b l n hn =>
    refine ⟨H, h.passive rfl rfl rfl (fun m' hm' => h.net _ (hn ▸ Multiset.mem_cons_of_mem hm'))
      (fun b' a' l' hl' => ?_) h.heard h.decided⟩
    by_cases e : b' = b
    · subst e
      simp only [Function.update_self, Set.mem_insert_iff, Prod.mk.injEq] at hl'
      rcases hl' with ⟨rfl, rfl⟩ | hl'
      · exact h.net _ (hn ▸ Multiset.mem_cons_self _ _)
      · exact h.promises _ _ _ hl'
    · simp only [Function.update_of_ne e] at hl'
      exact h.promises _ _ _ hl'
  | propose b v Q rep hQ hnew hrep hv =>
    refine ⟨insert (.accept b v) H, ?_⟩
    have hV : ∀ a' c v', Voted (insert (.accept b v) H) a' c v' ↔ Voted H a' c v' := by simp [Voted]
    constructor <;> simp only [hV, SafeAt, Set.mem_insert_iff, Multiset.mem_cons, reduceCtorEq,
      false_or, Msg.accept.injEq]
    · rintro m (rfl | hm)
      exacts [.inl rfl, .inr (h.net _ hm)]
    · exact h.promises
    · exact h.heard
    · intro b' v'
      by_cases e : b' = b
      · subst e
        have : ¬ Msg.accept b' v' ∈ H := fun hm => by simp [(h.accept_iff _ _).1 hm] at hnew
        simp [this, eq_comm]
      · simp [e, h.accept_iff]
    · exact fun a c v' hv' => .inr (h.voted_accept _ _ _ hv')
    · exact h.voted_le
    · exact h.vote_voted
    · exact h.promise_le
    · exact h.promise_last
    · exact h.promise_voted
    · rintro b' v' (⟨rfl, rfl⟩ | hm) c hc
      · exact h.safe_choice hQ hrep hv hc
      · exact h.safe _ _ hm c hc
    · exact h.decided
  | vote a b v n hn hb =>
    have hacc : Msg.accept b v ∈ H := h.net _ (hn ▸ Multiset.mem_cons_self _ _)
    refine ⟨insert (.accepted b a v) H, ?_⟩
    have hV : ∀ a' c v', Voted (insert (.accepted b a v) H) a' c v' ↔
        (c = b ∧ a' = a ∧ v' = v) ∨ Voted H a' c v' := by simp [Voted]
    have hup : ∀ a', s.promised a' ≤ Function.update s.promised a (b : WithBot ℕ) a' := fun a' => by
      by_cases e : a' = a
      · subst e; simpa using hb
      · simp [e]
    constructor <;> simp only [hV, SafeAt, Set.mem_insert_iff, Multiset.mem_cons, reduceCtorEq,
      false_or]
    · rintro m (rfl | hm)
      exacts [.inl rfl, .inr (h.net _ (hn ▸ Multiset.mem_cons_of_mem hm))]
    · exact h.promises
    · exact fun l b' a' v' hl => .inr (h.heard _ _ _ _ hl)
    · exact h.accept_iff
    · rintro a' b' v' (⟨rfl, rfl, rfl⟩ | hv')
      exacts [hacc, h.voted_accept _ _ _ hv']
    · rintro a' b' v' (⟨rfl, rfl, rfl⟩ | hv')
      · simp
      · have hle := (h.voted_le _ _ _ hv').1
        refine ⟨hle.trans (hup a'), ?_⟩
        by_cases e : a' = a
        · subst e
          exact ⟨b, v, by simp, WithBot.coe_le_coe.1 (hle.trans hb)⟩
        · simpa [e] using (h.voted_le _ _ _ hv').2
    · intro a' c w hw
      by_cases e : a' = a
      · subst e
        simp only [Function.update_self, Option.some.injEq, Prod.mk.injEq] at hw
        exact .inl ⟨hw.1.symm, rfl, hw.2.symm⟩
      · simp only [Function.update_of_ne e] at hw
        exact .inr (h.vote_voted _ _ _ hw)
    · exact fun b' a' l hl => (h.promise_le _ _ _ hl).trans (hup a')
    · rintro b' a' l hl c v' (⟨rfl, rfl, rfl⟩ | hv') hc
      · have : b' ≤ c := by exact_mod_cast (h.promise_le _ _ _ hl).trans hb
        omega
      · exact h.promise_last _ _ _ hl _ _ hv' hc
    · exact fun b' a' d w hl => ⟨.inr (h.promise_voted _ _ _ _ hl).1, (h.promise_voted _ _ _ _ hl).2⟩
    · intro b' v' hv' c hc
      obtain ⟨Q, hQ, hQ'⟩ := h.safe b' v' hv' c hc
      refine ⟨Q, hQ, fun a' ha' => ?_⟩
      rcases hQ' a' ha' with hx | ⟨hx, hy⟩
      · exact .inl (.inr hx)
      · refine .inr ⟨hx.trans_le (hup a'), ?_⟩
        rintro v'' (⟨rfl, rfl, rfl⟩ | hz)
        exacts [absurd hb (not_le.2 hx), hy _ hz]
    · intro l v' hv'
      obtain ⟨b', Q, hQ, hQ'⟩ := h.decided l v' hv'
      exact ⟨b', Q, hQ, fun a' ha' => .inr (hQ' a' ha')⟩
  | hear l a b v n hn =>
    refine ⟨H, h.passive rfl rfl rfl (fun m' hm' => h.net _ (hn ▸ Multiset.mem_cons_of_mem hm'))
      h.promises (fun l' b' a' v' hl' => ?_) h.decided⟩
    by_cases e : l' = l
    · subst e
      simp only [Function.update_self, Set.mem_insert_iff, Prod.mk.injEq] at hl'
      rcases hl' with ⟨rfl, rfl, rfl⟩ | hl'
      · exact h.net _ (hn ▸ Multiset.mem_cons_self _ _)
      · exact h.heard _ _ _ _ hl'
    · simp only [Function.update_of_ne e] at hl'
      exact h.heard _ _ _ _ hl'
  | decide l b v Q hQ hl =>
    refine ⟨H, h.passive rfl rfl rfl h.net h.promises h.heard fun l' v' hv' => ?_⟩
    by_cases e : l' = l
    · subst e
      simp only [Function.update_self, Set.mem_insert_iff] at hv'
      rcases hv' with rfl | hv'
      · exact ⟨b, Q, hQ, fun a ha => h.heard _ _ _ _ (hl a ha)⟩
      · exact h.decided _ _ hv'
    · simp only [Function.update_of_ne e] at hv'
      exact h.decided _ _ hv'

theorem Reachable.inv {quorum : Set (Set A)} {s : State A L V} (h : Reachable quorum s) :
    ∃ H, Inv quorum s H := by
  induction h with
  | refl => exact ⟨∅, inv_init quorum⟩
  | tail _ hst ih => obtain ⟨H, hH⟩ := ih; exact hH.step hst

/-- Entry 77, **consensus safety**: in every reachable state of single-decree Paxos, over a network that
may lose, duplicate and reorder messages, all values decided by any learners are equal. The only
assumption on quorums is that any two of them have a common acceptor. The model itself assumes that agents
keep their state, that no message is forged, and that each ballot proposes at most one value. -/
theorem agreement {quorum : Set (Set A)}
    (hquorum : ∀ Q ∈ quorum, ∀ Q' ∈ quorum, (Q ∩ Q').Nonempty)
    {s : State A L V} (hs : Reachable quorum s) {l l' : L} {v v' : V}
    (h : v ∈ s.decided l) (h' : v' ∈ s.decided l') : v = v' := by
  obtain ⟨H, hH⟩ := hs.inv
  have key : ∀ {b b' : ℕ} {v v' : V} {Q Q' : Set A}, Q ∈ quorum → Q' ∈ quorum →
      (∀ a ∈ Q, Voted H a b v) → (∀ a ∈ Q', Voted H a b' v') → b < b' → v = v' := by
    intro b b' v v' Q Q' hQ hQ' hv hv' hlt
    obtain ⟨a, ha, -⟩ := hquorum Q' hQ' Q' hQ'
    obtain ⟨R, hR, hR'⟩ := hH.safe b' v' (hH.voted_accept _ _ _ (hv' a ha)) b hlt
    obtain ⟨x, hx, hxR⟩ := hquorum Q hQ R hR
    rcases hR' x hxR with hy | ⟨-, hy⟩
    · exact hH.unique (hv x hx) hy
    · exact absurd (hv x hx) (hy v)
  obtain ⟨b, Q, hQ, hv⟩ := hH.decided l v h
  obtain ⟨b', Q', hQ', hv'⟩ := hH.decided l' v' h'
  rcases lt_trichotomy b b' with hlt | rfl | hlt
  · exact key hQ hQ' hv hv' hlt
  · obtain ⟨a, ha, ha'⟩ := hquorum Q hQ Q' hQ'
    exact hH.unique (hv a ha) (hv' a ha')
  · exact (key hQ' hQ hv' hv hlt).symm

/-- The sets that contain more than half of the acceptors. -/
def majorities (A : Type*) [Fintype A] : Set (Set A) := {Q | Fintype.card A < 2 * Q.ncard}

/-- Two majorities have a common member, so `agreement` applies to majority quorums. -/
theorem majorities_inter [Fintype A] : ∀ Q ∈ majorities A, ∀ Q' ∈ majorities A, (Q ∩ Q').Nonempty := by
  intro Q hQ Q' hQ'
  simp only [majorities, Set.mem_setOf_eq] at hQ hQ'
  by_contra hne
  rw [Set.not_nonempty_iff_eq_empty, ← Set.disjoint_iff_inter_eq_empty] at hne
  have h1 := Set.ncard_union_eq hne (Set.toFinite _) (Set.toFinite _)
  have h2 := Set.ncard_le_ncard (Set.subset_univ (Q ∪ Q')) (Set.toFinite _)
  rw [Set.ncard_univ, Nat.card_eq_fintype_card] at h2
  omega

/-- Entry 77, **consensus safety** with majority quorums. -/
theorem agreement_majority [Fintype A] {s : State A L V} (hs : Reachable (majorities A) s) {l l' : L}
    {v v' : V} (h : v ∈ s.decided l) (h' : v' ∈ s.decided l') : v = v' :=
  agreement majorities_inter hs h h'

/-- The statement is not void: with three acceptors, a majority of two can decide any value. The run uses
the duplication of a message. -/
theorem can_decide (v : V) (l : L) :
    ∃ s : State (Fin 3) L V, Reachable (majorities (Fin 3)) s ∧ v ∈ s.decided l := by
  have hQ : ({0, 1} : Set (Fin 3)) ∈ majorities (Fin 3) := by simp [majorities, Set.ncard_pair]
  refine ⟨_, ((((((((((((Relation.ReflTransGen.refl.tail (.prepare _ 0)).tail
    (.promise _ 0 0 0 rfl ?_)).tail (.collect _ 0 0 none 0 rfl)).tail (.prepare _ 0)).tail
    (.promise _ 1 0 0 rfl ?_)).tail (.collect _ 1 0 none 0 rfl)).tail
    (.propose _ 0 v {0, 1} (fun _ => none) hQ rfl ?_ (.inl fun _ _ => rfl))).tail
    (.duplicate _ (.accept 0 v) ?_)).tail
    (.vote _ 0 0 v (.accept 0 v ::ₘ 0) rfl ?_)).tail (.hear _ l 0 0 v (.accept 0 v ::ₘ 0) rfl)).tail
    (.vote _ 1 0 v 0 rfl ?_)).tail (.hear _ l 1 0 v 0 rfl)).tail
    (.decide _ l 0 v {0, 1} hQ ?_), ?_⟩ <;> simp [init]

end Discipline.Paxos
