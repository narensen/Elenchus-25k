# Supplementary worked examples

Research inventory only. No material is approved for training, release or evaluation. Keep the source and review ledgers separate from the original Elenchus dataset.

OpenStax, Rice University and the contributing authors of the following editions supplied the worked examples. The extraction removes titles from prompts, converts CNXML and MathML to plain text and LaTeX, and normalizes spacing. Preserve the original contributors and notices from each volume's preface and module when preparing a review packet.

- [Algebra and Trigonometry 2e](https://github.com/openstax/osbooks-college-algebra-bundle/tree/4922e46ebc04326979e19392ccc2384cb8b9076c) uses the existing CC BY 4.0 snapshot. Only modules outside Precalculus 2e are scanned.
- [Introductory Statistics 2e and Introductory Business Statistics 2e](https://github.com/openstax/osbooks-introductory-statistics-bundle/tree/50ec91749080bb040b57bb40c34337cacc994cba) carry CC BY 4.0 in this snapshot.
- [Calculus volumes 1–3](https://github.com/openstax/osbooks-calculus-bundle/tree/a1d4e43b56e53f7022f9eb04f727ee3b7d2c3ea3) carry CC BY-NC-SA 4.0. Keep separate pending rights review. Do not include in a general-purpose export.

Use the pinned LICENSE files in each checkout. Check third-party assets separately. Local checks compare questions to the frozen local registry, both earlier candidate pools and prior retained questions. They cannot establish semantic disjointness, correctness of the conversion or mathematical validity. Counts use the Qwen tokenizer with one response terminator. Topic labels come from sections and may overlap.

From this directory after restoring the original pilot inputs, run:

```sh
bash sources.sh
python3 -B ../extract_book.py --extra-algebra
python3 -B extract.py
~/.cache/elenchus/qwen-cuda/bin/python -B screen.py
```
