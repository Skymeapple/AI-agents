import Mathlib.MeasureTheory.Group.GeometryOfNumbers
import Mathlib.Algebra.Module.ZLattice.Basic
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.Topology.Algebra.Group.Matrix
import Mathlib.Topology.Algebra.Group.Quotient
import Mathlib.LinearAlgebra.Matrix.Adjugate
import Mathlib.LinearAlgebra.Matrix.AbsoluteValue
import Mathlib.Tactic

/-! # Mahler's compactness theorem -/

open MeasureTheory Matrix Topology Filter

namespace Thousand.Number3MahlerCompactness

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The real vector with given integer coordinates. -/
def real (z : ι → ℤ) : ι → ℝ := fun i => z i

/-- **Minkowski's theorem on linear forms**. -/
theorem linear_forms (B : Matrix ι ι ℝ) (hB : B.det ≠ 0) (ρ : ι → ℝ) (hρ : ∀ i, 0 < ρ i) (h : |B.det| < ∏ i, ρ i) :
    ∃ z : ι → ℤ, z ≠ 0 ∧ ∀ i, |(B *ᵥ real z) i| < ρ i := by
  let b : Module.Basis ι ℝ (ι → ℝ) := Pi.basisFun ℝ ι
  set S : Set (ι → ℝ) := (toLin' B) ⁻¹' Set.pi Set.univ fun i => Set.Ioo (-ρ i) (ρ i) with hS
  have hvol : volume S = ENNReal.ofReal |B.det⁻¹| * ∏ i, ENNReal.ofReal (2 * ρ i) := by
    rw [hS, Measure.addHaar_preimage_linearMap _ (by rwa [LinearMap.det_toLin']), LinearMap.det_toLin']
    congr 1
    rw [Real.volume_pi_Ioo]
    exact Finset.prod_congr rfl fun i _ => by rw [sub_neg_eq_add, two_mul]
  have hfund : volume (ZSpan.fundamentalDomain b) = 1 := by
    rw [ZSpan.volume_fundamentalDomain]
    have : (Matrix.of ⇑b : Matrix ι ι ℝ) = 1 := by
      ext i j; simp [b, Matrix.one_apply, Pi.single_apply, eq_comm]
    rw [this]; simp
  haveI : Countable (Submodule.span ℤ (Set.range b)).toAddSubgroup := inferInstanceAs (Countable (Submodule.span ℤ (Set.range b)))
  obtain ⟨x, hx0, hx⟩ := exists_ne_zero_mem_lattice_of_measure_mul_two_pow_lt_measure
    (ZSpan.isAddFundamentalDomain' b volume) (s := S) (fun x hx => by
      intro i hi
      have := hx i hi
      rw [map_neg, Pi.neg_apply]
      exact ⟨neg_lt_neg this.2, by linarith [this.1]⟩)
    ((convex_pi fun i _ => convex_Ioo _ _).linear_preimage _) (by
      rw [hfund, one_mul, hvol, ← ENNReal.ofReal_prod_of_nonneg fun i _ => by have := hρ i; positivity,
        ← ENNReal.ofReal_mul (abs_nonneg _), Finset.prod_mul_distrib, Finset.prod_const, Module.finrank_fintype_fun_eq_card,
        Finset.card_univ]
      rw [show (2 : ENNReal) ^ Fintype.card ι = ENNReal.ofReal (2 ^ Fintype.card ι) by
        rw [ENNReal.ofReal_pow two_pos.le]; norm_num]
      rw [ENNReal.ofReal_lt_ofReal_iff (by
        have : 0 < |B.det⁻¹| := abs_pos.2 (inv_ne_zero hB)
        have := Finset.prod_pos fun i (_ : i ∈ Finset.univ) => hρ i
        positivity), abs_inv, inv_mul_eq_div, lt_div_iff₀ (abs_pos.2 hB)]
      exact mul_lt_mul_of_pos_left h (by positivity))
  have hmem := (b.mem_span_iff_repr_mem ℤ (x : ι → ℝ)).1 x.2
  choose z hz using hmem
  have hz' : real z = x := by
    funext i; have := hz i; simpa [real, b] using this
  refine ⟨z, ?_, fun i => ?_⟩
  · rintro rfl
    exact hx0 (Subtype.ext (by rw [← hz']; funext i; simp [real]))
  · rw [hz']
    have := hx i (Set.mem_univ i)
    rw [toLin'_apply] at this
    exact abs_lt.2 this

/-- A lattice without short vectors has a bounded family of `n` linearly independent vectors. -/
theorem exists_good {g : Matrix ι ι ℝ} (hg : g.det ≠ 0) {ε C : ℝ} (hε : 0 < ε) (hC : |g.det| ≤ C)
    (h : ∀ z : ι → ℤ, z ≠ 0 → ε ≤ ‖g *ᵥ real z‖) :
    ∃ Z : Matrix ι ι ℤ, Z.det ≠ 0 ∧ ∀ i j, |(g * Z.map (Int.cast : ℤ → ℝ)) i j| ≤
      C / (ε / Fintype.card ι) ^ (Fintype.card ι - 1) + 1 + ε := by
  classical
  rcases isEmpty_or_nonempty ι with hι | hι
  · exact ⟨1, by simp, fun i => (hι.false i).elim⟩
  set m := Fintype.card ι with hm
  have hm0 : 0 < m := Fintype.card_pos
  have hm1 : (1 : ℝ) ≤ m := by exact_mod_cast hm0
  set e := ε / m with he
  have he0 : 0 < e := by positivity
  have hme : m * e = ε := by rw [he]; field_simp
  have hC0 : 0 ≤ C := (abs_nonneg _).trans hC
  set T := C / e ^ (m - 1) + 1 with hT
  have hT0 : 0 < T := by positivity
  let S : Set (ι → ℝ) := {v | (∃ z : ι → ℤ, v = g *ᵥ real z) ∧ ‖v‖ ≤ T + ε}
  have hspan : Submodule.span ℝ S = ⊤ := by
    by_contra hne
    obtain ⟨f, hf0, hf⟩ := Submodule.exists_le_ker_of_lt_top _ (lt_top_iff_ne_top.2 hne)
    let c : ι → ℝ := fun i => f (Pi.single i 1)
    have hfc (x : ι → ℝ) : f x = ∑ i, c i * x i := by
      rw [LinearMap.pi_apply_eq_sum_univ f x]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [smul_eq_mul, mul_comm]
      congr 2
      funext j; simp [Pi.single_apply, eq_comm]
    obtain ⟨j, -, hj⟩ := Finset.exists_max_image Finset.univ (fun i => |c i|) Finset.univ_nonempty
    have hcj : c j ≠ 0 := by
      intro h0
      apply hf0
      refine LinearMap.ext fun x => ?_
      rw [hfc, LinearMap.zero_apply]
      refine Finset.sum_eq_zero fun i _ => ?_
      have h1 := hj i (Finset.mem_univ i)
      rw [h0, abs_zero] at h1
      rw [abs_nonpos_iff.1 h1, zero_mul]
    let d : ι → ℝ := fun i => c i / c j
    have hd1 (i) : |d i| ≤ 1 := by
      rw [abs_div, div_le_one (abs_pos.2 hcj)]; exact hj i (Finset.mem_univ i)
    have hdj : d j = 1 := div_self hcj
    have hfd (x : ι → ℝ) : f x = c j * ∑ i, d i * x i := by
      rw [hfc, Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      simp only [d]; field_simp
    let A : Matrix ι ι ℝ := updateRow 1 j d
    have hA : A.det = 1 := by
      have h1 := cramer_transpose_apply (1 : Matrix ι ι ℝ) d j
      rw [transpose_one, cramer_one] at h1
      rw [← hdj]; exact h1.symm
    have hAi (x : ι → ℝ) (i : ι) (hi : i ≠ j) : (A *ᵥ x) i = x i := by
      change updateRow 1 j d i ⬝ᵥ x = x i
      rw [updateRow_ne hi]
      exact congrFun (one_mulVec x) i
    have hAj (x : ι → ℝ) : (A *ᵥ x) j = ∑ i, d i * x i := by
      change updateRow 1 j d j ⬝ᵥ x = _
      rw [updateRow_self]; rfl
    obtain ⟨z, hz0, hz⟩ := linear_forms (A * g) (by rwa [det_mul, hA, one_mul]) (fun i => if i = j then T else e)
      (fun i => by split_ifs <;> assumption) (by
        rw [det_mul, hA, one_mul, ← Finset.mul_prod_erase _ _ (Finset.mem_univ j), if_pos rfl,
          Finset.prod_congr rfl fun i hi => if_neg (Finset.ne_of_mem_erase hi), Finset.prod_const,
          Finset.card_erase_of_mem (Finset.mem_univ j), Finset.card_univ, ← hm, hT, add_mul, one_mul,
          div_mul_cancel₀ _ (by positivity)]
        have : 0 < e ^ (m - 1) := by positivity
        linarith)
    set x := g *ᵥ real z with hx
    have hz' (i) : |(A *ᵥ x) i| < if i = j then T else e := by
      have := hz i
      rwa [← mulVec_mulVec] at this
    have h1 (i) (hi : i ≠ j) : |x i| < e := by
      have := hz' i; rwa [hAi x i hi, if_neg hi] at this
    have h2 : |∑ i, d i * x i| < T := by
      have := hz' j; rwa [hAj, if_pos rfl] at this
    have h3 : |x j| ≤ |∑ i, d i * x i| + (m - 1) * e := by
      have e1 : x j = ∑ i, d i * x i - ∑ i ∈ Finset.univ.erase j, d i * x i := by
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j), hdj]; ring
      have e2 : |∑ i ∈ Finset.univ.erase j, d i * x i| ≤ (m - 1) * e := by
        refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
        refine (Finset.sum_le_card_nsmul _ _ e fun i hi => ?_).trans_eq ?_
        · rw [abs_mul]
          exact (mul_le_mul (hd1 i) (h1 i (Finset.ne_of_mem_erase hi)).le (abs_nonneg _) zero_le_one).trans_eq (one_mul _)
        · rw [Finset.card_erase_of_mem (Finset.mem_univ j), Finset.card_univ, nsmul_eq_mul, Nat.cast_sub hm0, Nat.cast_one]
      rw [e1]
      exact (abs_sub _ _).trans (add_le_add_right e2 _)
    have hee : e ≤ ε := by nlinarith
    have h4 : x ∈ S := by
      refine ⟨⟨z, rfl⟩, (pi_norm_le_iff_of_nonneg (by positivity)).2 fun i => ?_⟩
      rw [Real.norm_eq_abs]
      by_cases hi : i = j
      · subst hi; nlinarith
      · linarith [h1 i hi]
    have h5 : ∑ i, d i * x i = 0 := by
      have : f x = 0 := hf (Submodule.subset_span h4)
      rw [hfd] at this
      exact (mul_eq_zero.1 this).resolve_left hcj
    rw [h5, abs_zero, zero_add] at h3
    refine absurd (h z hz0) (not_le.2 ((pi_norm_lt_iff hε).2 fun i => ?_))
    rw [Real.norm_eq_abs]
    by_cases hi : i = j
    · subst hi; nlinarith
    · exact (h1 i hi).trans_le hee
  let b₀ := Module.Basis.ofSpan hspan.ge
  let eq := b₀.indexEquiv (Pi.basisFun ℝ ι)
  let b := b₀.reindex eq
  have hb (i) : b i ∈ S := Module.Basis.ofSpan_subset hspan.ge (by rw [Module.Basis.reindex_apply]; exact ⟨_, rfl⟩)
  choose z hz using fun i => (hb i).1
  refine ⟨(Matrix.of z)ᵀ, ?_, fun i j => ?_⟩
  · intro h0
    have h1 : g * ((Matrix.of z)ᵀ).map (Int.cast : ℤ → ℝ) = ((Pi.basisFun ℝ ι).toMatrix b) := by
      ext i j
      rw [Module.Basis.toMatrix_apply, Pi.basisFun_repr, hz j]; rfl
    have h2 := congrArg det h1
    rw [det_mul, show (((Matrix.of z)ᵀ).map (Int.cast : ℤ → ℝ)).det = 0 by
      have := (Int.castRingHom ℝ).map_det (Matrix.of z)ᵀ
      rw [h0, map_zero] at this; exact this.symm, mul_zero] at h2
    exact ((Pi.basisFun ℝ ι).isUnit_det b).ne_zero h2.symm
  · have h1 : (g * ((Matrix.of z)ᵀ).map (Int.cast : ℤ → ℝ)) i j = b j i := by rw [hz j]; rfl
    rw [h1, ← Real.norm_eq_abs]
    exact (norm_le_pi_norm _ _).trans (hb j).2

/-- Up to multiplication by unimodular matrices from the left, there are only finitely many integer matrices of
bounded non-zero determinant. -/
theorem finite_classes (D : ℕ) : ∃ F : Set (Matrix ι ι ℤ), F.Finite ∧ ∀ Z : Matrix ι ι ℤ, Z.det ≠ 0 → |Z.det| ≤ D →
    ∃ Z₀ ∈ F, ∃ γ : GL ι ℤ, Z = (γ : Matrix ι ι ℤ) * Z₀ := by
  classical
  haveI : NeZero D.factorial := ⟨D.factorial_ne_zero⟩
  let κ : Matrix ι ι ℤ → ℤ × Matrix ι ι (ZMod D.factorial) := fun Z => (Z.det, Z.map (Int.cast : ℤ → ZMod D.factorial))
  let pick : ℤ × Matrix ι ι (ZMod D.factorial) → Matrix ι ι ℤ := fun k => if h : ∃ Z, κ Z = k then h.choose else 1
  have hpick (Z) : κ (pick (κ Z)) = κ Z := by
    have h : ∃ Z', κ Z' = κ Z := ⟨Z, rfl⟩
    simp only [pick, dif_pos h]
    exact h.choose_spec
  refine ⟨pick '' (Set.Icc (-(D : ℤ)) D ×ˢ Set.univ), ((Set.finite_Icc _ _).prod Set.finite_univ).image _, fun Z hZ hZD => ?_⟩
  refine ⟨pick (κ Z), ⟨κ Z, ⟨abs_le.1 hZD, trivial⟩, rfl⟩, ?_⟩
  set Z₀ := pick (κ Z)
  have h1 := hpick Z
  have hdet : Z₀.det = Z.det := congrArg Prod.fst h1
  have hmod : Z₀.map (Int.cast : ℤ → ZMod D.factorial) = Z.map Int.cast := congrArg Prod.snd h1
  have h2 (i j) : ∃ w : ℤ, Z i j = Z₀ i j + (D.factorial : ℤ) * w := by
    have h3 : ((Z₀ i j : ℤ) : ZMod D.factorial) = (Z i j : ℤ) := congrFun (congrFun hmod i) j
    obtain ⟨w, hw⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).1 h3
    exact ⟨w, by linarith⟩
  choose W hW using h2
  obtain ⟨k, hk⟩ : Z₀.det ∣ (D.factorial : ℤ) := by
    rw [hdet]
    refine Int.dvd_natCast.2 (Nat.dvd_factorial (Int.natAbs_pos.2 hZ) ?_)
    rw [← Int.natCast_natAbs] at hZD; exact_mod_cast hZD
  have h4 : Z = (1 + k • (Matrix.of W * Z₀.adjugate)) * Z₀ := by
    rw [add_mul, one_mul, smul_mul_assoc, Matrix.mul_assoc, adjugate_mul, Matrix.mul_smul, Matrix.mul_one, smul_smul]
    ext i j
    rw [Matrix.add_apply, Matrix.smul_apply, hW, hk, smul_eq_mul, Matrix.of_apply]; ring
  have h5 : (1 + k • (Matrix.of W * Z₀.adjugate)).det = 1 := by
    have := congrArg det h4
    rw [det_mul, hdet] at this
    exact mul_right_cancel₀ hZ (by rw [one_mul]; exact this.symm)
  exact ⟨GeneralLinearGroup.mk'' _ (by rw [h5]; exact isUnit_one), h4⟩

/-! ### The space of lattices -/

variable (ι) in
/-- The subgroup `GL n ℤ` of `GL n ℝ`. -/
def Γ : Subgroup (GL ι ℝ) := (GeneralLinearGroup.map (Int.castRingHom ℝ)).range

variable (ι) in
/-- The space `GL n ℝ ⧸ GL n ℤ` of lattices in `ℝ ^ n`, with the quotient topology; the class of `g` stands for the
lattice `g ℤ ^ n`, that is, the lattice whose basis consists of the columns of `g`. -/
abbrev Lattices : Type _ := GL ι ℝ ⧸ Γ ι

/-- The conditions on a matrix: bounded determinant, and no short lattice vectors. -/
def Good (C ε : ℝ) (g : GL ι ℝ) : Prop :=
  |(g : Matrix ι ι ℝ).det| ≤ C ∧ ∀ z : ι → ℤ, z ≠ 0 → ε ≤ ‖(g : Matrix ι ι ℝ) *ᵥ real z‖

theorem real_mulVec (A : Matrix ι ι ℤ) (z : ι → ℤ) : A.map (Int.cast : ℤ → ℝ) *ᵥ real z = real (A *ᵥ z) := by
  funext i; simp [real, mulVec, dotProduct]

theorem Good.smul {C ε : ℝ} {g : GL ι ℝ} (h : Good C ε g) {γ : GL ι ℝ} (hγ : γ ∈ Γ ι) : Good C ε (g * γ) := by
  obtain ⟨γ, rfl⟩ := hγ
  have hγ : ((GeneralLinearGroup.map (Int.castRingHom ℝ) γ : GL ι ℝ) : Matrix ι ι ℝ) = (γ : Matrix ι ι ℤ).map (Int.cast : ℤ → ℝ) := rfl
  refine ⟨?_, fun z hz => ?_⟩
  · rw [Units.val_mul, det_mul, hγ]
    have h1 : ((γ : Matrix ι ι ℤ).map (Int.cast : ℤ → ℝ)).det = ((γ : Matrix ι ι ℤ).det : ℤ) :=
      ((Int.castRingHom ℝ).map_det _).symm
    have h2 : |(γ : Matrix ι ι ℤ).det| = 1 := Int.isUnit_iff_abs_eq.1 ((isUnit_iff_isUnit_det _).1 γ.isUnit)
    rw [h1, abs_mul, ← Int.cast_abs, h2, Int.cast_one, mul_one]
    exact h.1
  · rw [Units.val_mul, hγ, ← mulVec_mulVec, real_mulVec]
    refine h.2 _ fun h0 => hz ?_
    have := congrArg (fun v => ((γ⁻¹ : GL ι ℤ) : Matrix ι ι ℤ) *ᵥ v) h0
    simpa [mulVec_mulVec, ← Units.val_mul] using this

theorem good_iff {C ε : ℝ} {g h : GL ι ℝ} (hgh : (g : Lattices ι) = h) : Good C ε g ↔ Good C ε h := by
  rw [QuotientGroup.eq] at hgh
  constructor
  · intro hg; have := hg.smul hgh; rwa [mul_inv_cancel_left] at this
  · intro hh; have := hh.smul (inv_mem hgh); rwa [_root_.mul_inv_rev, inv_inv, mul_inv_cancel_left] at this

/-- The set of lattices that satisfy the conditions. -/
def Y (C ε : ℝ) : Set (Lattices ι) := {x | ∀ g : GL ι ℝ, (g : Lattices ι) = x → Good C ε g}

theorem isClosed_Y (C ε : ℝ) : IsClosed (Y (ι := ι) C ε) := by
  rw [← (QuotientGroup.isQuotientMap_mk (Γ ι)).isClosed_preimage]
  have h1 : (QuotientGroup.mk : GL ι ℝ → Lattices ι) ⁻¹' Y C ε = {g | Good C ε g} := by
    ext g
    exact ⟨fun h => h g rfl, fun h g' hg' => (good_iff hg').2 h⟩
  rw [h1]
  have h2 : Continuous fun g : GL ι ℝ => (g : Matrix ι ι ℝ) := Units.continuous_val
  refine IsClosed.and (isClosed_le h2.matrix_det.abs continuous_const) ?_
  have h3 : {g : GL ι ℝ | ∀ z : ι → ℤ, z ≠ 0 → ε ≤ ‖(g : Matrix ι ι ℝ) *ᵥ real z‖} =
      ⋂ (z : ι → ℤ) (_ : z ≠ 0), {g : GL ι ℝ | ε ≤ ‖(g : Matrix ι ι ℝ) *ᵥ real z‖} := by
    ext g; simp
  rw [h3]
  exact isClosed_iInter fun z => isClosed_iInter fun _ =>
    isClosed_le continuous_const (h2.matrix_mulVec continuous_const).norm

/-- Matrices with bounded entries and determinant bounded away from `0`. -/
theorem isCompact_V (R : ℝ) {δ : ℝ} (hδ : 0 < δ) :
    IsCompact {g : GL ι ℝ | (∀ i j, |(g : Matrix ι ι ℝ) i j| ≤ R) ∧ δ ≤ |(g : Matrix ι ι ℝ).det|} := by
  let K : Set (Matrix ι ι ℝ) := {A | ∀ i j, A i j ∈ Set.Icc (-R) R} ∩ {A | δ ≤ |A.det|}
  have hK : IsCompact K := by
    have h1 : IsCompact {A : Matrix ι ι ℝ | ∀ i j, A i j ∈ Set.Icc (-R) R} := by
      have := isCompact_Icc (a := -R) (b := R) |>.matrix (m := ι) (n := ι)
      exact this
    exact h1.inter_right (isClosed_le continuous_const (continuous_id.matrix_det).abs)
  haveI : CompactSpace K := isCompact_iff_compactSpace.1 hK
  have hne (A : K) : (A : Matrix ι ι ℝ).det ≠ 0 := fun h => by
    have : δ ≤ |(A : Matrix ι ι ℝ).det| := A.2.2
    rw [h, abs_zero] at this; linarith
  let f : K → GL ι ℝ := fun A => GeneralLinearGroup.mkOfDetNeZero A (hne A)
  have hf : Continuous f := by
    refine Units.continuous_iff.2 ⟨continuous_subtype_val, ?_⟩
    have h1 (A : K) : ((f A)⁻¹ : GL ι ℝ) = ((A : Matrix ι ι ℝ).det)⁻¹ • (A : Matrix ι ι ℝ).adjugate := by
      have h2 : (((f A)⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) = (A : Matrix ι ι ℝ)⁻¹ := by
        rw [coe_units_inv]; rfl
      rw [h2, inv_def, Ring.inverse_eq_inv']
    change Continuous fun A : K => (((f A)⁻¹ : GL ι ℝ) : Matrix ι ι ℝ)
    simp only [h1]
    exact (continuous_subtype_val.matrix_det.inv₀ hne).smul continuous_subtype_val.matrix_adjugate
  convert isCompact_range hf using 1
  ext g
  constructor
  · rintro ⟨h1, h2⟩
    exact ⟨⟨g, fun i j => abs_le.1 (h1 i j), h2⟩, Units.ext rfl⟩
  · rintro ⟨A, rfl⟩
    exact ⟨fun i j => abs_le.2 (A.2.1 i j), A.2.2⟩

theorem det_ge {g : Matrix ι ι ℝ} (hg : g.det ≠ 0) {ε : ℝ} (hε : 0 < ε)
    (h : ∀ z : ι → ℤ, z ≠ 0 → ε ≤ ‖g *ᵥ real z‖) : ε ^ Fintype.card ι ≤ |g.det| := by
  by_contra hlt
  rw [not_le] at hlt
  obtain ⟨z, hz0, hz⟩ := linear_forms g hg (fun _ => ε) (fun _ => hε) (by rwa [Finset.prod_const, Finset.card_univ])
  exact absurd (h z hz0) (not_le.2 ((pi_norm_lt_iff hε).2 hz))

theorem isCompact_Y (C : ℝ) {ε : ℝ} (hε : 0 < ε) : IsCompact (Y (ι := ι) C ε) := by
  classical
  set R := C / (ε / Fintype.card ι) ^ (Fintype.card ι - 1) + 1 + ε
  set V : Set (GL ι ℝ) := {g | (∀ i j, |(g : Matrix ι ι ℝ) i j| ≤ R) ∧ ε ^ Fintype.card ι ≤ |(g : Matrix ι ι ℝ).det|}
  have hV : IsCompact V := isCompact_V R (by positivity)
  obtain ⟨B, hB⟩ : ∃ B : ℝ, ∀ g ∈ V, |(g : Matrix ι ι ℝ).det| ≤ B := by
    obtain ⟨B, hB⟩ := (hV.image (f := fun g : GL ι ℝ => |(g : Matrix ι ι ℝ).det|) (Units.continuous_val.matrix_det.abs)).bddAbove
    exact ⟨B, fun g hg => hB ⟨g, hg, rfl⟩⟩
  obtain ⟨D, hD⟩ := exists_nat_ge (B / ε ^ Fintype.card ι)
  obtain ⟨F, hF, hFZ⟩ := finite_classes (ι := ι) D
  let F' : Set (GL ι ℝ) := {u | (u : Matrix ι ι ℝ) ∈ (fun Z : Matrix ι ι ℤ => Z.map (Int.cast : ℤ → ℝ)) '' F}
  have hF' : F'.Finite := (hF.image _).preimage Units.val_injective.injOn
  have hcpt : IsCompact (⋃ u ∈ F', (fun v : GL ι ℝ => ((v * u⁻¹ : GL ι ℝ) : Lattices ι)) '' V) :=
    hF'.isCompact_biUnion fun u _ => hV.image (QuotientGroup.continuous_mk.comp (continuous_mul_const _))
  refine hcpt.of_isClosed_subset (isClosed_Y C ε) fun x hx => ?_
  obtain ⟨g, rfl⟩ := QuotientGroup.mk_surjective x
  have hg := hx g rfl
  have hg0 : (g : Matrix ι ι ℝ).det ≠ 0 := ((isUnit_iff_isUnit_det _).1 g.isUnit).ne_zero
  obtain ⟨Z, hZ0, hZ⟩ := exists_good hg0 hε hg.1 hg.2
  have hcast (A : Matrix ι ι ℤ) : (A.map (Int.cast : ℤ → ℝ)).det = (A.det : ℤ) := ((Int.castRingHom ℝ).map_det _).symm
  let z : GL ι ℝ := GeneralLinearGroup.mkOfDetNeZero (Z.map (Int.cast : ℤ → ℝ)) (by rw [hcast]; exact_mod_cast hZ0)
  have hge := det_ge hg0 hε hg.2
  have hepos : 0 < ε ^ Fintype.card ι := by positivity
  have hgz : |((g * z : GL ι ℝ) : Matrix ι ι ℝ).det| = |(g : Matrix ι ι ℝ).det| * ((|Z.det| : ℤ) : ℝ) := by
    rw [Units.val_mul, det_mul, abs_mul, show (z : Matrix ι ι ℝ) = Z.map (Int.cast : ℤ → ℝ) from rfl, hcast, Int.cast_abs]
  have hZ1 : (1 : ℝ) ≤ ((|Z.det| : ℤ) : ℝ) := by exact_mod_cast Int.one_le_abs hZ0
  have hv : g * z ∈ V := ⟨hZ, by rw [hgz]; nlinarith⟩
  have hZD : |Z.det| ≤ D := by
    have h1 := hB _ hv
    rw [hgz] at h1
    have h2 : ((|Z.det| : ℤ) : ℝ) ≤ B / ε ^ Fintype.card ι := by
      rw [le_div_iff₀ hepos]
      calc _ = ε ^ Fintype.card ι * ((|Z.det| : ℤ) : ℝ) := mul_comm _ _
        _ ≤ |(g : Matrix ι ι ℝ).det| * ((|Z.det| : ℤ) : ℝ) := mul_le_mul_of_nonneg_right hge (by linarith)
        _ ≤ B := h1
    exact_mod_cast h2.trans hD
  obtain ⟨Z₀, hZ₀, γ, hγ⟩ := hFZ Z hZ0 hZD
  let γ' : GL ι ℝ := GeneralLinearGroup.map (Int.castRingHom ℝ) γ
  have hz : (z : Matrix ι ι ℝ) = (γ' : Matrix ι ι ℝ) * Z₀.map (Int.cast : ℤ → ℝ) := by
    change Z.map (Int.cast : ℤ → ℝ) = (γ : Matrix ι ι ℤ).map (Int.castRingHom ℝ) * Z₀.map (Int.castRingHom ℝ)
    rw [← Matrix.map_mul, ← hγ]; rfl
  refine Set.mem_iUnion₂.2 ⟨γ'⁻¹ * z, ⟨Z₀, hZ₀, ?_⟩, g * z, hv, ?_⟩
  · rw [Units.val_mul, hz, ← Matrix.mul_assoc, ← Units.val_mul, inv_mul_cancel, Units.val_one, Matrix.one_mul]
  · refine QuotientGroup.eq.2 ?_
    have : (g * z * (γ'⁻¹ * z)⁻¹)⁻¹ * g = γ'⁻¹ := by group
    rw [this]
    exact inv_mem ⟨γ, rfl⟩

theorem good_of_bound {g : GL ι ℝ} {m : ℝ} (hm : 0 ≤ m) (h1 : ∀ i j, |(g : Matrix ι ι ℝ) i j| ≤ m)
    (h2 : ∀ i j, |((g⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) i j| ≤ m) :
    Good ((Fintype.card ι).factorial • m ^ Fintype.card ι) (1 / (Fintype.card ι * m + 1)) g := by
  refine ⟨Matrix.det_le (abv := IsAbsoluteValue.toAbsoluteValue (abs : ℝ → ℝ)) h1, fun z hz => ?_⟩
  obtain ⟨i, hi⟩ := Function.ne_iff.1 hz
  have h3 : (1 : ℝ) ≤ |real z i| := by
    have : (1 : ℤ) ≤ |z i| := Int.one_le_abs hi
    have h4 : ((1 : ℤ) : ℝ) ≤ ((|z i| : ℤ) : ℝ) := by exact_mod_cast this
    rwa [Int.cast_one, Int.cast_abs] at h4
  have h4 : real z = ((g⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) *ᵥ ((g : Matrix ι ι ℝ) *ᵥ real z) := by
    rw [mulVec_mulVec, ← Units.val_mul, inv_mul_cancel, Units.val_one, one_mulVec]
  set w := (g : Matrix ι ι ℝ) *ᵥ real z
  have h5 : |real z i| ≤ Fintype.card ι * m * ‖w‖ := by
    rw [h4]
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    refine (Finset.sum_le_card_nsmul _ _ (m * ‖w‖) fun j _ => ?_).trans_eq ?_
    · rw [abs_mul]
      exact mul_le_mul (h2 i j) (norm_le_pi_norm w j) (abs_nonneg _) hm
    · rw [Finset.card_univ, nsmul_eq_mul, mul_assoc]
  have h6 : 0 ≤ (Fintype.card ι : ℝ) * m := by positivity
  rw [div_le_iff₀ (by linarith)]
  nlinarith [norm_nonneg w]

theorem subset_Y_of_isCompact {K : Set (Lattices ι)} (hK : IsCompact K) : ∃ C ε : ℝ, 0 < ε ∧ K ⊆ Y C ε := by
  let O : ℕ → Set (GL ι ℝ) := fun m => {g | (∀ i j, |(g : Matrix ι ι ℝ) i j| < m) ∧
    ∀ i j, |((g⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) i j| < m}
  have hO (m) : IsOpen (O m) := by
    have e1 : O m = (⋂ i, ⋂ j, {g : GL ι ℝ | |(g : Matrix ι ι ℝ) i j| < m}) ∩
        ⋂ i, ⋂ j, {g : GL ι ℝ | |((g⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) i j| < m} := by
      ext g; simp [O]
    rw [e1]
    refine IsOpen.inter (isOpen_iInter_of_finite fun i => isOpen_iInter_of_finite fun j => ?_)
      (isOpen_iInter_of_finite fun i => isOpen_iInter_of_finite fun j => ?_)
    · exact isOpen_lt (Units.continuous_val.matrix_elem i j).abs continuous_const
    · exact isOpen_lt ((Units.continuous_val.comp continuous_inv).matrix_elem i j).abs continuous_const
  have hmono : Monotone O := fun a b hab g hg =>
    ⟨fun i j => (hg.1 i j).trans_le (by exact_mod_cast hab), fun i j => (hg.2 i j).trans_le (by exact_mod_cast hab)⟩
  obtain ⟨m, hm⟩ := hK.elim_directed_cover (fun m => (QuotientGroup.mk : GL ι ℝ → Lattices ι) '' O m)
    (fun m => QuotientGroup.isOpenMap_coe _ (hO m)) (fun x _ => by
      obtain ⟨g, rfl⟩ := QuotientGroup.mk_surjective x
      obtain ⟨m, hm⟩ := exists_nat_gt (∑ i, ∑ j, (|(g : Matrix ι ι ℝ) i j| + |((g⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) i j|))
      have h1 (i j) : |(g : Matrix ι ι ℝ) i j| + |((g⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) i j| < m := by
        refine lt_of_le_of_lt ?_ hm
        refine le_trans ?_ (Finset.single_le_sum (f := fun i => ∑ j, (|(g : Matrix ι ι ℝ) i j| + |((g⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) i j|))
          (fun i _ => Finset.sum_nonneg fun j _ => by positivity) (Finset.mem_univ i))
        exact Finset.single_le_sum (f := fun j => (|(g : Matrix ι ι ℝ) i j| + |((g⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) i j|))
          (fun j _ => by positivity) (Finset.mem_univ j)
      refine Set.mem_iUnion.2 ⟨m, g, ⟨fun i j => ?_, fun i j => ?_⟩, rfl⟩
      · linarith [h1 i j, abs_nonneg (((g⁻¹ : GL ι ℝ) : Matrix ι ι ℝ) i j)]
      · linarith [h1 i j, abs_nonneg ((g : Matrix ι ι ℝ) i j)])
    (Monotone.directed_le fun a b hab => Set.image_mono (hmono hab))
  refine ⟨(Fintype.card ι).factorial • (m : ℝ) ^ Fintype.card ι, 1 / (Fintype.card ι * (m : ℝ) + 1), by positivity, fun x hx g hg => ?_⟩
  obtain ⟨g', hg', rfl⟩ := hm hx
  exact (good_iff hg).2 (good_of_bound (Nat.cast_nonneg m) (fun i j => (hg'.1 i j).le) fun i j => (hg'.2 i j).le)

/-- Q6734194, **Mahler's compactness theorem**: let `X = GL n ℝ ⧸ GL n ℤ` be the space of lattices in `ℝ ^ n`, where
the class of `g` stands for the lattice `g ℤ ^ n`, whose covolume is `|det g|`. A set `M` of lattices is relatively
compact in `X` if and only if the covolume is bounded on `M` and there is a neighbourhood `U` of `0` in `ℝ ^ n` such
that no lattice in `M` has a point other than `0` in `U`. -/
theorem mahler (n : ℕ) (M : Set (Lattices (Fin n))) : IsCompact (closure M) ↔
    (∃ C : ℝ, ∀ g : GL (Fin n) ℝ, (g : Lattices (Fin n)) ∈ M → |(g : Matrix (Fin n) (Fin n) ℝ).det| ≤ C) ∧
    ∃ U ∈ 𝓝 (0 : Fin n → ℝ), ∀ g : GL (Fin n) ℝ, (g : Lattices (Fin n)) ∈ M → ∀ z : Fin n → ℤ,
      (g : Matrix (Fin n) (Fin n) ℝ) *ᵥ (fun i => (z i : ℝ)) ∈ U →
      (g : Matrix (Fin n) (Fin n) ℝ) *ᵥ (fun i => (z i : ℝ)) = 0 := by
  constructor
  · intro hM
    obtain ⟨C, ε, hε, h⟩ := subset_Y_of_isCompact hM
    refine ⟨⟨C, fun g hg => (h (subset_closure hg) g rfl).1⟩, Metric.ball 0 ε, Metric.ball_mem_nhds _ hε,
      fun g hg z hz => ?_⟩
    by_cases hz0 : z = 0
    · subst hz0
      have h0 : (fun i : Fin n => (((0 : Fin n → ℤ) i : ℤ) : ℝ)) = 0 := by funext i; simp
      rw [h0, mulVec_zero]
    · rw [mem_ball_zero_iff] at hz
      exact absurd ((h (subset_closure hg) g rfl).2 z hz0) (not_le.2 hz)
  · rintro ⟨⟨C, hC⟩, U, hU, h⟩
    obtain ⟨ε, hε, hεU⟩ := Metric.mem_nhds_iff.1 hU
    have h1 : M ⊆ Y C ε := by
      intro x hx g hg
      have hgM : (g : Lattices (Fin n)) ∈ M := by rw [hg]; exact hx
      refine ⟨hC g hgM, fun z hz => ?_⟩
      by_contra hlt
      rw [not_le] at hlt
      have h2 := h g hgM z (hεU (by rw [mem_ball_zero_iff]; exact hlt))
      have h3 := congrArg (fun v => ((g⁻¹ : GL (Fin n) ℝ) : Matrix (Fin n) (Fin n) ℝ) *ᵥ v) h2
      simp only [mulVec_mulVec, ← Units.val_mul, inv_mul_cancel, Units.val_one, one_mulVec, mulVec_zero] at h3
      refine hz (funext fun i => ?_)
      have h4 : ((z i : ℤ) : ℝ) = 0 := congrFun h3 i
      exact_mod_cast h4
    exact (isCompact_Y C hε).of_isClosed_subset isClosed_closure (closure_minimal h1 (isClosed_Y C ε))

end Thousand.Number3MahlerCompactness
