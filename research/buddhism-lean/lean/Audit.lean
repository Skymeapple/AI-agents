import Lean
import Buddhism
/-! 列出每条手写定理所用的公理；出现 `sorryAx` 等非标准公理则报错。 -/
open Lean Elab Command

run_cmd do
  let env ← getEnv
  let ok := [``propext, ``Classical.choice, ``Quot.sound]
  let mut n := 0
  for (c, i) in env.constants.toList do
    if (`Buddhism).isPrefixOf c then
      let axs ← liftCoreM (collectAxioms c)
      for a in axs do
        unless ok.contains a do throwError "{c} 使用了公理 {a}"
      if i matches .thmInfo _ then
        if (← liftCoreM (findDeclarationRanges? c)).isSome && !env.isProjectionFn c then
          n := n + 1
          logInfo m!"{c}: {axs.toList}"
  logInfo m!"定理数: {n}；全部只用标准公理"
