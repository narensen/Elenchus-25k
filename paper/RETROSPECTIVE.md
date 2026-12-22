# Elenchus retrospective

Archived as a learning project. The checked corpus and evaluation tooling are the main artifacts. The pilots did not establish a general reasoning improvement.

## What we measured

The Qwen run used 2,320 checked targets in 19,892 rows. The [packer](../reports/qwen_math/pack.py) counted 2,855,743 supervised response tokens including terminators. The larger corpus content count includes prompts and uses a different tokenizer. Unreviewed drafts and the proposed V2 supplement were excluded.

On MATH-500, Qwen2.5-Math-1.5B-Instruct answered 367/500 correctly before adaptation and 360/500 after one epoch of multi-view LoRA. These are final-answer grades under a single greedy protocol. Both succeeded on 334 questions and both failed on 107. The adapter gained 26 and lost 33. An exact two-sided McNemar test gives p = 0.435 assuming independent problems. That leaves the direction uncertain. It does not establish equivalence or measure variability across training seeds. Only one of the 33 losses lacked an extracted boxed answer.

Kimina's [corrected results](../reports/kimina/matched/RESULTS.md) rose from 7/84 to 20/84 after multi-view SFT and 21/84 after the additional RL pilot on development goals. The [packer](../reports/kimina/full/pack.py) used the known verdict to choose the target or its negation. The model received a proof goal with the direction already chosen. This is evidence about proof completion on exposed development data. It cannot answer whether a model can identify the essential premise on unseen families.

On miniF2F validation, greedy 128-token proof completion tied at 75/244. Sampled 2,048-token continuations produced 79/244 for the original model and 68/244 for the combined SFT and RL adapter. Different decoding budgets gave different gaps. There was no completed external three-way comparison isolating the RL effect. The later Kimina English MATH-500 evaluation stopped at 256 responses and is excluded.

Reproduce paired counts and count separately replayed successes from the repository root with `python3 reports/qwen_math/audit_results.py`. This reads recorded grades. It does not regenerate predictions or independently regrade them.

## What went wrong

1. **The primary question got lost.** The proposed benchmark tested whether a model could prove a theorem and tell which premise deletions break it. The completed evaluations either supplied the direction or asked for competition answers. A blind, family-disjoint test of the intended skill should have come first.
2. **We changed too many things at once.** A row could ask for a certificate, translation, exposition or conjecture. Several views provide the argument in the prompt. Eight views of one theorem do not provide eight independent opportunities to discover a solution. The proof-only and multi-view comparisons used different budgets. The later matched experiment was cancelled. The proposed V2 mixture was never trained.
3. **The training loop changed token weights.** The [Qwen trainer](../reports/qwen_math/train.py) averaged each variable-size microbatch separately, then divided by four. Reconstructing the local packed batches gave 1,006 of 3,399 updates with at least a fourfold difference in supervised token counts across microbatches. Short microbatches consequently gave more weight per token. For a token-average objective, sum the losses and divide by all supervised tokens in the update, as explained in [Hugging Face's gradient accumulation note](https://huggingface.co/blog/gradient_accumulation). This is a real weighting difference with unknown impact on accuracy. The 320-token chunks continued longer answers, although 196 initial windows lost part of the prompt.
4. **The RL trial was tiny.** The [Kimina loop](../reports/kimina/full/train.py) sampled 24 prompt groups with four completions each. Only seven groups had mixed rewards. It made two optimizer updates. The ratio used a detached copy of the current log probability, so it was numerically one and clipping never engaged. This permits a one-step policy gradient but cannot demonstrate the effect of clipped reuse of rollouts.
5. **Verification needed its own tests.** Lean's error cutoff initially undercounted successful proofs. The corrected runs raised the limit, checked for cutoff and replayed positives. Only the corrected results should be cited. A valid certificate verifies its formal proposition. It cannot certify the prose, source alignment or benchmark independence on its own.

## What other work suggests

- [Qwen2.5-Math, section 3](https://arxiv.org/html/2409.12122v1) trained on worked solutions, selected candidate responses, removed duplicates and used further reward-based training. Our starting instruction model already had competition-oriented post-training. Its score was a demanding baseline for a different task.
- [Kimina-Prover](https://arxiv.org/html/2504.11354v1) explicitly aligned informal reasoning with formal proof generation. Our mixed instruction tasks differed from the partial Lean proof prefix used at evaluation.
- [s1, section 5](https://arxiv.org/html/2501.19393v1) tested data quantity, diversity and difficulty separately. Its model and inference setup differ. The transferable lesson is the controlled comparison, not a universal example count.

The most informative affordable design would have frozen a blind matched-family test, measured the original checkpoint, and compared proof-only against multi-view SFT under matched response-token budgets. It would have kept MATH-500 as a secondary transfer check. There is no evidence here that more tokens, a different LoRA rank, or extra RL alone would have fixed the result.
