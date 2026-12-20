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
      let mut keep := #[]
      let mut drops := 0
      for x in xs do
        if (← x.fvarId!.getUserName).toString == h && (← isProp (← inferType x)) then
          drops := drops + 1
        else
          keep := keep.push x
      let t ← mkForallFVars keep body
      let .thmInfo info := ci | throwError "unexpected declaration"
      let mut proof := info.value
      for x in xs do
        proof := proof.consumeMData
        if proof.isLambda then
          proof := proof.bindingBody!.instantiate1 x
      let used := xs.any fun x => !keep.contains x && proof.containsFVar x.fvarId!
      if drops != 1 || t.hasFVar || !(← isProp t) then
        IO.println s!"reject {id} dependent_or_missing"
      else
        IO.println (Json.compress (Json.mkObj [("referenced",toJson used),("id",toJson id),("declaration",toJson n.toString),("target",toJson (← ppExpr t).pretty),("original",toJson (← ppExpr ci.type).pretty)]))
