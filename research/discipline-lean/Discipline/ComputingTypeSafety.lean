import Mathlib

/-! # The simply typed lambda calculus: progress, preservation, strong normalisation (76)

Terms are raw terms with de Bruijn indices; the calculus has functions and booleans. -/

namespace Discipline.TypeSafety

/-- Types. -/
inductive Ty
  | bool
  | arr (A B : Ty)

/-- Raw terms; `var n` refers to the `n`-th enclosing binder. -/
inductive Tm
  | var (n : ℕ)
  | lam (A : Ty) (t : Tm)
  | app (t u : Tm)
  | tt
  | ff
  | ite (t a b : Tm)

/-! ### Substitution -/

/-- Put `x` in front of the sequence `f`. -/
def scons {X : Type} (x : X) (f : ℕ → X) : ℕ → X
  | 0 => x
  | n + 1 => f n

namespace Tm

/-- Rename the free variables. -/
def ren : (ℕ → ℕ) → Tm → Tm
  | ρ, var n => var (ρ n)
  | ρ, lam A t => lam A (t.ren (scons 0 fun n => ρ n + 1))
  | ρ, app t u => app (t.ren ρ) (u.ren ρ)
  | _, tt => tt
  | _, ff => ff
  | ρ, ite t a b => ite (t.ren ρ) (a.ren ρ) (b.ren ρ)

/-- Shift all free variables by one. -/
abbrev shift (t : Tm) : Tm := t.ren (· + 1)

/-- The substitution under a binder. -/
def up (σ : ℕ → Tm) : ℕ → Tm := scons (var 0) fun n => (σ n).shift

/-- Substitute terms for all free variables at once, without capture. -/
def subst : (ℕ → Tm) → Tm → Tm
  | σ, var n => σ n
  | σ, lam A t => lam A (t.subst (up σ))
  | σ, app t u => app (t.subst σ) (u.subst σ)
  | _, tt => tt
  | _, ff => ff
  | σ, ite t a b => ite (t.subst σ) (a.subst σ) (b.subst σ)

/-- Replace the variable `0` by `u` and lower the other variables. -/
def inst (t u : Tm) : Tm := t.subst (scons u var)

theorem ren_ren (t : Tm) : ∀ ρ ρ' : ℕ → ℕ, (t.ren ρ).ren ρ' = t.ren (ρ' ∘ ρ) := by
  induction t with
  | lam A t ih =>
    intro ρ ρ'
    simp only [ren, ih]
    congr 2; funext n; cases n <;> rfl
  | _ => intros; simp_all [ren]

theorem ren_subst (t : Tm) : ∀ (ρ : ℕ → ℕ) (σ : ℕ → Tm), (t.ren ρ).subst σ = t.subst (σ ∘ ρ) := by
  induction t with
  | lam A t ih =>
    intro ρ σ
    simp only [ren, subst, ih]
    congr 2; funext n; cases n <;> rfl
  | _ => intros; simp_all [ren, subst]

theorem subst_ren (t : Tm) : ∀ (σ : ℕ → Tm) (ρ : ℕ → ℕ),
    (t.subst σ).ren ρ = t.subst fun n => (σ n).ren ρ := by
  induction t with
  | lam A t ih =>
    intro σ ρ
    simp only [ren, subst, ih]
    congr 2; funext n
    cases n with
    | zero => rfl
    | succ n => simp only [up, scons, shift, ren_ren]; rfl
  | _ => intros; simp_all [ren, subst]

theorem subst_subst (t : Tm) : ∀ σ τ : ℕ → Tm,
    (t.subst σ).subst τ = t.subst fun n => (σ n).subst τ := by
  induction t with
  | lam A t ih =>
    intro σ τ
    simp only [subst, ih]
    congr 2; funext n
    cases n with
    | zero => rfl
    | succ n => simp only [up, scons, shift, ren_subst, subst_ren]; rfl
  | _ => intros; simp_all [subst]

theorem subst_var (t : Tm) : t.subst var = t := by
  induction t with
  | lam A t ih =>
    have : up var = var := by funext n; cases n <;> rfl
    simp only [subst, this, ih]
  | _ => simp_all [subst]

theorem subst_up_inst (t u : Tm) (σ : ℕ → Tm) : (t.subst (up σ)).inst u = t.subst (scons u σ) := by
  rw [inst, subst_subst]
  congr 1; funext n
  cases n with
  | zero => rfl
  | succ n =>
    simp only [up, scons, shift, ren_subst]
    exact subst_var _

theorem inst_subst (t u : Tm) (σ : ℕ → Tm) :
    (t.inst u).subst σ = (t.subst (up σ)).inst (u.subst σ) := by
  rw [subst_up_inst, inst, subst_subst]
  congr 1; funext n; cases n <;> rfl

end Tm

open Tm

/-! ### Typing and reduction -/

/-- `Typed Γ t A`: in the context `Γ`, which lists the types of the free variables, `t` has type `A`. -/
inductive Typed : List Ty → Tm → Ty → Prop
  | var {Γ n A} : Γ[n]? = some A → Typed Γ (var n) A
  | lam {Γ A B t} : Typed (A :: Γ) t B → Typed Γ (lam A t) (.arr A B)
  | app {Γ A B t u} : Typed Γ t (.arr A B) → Typed Γ u A → Typed Γ (app t u) B
  | tt {Γ} : Typed Γ tt .bool
  | ff {Γ} : Typed Γ ff .bool
  | ite {Γ A t a b} : Typed Γ t .bool → Typed Γ a A → Typed Γ b A → Typed Γ (ite t a b) A

/-- Full reduction: a redex may be contracted anywhere, also under binders. -/
inductive Red : Tm → Tm → Prop
  | beta {A t u} : Red (app (lam A t) u) (t.inst u)
  | iteT {a b} : Red (ite tt a b) a
  | iteF {a b} : Red (ite ff a b) b
  | lam {A t t'} : Red t t' → Red (lam A t) (lam A t')
  | appL {t t' u} : Red t t' → Red (app t u) (app t' u)
  | appR {t u u'} : Red u u' → Red (app t u) (app t u')
  | iteC {t t' a b} : Red t t' → Red (ite t a b) (ite t' a b)
  | iteL {t a a' b} : Red a a' → Red (ite t a b) (ite t a' b)
  | iteR {t a b b'} : Red b b' → Red (ite t a b) (ite t a b')

/-- Values: functions and the two booleans. -/
inductive Value : Tm → Prop
  | lam {A t} : Value (lam A t)
  | tt : Value tt
  | ff : Value ff

/-- Call-by-value evaluation, the deterministic strategy of a programming language. -/
inductive Step : Tm → Tm → Prop
  | beta {A t u} : Value u → Step (app (lam A t) u) (t.inst u)
  | iteT {a b} : Step (ite tt a b) a
  | iteF {a b} : Step (ite ff a b) b
  | appL {t t' u} : Step t t' → Step (app t u) (app t' u)
  | appR {t u u'} : Value t → Step u u' → Step (app t u) (app t u')
  | iteC {t t' a b} : Step t t' → Step (ite t a b) (ite t' a b)

theorem Step.red {t t' : Tm} (h : Step t t') : Red t t' := by
  induction h with
  | beta _ => exact .beta
  | iteT => exact .iteT
  | iteF => exact .iteF
  | appL _ ih => exact .appL ih
  | appR _ _ ih => exact .appR ih
  | iteC _ ih => exact .iteC ih

/-- Entry 76, **progress**: a closed well-typed term is a value or can take an evaluation step. -/
theorem progress {t : Tm} {A : Ty} (h : Typed [] t A) : Value t ∨ ∃ t', Step t t' := by
  generalize hΓ : ([] : List Ty) = Γ at h
  induction h with
  | var h => subst hΓ; simp at h
  | lam _ => exact .inl .lam
  | tt => exact .inl .tt
  | ff => exact .inl .ff
  | @app Γ A B t u ht hu iht ihu =>
    subst hΓ
    right
    rcases iht rfl with hv | ⟨t', h'⟩
    · rcases ihu rfl with hw | ⟨u', h'⟩
      · cases hv with
        | lam => exact ⟨_, .beta hw⟩
        | tt => cases ht
        | ff => cases ht
      · exact ⟨_, .appR hv h'⟩
    · exact ⟨_, .appL h'⟩
  | @ite Γ A t a b ht ha hb iht _ _ =>
    subst hΓ
    right
    rcases iht rfl with hv | ⟨t', h'⟩
    · cases hv with
      | lam => cases ht
      | tt => exact ⟨_, .iteT⟩
      | ff => exact ⟨_, .iteF⟩
    · exact ⟨_, .iteC h'⟩

theorem Typed.ren {Γ : List Ty} {t : Tm} {A : Ty} (h : Typed Γ t A) :
    ∀ {Δ : List Ty} {ρ : ℕ → ℕ}, (∀ n B, Γ[n]? = some B → Δ[ρ n]? = some B) → Typed Δ (t.ren ρ) A := by
  induction h with
  | var h => exact fun hρ => .var (hρ _ _ h)
  | lam _ ih =>
    refine fun hρ => .lam (ih fun n B hn => ?_)
    cases n with
    | zero => simpa [scons] using hn
    | succ n => simpa [scons] using hρ n B (by simpa using hn)
  | app _ _ ih1 ih2 => exact fun hρ => .app (ih1 hρ) (ih2 hρ)
  | tt => exact fun _ => .tt
  | ff => exact fun _ => .ff
  | ite _ _ _ ih1 ih2 ih3 => exact fun hρ => .ite (ih1 hρ) (ih2 hρ) (ih3 hρ)

theorem Typed.subst {Γ : List Ty} {t : Tm} {A : Ty} (h : Typed Γ t A) :
    ∀ {Δ : List Ty} {σ : ℕ → Tm}, (∀ n B, Γ[n]? = some B → Typed Δ (σ n) B) →
      Typed Δ (t.subst σ) A := by
  induction h with
  | var h => exact fun hσ => hσ _ _ h
  | lam _ ih =>
    refine fun hσ => .lam (ih fun n B hn => ?_)
    cases n with
    | zero => exact .var (by simpa using hn)
    | succ n => exact (hσ n B (by simpa using hn)).ren fun m C hm => by simpa using hm
  | app _ _ ih1 ih2 => exact fun hσ => .app (ih1 hσ) (ih2 hσ)
  | tt => exact fun _ => .tt
  | ff => exact fun _ => .ff
  | ite _ _ _ ih1 ih2 ih3 => exact fun hσ => .ite (ih1 hσ) (ih2 hσ) (ih3 hσ)

theorem Typed.inst {Γ : List Ty} {t u : Tm} {A B : Ty} (ht : Typed (A :: Γ) t B) (hu : Typed Γ u A) :
    Typed Γ (t.inst u) B :=
  ht.subst fun n C hn => by
    cases n with
    | zero =>
      obtain rfl : A = C := by simpa using hn
      exact hu
    | succ n => exact .var (by simpa using hn)

/-- Entry 76, **preservation** (subject reduction), for reduction anywhere in the term and in any
context. -/
theorem preservation {Γ : List Ty} {t t' : Tm} {A : Ty} (h : Typed Γ t A) (hr : Red t t') :
    Typed Γ t' A := by
  induction hr generalizing Γ A with
  | beta => cases h with | app h1 h2 => cases h1 with | lam h1 => exact h1.inst h2
  | iteT => cases h with | ite _ h _ => exact h
  | iteF => cases h with | ite _ _ h => exact h
  | lam _ ih => cases h with | lam h => exact .lam (ih h)
  | appL _ ih => cases h with | app h1 h2 => exact .app (ih h1) h2
  | appR _ ih => cases h with | app h1 h2 => exact .app h1 (ih h2)
  | iteC _ ih => cases h with | ite h1 h2 h3 => exact .ite (ih h1) h2 h3
  | iteL _ ih => cases h with | ite h1 h2 h3 => exact .ite h1 (ih h2) h3
  | iteR _ ih => cases h with | ite h1 h2 h3 => exact .ite h1 h2 (ih h3)

/-- Entry 76, **type safety**: evaluation of a closed well-typed term never gets stuck. -/
theorem type_safety {t t' : Tm} {A : Ty} (h : Typed [] t A) (hr : Relation.ReflTransGen Step t t') :
    Value t' ∨ ∃ t'', Step t' t'' := by
  refine progress (A := A) ?_
  induction hr with
  | refl => exact h
  | tail _ hs ih => exact preservation ih hs.red

/-! ### Strong normalisation -/

/-- `t` is strongly normalising: every reduction sequence from `t` ends. -/
def SN (t : Tm) : Prop := Acc (fun a b => Red b a) t

theorem Red.subst {t t' : Tm} (h : Red t t') : ∀ σ : ℕ → Tm, Red (t.subst σ) (t'.subst σ) := by
  induction h with
  | beta => intro σ; rw [inst_subst]; exact .beta
  | iteT => exact fun _ => .iteT
  | iteF => exact fun _ => .iteF
  | lam _ ih => exact fun _ => .lam (ih _)
  | appL _ ih => exact fun _ => .appL (ih _)
  | appR _ ih => exact fun _ => .appR (ih _)
  | iteC _ ih => exact fun _ => .iteC (ih _)
  | iteL _ ih => exact fun _ => .iteL (ih _)
  | iteR _ ih => exact fun _ => .iteR (ih _)

/-- Strong normalisation is reflected by maps that preserve reduction. -/
theorem SN.of_map {f : Tm → Tm} (hf : ∀ {a b}, Red a b → Red (f a) (f b)) {t : Tm} (h : SN (f t)) :
    SN t := by
  generalize hx : f t = x at h
  induction h generalizing t with
  | intro x _ ih => subst hx; exact ⟨_, fun t' ht' => ih _ (hf ht') rfl⟩

/-- Tait's reducibility predicate. -/
def Reducible : Ty → Tm → Prop
  | .bool, t => SN t
  | .arr A B, t => ∀ u, Reducible A u → Reducible B (app t u)

/-- Terms that do not start with a constructor. -/
def Neutral : Tm → Prop
  | lam _ _ | tt | ff => False
  | _ => True

theorem Reducible.red : ∀ {A : Ty} {t t' : Tm}, Reducible A t → Red t t' → Reducible A t'
  | .bool, _, _, h, hr => h.inv hr
  | .arr _ _, _, _, h, hr => fun u hu => (h u hu).red (.appL hr)

theorem reducible_aux (A : Ty) : (∀ t, Reducible A t → SN t) ∧
    (∀ t, Neutral t → (∀ t', Red t t' → Reducible A t') → Reducible A t) := by
  induction A with
  | bool => exact ⟨fun _ h => h, fun t _ h => ⟨_, h⟩⟩
  | arr A B ihA ihB =>
    refine ⟨fun t h => ?_, fun t hn h u hu => ?_⟩
    · have h0 : Reducible A (var 0) := ihA.2 _ trivial fun t' ht' => by cases ht'
      exact SN.of_map (f := fun t => app t (var 0)) Red.appL (ihB.1 _ (h _ h0))
    · have hs := ihA.1 u hu
      induction hs with
      | intro u _ ih =>
        refine ihB.2 _ trivial fun t' ht' => ?_
        cases ht' with
        | beta => exact hn.elim
        | appL hr => exact h _ hr u hu
        | appR hr => exact ih _ hr (hu.red hr)

theorem Reducible.sn {A : Ty} {t : Tm} (h : Reducible A t) : SN t := (reducible_aux A).1 t h

theorem reducible_of_neutral {A : Ty} {t : Tm} (hn : Neutral t) (h : ∀ t', Red t t' → Reducible A t') :
    Reducible A t := (reducible_aux A).2 t hn h

theorem reducible_var (A : Ty) (n : ℕ) : Reducible A (var n) :=
  reducible_of_neutral trivial fun t' ht' => by cases ht'

theorem reducible_beta {A B : Ty} {t u : Tm} (ht : SN t) (hu : SN u) :
    (∀ u, Reducible A u → Reducible B (t.inst u)) → Reducible A u →
      Reducible B (app (lam A t) u) := by
  induction ht generalizing u with
  | intro t ht' iht =>
    induction hu with
    | intro u _ ihu =>
      intro h hr
      refine reducible_of_neutral trivial fun t' hs => ?_
      cases hs with
      | beta => exact h u hr
      | appL hs => cases hs with
        | lam hs => exact iht _ hs hr.sn (fun v hv => (h v hv).red (hs.subst _)) hr
      | appR hs => exact ihu _ hs h (hr.red hs)

theorem reducible_ite {A : Ty} {t a b : Tm} (ht : SN t) (ha : SN a) (hb : SN b) :
    Reducible A a → Reducible A b → Reducible A (ite t a b) := by
  induction ht generalizing a b with
  | intro t _ iht =>
    induction ha generalizing b with
    | intro a ha' iha =>
      induction hb with
      | intro b hb' ihb =>
        intro h1 h2
        refine reducible_of_neutral trivial fun t' hs => ?_
        cases hs with
        | iteT => exact h1
        | iteF => exact h2
        | iteC hs => exact iht _ hs ⟨_, ha'⟩ ⟨_, hb'⟩ h1 h2
        | iteL hs => exact iha _ hs ⟨_, hb'⟩ (h1.red hs) h2
        | iteR hs => exact ihb _ hs h1 (h2.red hs)

theorem fundamental {Γ : List Ty} {t : Tm} {A : Ty} (h : Typed Γ t A) :
    ∀ {σ : ℕ → Tm}, (∀ n B, Γ[n]? = some B → Reducible B (σ n)) → Reducible A (t.subst σ) := by
  induction h with
  | var h => exact fun hσ => hσ _ _ h
  | @lam Γ A B t _ ih =>
    intro σ hσ u hu
    have key : ∀ u, Reducible A u → Reducible B ((t.subst (up σ)).inst u) := fun u hu => by
      rw [subst_up_inst]
      refine ih fun n C hn => ?_
      cases n with
      | zero =>
        obtain rfl : A = C := by simpa using hn
        exact hu
      | succ n => exact hσ n C (by simpa using hn)
    exact reducible_beta
      (SN.of_map (f := fun t => t.inst (var 0)) (fun hr => hr.subst _) (key _ (reducible_var A 0)).sn)
      hu.sn key hu
  | app _ _ ih1 ih2 => exact fun hσ => ih1 hσ _ (ih2 hσ)
  | tt => exact fun _ => ⟨_, fun t' ht' => by cases ht'⟩
  | ff => exact fun _ => ⟨_, fun t' ht' => by cases ht'⟩
  | ite _ _ _ ih1 ih2 ih3 =>
    exact fun hσ => reducible_ite (ih1 hσ) (ih2 hσ).sn (ih3 hσ).sn (ih2 hσ) (ih3 hσ)

/-- Entry 76, **strong normalisation**: every well-typed term, closed or not, is strongly normalising
for full reduction. -/
theorem strong_normalisation {Γ : List Ty} {t : Tm} {A : Ty} (h : Typed Γ t A) : SN t := by
  have := (fundamental h (σ := var) fun n B _ => reducible_var B n).sn
  rwa [subst_var] at this

/-- Entry 76, **strong normalisation** in terms of sequences: no infinite reduction sequence starts at a
well-typed term. -/
theorem no_infinite_reduction {Γ : List Ty} {t : Tm} {A : Ty} (h : Typed Γ t A) :
    ¬ ∃ f : ℕ → Tm, f 0 = t ∧ ∀ n, Red (f n) (f (n + 1)) := by
  rintro ⟨f, h0, hf⟩
  have hs := strong_normalisation h
  induction hs generalizing f A with
  | intro t _ ih =>
    subst h0
    exact ih (f 1) (hf 0) (preservation h (hf 0)) (fun n => f (n + 1)) rfl fun n => hf (n + 1)

end Discipline.TypeSafety
