import Mathlib.Algebra.Lie.CartanCriterion
import Mathlib.Algebra.Lie.Semisimple.Basic
import Mathlib.Algebra.Lie.Sl2
import Mathlib.LinearAlgebra.BilinearForm.Orthogonal
import Mathlib.Tactic

/-! # The Jacobson-Morozov theorem -/

open Module LieAlgebra

namespace Thousand.AlgebraJacobsonMorozov

section Associative

variable {K V : Type*} [Field K] [CharZero K] [AddCommGroup V] [Module K V]

/-- If `A` is nilpotent and commutes with `C = [A, B]`, then `C` is nilpotent. -/
theorem commutator_nilpotent {A B C : End K V} (hA : IsNilpotent A) (hC : A * B - B * A = C)
    (hAC : A * C = C * A) : IsNilpotent C := by
  let D : End K V →ₗ[K] End K V := LinearMap.mulLeft K A - LinearMap.mulRight K A
  have hD (X : End K V) : D X = A * X - X * A := rfl
  have hDnil : IsNilpotent D := by
    refine Commute.isNilpotent_sub ?_ ?_ ?_
    · exact LinearMap.ext fun X => by simp [Module.End.mul_apply, mul_assoc]
    · obtain ⟨n, hn⟩ := hA
      exact ⟨n, by rw [LinearMap.pow_mulLeft, hn]; ext; simp⟩
    · obtain ⟨n, hn⟩ := hA
      exact ⟨n, by rw [LinearMap.pow_mulRight, hn]; ext; simp⟩
  have hDB (X : End K V) : D (B * X) = B * D X + C * X := by
    rw [hD, hD, ← hC]; noncomm_ring
  have hDC (X : End K V) : D (C * X) = C * D X := by
    rw [hD, hD, ← mul_assoc, hAC]; noncomm_ring
  have hleib (k : ℕ) (X : End K V) :
      (D ^ (k + 1)) (B * X) = B * (D ^ (k + 1)) X + (k + 1 : K) • (C * (D ^ k) X) := by
    induction k with
    | zero => simp [hDB]
    | succ k ih =>
      rw [pow_succ' D (k + 1), Module.End.mul_apply, ih, map_add, map_smul, hDB, hDC,
        ← Module.End.mul_apply D (D ^ (k + 1)), ← Module.End.mul_apply D (D ^ k), ← pow_succ' D k,
        ← pow_succ']
      push_cast
      module
  have hmain (n : ℕ) : (D ^ (n + 1)) (B ^ n) = 0 ∧ (D ^ n) (B ^ n) = (n.factorial : K) • C ^ n := by
    induction n with
    | zero => simp [hD]
    | succ n ih =>
      constructor
      · rw [pow_succ' B n, hleib, ih.1, mul_zero, smul_zero, add_zero, pow_succ', Module.End.mul_apply,
          ih.1, map_zero, mul_zero]
      · rw [pow_succ' B n, hleib, ih.1, mul_zero, zero_add, ih.2, mul_smul_comm, smul_smul, ← pow_succ',
          Nat.factorial_succ]
        push_cast; rfl
  obtain ⟨n, hn⟩ := hDnil
  refine ⟨n, ?_⟩
  have h1 := (hmain n).2
  rw [hn, LinearMap.zero_apply] at h1
  exact (smul_eq_zero.1 h1.symm).resolve_left (by exact_mod_cast n.factorial_ne_zero)

/-- If `A` is nilpotent and commutes with `[A, B]`, then `A * B` is nilpotent. -/
theorem mul_nilpotent {A B : End K V} (hA : IsNilpotent A)
    (hAC : A * (A * B - B * A) = (A * B - B * A) * A) : IsNilpotent (A * B) := by
  obtain ⟨N, hN⟩ := commutator_nilpotent hA rfl hAC
  set C := A * B - B * A with hC
  let T (c : ℕ) : End K V := A * B + (c : K) • C
  have hAT (c : ℕ) : A * T c = T (c + 1) * A := by
    have h1 : A * (A * B) = A * B * A + A * C := by rw [hC]; noncomm_ring
    simp only [T, mul_add, add_mul, mul_smul_comm, smul_mul_assoc, h1, hAC]
    push_cast; module
  have hATn (c m : ℕ) : A * T c ^ m = T (c + 1) ^ m * A := by
    induction m with
    | zero => simp
    | succ m ih => rw [pow_succ, ← mul_assoc, ih, mul_assoc, hAT, ← mul_assoc, ← pow_succ]
  -- on the kernel of `A` the operator `T c` is a multiple of `C`
  have hker (c m : ℕ) (x : V) (hx : A x = 0) : (T c ^ m) x = ((c + 1 : K) ^ m) • (C ^ m) x := by
    induction m with
    | zero => simp
    | succ m ih =>
      have hCx : A ((C ^ m) x) = 0 := by
        have h1 : A * C ^ m = C ^ m * A := (show Commute A C from hAC).pow_right m
        rw [← Module.End.mul_apply, h1, Module.End.mul_apply, hx, map_zero]
      have h2 : (A * B) ((C ^ m) x) = C ((C ^ m) x) := by
        have h3 : A * B = B * A + C := by rw [hC]; abel
        rw [h3, LinearMap.add_apply, Module.End.mul_apply, hCx, map_zero, zero_add]
      rw [pow_succ', Module.End.mul_apply, ih, map_smul]
      simp only [T, LinearMap.add_apply, LinearMap.smul_apply, h2]
      rw [pow_succ' C, Module.End.mul_apply, pow_succ]
      module
  have hall (i : ℕ) : ∀ (c : ℕ) (x : V), (A ^ i) x = 0 → (T c ^ (i * N)) x = 0 := by
    induction i with
    | zero => intro c x hx; simpa using hx
    | succ i ih =>
      intro c x hx
      have h1 : A ((T c ^ (i * N)) x) = 0 := by
        rw [← Module.End.mul_apply, hATn, Module.End.mul_apply]
        exact ih _ _ (by rw [← Module.End.mul_apply, ← pow_succ]; exact hx)
      have h2 := hker c N _ h1
      rw [hN, LinearMap.zero_apply, smul_zero] at h2
      rw [Nat.succ_mul, add_comm, pow_add, Module.End.mul_apply]; exact h2
  obtain ⟨n, hn⟩ := hA
  refine ⟨n * N, LinearMap.ext fun x => ?_⟩
  have h1 := hall n 0 x (by rw [hn]; rfl)
  simpa [T] using h1

end Associative

variable {K L : Type*} [Field K] [CharZero K] [LieRing L] [LieAlgebra K L] [FiniteDimensional K L]

omit [CharZero K] [FiniteDimensional K L] in
theorem ad_lie' (x y : L) : ad K L ⁅x, y⁆ = ad K L x * ad K L y - ad K L y * ad K L x := by
  ext z; simp [lie_lie]

/-- A nilpotent `e` is orthogonal for the Killing form to the kernel of `(ad e)²`. -/
theorem killing_eq_zero {e z : L} (he : IsNilpotent (ad K L e)) (hz : ⁅e, ⁅e, z⁆⁆ = 0) :
    killingForm K L e z = 0 := by
  have h1 : ad K L e * ad K L z - ad K L z * ad K L e = ad K L ⁅e, z⁆ := by
    rw [ad_lie']
  have h2 : ad K L e * ad K L ⁅e, z⁆ = ad K L ⁅e, z⁆ * ad K L e := by
    rw [← sub_eq_zero]
    have h3 : ad K L ⁅e, ⁅e, z⁆⁆ = 0 := by rw [hz, map_zero]
    rw [ad_lie'] at h3; exact h3
  have h3 := mul_nilpotent he (B := ad K L z) (by rw [h1, h2])
  rw [killingForm_apply_apply]
  exact (LinearMap.isNilpotent_trace_of_isNilpotent h3).eq_zero

/-- `e` lies in the image of `(ad e)²`. -/
theorem exists_double [IsKilling K L] {e : L} (he : IsNilpotent (ad K L e)) :
    ∃ x, ⁅e, ⁅e, x⁆⁆ = e := by
  let κ : LinearMap.BilinForm K L := killingForm K L
  have hnd : κ.Nondegenerate := IsKilling.killingForm_nondegenerate K L
  have hsymm (x y : L) : κ x y = κ y x := LieModule.traceForm_comm K L L x y
  have hinv (x y : L) : κ ⁅e, x⁆ y = -κ x ⁅e, y⁆ := by
    have h1 : κ ⁅x, e⁆ y = κ x ⁅e, y⁆ := LieModule.traceForm_apply_lie_apply K L L x e y
    rw [← lie_skew e x, map_neg, LinearMap.neg_apply, h1]
  let T : L →ₗ[K] L := (ad K L e) ∘ₗ (ad K L e)
  have hT (x : L) : T x = ⁅e, ⁅e, x⁆⁆ := rfl
  have hmem : e ∈ κ.orthogonal (κ.orthogonal (LinearMap.range T)) := by
    intro z hz
    change κ z e = 0
    rw [hsymm]
    refine killing_eq_zero he (hnd.1 _ fun x => ?_)
    have h1 : κ (T x) z = 0 := hz _ ⟨x, rfl⟩
    rw [hT, hinv, hinv, neg_neg] at h1
    rw [hsymm]; exact h1
  rw [LinearMap.BilinForm.orthogonal_orthogonal hnd (fun x y h => by rw [hsymm, h])] at hmem
  obtain ⟨x, hx⟩ := hmem
  exact ⟨x, hx⟩

/-- If `[h, e] = 2 e` and `h = [e, f₀]`, then `ad h + 2` is injective on the kernel of `ad e`. -/
theorem eq_zero_of_lie {e h f₀ x : L} (he : IsNilpotent (ad K L e)) (h1 : ⁅h, e⁆ = (2 : K) • e)
    (h2 : ⁅e, f₀⁆ = h) (hx : ⁅e, x⁆ = 0) (hx2 : ⁅h, x⁆ = (-2 : K) • x) : x = 0 := by
  set E := ad K L e
  set F := ad K L f₀
  set H := ad K L h
  have hEF : E * F = F * E + H := by
    have h3 : H = E * F - F * E := by
      simp only [H, E, F, ← h2, ad_lie']
    rw [h3]; abel
  have hHE : H * E = E * H + (2 : K) • E := by
    have h3 : (2 : K) • E = H * E - E * H := by
      have h4 : ad K L ⁅h, e⁆ = (2 : K) • E := by rw [h1, map_smul]
      rw [← h4, ad_lie']
    rw [h3]; abel
  have hHEn (n : ℕ) : H * E ^ n = E ^ n * H + (2 * n : K) • E ^ n := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [pow_succ, ← mul_assoc, ih, add_mul, mul_assoc, hHE]
      simp only [mul_add, mul_smul_comm, smul_mul_assoc, mul_assoc]
      push_cast; module
  have hEnF (n : ℕ) : E ^ (n + 1) * F = F * E ^ (n + 1) +
      (n + 1 : K) • (H * E ^ n - (n : K) • E ^ n) := by
    induction n with
    | zero => simp [hEF]
    | succ n ih =>
      have h5 : E * H = H * E - (2 : K) • E := by rw [hHE]; abel
      rw [pow_succ' E (n + 1), mul_assoc, ih, mul_add, ← mul_assoc E F, hEF, mul_smul_comm, mul_sub,
        ← mul_assoc E H, h5]
      simp only [add_mul, sub_mul, mul_smul_comm, smul_mul_assoc, mul_assoc, ← pow_succ']
      push_cast; module
  have hEx : E x = 0 := hx
  have hHx : H x = (-2 : K) • x := hx2
  have hrange (n : ℕ) : ∃ y, (E ^ n) y = x := by
    induction n with
    | zero => exact ⟨x, rfl⟩
    | succ n ih =>
      obtain ⟨y, hy⟩ := ih
      have h3 := LinearMap.congr_fun (hEnF n) y
      simp only [LinearMap.add_apply, LinearMap.sub_apply, LinearMap.smul_apply, Module.End.mul_apply, hy]
        at h3
      rw [pow_succ' E n, Module.End.mul_apply E (E ^ n) y, hy, hEx, map_zero, zero_add, hHx] at h3
      have hc : ((n + 1 : K) * (-2 - n)) ≠ 0 := by
        refine mul_ne_zero (by exact_mod_cast n.succ_ne_zero) ?_
        have h6 : (-2 - n : K) = -((n + 2 : ℕ) : K) := by push_cast; ring
        rw [h6]; exact neg_ne_zero.2 (Nat.cast_ne_zero.2 (by omega))
      refine ⟨((n + 1 : K) * (-2 - n))⁻¹ • F y, ?_⟩
      rw [map_smul, pow_succ', h3, ← sub_smul, ← mul_smul (n + 1 : K), ← mul_smul, inv_mul_cancel₀ hc,
        one_smul]
  obtain ⟨n, hn⟩ := he
  obtain ⟨y, hy⟩ := hrange n
  rw [← hy, hn]; rfl

/-- Q104841721, **Jacobson-Morozov theorem**: let `L` be a finite-dimensional semisimple Lie algebra over a
field of characteristic zero, and `e` a nonzero nilpotent element of `L` (`ad e` is nilpotent). Then `e`
can be completed to an `sl₂` triple: there are `h` and `f` in `L` with `[e, f] = h`, `[h, e] = 2 e`,
`[h, f] = -2 f` (and `h ≠ 0`). -/
theorem jacobson_morozov [LieAlgebra.IsSemisimple K L] {e : L} (he0 : e ≠ 0)
    (he : IsNilpotent (ad K L e)) : ∃ h f : L, IsSl2Triple h e f := by
  have hrad : HasTrivialRadical K L := inferInstance
  have hk : IsKilling K L := inferInstance
  obtain ⟨x, hx⟩ := exists_double he
  obtain ⟨f₀, h, hh, h1⟩ : ∃ f₀ h : L, h = ⁅e, f₀⁆ ∧ ⁅h, e⁆ = (2 : K) • e := by
    refine ⟨(-2 : K) • x, _, rfl, ?_⟩
    rw [← lie_skew, lie_smul, lie_smul, hx]; module
  have h1' : ⁅e, h⁆ = (-2 : K) • e := by rw [← lie_skew, h1]; module
  -- correct `f₀` by an element of the kernel of `ad e`
  let Z : Submodule K L := LinearMap.ker (ad K L e)
  have hZ (z : L) : z ∈ Z ↔ ⁅e, z⁆ = 0 := LinearMap.mem_ker
  let S : L →ₗ[K] L := ad K L h + (2 : K) • LinearMap.id
  have hS (z : L) : S z = ⁅h, z⁆ + (2 : K) • z := rfl
  have hSZ : ∀ z ∈ Z, S z ∈ Z := by
    intro z hz
    rw [hZ] at hz ⊢
    rw [hS, lie_add, lie_smul, hz, leibniz_lie, h1', hz, smul_lie, hz, lie_zero]; simp
  have hinj : Function.Injective (S.restrict hSZ) := by
    refine (injective_iff_map_eq_zero _).2 fun z hz => Subtype.ext ?_
    have h3 : ⁅h, (z : L)⁆ + (2 : K) • (z : L) = 0 := congrArg Subtype.val hz
    exact eq_zero_of_lie he h1 hh.symm ((hZ _).1 z.2)
      (by rw [eq_neg_of_add_eq_zero_left h3]; module)
  have hsurj := LinearMap.injective_iff_surjective.1 hinj
  have hy : ⁅h, f₀⁆ + (2 : K) • f₀ ∈ Z := by
    rw [hZ, lie_add, lie_smul, leibniz_lie, h1', smul_lie, ← hh, lie_self]; module
  obtain ⟨⟨g, hg⟩, hg'⟩ := hsurj ⟨_, hy⟩
  have hg2 : ⁅h, g⁆ + (2 : K) • g = ⁅h, f₀⁆ + (2 : K) • f₀ := congrArg Subtype.val hg'
  have h2e : (2 : K) • e = 2 • e := by rw [two_smul, two_nsmul]
  refine ⟨h, f₀ - g, ?_, ?_, ?_, ?_⟩
  · intro h0
    rw [h0, zero_lie] at h1
    exact he0 ((smul_eq_zero.1 h1.symm).resolve_left two_ne_zero)
  · rw [lie_sub, (hZ g).1 hg, sub_zero, ← hh]
  · rw [h1, h2e]
  · rw [lie_sub]
    have h4 : ⁅h, f₀⁆ - ⁅h, g⁆ = (2 : K) • g - (2 : K) • f₀ := by
      rw [sub_eq_sub_iff_add_eq_add, ← hg2]; abel
    rw [h4, two_smul, two_smul, two_nsmul]; abel

end Thousand.AlgebraJacobsonMorozov
