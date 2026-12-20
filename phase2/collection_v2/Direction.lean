import Mathlib
open Lean Meta
set_option maxHeartbeats 0
run_meta do
  let env ← getEnv
  let mut index : Std.HashMap String (Array Name) := {}
  for (n, ci) in env.constants do
    if let .thmInfo _ := ci then
      if let .str _ s := n then
        if let some i := env.getModuleIdxFor? n then
          let key := toString env.header.moduleNames[i.toNat]! ++ ":" ++ s
          index := index.insert key ((index.getD key #[]).push n)
  let input ← IO.FS.readFile (← IO.getEnv "ELEN_INPUT").get!
  for line in input.splitOn "\n" do
    let [id,key,h] := line.splitOn "\t" | continue
    let #[n] := index.getD key #[] | IO.println s!"reject {id} resolution"; continue
    let ci ← getConstInfo n
    forallTelescope ci.type fun xs body => do
      unless body.isAppOfArity ``Iff 2 do
        IO.println s!"reject {id} not_iff"
        return
      let forward := h == "mp"
      let a := body.appFn!.appArg!
      let b := body.appArg!
      let t ← mkForallFVars xs (← if forward then mkArrow a b else mkArrow b a)
      let proof ← mkAppM (if forward then ``Iff.mp else ``Iff.mpr)
        #[mkAppN (mkConst n (ci.levelParams.map Level.param)) xs]
      let closed ← mkLambdaFVars xs proof
      unless ← isDefEq (← inferType closed) t do throwError "direction mismatch"
      IO.println (Json.compress (Json.mkObj [("id",toJson id),("declaration",toJson n.toString),("target",toJson (← ppExpr t).pretty),("original",toJson (← ppExpr ci.type).pretty)]))
