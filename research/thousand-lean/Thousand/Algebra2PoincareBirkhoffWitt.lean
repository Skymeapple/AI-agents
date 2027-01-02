import Mathlib.Algebra.Lie.UniversalEnveloping
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.FreeModule.Basic
import Mathlib.SetTheory.Cardinal.Order
import Mathlib.Tactic

/-! # The Poincaré–Birkhoff–Witt theorem

Words in the basis elements are straightened: a descent `a b` with `b < a` is replaced by `b a + [a, b]`.
The result does not depend on the choices, by the Jacobi identity, and it defines a representation of the
Lie algebra on the free module with the ordered words as basis. -/

open Module

namespace Thousand.Algebra2PoincareBirkhoffWitt

attribute [local instance 100] LieRing.ofAssociativeRing

section words

variable {I : Type*} [LinearOrder I]

/-- The number of inversions of a word. -/
def inv : List I → ℕ
  | [] => 0
  | x :: l => l.countP (· < x) + inv l

theorem inv_swap (u v : List I) {a b : I} (h : b < a) :
    inv (u ++ b :: a :: v) < inv (u ++ a :: b :: v) := by
  induction u with
  | nil =>
    simp only [List.nil_append, inv, List.countP_cons, h, decide_true, h.le.not_gt, decide_false]
    simp; omega
  | cons x u ih =>
    simp only [List.cons_append, inv]
    have : (u ++ b :: a :: v).countP (· < x) = (u ++ a :: b :: v).countP (· < x) :=
      (List.Perm.append_left u (.swap _ _ _)).countP_eq _
    omega

theorem ind {P : List I → Prop} (h : ∀ w, (∀ w' : List I, w'.length < w.length → P w') →
    (∀ w' : List I, w'.length = w.length → inv w' < inv w → P w') → P w) (w : List I) : P w := by
  obtain ⟨n, hn⟩ : ∃ n, w.length = n := ⟨_, rfl⟩
  induction n using Nat.strong_induction_on generalizing w with
  | _ n ih =>
  obtain ⟨k, hk⟩ : ∃ k, inv w = k := ⟨_, rfl⟩
  induction k using Nat.strong_induction_on generalizing w with
  | _ k ih2 =>
  exact h w (fun w' h' => ih _ (hn ▸ h') w' rfl) fun w' h1 h2 => ih2 _ (hk ▸ h2) w' (h1.trans hn) rfl

/-- A descent of a word. -/
structure Desc (w : List I) where
  u : List I
  a : I
  b : I
  v : List I
  hw : w = u ++ a :: b :: v
  hlt : b < a

theorem exists_desc {w : List I} (h : ¬w.Pairwise (· ≤ ·)) : Nonempty (Desc w) := by
  induction w with
  | nil => exact (h .nil).elim
  | cons x w ih =>
    by_cases hw : w.Pairwise (· ≤ ·)
    · match w, hw with
      | [], _ => exact (h (List.pairwise_singleton _ _)).elim
      | y :: v, hw =>
        refine ⟨⟨[], x, y, v, rfl, ?_⟩⟩
        by_contra! hxy
        refine h (List.pairwise_cons.2 ⟨fun z hz => ?_, hw⟩)
        rcases List.mem_cons.1 hz with rfl | hz
        · exact hxy
        · exact hxy.trans ((List.pairwise_cons.1 hw).1 z hz)
    · obtain ⟨⟨u, a, b, v, hw, hlt⟩⟩ := ih hw
      exact ⟨⟨x :: u, a, b, v, by rw [hw]; rfl, hlt⟩⟩

/-- The chosen descent. -/
noncomputable def desc {w : List I} (h : ¬w.Pairwise (· ≤ ·)) : Desc w := (exists_desc h).some

end words

variable {R L I : Type*} [CommRing R] [LieRing L] [LieAlgebra R L] [LinearOrder I] (B : Basis I R L)

theorem basis_ind {P : L → Prop} (zero : P 0) (coe : ∀ i, P (B i)) (add : ∀ x y, P x → P y → P (x + y))
    (smul : ∀ (c : R) x, P x → P (c • x)) (x : L) : P x := by
  have hx : x ∈ Submodule.span R (Set.range B) := B.mem_span x
  induction hx using Submodule.span_induction with
  | mem x hx => obtain ⟨i, rfl⟩ := hx; exact coe i
  | zero => exact zero
  | add x y _ _ hx hy => exact add x y hx hy
  | smul c x _ hx => exact smul c x hx

/-- The free module on the ordered words. -/
abbrev N (R I : Type*) [CommRing R] [LinearOrder I] := {l : List I // l.Pairwise (· ≤ ·)} →₀ R

/-- The straightening of a word. -/
noncomputable def str (w : List I) : N R I :=
  open Classical in
  if h : w.Pairwise (· ≤ ·) then Finsupp.single ⟨w, h⟩ 1 else
    str ((desc h).u ++ (desc h).b :: (desc h).a :: (desc h).v) +
      (B.repr ⁅B (desc h).a, B (desc h).b⁆).sum fun k c => c • str ((desc h).u ++ k :: (desc h).v)
termination_by (w.length, inv w)
decreasing_by
  · have hd := (desc h).hw
    have h1 := inv_swap (desc h).u (desc h).v (desc h).hlt
    rw [← hd] at h1
    have h2 : ((desc h).u ++ (desc h).b :: (desc h).a :: (desc h).v).length = w.length := by
      conv_rhs => rw [hd]
      simp
    rw [h2]
    exact Prod.Lex.right _ h1
  · have h2 : ((desc h).u ++ k :: (desc h).v).length < w.length := by
      conv_rhs => rw [(desc h).hw]
      simp
    exact Prod.Lex.left _ _ h2

theorem str_sorted {w : List I} (h : w.Pairwise (· ≤ ·)) : str B w = Finsupp.single ⟨w, h⟩ 1 := by
  rw [str, dif_pos h]

/-- `str (u x v)` for an element `x` of the Lie algebra. -/
noncomputable def S (u v : List I) : L →ₗ[R] N R I := B.constr R fun k => str B (u ++ k :: v)

theorem S_basis (u v : List I) (k : I) : S B u v (B k) = str B (u ++ k :: v) := B.constr_basis R _ k

/-- `str (u x m y v)` for elements `x`, `y` of the Lie algebra. -/
noncomputable def S2 (u m v : List I) : L →ₗ[R] L →ₗ[R] N R I :=
  B.constr R fun k => S B (u ++ k :: m) v

theorem S2_basis (u m v : List I) (k : I) (y : L) : S2 B u m v (B k) y = S B (u ++ k :: m) v y := by
  rw [S2, B.constr_basis]

theorem S2_basis_right (u m v : List I) (x : L) (k : I) :
    S2 B u m v x (B k) = S B u (m ++ k :: v) x := by
  have : (S2 B u m v).flip (B k) = S B u (m ++ k :: v) := B.ext fun l => by
    rw [LinearMap.flip_apply, S2_basis, S_basis, S_basis]; simp
  exact LinearMap.congr_fun this x

theorem str_desc {w : List I} (h : ¬w.Pairwise (· ≤ ·)) :
    str B w = str B ((desc h).u ++ (desc h).b :: (desc h).a :: (desc h).v) +
      S B (desc h).u (desc h).v ⁅B (desc h).a, B (desc h).b⁆ := by
  rw [str, dif_neg h, S, Basis.constr_apply]

/-- The straightening can start at any descent. -/
def Good (w : List I) : Prop := ∀ (u v : List I) (a b : I), b < a → w = u ++ a :: b :: v →
  str B w = str B (u ++ b :: a :: v) + S B u v ⁅B a, B b⁆

/-- If all words of the length of `u a b v` are good, then the commutation relation holds. -/
theorem comm_basis {n : ℕ} (hn : ∀ w : List I, w.length = n → Good B w) (u v : List I) (a b : I)
    (h : (u ++ a :: b :: v).length = n) :
    str B (u ++ a :: b :: v) = str B (u ++ b :: a :: v) + S B u v ⁅B a, B b⁆ := by
  rcases lt_trichotomy a b with h1 | rfl | h1
  · rw [hn (u ++ b :: a :: v) (by rw [← h]; simp) u v b a h1 rfl, add_assoc, ← map_add,
      ← lie_skew (B a) (B b), add_neg_cancel, map_zero, add_zero]
  · rw [lie_self, map_zero, add_zero]
  · exact hn _ h u v a b h1 rfl

theorem comm {n : ℕ} (hn : ∀ w : List I, w.length = n → Good B w) (u v : List I)
    (h : u.length + v.length + 2 = n) (x y : L) :
    S2 B u [] v x y = S2 B u [] v y x + S B u v ⁅x, y⁆ := by
  have : S2 B u [] v = (S2 B u [] v).flip + (LieModule.toEnd R L L : L →ₗ[R] L →ₗ[R] L).compr₂ (S B u v) := by
    refine B.ext fun a => B.ext fun b => ?_
    have h1 := comm_basis B hn u v a b (by rw [← h]; simp; omega)
    simp only [LinearMap.add_apply, LinearMap.flip_apply, S2_basis, S_basis, LinearMap.compr₂_apply]
    simpa using h1
  have h2 := LinearMap.congr_fun (LinearMap.congr_fun this x) y
  simpa using h2

/-- Two descents of a word give the same result. -/
theorem confluent {w : List I} (h1 : ∀ w' : List I, w'.length < w.length → Good B w')
    (h2 : ∀ w' : List I, w'.length = w.length → inv w' < inv w → Good B w')
    {u v u' v' : List I} {a b a' b' : I} (hab : b < a) (hab' : b' < a')
    (hw : w = u ++ a :: b :: v) (hw' : w = u' ++ a' :: b' :: v') (hu : u.length ≤ u'.length) :
    str B (u ++ b :: a :: v) + S B u v ⁅B a, B b⁆ =
      str B (u' ++ b' :: a' :: v') + S B u' v' ⁅B a', B b'⁆ := by
  have hg1 : Good B (u ++ b :: a :: v) := h2 _ (by rw [hw]; simp) (hw ▸ inv_swap u v hab)
  have hg2 : Good B (u' ++ b' :: a' :: v') := h2 _ (by rw [hw']; simp) (hw' ▸ inv_swap u' v' hab')
  have h3 : u <+: u' := List.prefix_of_prefix_length_le (l₃ := w) ⟨_, hw.symm⟩ ⟨_, hw'.symm⟩ hu
  obtain ⟨m, rfl⟩ := h3
  have h4 : a :: b :: v = m ++ a' :: b' :: v' := by
    rw [hw, List.append_assoc] at hw'; exact List.append_cancel_left hw'
  match m, h4 with
  | [], h4 =>
    simp only [List.nil_append, List.cons.injEq] at h4
    obtain ⟨rfl, rfl, rfl⟩ := h4
    simp
  | [x], h4 =>
    -- the overlap `a b c` with `c < b < a`
    simp only [List.cons_append, List.nil_append, List.cons.injEq] at h4
    obtain ⟨rfl, rfl, rfl⟩ := h4
    have e1 := hg1 (u ++ [b]) v' a b' (hab'.trans hab) (by simp)
    have e2 := hg2 u (b :: v') a b' (hab'.trans hab) (by simp)
    have hl : u.length + v'.length + 3 = w.length := by rw [hw]; simp; omega
    have i1 : inv (u ++ b :: b' :: a :: v') < inv w := by
      have := inv_swap (u ++ [b]) v' (hab'.trans hab)
      have h5 := inv_swap u (b' :: v') hab
      rw [← hw] at h5
      simp only [List.append_assoc, List.cons_append, List.nil_append] at this
      omega
    have i2 : inv (u ++ b' :: a :: b :: v') < inv w := by
      have := inv_swap u (b :: v') (hab'.trans hab)
      have h5 := inv_swap (u ++ [a]) v' hab'
      rw [← hw'] at h5
      simp only [List.append_assoc, List.cons_append, List.nil_append] at this h5
      omega
    have e3 := h2 (u ++ b :: b' :: a :: v') (by rw [hw]; simp) i1 u (a :: v') b b' hab' rfl
    have e4 := h2 (u ++ b' :: a :: b :: v') (by rw [hw]; simp) i2 (u ++ [b']) v' a b hab (by simp)
    have hn : ∀ w' : List I, w'.length = u.length + v'.length + 2 → Good B w' :=
      fun w' h => h1 w' (by omega)
    have c1 := comm B hn u v' rfl ⁅B a, B b⁆ (B b')
    have c2 := comm B hn u v' rfl (B b) ⁅B a, B b'⁆
    have c3 := comm B hn u v' rfl ⁅B b, B b'⁆ (B a)
    simp only [S2_basis, S2_basis_right, List.nil_append] at c1 c2 c3
    simp only [List.append_assoc, List.cons_append, List.nil_append] at e1 e2 e3 e4 ⊢
    rw [e1, e2, e3, e4, c1, c2, c3]
    have hJ : ⁅⁅B a, B b⁆, B b'⁆ + ⁅B b, ⁅B a, B b'⁆⁆ + ⁅⁅B b, B b'⁆, B a⁆ = 0 := by
      have := lie_lie (B a) (B b) (B b')
      rw [this, ← lie_skew (B a) ⁅B b, B b'⁆]; abel
    have hJ' := congrArg (S B u v') hJ
    rw [map_add, map_add, map_zero] at hJ'
    rw [← sub_eq_zero, ← hJ']
    abel
  | x :: y :: m, h4 =>
    simp only [List.cons_append, List.cons.injEq] at h4
    obtain ⟨rfl, rfl, rfl⟩ := h4
    have hl : u.length + m.length + v'.length + 4 = w.length := by rw [hw]; simp; omega
    have e1 := hg1 (u ++ b :: a :: m) v' a' b' hab' (by simp)
    have e2 := hg2 u (m ++ b' :: a' :: v') a b hab (by simp)
    -- the two corrections commute
    have e3 (x : L) : S B u (m ++ a' :: b' :: v') x = S B u (m ++ b' :: a' :: v') x +
        S2 B u m v' x ⁅B a', B b'⁆ := by
      have : S B u (m ++ a' :: b' :: v') = S B u (m ++ b' :: a' :: v') +
          (S2 B u m v').flip ⁅B a', B b'⁆ := B.ext fun k => by
        have := h1 (u ++ k :: (m ++ a' :: b' :: v')) (by rw [← hl]; simp; omega) (u ++ k :: m) v' a' b'
          hab' (by simp)
        rw [LinearMap.add_apply, LinearMap.flip_apply, S_basis, S_basis, S2_basis, this]
        simp
      exact LinearMap.congr_fun this x
    have e4 (x : L) : S B (u ++ a :: b :: m) v' x = S B (u ++ b :: a :: m) v' x +
        S2 B u m v' ⁅B a, B b⁆ x := by
      have : S B (u ++ a :: b :: m) v' = S B (u ++ b :: a :: m) v' + S2 B u m v' ⁅B a, B b⁆ :=
        B.ext fun k => by
        have := h1 (u ++ a :: b :: (m ++ k :: v')) (by rw [← hl]; simp; omega) u (m ++ k :: v') a b
          hab rfl
        rw [LinearMap.add_apply, S_basis, S_basis, S2_basis_right]
        simpa using this
      exact LinearMap.congr_fun this x
    simp only [List.append_assoc, List.cons_append] at e1 e2 ⊢
    rw [e1, e2, e3, e4]
    abel

theorem good (w : List I) : Good B w := by
  induction w using ind with
  | _ w h1 h2 =>
  intro u v a b hab hw
  have h : ¬w.Pairwise (· ≤ ·) := by
    intro h
    rw [hw, List.pairwise_append] at h
    exact hab.not_ge ((List.pairwise_cons.1 h.2.1).1 b (by simp))
  rw [str_desc B h]
  rcases le_total (desc h).u.length u.length with h3 | h3
  · exact confluent B h1 h2 (desc h).hlt hab (desc h).hw hw h3
  · exact (confluent B h1 h2 hab (desc h).hlt hw (desc h).hw h3).symm

/-- Left multiplication by a basis element. -/
noncomputable def A (a : I) : N R I →ₗ[R] N R I :=
  Finsupp.linearCombination R fun w => str B (a :: w.1)

theorem A_str (a : I) (w : List I) : A B a (str B w) = str B (a :: w) := by
  induction w using ind with
  | _ w h1 h2 =>
  by_cases h : w.Pairwise (· ≤ ·)
  · rw [str_sorted B h, A, Finsupp.linearCombination_single, one_smul]
  · obtain ⟨d⟩ := exists_desc h
    obtain ⟨u, a', b, v, rfl, hlt⟩ := d
    rw [good B _ u v a' b hlt rfl, show a :: (u ++ a' :: b :: v) = (a :: u) ++ a' :: b :: v from rfl,
      good B _ (a :: u) v a' b hlt rfl, map_add,
      h2 _ (by simp) (inv_swap u v hlt)]
    congr 1
    have : A B a ∘ₗ S B u v = S B (a :: u) v := B.ext fun k => by
      rw [LinearMap.comp_apply, S_basis, S_basis, h1 _ (by simp)]; rfl
    exact LinearMap.congr_fun this _

/-- The linear map from the Lie algebra to the operators on the free module. -/
noncomputable def ρ₀ : L →ₗ[R] End R (N R I) := B.constr R (A B)

theorem ρ₀_str (x : L) (w : List I) : ρ₀ B x (str B w) = S B [] w x := by
  have : (ρ₀ B).flip (str B w) = S B [] w := B.ext fun k => by
    rw [LinearMap.flip_apply, ρ₀, B.constr_basis, A_str, S_basis]; rfl
  exact LinearMap.congr_fun this x

/-- The representation of the Lie algebra on the free module on the ordered words. -/
noncomputable def ρ : L →ₗ⁅R⁆ End R (N R I) :=
  { ρ₀ B with
    map_lie' := by
      intro x y
      change ρ₀ B ⁅x, y⁆ = ⁅ρ₀ B x, ρ₀ B y⁆
      refine Finsupp.lhom_ext' fun w => LinearMap.ext_ring ?_
      change ρ₀ B ⁅x, y⁆ (Finsupp.single w 1) = ⁅ρ₀ B x, ρ₀ B y⁆ (Finsupp.single w 1)
      have h (x y : L) : ρ₀ B x (ρ₀ B y (str B w.1)) = S2 B [] [] w.1 x y := by
        rw [ρ₀_str]
        have : ρ₀ B x ∘ₗ S B [] w.1 = S2 B [] [] w.1 x := B.ext fun k => by
          rw [LinearMap.comp_apply, S_basis, ρ₀_str, S2_basis_right]
        exact LinearMap.congr_fun this y
      rw [← str_sorted B w.2, show ⁅ρ₀ B x, ρ₀ B y⁆ = ρ₀ B x * ρ₀ B y - ρ₀ B y * ρ₀ B x from rfl,
        LinearMap.sub_apply,
        Module.End.mul_apply, Module.End.mul_apply, h, h, ρ₀_str,
        comm B (fun w _ => good B w) [] w.1 rfl x y, add_sub_cancel_left] }

/-- The product of a word in the universal enveloping algebra. -/
noncomputable def mon (w : List I) : UniversalEnvelopingAlgebra R L :=
  (w.map fun i => UniversalEnvelopingAlgebra.ι R (B i)).prod

theorem lift_mon (w : List I) :
    UniversalEnvelopingAlgebra.lift R (ρ B) (mon B w) (str B []) = str B w := by
  induction w with
  | nil => simp [mon]
  | cons a w ih =>
    have : mon B (a :: w) = UniversalEnvelopingAlgebra.ι R (B a) * mon B w := by simp [mon]
    rw [this, map_mul, Module.End.mul_apply, ih, UniversalEnvelopingAlgebra.lift_ι_apply]
    exact (ρ₀_str B (B a) w).trans (S_basis B [] w a)

theorem linearIndependent_mon :
    LinearIndependent R fun w : {l : List I // l.Pairwise (· ≤ ·)} => mon B w.1 := by
  refine LinearIndependent.of_comp
    ((LinearMap.applyₗ (str B [])).comp (UniversalEnvelopingAlgebra.lift R (ρ B)).toLinearMap) ?_
  have h := (Finsupp.basisSingleOne (R := R) (ι := {l : List I // l.Pairwise (· ≤ ·)})).linearIndependent
  rw [Finsupp.coe_basisSingleOne] at h
  have h2 (w : {l : List I // l.Pairwise (· ≤ ·)}) : (Finsupp.single w 1 : N R I) =
      UniversalEnvelopingAlgebra.lift R (ρ B) (mon B w.1) (str B []) :=
    ((lift_mon B w.1).trans (str_sorted B w.2)).symm
  simp only [h2] at h
  exact h

theorem mon_mem (w : List I) :
    mon B w ∈ Submodule.span R (Set.range fun w : {l : List I // l.Pairwise (· ≤ ·)} => mon B w.1) := by
  induction w using ind with
  | _ w h1 h2 =>
  by_cases h : w.Pairwise (· ≤ ·)
  · exact Submodule.subset_span ⟨⟨w, h⟩, rfl⟩
  · obtain ⟨u, a, b, v, rfl, hlt⟩ := (exists_desc h).some
    have h3 (x : L) : mon B u * UniversalEnvelopingAlgebra.ι R x * mon B v ∈
        Submodule.span R (Set.range fun w : {l : List I // l.Pairwise (· ≤ ·)} => mon B w.1) := by
      induction x using basis_ind B with
      | zero => simp
      | coe k => simpa [mon, mul_assoc] using h1 (u ++ k :: v) (by simp)
      | add x y hx hy => rw [map_add, mul_add, add_mul]; exact add_mem hx hy
      | smul c x hx =>
        rw [map_smul, mul_smul_comm, smul_mul_assoc]; exact Submodule.smul_mem _ c hx
    have h4 : mon B (u ++ a :: b :: v) = mon B (u ++ b :: a :: v) +
        mon B u * UniversalEnvelopingAlgebra.ι R ⁅B a, B b⁆ * mon B v := by
      rw [LieHom.map_lie, LieRing.of_associative_ring_bracket]
      simp only [mon, List.map_append, List.map_cons, List.prod_append, List.prod_cons]
      noncomm_ring
    rw [h4]
    exact add_mem (h2 _ (by simp) (inv_swap u v hlt)) (h3 _)

theorem span_mon :
    ⊤ ≤ Submodule.span R (Set.range fun w : {l : List I // l.Pairwise (· ≤ ·)} => mon B w.1) := by
  have hmul (w : List I) (x : UniversalEnvelopingAlgebra R L)
      (hx : x ∈ Submodule.span R (Set.range (mon B))) : mon B w * x ∈ Submodule.span R (Set.range (mon B)) := by
    induction hx using Submodule.span_induction with
    | mem x hx =>
      obtain ⟨w', rfl⟩ := hx
      exact Submodule.subset_span ⟨w ++ w', by simp [mon]⟩
    | zero => simp
    | add x y _ _ hx hy => rw [mul_add]; exact add_mem hx hy
    | smul c x _ hx => rw [mul_smul_comm]; exact Submodule.smul_mem _ c hx
  let T : Subalgebra R (UniversalEnvelopingAlgebra R L) :=
    { Submodule.span R (Set.range (mon B)) with
      mul_mem' := by
        intro x y hx hy
        change x * y ∈ Submodule.span R (Set.range (mon B))
        induction hx using Submodule.span_induction with
        | mem x hx => obtain ⟨w, rfl⟩ := hx; exact hmul w y hy
        | zero => simp
        | add x x' _ _ hx hy => rw [add_mul]; exact add_mem hx hy
        | smul c x _ hx => rw [smul_mul_assoc]; exact Submodule.smul_mem _ c hx
      algebraMap_mem' := fun c => by
        rw [Algebra.algebraMap_eq_smul_one]
        exact Submodule.smul_mem _ c (Submodule.subset_span ⟨[], rfl⟩) }
  have hι (x : L) : UniversalEnvelopingAlgebra.ι R x ∈ T := by
    induction x using basis_ind B with
    | zero => rw [map_zero]; exact zero_mem T
    | coe k => exact Submodule.subset_span ⟨[k], by simp [mon]⟩
    | add x y hx hy => rw [map_add]; exact add_mem hx hy
    | smul c x hx => rw [map_smul]; exact T.smul_mem hx c
  let f : L →ₗ⁅R⁆ T :=
    { toFun := fun x => ⟨UniversalEnvelopingAlgebra.ι R x, hι x⟩
      map_add' := fun x y => Subtype.ext (map_add _ _ _)
      map_smul' := fun c x => Subtype.ext (map_smul _ _ _)
      map_lie' := fun {x y} => Subtype.ext (LieHom.map_lie _ _ _) }
  have h1 : T.val.comp (UniversalEnvelopingAlgebra.lift R f) = AlgHom.id R _ := by
    ext x
    simp [f]
  intro x _
  have h2 : x ∈ T := by
    have := DFunLike.congr_fun h1 x
    rw [AlgHom.id_apply] at this
    rw [← this]
    exact (UniversalEnvelopingAlgebra.lift R f x).2
  refine Submodule.span_le.2 ?_ (show x ∈ Submodule.span R (Set.range (mon B)) from h2)
  rintro _ ⟨w, rfl⟩
  exact mon_mem B w

/-- Q2270905, **Poincaré–Birkhoff–Witt theorem**: let `L` be a Lie algebra over a commutative ring `R` that
is free as a module, with a basis `B` indexed by a totally ordered set. Then the ordered monomials
`B i₁ * B i₂ * ⋯ * B iₙ` with `i₁ ≤ i₂ ≤ ⋯ ≤ iₙ` (and the empty one, `1`) form a basis of the universal
enveloping algebra of `L`. -/
theorem poincare_birkhoff_witt :
    ∃ M : Basis {l : List I // l.Pairwise (· ≤ ·)} R (UniversalEnvelopingAlgebra R L),
      ∀ w, M w = (w.1.map fun i => UniversalEnvelopingAlgebra.ι R (B i)).prod :=
  ⟨.mk (linearIndependent_mon B) (span_mon B), fun w => by rw [Basis.mk_apply]; rfl⟩

/-- A Lie algebra that is free as a module, for instance any Lie algebra over a field, embeds in its
universal enveloping algebra. -/
theorem ι_injective (R L : Type*) [CommRing R] [LieRing L] [LieAlgebra R L] [Module.Free R L] :
    Function.Injective (UniversalEnvelopingAlgebra.ι R : L → UniversalEnvelopingAlgebra R L) := by
  classical
  let B := Module.Free.chooseBasis R L
  letI : LinearOrder (Module.Free.ChooseBasisIndex R L) := linearOrderOfSTO WellOrderingRel
  have h1 : LinearIndependent R fun i => mon B [i] :=
    (linearIndependent_mon B).comp (fun i => ⟨[i], List.pairwise_singleton _ _⟩) fun i j h => by
      simpa using h
  have h2 (x : L) : UniversalEnvelopingAlgebra.ι R x =
      Finsupp.linearCombination R (fun i => mon B [i]) (B.repr x) := by
    induction x using basis_ind B with
    | zero => simp
    | coe i => simp [mon]
    | add x y hx hy => rw [map_add, map_add, map_add, hx, hy]
    | smul c x hx => rw [map_smul, map_smul, map_smul, hx]
  intro x y hxy
  rw [h2, h2] at hxy
  exact B.repr.injective (h1 hxy)

end Thousand.Algebra2PoincareBirkhoffWitt
