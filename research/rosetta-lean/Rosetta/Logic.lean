import Rosetta.Syntax
/-!
# Proofs as data, and a checker for them

`check Γ p` returns the formula that `p` proves from hypotheses `Γ`, or `none`.
`check_sound`: whatever the checker accepts is true in every model of `Γ`.
-/
namespace Rosetta

/-! ## Substitution -/

def Term.has (x : Nat) : Term → Bool
  | .var n => n == x
  | .lit _ => false
  | .add a b | .mul a b => a.has x || b.has x

def Form.free (x : Nat) : Form → Bool
  | .tt | .ff => false
  | .eq a b | .le a b => a.has x || b.has x
  | .pred _ a => a.has x
  | .neg p => p.free x
  | .and p q | .or p q | .imp p q | .iff p q => p.free x || q.free x
  | .all y p | .ex y p => y != x && p.free x

def Term.subst : Term → Nat → Term → Term
  | .var n, x, s => if n = x then s else .var n
  | .lit n, _, _ => .lit n
  | .add a b, x, s => .add (a.subst x s) (b.subst x s)
  | .mul a b, x, s => .mul (a.subst x s) (b.subst x s)

/-- `none` when a variable of `s` would be captured by a quantifier. -/
def Form.subst (x : Nat) (s : Term) : Form → Option Form
  | .tt => some .tt
  | .ff => some .ff
  | .eq a b => some (.eq (a.subst x s) (b.subst x s))
  | .le a b => some (.le (a.subst x s) (b.subst x s))
  | .pred k a => some (.pred k (a.subst x s))
  | .neg p => (p.subst x s).map .neg
  | .and p q => (p.subst x s).bind fun p' => (q.subst x s).map (.and p')
  | .or p q => (p.subst x s).bind fun p' => (q.subst x s).map (.or p')
  | .imp p q => (p.subst x s).bind fun p' => (q.subst x s).map (.imp p')
  | .iff p q => (p.subst x s).bind fun p' => (q.subst x s).map (.iff p')
  | .all y p =>
      if y = x then some (.all y p)
      else if s.has y then none else (p.subst x s).map (.all y)
  | .ex y p =>
      if y = x then some (.ex y p)
      else if s.has y then none else (p.subst x s).map (.ex y)

theorem upd_same {D : Type} (ρ : Nat → D) (x : Nat) (d e : D) :
    upd (upd ρ x d) x e = upd ρ x e := by
  funext y; simp only [upd]; split <;> rfl

theorem upd_comm {D : Type} (ρ : Nat → D) {x y : Nat} (h : y ≠ x) (d e : D) :
    upd (upd ρ x d) y e = upd (upd ρ y e) x d := by
  funext z; simp only [upd]; split <;> split <;> simp_all

theorem Term.eval_upd {M : Model} {x : Nat} {t : Term} (h : t.has x = false)
    (ρ : Nat → M.D) (d : M.D) : t.eval M (upd ρ x d) = t.eval M ρ := by
  induction t <;> simp_all [Term.has, upd]

theorem Form.eval_upd {M : Model} {x : Nat} {p : Form} (h : p.free x = false) :
    ∀ (ρ : Nat → M.D) (d : M.D), p.eval M (upd ρ x d) ↔ p.eval M ρ := by
  induction p with
  | tt | ff => simp
  | eq a b | le a b =>
    simp [Form.free] at h
    simp [Term.eval_upd h.1, Term.eval_upd h.2]
  | pred k a => simp [Form.free] at h; simp [Term.eval_upd h]
  | neg p ih => simp [Form.free] at h; simp [ih h]
  | and p q ihp ihq | or p q ihp ihq | imp p q ihp ihq | iff p q ihp ihq =>
    simp [Form.free] at h; simp [ihp h.1, ihq h.2]
  | all y p ih | ex y p ih =>
    intro ρ d
    simp only [Form.eval]
    by_cases hy : y = x
    · subst hy; simp [upd_same]
    · simp [Form.free, hy] at h
      simp [upd_comm ρ hy, ih h]

theorem Term.eval_subst {M : Model} (x : Nat) (s t : Term) (ρ : Nat → M.D) :
    (t.subst x s).eval M ρ = t.eval M (upd ρ x (s.eval M ρ)) := by
  induction t with
  | var n => simp only [Term.subst, Term.eval, upd]; split <;> simp
  | _ => simp_all [Term.subst]

/-- Substituting in the text is the same as changing the assignment. -/
theorem Form.eval_subst {M : Model} (x : Nat) (s : Term) (p : Form) :
    ∀ {q : Form}, p.subst x s = some q →
      ∀ ρ : Nat → M.D, q.eval M ρ ↔ p.eval M (upd ρ x (s.eval M ρ)) := by
  induction p with
  | tt | ff => intro q h; simp [Form.subst] at h; subst h; simp
  | eq a b | le a b | pred k a =>
    intro q h; simp [Form.subst] at h; subst h; simp [Term.eval_subst]
  | neg p ih =>
    intro q h ρ
    simp [Form.subst] at h
    obtain ⟨p', hp, rfl⟩ := h
    simp [ih hp ρ]
  | and p q ihp ihq | or p q ihp ihq | imp p q ihp ihq | iff p q ihp ihq =>
    intro r h ρ
    simp only [Form.subst, Option.bind_eq_some_iff, Option.map_eq_some_iff] at h
    obtain ⟨p', hp, q', hq, rfl⟩ := h
    simp [ihp hp ρ, ihq hq ρ]
  | all y p ih | ex y p ih =>
    intro r h ρ
    simp only [Form.subst] at h
    split at h
    · rename_i hy; subst hy; simp at h; subst h; simp [upd_same]
    · rename_i hy
      split at h
      · simp at h
      · rename_i hs
        simp at h hs
        obtain ⟨p', hp, rfl⟩ := h
        simp [ih hp, Term.eval_upd hs, upd_comm ρ hy]

/-! ## Natural deduction -/

inductive Pf where
  | hyp (n : Nat)
  | trueI
  | falseE (goal : Form) (p : Pf)
  | em (a : Form)
  | negI (a : Form) (p : Pf)
  | negE (p q : Pf)
  | andI (p q : Pf)
  | andL (p : Pf)
  | andR (p : Pf)
  | orL (right : Form) (p : Pf)
  | orR (left : Form) (p : Pf)
  | orE (p q r : Pf)
  | impI (a : Form) (p : Pf)
  | impE (p q : Pf)
  | iffI (p q : Pf)
  | iffL (p : Pf)
  | iffR (p : Pf)
  | allI (x : Nat) (p : Pf)
  | allE (t : Term) (p : Pf)
  | exI (x : Nat) (body : Form) (t : Term) (p : Pf)
  | exE (p q : Pf)
  | refl (t : Term)
  /-- from `s = t` and `body[s/x]` get `body[t/x]` -/
  | rw (x : Nat) (body : Form) (p q : Pf)
deriving Repr

def check (Γ : List Form) : Pf → Option Form
  | .hyp n => Γ[n]?
  | .trueI => some .tt
  | .falseE g p => match check Γ p with | some .ff => some g | _ => none
  | .em a => some (.or a (.neg a))
  | .negI a p => match check (a :: Γ) p with | some .ff => some (.neg a) | _ => none
  | .negE p q =>
      match check Γ p, check Γ q with
      | some (.neg a), some b => if a = b then some .ff else none
      | _, _ => none
  | .andI p q =>
      match check Γ p, check Γ q with
      | some a, some b => some (.and a b)
      | _, _ => none
  | .andL p => match check Γ p with | some (.and a _) => some a | _ => none
  | .andR p => match check Γ p with | some (.and _ b) => some b | _ => none
  | .orL b p => match check Γ p with | some a => some (.or a b) | _ => none
  | .orR a p => match check Γ p with | some b => some (.or a b) | _ => none
  | .orE p q r =>
      match check Γ p with
      | some (.or a b) =>
          match check (a :: Γ) q, check (b :: Γ) r with
          | some c, some d => if c = d then some c else none
          | _, _ => none
      | _ => none
  | .impI a p => match check (a :: Γ) p with | some b => some (.imp a b) | _ => none
  | .impE p q =>
      match check Γ p, check Γ q with
      | some (.imp a b), some c => if a = c then some b else none
      | _, _ => none
  | .iffI p q =>
      match check Γ p, check Γ q with
      | some (.imp a b), some (.imp c d) =>
          if a = d ∧ b = c then some (.iff a b) else none
      | _, _ => none
  | .iffL p => match check Γ p with | some (.iff a b) => some (.imp a b) | _ => none
  | .iffR p => match check Γ p with | some (.iff a b) => some (.imp b a) | _ => none
  | .allI x p =>
      if Γ.all (fun h => !h.free x) then
        match check Γ p with | some a => some (.all x a) | _ => none
      else none
  | .allE t p => match check Γ p with | some (.all x a) => a.subst x t | _ => none
  | .exI x a t p =>
      match a.subst x t, check Γ p with
      | some b, some c => if b = c then some (.ex x a) else none
      | _, _ => none
  | .exE p q =>
      match check Γ p with
      | some (.ex x a) =>
          match check (a :: Γ) q with
          | some c =>
              if Γ.all (fun h => !h.free x) ∧ c.free x = false then some c else none
          | _ => none
      | _ => none
  | .refl t => some (.eq t t)
  | .rw x a p q =>
      match check Γ p, check Γ q with
      | some (.eq s t), some b => if a.subst x s = some b then a.subst x t else none
      | _, _ => none

/-- `φ` holds in every model and assignment where all of `Γ` hold. -/
def Entails (Γ : List Form) (φ : Form) : Prop :=
  ∀ (M : Model) (ρ : Nat → M.D), (∀ h ∈ Γ, h.eval M ρ) → φ.eval M ρ

theorem hyps_upd {Γ : List Form} {x : Nat} (h : Γ.all (fun h => !h.free x) = true)
    {M : Model} {ρ : Nat → M.D} (hΓ : ∀ h ∈ Γ, h.eval M ρ) (d : M.D) :
    ∀ h ∈ Γ, h.eval M (upd ρ x d) := by
  intro g hg
  have := List.all_eq_true.mp h g hg
  exact (Form.eval_upd (by simpa using this) ρ d).mpr (hΓ g hg)

theorem hyps_cons {Γ : List Form} {a : Form} {M : Model} {ρ : Nat → M.D}
    (ha : a.eval M ρ) (hΓ : ∀ h ∈ Γ, h.eval M ρ) : ∀ h ∈ a :: Γ, h.eval M ρ := by
  intro g hg
  cases hg with
  | head => exact ha
  | tail _ hg => exact hΓ g hg

/-- **Soundness**: a checked proof establishes a truth in every model. -/
theorem check_sound (p : Pf) : ∀ {Γ : List Form} {φ : Form},
    check Γ p = some φ → Entails Γ φ := by
  induction p with
  | hyp n =>
    intro Γ φ h M ρ hΓ
    exact hΓ φ (List.mem_of_getElem? h)
  | trueI => intro Γ φ h M ρ _; simp [check] at h; subst h; trivial
  | falseE g p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp; exact (ih hp M ρ hΓ).elim
  | em a => intro Γ φ h M ρ _; simp [check] at h; subst h; exact Classical.em _
  | negI a p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp; subst h; exact fun ha => ih hp M ρ (hyps_cons ha hΓ)
  | negE p q ihp ihq =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp hq; obtain ⟨rfl, rfl⟩ := h
    exact ihp hp M ρ hΓ (ihq hq M ρ hΓ)
  | andI p q ihp ihq =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp hq; subst h; exact ⟨ihp hp M ρ hΓ, ihq hq M ρ hΓ⟩
  | andL p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp; subst h; exact (ih hp M ρ hΓ).1
  | andR p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp; subst h; exact (ih hp M ρ hΓ).2
  | orL b p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp; subst h; exact Or.inl (ih hp M ρ hΓ)
  | orR a p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp; subst h; exact Or.inr (ih hp M ρ hΓ)
  | orE p q r ihp ihq ihr =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> try simp at h
    rename_i hp; split at h <;> simp at h
    rename_i hq hr; obtain ⟨rfl, rfl⟩ := h
    exact (ihp hp M ρ hΓ).elim (fun ha => ihq hq M ρ (hyps_cons ha hΓ))
      (fun hb => ihr hr M ρ (hyps_cons hb hΓ))
  | impI a p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp; subst h; exact fun ha => ih hp M ρ (hyps_cons ha hΓ)
  | impE p q ihp ihq =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp hq; obtain ⟨rfl, rfl⟩ := h
    exact ihp hp M ρ hΓ (ihq hq M ρ hΓ)
  | iffI p q ihp ihq =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp hq; obtain ⟨⟨rfl, rfl⟩, rfl⟩ := h
    exact ⟨ihp hp M ρ hΓ, ihq hq M ρ hΓ⟩
  | iffL p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp; subst h; exact (ih hp M ρ hΓ).mp
  | iffR p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hp; subst h; exact (ih hp M ρ hΓ).mpr
  | allI x p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> try simp at h
    rename_i hx; split at h <;> simp at h
    rename_i hp; subst h
    exact fun d => ih hp M _ (hyps_upd hx hΓ d)
  | allE t p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> try simp at h
    rename_i hp
    exact (Form.eval_subst _ t _ h ρ).mpr (ih hp M ρ hΓ _)
  | exI x a t p ih =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> simp at h
    rename_i hs hp; obtain ⟨rfl, rfl⟩ := h
    exact ⟨_, (Form.eval_subst x t a hs ρ).mp (ih hp M ρ hΓ)⟩
  | exE p q ihp ihq =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> try simp at h
    rename_i x a hp; split at h <;> try simp at h
    rename_i c hq
    obtain ⟨⟨hx, hc⟩, rfl⟩ := h
    obtain ⟨d, hd⟩ := ihp hp M ρ hΓ
    have hx' : Γ.all (fun h => !h.free x) = true := by simpa using hx
    exact (Form.eval_upd hc ρ d).mp (ihq hq M _ (hyps_cons hd (hyps_upd hx' hΓ d)))
  | refl t => intro Γ φ h M ρ _; simp [check] at h; subst h; rfl
  | rw x a p q ihp ihq =>
    intro Γ φ h M ρ hΓ
    simp only [check] at h; split at h <;> try simp at h
    rename_i s t b hp hq
    obtain ⟨hs, ht⟩ := h
    have e : s.eval M ρ = t.eval M ρ := ihp hp M ρ hΓ
    have hb := (Form.eval_subst x s a hs ρ).mp (ihq hq M ρ hΓ)
    rw [e] at hb
    exact (Form.eval_subst x t a ht ρ).mpr hb

/-- The proof system is consistent: nothing proves falsity from no hypotheses. -/
theorem consistent (p : Pf) : check [] p ≠ some .ff := fun h =>
  check_sound p h (natModel fun _ _ => True) (fun _ => (0 : Nat)) (by simp)

/-! ## Arithmetic: hypotheses that hold in the natural numbers -/

/-- Recursion equations for `+` and `*`. -/
def arith : List Form :=
  [ .all 0 (.eq (.add (.var 0) (.lit 0)) (.var 0)),
    .all 0 (.all 1 (.eq (.add (.var 0) (.add (.var 1) (.lit 1)))
      (.add (.add (.var 0) (.var 1)) (.lit 1)))),
    .all 0 (.eq (.mul (.var 0) (.lit 0)) (.lit 0)),
    .all 0 (.all 1 (.eq (.mul (.var 0) (.add (.var 1) (.lit 1)))
      (.add (.mul (.var 0) (.var 1)) (.var 0)))) ]

theorem arith_true (P : Nat → Nat → Prop) (ρ : Nat → Nat) :
    ∀ h ∈ arith, h.eval (natModel P) ρ := by
  simp [arith, upd, Nat.mul_add, Nat.add_assoc]

/-- The induction axiom for `p` in variable `x`. -/
def induct (x : Nat) (p : Form) : Option Form :=
  (p.subst x (.lit 0)).bind fun z =>
    (p.subst x (.add (.var x) (.lit 1))).map fun s =>
      .imp (.and z (.all x (.imp p s))) (.all x p)

theorem induct_true {x : Nat} {p φ : Form} (h : induct x p = some φ)
    (P : Nat → Nat → Prop) (ρ : Nat → Nat) : φ.eval (natModel P) ρ := by
  simp only [induct, Option.bind_eq_some_iff, Option.map_eq_some_iff] at h
  obtain ⟨z, hz, s, hs, rfl⟩ := h
  rintro ⟨h0, h1⟩ d
  have h0 := (Form.eval_subst x _ p hz (M := natModel P) ρ).mp h0
  induction d with
  | zero => exact h0
  | succ n ih =>
    have := (Form.eval_subst x _ p hs (M := natModel P) _).mp (h1 n ih)
    simpa [upd_same, upd] using this

end Rosetta
