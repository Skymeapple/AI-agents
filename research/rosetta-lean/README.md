# rosetta-lean：一个经 Lean 4 验证的多语言转换系统

把同一个命题在七种写法之间互译：受控中文、受控英文、数学符号、LaTeX、逻辑前缀式、
Lean 4 源码、整数 token 序列（大模型看到文本的形式）。

**它不能翻译任意自然语言。** 中文和英文都是受控片段：固定词表、固定句式、词间留空格。
表达范围是带一元谓词 `P0, P1, …` 的一阶算术（加、乘、等于、不大于、与或非、蕴含、
等价、任意、存在）。

```
zh      对任意 x0 ， 如果 ( x0 满足 P0 ) 那么 存在某个 x1 ， ( ( x0 加 1 ) 不大于 x1 )
en      for-all x0 , if ( x0 satisfies P0 ) then for-some x1 , ( ( x0 plus 1 ) is-at-most x1 )
math    ( ∀ x0 , ( ( x0 ∈ P0 ) ⇒ ( ∃ x1 , ( ( x0 + 1 ) ≤ x1 ) ) ) )
latex   ( \forall x0 , ( ( x0 \in P0 ) \Rightarrow ( \exists x1 , ( ( x0 + 1 ) \leq x1 ) ) ) )
logic   ( forall x0 . ( => ( P0 x0 ) ( exists x1 . ( <= ( + x0 1 ) x1 ) ) ) )
lean    ( ∀ x0 :Nat, ( ( P0 x0 ) → ( ∃ x1 :Nat, ( ( x0 + 1 ) ≤ x1 ) ) ) )
tokens  7 25 2 15 27 25 8 28 2 12 9 25 29 28
```

## 本质联系

它们都用有限的符号串表达内容，区别在于**由谁来判定对错**：

| 描述方式 | 提供什么 | 由谁判定 | 本系统中的对应 |
|---|---|---|---|
| 语言 | 写法：词和语序 | 使用者的约定 | `Lang`：词表加语序 |
| 逻辑 | 真值条件与推理规则 | 模型（语义） | `Form.eval`、`check` |
| 数学 | 公理之下的必然结论 | 证明 | `Entails`、`arith`、`induct` |
| 科学 | 关于世界的可错断言 | 观测 | `units_invariant`、`refuted_by_one` |
| 大模型 | 候选：翻译或证明 | 自身不能保证 | 任意函数 `propose` |
| Lean 4 | 对证明的机械检查 | 内核 | 检查以上全部定理 |

这张表是一种看法，不是定理。下面列出的才是定理。

翻译的方法由此而来：不做两两互译，而是**先读成共同的语义对象 `Form`，再写成目标语言**。
增加一种语言只需要一张词表和一种语序，由同一个证明覆盖。

## 证明了什么

对所有公式、所有语言，以及（涉及含义时）所有模型成立：

| 定理 | 内容 |
|---|---|
| `read_write` | 写出再读回，得到原公式（字符串层面） |
| `write_injective` | 无歧义：不同公式不会写成同一句话 |
| `translate_meaning` | 任何被接受的输入，译文与原文含义相同 |
| `translate_comp` | 经第三种语言中转，结果不变 |
| `check_sound` | 证明检查器接受的结论，在假设的每个模型中为真 |
| `consistent` | 该证明系统推不出矛盾 |
| `solve_sound` / `solve_complete` | 无论大模型输出什么：不误收；只要有一个候选通过检查，就不漏收 |
| `units_invariant` | 量纲正确的定律，真假不随单位制改变 |
| `refuted_by_one` / `not_proved_by_data` | 一个反例推翻全称定律；有限观测不能证成它 |
| `ambiguity` | 一句话若有两种意思，任何读法函数必错其一 |
| `no_universal_language` | 没有语言能表达关于自身语句的所有性质 |

`Examples.lean` 把各层串起来：中文三段论得出英文结论；中文写的 `0 + n = n` 经归纳证明，
落到 Lean 自己的 `Nat` 上；`F = ma` 通过量纲检查，`F = mv` 被拒绝，并给出换单位后真假改变的实例。

## 没有证明什么

- **词的意思符合人的理解。** 往返定理查不出这个：把“且”和“或”两个词对调，所有往返仍然成立。
  对 Lean 语言，`Bridge.lean` 用真实的 Lean 解析器测试了 400 个生成的公式，逐个由内核证明含义
  一致；这是抽样测试，不是普遍定理。对中文、英文、数学、LaTeX 和逻辑式，只能靠人读词表
  （`Translate.lean`）。
- **自由文本的形式化。** 大模型把自由文本改写成受控中文时是否忠实，这里无法判定，由人确认
  （见下一节）；`ambiguity` 说明了原因。Lean 证明里的 `propose` 是一个抽象函数。
- **检查器的完备性。** 只证明了可靠性，没有证明每个有效结论都有证明。
- **物理定律为真。** 量纲检查只排除写错的式子，不能确认定律。
- Lean 内核、编译器和字符串输入输出是被信任的部分。

## 自由中文改写成受控中文

`formalize.py` 调用 Claude 改写，过程如下：

1. Claude 给出候选句子、每个符号的意思；有歧义时每种读法一条；表达不了时说明缺少什么。
2. 编译后的 Lean 程序逐条读取，读不懂的、符号没有说明的退回重写，最多三次。
   没有通过检查的句子不会输出。
3. 另一次请求在看不到原文的情况下把句子回译成日常中文。
4. 人对照回译选定一种读法，然后输出七种写法。`--json` 不询问，结果标为 `"confirmed": false`。

第 2 步保证句子合乎语法、含义确定；是否符合原意只由第 4 步的人判断。量词的范围是所有对象，
Lean 写法里固定为 `Nat`，所以谈论人或物的句子在 Lean 里只保留逻辑结构。

```bash
pip install "anthropic>=1.8"
```

```bash
ant auth login   # or set ANTHROPIC_API_KEY, ant CLI: https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart
```

```bash
ROSETTA_MODEL=<模型 ID> python formalize.py "诚实或者勇敢并且聪明的人值得尊敬。"
```

**测试情况。** `test_formalize.py` 用桩对象代替模型，只检查流程，并确认提示词里的例子都能被
Lean 程序读取。提示词另做过一次小规模盲测：把提示词和 15 句话交给一个没有其他上下文的 Claude
子代理，只答一次。15 句都通过程序检查，其中 3 句（“每个人都爱着某个人”“大多数学生喜欢数学”
“明天可能会下雨”）被正确地判为无法表达；其余 12 句经开发时逐条阅读，未发现偏离原意。样本小、句子由
开发者自拟，不能当作准确率。`formalize.py` 尚未用有效凭据完整调用过 API，只确认过请求能到达服务器。

## 运行

需要 Lean 4.24.0，不用 Mathlib，不联网。

```bash
./run.sh
```

```bash
./negative_control.sh
```

```bash
.lake/build/bin/rosetta zh lean "对任意 x0 ， ( ( 0 加 x0 ) 等于 x0 )"
```

`run.sh` 构建并检查全部证明，审计公理（只允许 Lean 的三条标准公理，`sorry` 和
`native_decide` 会使构建失败），再用编译后的程序跑一句话的 49 个语言对。
`negative_control.sh` 故意弄坏系统五处，确认每处都在预期的模块报错。

## 文件

`Syntax` 语义 · `Grammar` 语法与解析 · `Lexicon` 字符与词 · `Translate` 七种语言 ·
`Logic` 证明检查器 · `Science` 量纲与证据 · `Gate` 大模型关卡与极限 · `Examples` 例子 ·
`Bridge` 与真实 Lean 对照 · `Audit` 公理审计 · `formalize.py` 自由中文改写
