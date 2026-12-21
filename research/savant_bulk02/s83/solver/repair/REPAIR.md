# s83 solver repair candidates

Originals in `solver/<ID>.json` are submitted and were NOT overwritten. These copies are
corrected candidates for the repair/review stage; use them as the correction payload.
Self-check was run on a scratch copy with `scripts/replay_mathlib.py` and `scripts/prompt_replay.py`:
all five records pass after these fixes, while the submitted originals fail as noted.

Common cause of the target-check failure: `isDefEq` compares universe level parameters by name.
The claim must use the source declaration's level parameter names (`u_1`, or `u_1`..`u_5`),
not a fresh `universe u`.

## 9bfc0067b0230748eb17e6ec-0
- original sha256: d79c7740dbf420f080dc4f778e6c96efaee9ed63247a13d7170535c7b75298f2
- repair sha256: ddfb5cdfa1006b42f0b7b02e3aaa39b2115fc25a725ad2fce6aa58c465b62451
- failure: target check (universe `u` vs source `u_1`).
- fix: rename universe to `u_1`.
- repair replay: target check ok, prompt ok.

## 883c9353f1715e44bf807fca-0
- original sha256: d1fe766322e741afdce66a0092a1b1526e5e439da34f238c13531cb238eee2ae
- repair sha256: e06b1bc6ffbef28842f3e81f23ec2ab63b717b741f3f96d722faa6dd79da6039
- failure: target check (universe names `u1..u5` vs source `u_1..u_5`).
- fix: rename universes to `u_1 u_2 u_3 u_4 u_5`.
- repair replay: target check ok, prompt ok.

## 09dbf5b5101014c0117edaa3-0
- original sha256: 5e4eb3ae2d1f5b7d1e0aea667a2f57361dd5d78145db756ab330e8fe67ff0f35
- repair sha256: 19edc27e5b4864e2008df6314f8d02d1dc5af32d732dafa118de5fbdaebd47d0
- failures: target check (universe names) and prompt_replay (`theorem claim ... :=` term mode; it requires `:= by`).
- fix: rename universe to `u_1`; write claim in tactic mode.
- repair replay: target check ok, prompt ok.

## 392acfb12323ff6c19775c5a-0
- original sha256: 133f31e3b6d6e5a6585946be06caf9358e8750939ecfe9102f32d3777b569915
- repair sha256: ce77bd94b379423c45df0fed090061adca32470431a705a868853703b7bf5e88
- failure: target check (universe `u` vs source `u_1`).
- fix: rename universe to `u_1`.
- repair replay: target check ok, prompt ok.
