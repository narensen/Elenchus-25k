# Elenchus-R | Adaptive recurrent experts for mathematical reasoning

Proposed standalone 1.5B model study. The [dataset paper](../../paper/PLAN.md) and the separate Inkling experiments have their own evaluation plans. All settings below are design hypotheses. No training run or performance result is implied.

## Research question

At a fixed inference FLOP budget, when does a small Lean prover benefit more from deeper recurrent computation than from generating more intermediate tokens or testing additional candidate proofs?

Start with the same checkpoint and one candidate per problem. Vary recurrent depth and generated tokens independently. Then test whether adaptive allocation beats the best fixed allocation selected on development data. A useful negative result would identify where extra loops stop helping.

## Proposed architecture

- Target 1.5B total parameters and 400–600M active per pass. Determine hidden width, vocabulary and expert size from a parameter and memory budget before committing to either figure.
- Two input layers, a shared 12-layer recurrent core and two output layers. With L passes the model applies 4 + 12L layers. Repeating the core saves parameters but still consumes compute on every pass.
- Start with RMSNorm, RoPE and SwiGLU. Test 16 routed experts per MoE layer, top-2 selection and one shared expert. Log routing entropy, load imbalance and unique experts visited across loops.
- Test loop embeddings, reinjection of the original hidden state and a learned stopping head separately. Measure whether routing changes across loops and whether forcing fixed routing hurts performance. Do not assume that individual experts specialize in planning or checking.
- Target a 32K context only after profiling memory and cache behavior. Test latent attention, multi-token prediction and retrieval separately after the core comparison.

## Reasoning effort

Illustrative caps for the same checkpoint. The token cap below covers intermediate generation. Reserve a separate certificate budget and count both in compute. Attempts are independent candidate limits. These presets vary several factors and cannot isolate their effects.

| Preset | Core passes | Layer applications per token at cap | Intermediate tokens per attempt | Attempts |
|---|---:|---:|---:|---:|
| Instant | 1 | 16 | 0 | 1 |
| Low | 2 | 28 | 1,024 | 1 |
| Medium | 3 | 40 | 4,096 | 2 |
| High | 5 | 64 | 8,192 | 4 |
| Extreme | 8 | 100 | 16,384 | 8 |

Train initially with variable depth over 2–4 passes. Evaluate 1 and 5–8 separately as extrapolation before enabling them. First implement fixed-depth inference, then condition stopping on the state, loop index and remaining budget. Stop at the hard cap even if the learned head never halts. Keep Lean verification external to the model.

## Training and evaluation

1. Prototype at smaller scale. Estimate total accelerator hours and compare continued pretraining with a from-scratch run. The preliminary from-scratch budget is 80–150B general tokens from Atlantic-CC, 20–50B math tokens and 2–5B formal tokens, subject to availability, rights and deduplication.
2. Compare proof-only, proof plus refutation, and multi-view Elenchus SFT. Run separate token-matched and problem-matched controls. Treat 100–120M content tokens as a proposed SFT budget. Track assistant loss-bearing tokens separately. Keep evaluation families out of all training and retrieval.
3. Test verifier-guided RL with a certificate reward and a normalized compute cost. Tune the cost on development data and monitor premature stopping. Require valid certificates for credit. Admit self-generated examples only after independent verification and split checks.
4. Compare dense, dense recurrent, nonrecurrent MoE and recurrent MoE baselines. Match training compute and report parameter counts, activated parameters, inference FLOPs, latency, memory, verifier calls and cost per verified solution. Count every attempt, including failures.
5. Report certificate pass@1, fixed-budget success, proof and refutation results separately, and whole-family success on unseen matched premise deletions. Use paired uncertainty intervals by family. Separate one-shot and Lean-feedback tracks. Frontier comparisons are a stretch goal and require transparent budget differences.
