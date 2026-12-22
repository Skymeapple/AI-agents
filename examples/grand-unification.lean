import Mathlib

/-!
# 大统一理论（GUT）中可以严格陈述并证明的部分

“实现宇宙大统一理论”本身不是数学命题，而是未解决的物理问题。本文件把它拆成：

1. `Realized`：“自然界由某个大统一理论描述”。它的真假取决于实验；
   `not_settled_by_logic` 证明仅凭逻辑既不能证明它，也不能否定它。
2. Georgi–Glashow SU(5) 方案的数学核心：规范群的嵌入、一代费米子的超荷、
   反常相消、电荷量子化、统一能标处的 sin²θ_W = 3/8。
3. 单圈耦合常数统一：标准模型不能统一，最小超对称标准模型（MSSM）可以。

4. 质子寿命：由上面的统一能标估计，最小 SU(5) 被 Super-Kamiokande 排除，
   MSSM 的六维算符衰变不被排除。
5. 五维算符衰变 p → K⁺ν̄：超粒子在 TeV 附近时最小超对称 SU(5) 被排除，
   超粒子足够重时不被排除。

不包括引力，也不证明 SU(5) 就是自然界的理论（最小 SU(5) 与质子衰变实验不符）。
-/

set_option autoImplicit false

namespace GrandUnification

/-! ## 1. 总命题 -/

/-- “存在一个大统一理论，并且它描述自然界。”三个参数都是未定义的物理概念。 -/
def Realized (Theory : Type) (IsGUT DescribesNature : Theory → Prop) : Prop :=
  ∃ T, IsGUT T ∧ DescribesNature T

/-- 总命题既非逻辑真理，也非逻辑矛盾：必须由实验判定。 -/
theorem not_settled_by_logic :
    (¬ ∀ (Theory : Type) (G D : Theory → Prop), Realized Theory G D) ∧
    (¬ ∀ (Theory : Type) (G D : Theory → Prop), ¬ Realized Theory G D) :=
  ⟨fun h => by obtain ⟨_, h, _⟩ := h Unit (fun _ => False) (fun _ => True); exact h,
   fun h => h Unit (fun _ => True) (fun _ => True) ⟨(), trivial, trivial⟩⟩

/-! ## 2. SU(3) × SU(2) × U(1) → SU(5) -/

open Matrix

abbrev SU (n : Type) [Fintype n] [DecidableEq n] := specialUnitaryGroup n ℂ

/-- 标准模型规范群（取覆盖群）。 -/
abbrev SMGroup := SU (Fin 3) × SU (Fin 2) × Circle

/-- 5 = 3 种颜色 + 2 个弱同位旋分量。 -/
abbrev Five := Fin 3 ⊕ Fin 2

/-- 分块对角矩阵 diag(z⁻² A, z³ B)。 -/
noncomputable def blockMatrix (g : SMGroup) : Matrix Five Five ℂ :=
  fromBlocks (((g.2.2 ^ (-2 : ℤ) : Circle) : ℂ) • (g.1 : Matrix _ _ ℂ)) 0 0
    (((g.2.2 ^ 3 : Circle) : ℂ) • (g.2.1 : Matrix _ _ ℂ))

theorem blockMatrix_mem (g : SMGroup) : blockMatrix g ∈ specialUnitaryGroup Five ℂ := by
  obtain ⟨⟨A, hA⟩, ⟨B, hB⟩, z⟩ := g
  rw [mem_specialUnitaryGroup_iff, mem_unitaryGroup_iff] at hA hB
  have unit (w : Circle) : (w : ℂ) * star (w : ℂ) = 1 := by
    have h := Circle.coe_inv_eq_conj w
    rw [Circle.coe_inv] at h
    rw [show star (w : ℂ) = (starRingEnd ℂ) (w : ℂ) from rfl, ← h]
    exact mul_inv_cancel₀ w.coe_ne_zero
  have block {n : Type} [Fintype n] [DecidableEq n] (w : Circle) (M : Matrix n n ℂ)
      (hM : M * star M = 1) : ((w : ℂ) • M) * ((w : ℂ) • M)ᴴ = 1 := by
    rw [conjTranspose_smul, smul_mul_smul_comm, unit, one_smul]
    exact hM
  rw [mem_specialUnitaryGroup_iff, mem_unitaryGroup_iff]
  constructor
  · simp only [blockMatrix, star_eq_conjTranspose, fromBlocks_conjTranspose, fromBlocks_multiply,
      conjTranspose_zero, Matrix.mul_zero, Matrix.zero_mul, add_zero, zero_add]
    rw [block _ A hA.1, block _ B hB.1, fromBlocks_one]
  · simp only [blockMatrix, det_fromBlocks_zero₂₁, det_smul, hA.2, hB.2, Fintype.card_fin, mul_one]
    norm_cast
    rw [← Circle.coe_one]
    congr 1
    group
    exact zpow_zero z

/-- 标准模型规范群到 SU(5) 的群同态。 -/
noncomputable def embed : SMGroup →* SU Five where
  toFun g := ⟨blockMatrix g, blockMatrix_mem g⟩
  map_one' := by
    apply Subtype.ext
    simp [blockMatrix, fromBlocks_one]
  map_mul' g h := by
    apply Subtype.ext
    change blockMatrix (g * h) = blockMatrix g * blockMatrix h
    simp only [blockMatrix, fromBlocks_multiply, Matrix.mul_zero, Matrix.zero_mul, add_zero,
      zero_add, smul_mul_smul_comm, Prod.fst_mul, Prod.snd_mul, mul_zpow, mul_pow, Circle.coe_mul]
    rfl

/-- 同态的核恰好是六次单位根：标准模型的规范群以
(SU(3) × SU(2) × U(1)) / ℤ₆ 的形式嵌入 SU(5)。 -/
theorem embed_eq_one_iff (A : SU (Fin 3)) (B : SU (Fin 2)) (z : Circle) :
    embed (A, B, z) = 1 ↔
      z ^ 6 = 1 ∧ (A : Matrix (Fin 3) (Fin 3) ℂ) = ((z : ℂ) ^ 2) • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧
        (B : Matrix (Fin 2) (Fin 2) ℂ) = ((z : ℂ) ^ 3)⁻¹ • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  have hz : (z : ℂ) ≠ 0 := z.coe_ne_zero
  have key : embed (A, B, z) = 1 ↔
      ((z : ℂ) ^ (-2 : ℤ)) • (A : Matrix (Fin 3) (Fin 3) ℂ) = 1 ∧ ((z : ℂ) ^ 3) • (B : Matrix (Fin 2) (Fin 2) ℂ) = 1 := by
    rw [Subtype.ext_iff]
    change blockMatrix (A, B, z) = 1 ↔ _
    rw [← fromBlocks_one, blockMatrix, fromBlocks_inj]
    simp
  have hA2 : ((z : ℂ) ^ (-2 : ℤ)) • (A : Matrix (Fin 3) (Fin 3) ℂ) = 1 ↔
      (A : Matrix (Fin 3) (Fin 3) ℂ) = ((z : ℂ) ^ 2) • 1 := by
    rw [show ((z : ℂ) ^ (-2 : ℤ)) = ((z : ℂ) ^ 2)⁻¹ by rw [_root_.zpow_neg]; rfl]
    exact inv_smul_eq_iff₀ (pow_ne_zero 2 hz)
  have hB3 : ((z : ℂ) ^ 3) • (B : Matrix (Fin 2) (Fin 2) ℂ) = 1 ↔
      (B : Matrix (Fin 2) (Fin 2) ℂ) = ((z : ℂ) ^ 3)⁻¹ • 1 :=
    (eq_inv_smul_iff₀ (pow_ne_zero 3 hz)).symm
  rw [key, hA2, hB3]
  refine ⟨fun h => ⟨?_, h⟩, fun h => h.2⟩
  have hdet : (A : Matrix (Fin 3) (Fin 3) ℂ).det = 1 := (mem_specialUnitaryGroup_iff.1 A.2).2
  rw [h.1, det_smul, det_one, Fintype.card_fin, mul_one, ← pow_mul] at hdet
  exact Circle.ext (by simpa using hdet)

/-! ### 一代费米子 = 5̄ ⊕ 10

超荷约定为 Q = T₃ + Y，全部写成左手场。 -/

/-- 基础表示 5 上的超荷；同态中 z 的指数就是 6Y。 -/
def Y : Fin 5 → ℚ := ![-1/3, -1/3, -1/3, 1/2, 1/2]

/-- 基础表示 5 上的弱同位旋第三分量。 -/
def T3 : Fin 5 → ℚ := ![0, 0, 0, 1/2, -1/2]

/-- 对角生成元 x 在 5̄ 上的本征值。 -/
def onFiveBar (x : Fin 5 → ℚ) : Multiset ℚ := Finset.univ.val.map fun i => -x i

/-- 对角生成元 x 在 10（反对称二阶张量）上的本征值。 -/
def onTen (x : Fin 5 → ℚ) : Multiset ℚ :=
  (Finset.univ.filter fun p : Fin 5 × Fin 5 => p.1 < p.2).val.map fun p => x p.1 + x p.2

def generation (x : Fin 5 → ℚ) : Multiset ℚ := onFiveBar x + onTen x

/-- 5̄ 给出 dᶜ（三色，Y = 1/3）与轻子二重态 L（Y = -1/2）。 -/
theorem fiveBar_hypercharge :
    onFiveBar Y = Multiset.replicate 3 (1/3) + Multiset.replicate 2 (-1/2) := by decide +kernel

/-- 10 给出 uᶜ（Y = -2/3）、夸克二重态 Q（Y = 1/6）与 eᶜ（Y = 1）。 -/
theorem ten_hypercharge :
    onTen Y = Multiset.replicate 3 (-2/3) + Multiset.replicate 6 (1/6) + {1} := by decide +kernel

/-- 电荷：dᶜ、e、ν；uᶜ、u、d、eᶜ，与观测到的一代费米子一致。 -/
theorem generation_charge :
    generation (T3 + Y) =
      Multiset.replicate 3 (1/3) + {-1, 0} + Multiset.replicate 3 (-2/3) +
      Multiset.replicate 3 (2/3) + Multiset.replicate 3 (-1/3) + {1} := by decide +kernel

/-- 反常相消：对 SU(5) 的任意（无迹）对角生成元，5̄ ⊕ 10 的三次迹为零。 -/
theorem anomaly_free (x : Fin 5 → ℚ) (hx : ∑ i, x i = 0) :
    ((generation x).map (· ^ 3)).sum = 0 := by
  have h10 : (Finset.univ.filter fun p : Fin 5 × Fin 5 => p.1 < p.2) =
      {(0,1),(0,2),(0,3),(0,4),(1,2),(1,3),(1,4),(2,3),(2,4),(3,4)} := by decide
  simp only [Fin.sum_univ_five] at hx
  have h4 : x 4 = -(x 0 + x 1 + x 2 + x 3) := by linarith
  have s5 : ((onFiveBar x).map (· ^ 3)).sum = ∑ i, (-x i) ^ 3 := by
    simp only [onFiveBar, Multiset.map_map]; rfl
  have s10 : ((onTen x).map (· ^ 3)).sum =
      ∑ p ∈ Finset.univ.filter (fun p : Fin 5 × Fin 5 => p.1 < p.2), (x p.1 + x p.2) ^ 3 := by
    simp only [onTen, Multiset.map_map]; rfl
  rw [generation, Multiset.map_add, Multiset.sum_add, s5, s10, h10, Fin.sum_univ_five]
  simp [Finset.sum_insert, h4]
  ring

/-- 电荷量子化：5̄ 含三色 dᶜ、e 与 ν。电荷是无迹生成元且 ν 中性，
于是下夸克的电荷必为电子的三分之一。 -/
theorem charge_quantization (qd qe qν : ℚ) (traceless : 3 * (-qd) + qe + qν = 0)
    (neutral : qν = 0) : qd = qe / 3 := by linarith

/-- 统一能标处 sin²θ_W = Tr T₃² / Tr Q² = 3/8（对一代费米子求迹）。 -/
theorem weinberg_angle :
    ((generation T3).map (· ^ 2)).sum / ((generation (T3 + Y)).map (· ^ 2)).sum = 3 / 8 := by
  decide +kernel

/-! ## 3. 单圈耦合常数统一

αᵢ⁻¹(μ) = αᵢ⁻¹(M_Z) - bᵢ t，其中 t = ln(μ / M_Z) / 2π。
忽略二圈与阈值修正；MSSM 情形假设超对称能标就在 M_Z。 -/

/-- 三代物质对 (U(1), SU(2), SU(3)) 指标之和的贡献；U(1) 取 SU(5) 归一化 3/5。 -/
def matter : Fin 3 → ℚ := ![3/5 * (3 * ((generation Y).map (· ^ 2)).sum), 3 * (4 * (1/2)),
  3 * (4 * (1/2))]

/-- 一个希格斯二重态（Y = 1/2）的贡献。 -/
def higgs : Fin 3 → ℚ := ![3/5 * (2 * (1/2) ^ 2), 1/2, 0]

/-- 伴随表示的二次 Casimir。 -/
def adjoint : Fin 3 → ℚ := ![0, 2, 3]

/-- 标准模型：规范场 -11/3，外尔费米子 2/3，复标量 1/3。 -/
def bSM (i : Fin 3) : ℚ := -11/3 * adjoint i + 2/3 * matter i + 1/3 * higgs i

/-- MSSM：矢量超场 -3，手征超场 1，两个希格斯二重态。 -/
def bMSSM (i : Fin 3) : ℚ := -3 * adjoint i + matter i + 2 * higgs i

theorem bSM_eq : bSM = ![41/10, -19/6, -7] := by decide +kernel
theorem bMSSM_eq : bMSSM = ![33/5, 1, -3] := by decide +kernel

/-- M_Z 处的 αᵢ⁻¹，由 A = α⁻¹、s = sin²θ_W、g = α_s 给出。 -/
noncomputable def inverseCouplings (A s g : ℝ) : Fin 3 → ℝ := ![3/5 * A * (1 - s), A * s, 1 / g]

/-- 在 M_Z 以上某个能标，三个耦合常数相等。 -/
def Unifies (a : Fin 3 → ℝ) (b : Fin 3 → ℚ) : Prop :=
  ∃ t > 0, ∃ u, ∀ i, a i - (b i : ℝ) * t = u

/-- 假定（assumed）的取值范围，有意取得比实验误差宽，包含 M_Z 处的测量值：
α⁻¹ = 127.925 ± 0.016 与 sin²θ_W = 0.23119 ± 0.00014
（PDG，转引自 arXiv:1003.2570 式 (46)），α_s = 0.1179 ± 0.0009（arXiv:2203.08271）。 -/
def InRange (A s g : ℝ) : Prop :=
  A ∈ Set.Icc 127 129 ∧ s ∈ Set.Icc 0.230 0.232 ∧ g ∈ Set.Icc 0.115 0.121

/-- 标准模型单圈不统一，对范围内的所有取值都成立。 -/
theorem standardModel_not_unified (A s g : ℝ) (h : InRange A s g) :
    ¬ Unifies (inverseCouplings A s g) bSM := by
  rintro ⟨t, -, u, hu⟩
  obtain ⟨⟨hA, hA'⟩, ⟨hs, hs'⟩, ⟨hg, hg'⟩⟩ := h
  have h0 := hu 0
  have h1 := hu 1
  have h2 := hu 2
  rw [bSM_eq] at h0 h1 h2
  simp [inverseCouplings] at h0 h1 h2
  have hG : g⁻¹ ≤ 9 := by
    rw [inv_le_comm₀ (by linarith) (by norm_num)]; norm_num at hg ⊢; linarith
  norm_num at hs hs'
  nlinarith [mul_nonneg (sub_nonneg.2 hA) (sub_nonneg.2 hs)]

/-- MSSM 单圈可以统一：范围内存在精确统一的取值，且 t > 0。 -/
theorem mssm_can_unify : ∃ A s g, InRange A s g ∧ Unifies (inverseCouplings A s g) bMSSM := by
  refine ⟨128, 0.231, 175/1488, ?_, 18432/3500, by norm_num, 128 * 0.231 - 18432/3500, ?_⟩
  · norm_num [InRange]
  · rw [bMSSM_eq]
    intro i
    fin_cases i <;> norm_num [inverseCouplings]

/-! ## 4. 质子寿命

SU(5) 的 X、Y 玻色子把夸克变成轻子，于是质子会衰变（p → e⁺π⁰）。量级估计
Γ ≈ α_G² m_p⁵ / M_X⁴ 见 arXiv:hep-ph/0601023 式 (33)。

M_X 取自第 3 节的单圈统一。标准模型的三条线不交于一点，所以这里用传统做法：
输入 α 与 α_s，解出统一能标，把 sin²θ_W 留作预言（`fit_unique`）。
标准模型由此预言的 sin²θ_W 与实验不符，这是最小 SU(5) 的另一个独立困难。

系数 K 收纳强子矩阵元、重整化因子与分支比，是假定（assumed）的不确定度，
下面的结论对一整段 K 成立。作为对照，arXiv:1003.2570 的详细计算
（M = 1.03 × 10¹⁶ GeV，α_G ≈ 0.04，τ ≈ 0.95 × 10³⁵ 年）相当于 K ≈ 0.5。 -/

/-- Z 玻色子质量，GeV（PDG，转引自 arXiv:1003.2570 式 (46)）。 -/
noncomputable def massZ : ℝ := 91.1876
/-- 质子质量，GeV（CODATA，四舍五入）。 -/
noncomputable def massProton : ℝ := 0.938272
/-- 约化普朗克常数，GeV·s（SI 精确值，四舍五入）；把 GeV⁻¹ 换算成秒。 -/
noncomputable def hbar : ℝ := 6.582119569e-25
/-- 一儒略年的秒数（定义值）。 -/
noncomputable def year : ℝ := 31557600

/-- Super-Kamiokande 对 p → e⁺π⁰ 的下限 τ/B > 2.4 × 10³⁴ 年，90% 置信度
（arXiv:2010.16098）。 -/
noncomputable def superKLimit : ℝ := 2.4e34

/-- 以年为单位的寿命估计 K · M⁴ / (α_G² m_p⁵)，其中 aInv = α_G⁻¹。 -/
noncomputable def lifetime (K M aInv : ℝ) : ℝ :=
  K * M ^ 4 * aInv ^ 2 / massProton ^ 5 * hbar / year

/-- 由 α⁻¹ = A 与 α_s = g 解出的统一点 t = ln(M_X / M_Z) / 2π。 -/
noncomputable def fitT (b : Fin 3 → ℚ) (A g : ℝ) : ℝ :=
  (A - 8/3 * (1 / g)) / (5/3 * b 0 + b 1 - 8/3 * b 2)

/-- 统一能标，GeV。 -/
noncomputable def massX (b : Fin 3 → ℚ) (A g : ℝ) : ℝ :=
  massZ * Real.exp (2 * Real.pi * fitT b A g)

/-- 统一点处的 α_G⁻¹。 -/
noncomputable def unifiedInverse (b : Fin 3 → ℚ) (A g : ℝ) : ℝ := 1 / g - b 2 * fitT b A g

/-- `fitT` 就是使三个耦合常数相等的唯一能标（sin²θ_W 自由）。 -/
theorem fit_unique (b : Fin 3 → ℚ) (A g t : ℝ) (hA : A ≠ 0)
    (hb : (5/3 * b 0 + b 1 - 8/3 * b 2 : ℝ) ≠ 0) :
    (∃ s, ∀ i, inverseCouplings A s g i - b i * t = 1 / g - b 2 * t) ↔ t = fitT b A g := by
  rw [fitT, eq_div_iff hb]
  constructor
  · rintro ⟨s, h⟩
    have h0 := h 0
    have h1 := h 1
    simp only [inverseCouplings, Matrix.cons_val_zero, Matrix.cons_val_one] at h0 h1
    linear_combination -5/3 * h0 - h1
  · intro h
    refine ⟨(1 / g + (b 1 - b 2) * t) / A, fun i => ?_⟩
    fin_cases i
    · simp only [inverseCouplings]
      simp
      field_simp
      field_simp at h
      linear_combination -h
    · simp only [inverseCouplings]
      simp
      field_simp
      ring
    · simp [inverseCouplings]

theorem inverse_strong_bounds {g : ℝ} (hg : g ∈ Set.Icc (0.115 : ℝ) 0.121) :
    8.26 ≤ 1 / g ∧ 1 / g ≤ 8.7 := by
  obtain ⟨h1, h2⟩ := hg
  have h0 : 0 < g := by norm_num at h1; linarith
  constructor
  · rw [le_div_iff₀ h0]; norm_num at h2 ⊢; linarith
  · rw [div_le_iff₀ h0]; norm_num at h1 ⊢; linarith

theorem fitT_SM (A g : ℝ) : fitT bSM A g = (A - 8/3 * (1 / g)) / (67/3) := by
  rw [fitT, bSM_eq]; congr 1; norm_num

theorem fitT_MSSM (A g : ℝ) : fitT bMSSM A g = (A - 8/3 * (1 / g)) / 20 := by
  rw [fitT, bMSSM_eq]; congr 1; norm_num

theorem exp_upper : Real.exp 30.1 ≤ 1.19e13 := by
  have h1 : Real.exp 30.1 * Real.exp (-0.1) = Real.exp 1 ^ 30 := by
    rw [← Real.exp_add, ← Real.exp_natCast_mul]; norm_num
  have h2 : (0.9 : ℝ) ≤ Real.exp (-0.1) := by
    have := Real.add_one_le_exp (-0.1 : ℝ); norm_num at this ⊢; linarith
  have h3 : Real.exp 1 ^ 30 ≤ 2.7182818286 ^ 30 :=
    pow_le_pow_left₀ (Real.exp_pos 1).le Real.exp_one_lt_d9.le 30
  have h4 : (2.7182818286 : ℝ) ^ 30 ≤ 1.19e13 * 0.9 := by norm_num
  nlinarith [Real.exp_pos 30.1]

theorem exp_lower : 1.26e14 ≤ Real.exp 32.6 := by
  have h1 : Real.exp 32.6 = Real.exp 1 ^ 32 * Real.exp 0.6 := by
    rw [← Real.exp_natCast_mul, ← Real.exp_add]; norm_num
  have h2 : (1.6 : ℝ) ≤ Real.exp 0.6 := by
    have := Real.add_one_le_exp (0.6 : ℝ); norm_num at this ⊢; linarith
  have h3 : (2.7182818283 : ℝ) ^ 32 ≤ Real.exp 1 ^ 32 :=
    pow_le_pow_left₀ (by norm_num) Real.exp_one_gt_d9.le 32
  rw [h1]
  calc (1.26e14 : ℝ) ≤ 2.7182818283 ^ 32 * 1.6 := by norm_num
    _ ≤ _ := mul_le_mul h3 h2 (by norm_num) (by positivity)

/-- 寿命随 K、M_X、α_G⁻¹ 单调增加。 -/
theorem lifetime_mono {K K' M M' a a' : ℝ} (hK0 : 0 ≤ K) (hM0 : 0 ≤ M) (ha0 : 0 ≤ a)
    (hK : K ≤ K') (hM : M ≤ M') (ha : a ≤ a') : lifetime K M a ≤ lifetime K' M' a' := by
  have : 0 ≤ K' := hK0.trans hK
  unfold lifetime massProton hbar year
  gcongr

/-- 最小 SU(5) 的统一能标低于 1.09 × 10¹⁵ GeV。 -/
theorem minimalSU5_massX {A g : ℝ} (hA : A ∈ Set.Icc (127 : ℝ) 129)
    (hg : g ∈ Set.Icc (0.115 : ℝ) 0.121) : massX bSM A g ≤ 1.09e15 := by
  obtain ⟨l, -⟩ := inverse_strong_bounds hg
  have ht : fitT bSM A g ≤ 4.79 := by
    rw [fitT_SM, div_le_iff₀ (by norm_num)]; norm_num at l ⊢; linarith [hA.2]
  have hx : 2 * Real.pi * fitT bSM A g ≤ 30.1 := by
    have := mul_le_mul_of_nonneg_left ht (by positivity : 0 ≤ 2 * Real.pi)
    have := Real.pi_lt_d4
    norm_num at *; linarith
  have := (Real.exp_le_exp.2 hx).trans exp_upper
  unfold massX massZ
  norm_num at *; linarith

/-- **最小（非超对称）SU(5) 被排除**：即使 K 大到 100，寿命仍低于实验下限。 -/
theorem minimalSU5_excluded {A g K : ℝ} (hA : A ∈ Set.Icc (127 : ℝ) 129)
    (hg : g ∈ Set.Icc (0.115 : ℝ) 0.121) (hK : K ∈ Set.Icc (0 : ℝ) 100) :
    lifetime K (massX bSM A g) (unifiedInverse bSM A g) < superKLimit := by
  obtain ⟨l, u⟩ := inverse_strong_bounds hg
  have ha : unifiedInverse bSM A g = 1 / g + 7 * fitT bSM A g := by
    rw [unifiedInverse, bSM_eq]; norm_num
  have ht : fitT bSM A g ≤ 4.79 := by
    rw [fitT_SM, div_le_iff₀ (by norm_num)]; norm_num at l ⊢; linarith [hA.2]
  have ht0 : 0 ≤ fitT bSM A g := by
    rw [fitT_SM]; apply div_nonneg _ (by norm_num); norm_num at u ⊢; linarith [hA.1]
  refine (lifetime_mono hK.1 (by unfold massX massZ; positivity) ?_ hK.2
    (minimalSU5_massX hA hg) (a' := 42.3) ?_).trans_lt ?_
  · rw [ha]; linarith
  · rw [ha]; norm_num at u ht ⊢; linarith
  · unfold lifetime superKLimit massProton hbar year; norm_num

/-- **MSSM 的六维算符衰变不被排除**：即使 K 小到 1/10，寿命仍高于实验下限。
这里不包括五维算符，它们对最小超对称 SU(5) 的限制更强，见第 5 节。 -/
theorem mssm_dimensionSix_allowed {A g K : ℝ} (hA : A ∈ Set.Icc (127 : ℝ) 129)
    (hg : g ∈ Set.Icc (0.115 : ℝ) 0.121) (hK : 1/10 ≤ K) :
    superKLimit < lifetime K (massX bMSSM A g) (unifiedInverse bMSSM A g) := by
  obtain ⟨l, u⟩ := inverse_strong_bounds hg
  have ha : unifiedInverse bMSSM A g = 1 / g + 3 * fitT bMSSM A g := by
    rw [unifiedInverse, bMSSM_eq]; norm_num
  have ht : 5.19 ≤ fitT bMSSM A g := by
    rw [fitT_MSSM, le_div_iff₀ (by norm_num)]; norm_num at u ⊢; linarith [hA.1]
  have hx : 32.6 ≤ 2 * Real.pi * fitT bMSSM A g := by
    have := mul_le_mul_of_nonneg_left ht (by positivity : 0 ≤ 2 * Real.pi)
    have := Real.pi_gt_d4
    norm_num at *; linarith
  have hM : 1.14e16 ≤ massX bMSSM A g := by
    have := exp_lower.trans (Real.exp_le_exp.2 hx)
    unfold massX massZ
    norm_num at *; linarith
  refine lt_of_lt_of_le ?_ (lifetime_mono (K := 1/10) (M := 1.14e16) (a := 23.8)
    (by norm_num) (by norm_num) (by norm_num) hK hM ?_)
  · unfold lifetime superKLimit massProton hbar year; norm_num
  · rw [ha]; norm_num at l ht ⊢; linarith

/-- 实验对任何同类理论的要求：若 K ≤ 1、α_G⁻¹ ≤ 42，且寿命不低于实验下限，
则 M_X > 4.6 × 10¹⁵ GeV。 -/
theorem massX_lower_bound {K M a : ℝ} (hK : K ∈ Set.Icc (0 : ℝ) 1) (hM : 0 ≤ M)
    (ha : a ∈ Set.Icc (0 : ℝ) 42) (h : superKLimit ≤ lifetime K M a) : 4.6e15 < M := by
  by_contra hlt
  have := h.trans (lifetime_mono hK.1 hM ha.1 hK.2 (not_lt.1 hlt) ha.2)
  unfold lifetime superKLimit massProton hbar year at this
  norm_num at this

/-! ## 5. 五维算符：p → K⁺ν̄

超对称 SU(5) 中，希格斯 5 重态含有带色的三重态 H_C。交换它的费米子伴子产生
五维算符，振幅只被 1/M_HC 压低（规范玻色子交换是 1/M_X²），所以限制更强。

寿命用 arXiv:1304.3651 式 (19)：μ_H = M_S 时由希格斯微子交换主导，
τ ≈ 4 × 10³⁵ 年 · sin⁴2β · (0.1/A_R)² · (M_S / 10² TeV)² · (M_HC / 10¹⁶ GeV)²。
该式为 M_S 远高于电弱能标的情形给出；把它用到 TeV 附近是外推。外推的合理性
有一个对照：M_S = 1 TeV、M_HC = 3.6 × 10¹⁵ GeV、tan β = 1 时它给出
5 × 10³⁰ 年，而 arXiv:hep-ph/0108104 扫描参数得到的上限是 2.9 × 10³⁰ 年。
假定的系数 K 收纳 (0.1/A_R)²、强子矩阵元和这种外推的误差。 -/

/-- Super-Kamiokande 对 p → K⁺ν̄ 的下限 τ/B > 5.9 × 10³³ 年，90% 置信度
（arXiv:1408.1195）。 -/
noncomputable def superKLimitKaon : ℝ := 5.9e33

/-- 最小超对称 SU(5) 与规范耦合统一相容的 M_HC 上限，GeV
（arXiv:hep-ph/0108104 式 (7)，90% 置信度，双圈，超粒子约在 1 TeV）。
这是外部输入，本文件没有推导它：单圈关系 `tripletMass` 在同样条件下给出约
2 × 10¹⁷ GeV，单凭单圈不能得到下面的排除结论。 -/
noncomputable def tripletMassMax : ℝ := 3.6e15

/-- 阈值匹配（arXiv:hep-ph/0108104 式 (2)，单圈，N 代物质）。
L 是匹配能标，V、Σ、H 是规范玻色子、24 重态与 H_C 的质量，S 是超粒子能标。 -/
def Matching (N a5 a1 a2 a3 mZ S L V Sig H : ℝ) : Prop :=
  a3 = a5 + 1 / (2 * Real.pi) * ((-2 - 2/3 * N) * Real.log (S / mZ)
    + (-9 + 2 * N) * Real.log (L / mZ) - 4 * Real.log (L / V) + 3 * Real.log (L / Sig)
    + Real.log (L / H)) ∧
  a2 = a5 + 1 / (2 * Real.pi) * ((-13/6 - 2/3 * N) * Real.log (S / mZ)
    + (-5 + 2 * N) * Real.log (L / mZ) - 6 * Real.log (L / V) + 2 * Real.log (L / Sig)) ∧
  a1 = a5 + 1 / (2 * Real.pi) * ((-2/3 * N - 1/2) * Real.log (S / mZ)
    + (3/5 + 2 * N) * Real.log (L / mZ) - 10 * Real.log (L / V) + 2/5 * Real.log (L / H))

/-- 组合 3α₂⁻¹ - 2α₃⁻¹ - α₁⁻¹ 消去 α₅、L、V、Σ 与代数 N，只剩三重态质量和
超粒子能标。低能耦合常数因此能约束一个 10¹⁶ GeV 附近的粒子。 -/
theorem triplet_relation {N a5 a1 a2 a3 mZ S L V Sig H : ℝ} (hZ : 0 < mZ) (hL : 0 < L)
    (hV : 0 < V) (hSig : 0 < Sig) (hH : 0 < H) (h : Matching N a5 a1 a2 a3 mZ S L V Sig H) :
    3 * a2 - 2 * a3 - a1 =
      1 / (2 * Real.pi) * (12/5 * Real.log (H / mZ) - 2 * Real.log (S / mZ)) := by
  obtain ⟨h3, h2, h1⟩ := h
  rw [Real.log_div hL.ne' hZ.ne', Real.log_div hL.ne' hV.ne'] at h1 h2 h3
  rw [Real.log_div hL.ne' hSig.ne'] at h2 h3
  rw [Real.log_div hL.ne' hH.ne'] at h1 h3
  rw [Real.log_div hH.ne' hZ.ne']
  linear_combination 3 * h2 - 2 * h3 - h1

/-- 由上式解出的单圈三重态质量，C = 3α₂⁻¹ - 2α₃⁻¹ - α₁⁻¹。 -/
noncomputable def tripletMass (mZ S C : ℝ) : ℝ :=
  mZ * Real.exp (5/6 * (Real.pi * C + Real.log (S / mZ)))

theorem tripletMass_unique {mZ S C H : ℝ} (hZ : 0 < mZ) (hH : 0 < H) :
    C = 1 / (2 * Real.pi) * (12/5 * Real.log (H / mZ) - 2 * Real.log (S / mZ)) ↔
      H = tripletMass mZ S C := by
  have hpi := Real.pi_pos
  rw [tripletMass, mul_comm mZ (Real.exp _), ← div_eq_iff hZ.ne',
    show H / mZ = Real.exp (5/6 * (Real.pi * C + Real.log (S / mZ))) ↔
      Real.log (H / mZ) = 5/6 * (Real.pi * C + Real.log (S / mZ)) from
      ⟨fun h => by rw [h, Real.log_exp], fun h => by rw [← h, Real.exp_log (div_pos hH hZ)]⟩]
  constructor
  · intro h; rw [h]; field_simp; ring
  · intro h; rw [h]; field_simp; ring

/-- sin 2β，用 tan β 表示。 -/
noncomputable def sin2beta (tb : ℝ) : ℝ := 2 * tb / (1 + tb ^ 2)

theorem sin2beta_eq (tb : ℝ) : sin2beta tb = Real.sin (2 * Real.arctan tb) := by
  rw [Real.sin_two_mul, Real.sin_arctan, Real.cos_arctan, sin2beta]
  have h : (0 : ℝ) < 1 + tb ^ 2 := by positivity
  field_simp
  rw [Real.sq_sqrt h.le]

theorem sin2beta_nonneg {tb : ℝ} (h : 0 ≤ tb) : 0 ≤ sin2beta tb := by
  unfold sin2beta; positivity

theorem sin2beta_le_one (tb : ℝ) : sin2beta tb ≤ 1 := by
  rw [sin2beta, div_le_one (by positivity)]; nlinarith [sq_nonneg (tb - 1)]

/-- p → K⁺ν̄ 的寿命，年；质量以 GeV 为单位。 -/
noncomputable def lifetimeKaon (K tb S H : ℝ) : ℝ :=
  K * 4e35 * sin2beta tb ^ 4 * (S / 1e5) ^ 2 * (H / 1e16) ^ 2

/-- 用 sin 2β 的上界 s 得到的寿命上界。 -/
theorem lifetimeKaon_le {K K' tb s S S' H H' : ℝ} (hK0 : 0 ≤ K) (htb : 0 ≤ tb) (hS0 : 0 ≤ S)
    (hH0 : 0 ≤ H) (hK : K ≤ K') (hs : sin2beta tb ≤ s) (hS : S ≤ S') (hH : H ≤ H') :
    lifetimeKaon K tb S H ≤ K' * 4e35 * s ^ 4 * (S' / 1e5) ^ 2 * (H' / 1e16) ^ 2 := by
  have h0 := sin2beta_nonneg htb
  have : 0 ≤ K' := hK0.trans hK
  unfold lifetimeKaon
  gcongr

/-- **低能标最小超对称 SU(5) 被排除**：M_S ≤ 3 TeV 且 M_HC 不超过统一允许的上限时，
对任意 tan β，即使 K 大到 100，寿命仍低于实验下限。 -/
theorem lowScaleSUSY_excluded {K tb S H : ℝ} (hK : K ∈ Set.Icc (0 : ℝ) 100) (htb : 0 ≤ tb)
    (hS : S ∈ Set.Icc (0 : ℝ) 3e3) (hH : H ∈ Set.Icc 0 tripletMassMax) :
    lifetimeKaon K tb S H < superKLimitKaon := by
  refine (lifetimeKaon_le hK.1 htb hS.1 hH.1 hK.2 (sin2beta_le_one tb) hS.2 hH.2).trans_lt ?_
  unfold tripletMassMax superKLimitKaon; norm_num

/-- 不依赖双圈输入的要求：M_S ≤ 1 TeV、K ≤ 1 时，实验要求 M_HC > 1.2 × 10¹⁷ GeV。 -/
theorem tripletMass_lower_bound {K tb S H : ℝ} (hK : K ∈ Set.Icc (0 : ℝ) 1) (htb : 0 ≤ tb)
    (hS : S ∈ Set.Icc (0 : ℝ) 1e3) (hH : 0 ≤ H)
    (h : superKLimitKaon ≤ lifetimeKaon K tb S H) : 1.2e17 < H := by
  by_contra hlt
  have := h.trans (lifetimeKaon_le hK.1 htb hS.1 hH hK.2 (sin2beta_le_one tb) hS.2 (not_lt.1 hlt))
  unfold superKLimitKaon at this
  norm_num at this

/-- 反过来约束超粒子：M_HC ≤ 10¹⁶ GeV、tan β ≥ 3、K ≤ 1 时，实验要求 M_S > 33 TeV。 -/
theorem superpartner_lower_bound {K tb S H : ℝ} (hK : K ∈ Set.Icc (0 : ℝ) 1) (htb : 3 ≤ tb)
    (hS : 0 ≤ S) (hH : H ∈ Set.Icc (0 : ℝ) 1e16)
    (h : superKLimitKaon ≤ lifetimeKaon K tb S H) : 3.3e4 < S := by
  have hs : sin2beta tb ≤ 0.6 := by
    rw [sin2beta, div_le_iff₀ (by positivity)]
    nlinarith [mul_nonneg (sub_nonneg.2 htb) (by linarith : 0 ≤ 3 * tb - 1)]
  by_contra hlt
  have := h.trans (lifetimeKaon_le hK.1 (by linarith) hS hH.1 hK.2 hs (not_lt.1 hlt) hH.2)
  unfold superKLimitKaon at this
  norm_num at this

/-- **高能标超对称不被排除**：M_S ≥ 100 TeV、M_HC ≥ 10¹⁶ GeV、1 ≤ tan β ≤ 3 时，
即使 K 小到 1/8，寿命仍高于实验下限。 -/
theorem highScaleSUSY_allowed {K tb S H : ℝ} (hK : 1/8 ≤ K) (htb : tb ∈ Set.Icc (1 : ℝ) 3)
    (hS : 1e5 ≤ S) (hH : 1e16 ≤ H) : superKLimitKaon < lifetimeKaon K tb S H := by
  have hs : 0.6 ≤ sin2beta tb := by
    rw [sin2beta, le_div_iff₀ (by positivity)]
    nlinarith [mul_nonneg (sub_nonneg.2 htb.1) (sub_nonneg.2 htb.2), htb.1]
  calc superKLimitKaon < 1/8 * 4e35 * 0.6 ^ 4 * (1e5 / 1e5) ^ 2 * (1e16 / 1e16) ^ 2 := by
        unfold superKLimitKaon; norm_num
    _ ≤ lifetimeKaon K tb S H := by unfold lifetimeKaon; gcongr

end GrandUnification

#print axioms GrandUnification.not_settled_by_logic
#print axioms GrandUnification.embed_eq_one_iff
#print axioms GrandUnification.fiveBar_hypercharge
#print axioms GrandUnification.ten_hypercharge
#print axioms GrandUnification.generation_charge
#print axioms GrandUnification.anomaly_free
#print axioms GrandUnification.charge_quantization
#print axioms GrandUnification.weinberg_angle
#print axioms GrandUnification.standardModel_not_unified
#print axioms GrandUnification.mssm_can_unify
#print axioms GrandUnification.fit_unique
#print axioms GrandUnification.minimalSU5_massX
#print axioms GrandUnification.minimalSU5_excluded
#print axioms GrandUnification.mssm_dimensionSix_allowed
#print axioms GrandUnification.massX_lower_bound
#print axioms GrandUnification.triplet_relation
#print axioms GrandUnification.tripletMass_unique
#print axioms GrandUnification.sin2beta_eq
#print axioms GrandUnification.lowScaleSUSY_excluded
#print axioms GrandUnification.tripletMass_lower_bound
#print axioms GrandUnification.superpartner_lower_bound
#print axioms GrandUnification.highScaleSUSY_allowed
