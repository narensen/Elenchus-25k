"""Build and verify the standalone Lean list SFT claims.

Requires Lean 4.37.1 on PATH (for example ~/.elan/bin).
"""

import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

OUT = Path(__file__).resolve().parent


def pair(base, binders, hyps, drop, conc, proof, witness, proven, broken):
    return dict(
        base=base,
        binders=binders,
        hyps=hyps,
        drop=drop,
        conc=conc,
        proof=proof,
        witness=witness,
        proven=proven,
        broken=broken,
    )


pairs = [
    pair(
        "rev-injective",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["l.reverse = m.reverse"],
        0,
        "l = m",
        "by intro α l m h; have := congrArg List.reverse h; simpa using this",
        {"l": "[]", "m": "[0]"},
        {
            "reasoning": "If reversing l and reversing m give the same list, applying reverse again recovers l and m, so l = m.",
            "method": "Apply congrArg List.reverse to the hypothesis, then simplify double reversal.",
            "autopsy": "The equation l.reverse = m.reverse is exactly the premise needed to turn double reversal into equality, so the implication closes without side goals.",
            "intuition": "Reversal loses no order information, so it cannot merge two lists.",
        },
        {
            "reasoning": "With α = Nat, l = [], m = [0], the conclusion says [] = [0], which is false.",
            "method": "Instantiate the claim at Nat, [], and [0], then refute the resulting inequality with decide.",
            "autopsy": "Deleting l.reverse = m.reverse leaves l and m completely unrelated, so the empty list and a singleton become an immediate counterexample.",
            "intuition": "Aligned reversals say nothing once the alignment requirement is removed.",
        },
    ),
    pair(
        "rev-empty-reflect",
        [("α", "Type"), ("l", "List α")],
        ["l.reverse = []"],
        0,
        "l = [] ∧ l.length = 0",
        "by intro α l h; have hl := List.reverse_eq_nil_iff.mp h; rw [hl]; simp",
        {"l": "[0]"},
        {
            "reasoning": "If a list's reversal is empty, the list is empty and therefore has length zero; reversal cannot erase a nonempty list.",
            "method": "Apply List.reverse_eq_nil_iff.mp to get l = [], then rewrite and simplify both conjuncts.",
            "autopsy": "The reverse-empty equation yields l = [], and substituting nil makes emptiness and zero length immediate.",
            "intuition": "An empty mirror image means the original has neither items nor length.",
        },
        {
            "reasoning": "At α = Nat and l = [0], the conclusion demands [0] = [] and length 0, so its first conjunct is false.",
            "method": "Specialize to the singleton [0] over Nat and let decide reject the conjunction [0] = [] ∧ 1 = 0.",
            "autopsy": "Removing l.reverse = [] leaves no constraint on l, so a one-element list contradicts both asserted emptiness and zero length.",
            "intuition": "Not every list is empty and zero-long just because empty lists reverse to empty.",
        },
    ),
    pair(
        "rev-mem-transport",
        [("α", "Type"), ("x", "α"), ("l", "List α")],
        ["x ∈ l"],
        0,
        "x ∈ l.reverse",
        "by intro α x l h; exact List.mem_reverse.mpr h",
        {"x": "0", "l": "[]"},
        {
            "reasoning": "Membership is unchanged by reversal: x appears in l.reverse exactly when it appears in l.",
            "method": "Use List.mem_reverse.mpr to move membership into the reversed list.",
            "autopsy": "The proof relies on the iff List.mem_reverse; once x ∈ l is assumed, the backward direction supplies the reversed membership.",
            "intuition": "Reversing a line keeps the same passengers.",
        },
        {
            "reasoning": "Take α = Nat, x = 0 and l = []. Membership 0 ∈ [].reverse is 0 ∈ [], which is false.",
            "method": "Evaluate the universal claim at Nat, 0, and [], then decide the resulting membership proposition.",
            "autopsy": "Without x ∈ l there is no element to place in the reversed list, so the empty list refutes the unrestricted claim.",
            "intuition": "Transport needs cargo; without membership the reversed list may be empty.",
        },
    ),
    pair(
        "rev-pal-drop",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["l.reverse = l"],
        0,
        "(l.drop n).reverse = l.take (l.length - n)",
        "by intro α l n h; rw [List.reverse_drop, h]",
        {"l": "[0, 1]", "n": "0"},
        {
            "reasoning": "For a palindromic list l, reversing a suffix drop n l equals taking the first length(l) - n entries of l.",
            "method": "Rewrite with List.reverse_drop and then substitute the palindrome equation l.reverse = l.",
            "autopsy": "The palindrome equation is what replaces l.reverse by l after List.reverse_drop introduces it, so no inequality side condition is needed.",
            "intuition": "In a palindrome, the reversed tail mirrors the matching prefix.",
        },
        {
            "reasoning": "At l = [0, 1] and n = 0, the left side is [1, 0] while the right side is [0, 1], so the equation fails.",
            "method": "Instantiate at Nat, [0, 1], and 0; decide compares the two concrete lists.",
            "autopsy": "Deleting l.reverse = l allows a non-palindrome; critically, [0, 1] reverses to a different prefix, falsifying the equality.",
            "intuition": "Without symmetry, reversing a suffix does not match the front.",
        },
    ),
    pair(
        "rev-pal-append",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["l.reverse = l"],
        0,
        "(l ++ m).reverse = m.reverse ++ l",
        "by intro α l m h; rw [List.reverse_append, h]",
        {"l": "[0, 1]", "m": "[]"},
        {
            "reasoning": "When l is a palindrome, reversing l ++ m gives m.reverse ++ l rather than m.reverse ++ l.reverse.",
            "method": "Apply List.reverse_append, then rewrite the remaining l.reverse using the palindrome hypothesis.",
            "autopsy": "Reversing an append swaps the order; the palindrome premise removes the final reversal on l and completes the proof.",
            "intuition": "A symmetric front block emerges unchanged from a reversed concatenation.",
        },
        {
            "reasoning": "With l = [0, 1] and m = [], the left side reverses to [1, 0] but the claimed right side is [0, 1].",
            "method": "Test the claim at Nat, [0, 1], and []; decide separates the two list literals.",
            "autopsy": "Without the palindrome constraint, reversing l changes it, so the right-hand concatenation keeps the wrong order.",
            "intuition": "A nonsymmetric l cannot survive reversal untouched.",
        },
    ),
    pair(
        "rev-cons-mem",
        [("α", "Type"), ("x", "α"), ("l", "List α"), ("m", "List α")],
        ["l.reverse = m ++ [x]"],
        0,
        "x ∈ l",
        "by intro α x l m h; rw [← List.mem_reverse, h]; simp",
        {"x": "0", "l": "[]", "m": "[]"},
        {
            "reasoning": "If l.reverse ends with x, then l begins with x, so x is a member of l.",
            "method": "Move the membership goal to l.reverse with List.mem_reverse, rewrite by the suffix equation, and simplify.",
            "autopsy": "The suffix equality places x in m ++ [x], and simplification extracts membership in l.reverse and hence in l.",
            "intuition": "The last item of the reversed list is the first item of the original.",
        },
        {
            "reasoning": "Choose α = Nat, x = 0, l = [], m = []; the conclusion 0 ∈ [] is false.",
            "method": "Instantiate at Nat, 0, [], and [], then decide the false membership.",
            "autopsy": "Once the suffix equation l.reverse = m ++ [x] is deleted, nothing ties x to l, and the empty list disproves universal membership.",
            "intuition": "A list does not contain every possible element.",
        },
    ),
    pair(
        "rev-length-eq",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["l.reverse = m"],
        0,
        "l.length = m.length",
        "by intro α l m h; rw [← h, List.length_reverse]",
        {"l": "[]", "m": "[0]"},
        {
            "reasoning": "If l.reverse equals m, then l and m have the same length because reversal preserves length.",
            "method": "Rewrite m using the symmetry of l.reverse = m, then apply List.length_reverse.",
            "autopsy": "The equality identifies m with a reversed copy of l, so the length preservation lemma finishes the goal.",
            "intuition": "A list and its mirror have equal size.",
        },
        {
            "reasoning": "At l = [] and m = [0], the lengths are 0 and 1, so equality fails.",
            "method": "Specialize to Nat, [], and [0]; decide rejects the length equality.",
            "autopsy": "Deleting l.reverse = m leaves l and m independent, so lists of different sizes violate the claim.",
            "intuition": "Unrelated lists need not be equally long.",
        },
    ),
    pair(
        "append-nil-both",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["l ++ m = []"],
        0,
        "l = [] ∧ m = []",
        "by intro α l m h; have hlen := congrArg List.length h; simp only [List.length_append, List.length_nil] at hlen; exact ⟨List.eq_nil_of_length_eq_zero (by omega), List.eq_nil_of_length_eq_zero (by omega)⟩",
        {"l": "[0]", "m": "[]"},
        {
            "reasoning": "If l ++ m is empty, both summands must be empty, since any element of either side would survive in the concatenation.",
            "method": "Take lengths of both sides to get l.length + m.length = 0, use omega for each zero, then eq_nil_of_length_eq_zero.",
            "autopsy": "The empty-append equation forces the combined length to zero, and the two nonnegative length terms can only both vanish.",
            "intuition": "An empty concatenation has nothing on either side.",
        },
        {
            "reasoning": "At l = [0] and m = [], the conclusion [0] = [] ∧ [] = [] fails in its first conjunct.",
            "method": "Test Nat, [0], [] and let decide reject the conjunction.",
            "autopsy": "Removing l ++ m = [] permits a nonempty left summand; the witness [0] on the left breaks the claimed double emptiness.",
            "intuition": "A nonempty piece cannot join to an empty whole.",
        },
    ),
    pair(
        "append-left-cancel",
        [("α", "Type"), ("l", "List α"), ("m", "List α"), ("n", "List α")],
        ["l ++ m = l ++ n"],
        0,
        "m = n",
        "by intro α l m n h; exact List.append_cancel_left h",
        {"l": "[]", "m": "[0]", "n": "[]"},
        {
            "reasoning": "A common prefix can be cancelled from an append equation, so l ++ m = l ++ n implies m = n.",
            "method": "Apply the core cancellation theorem List.append_cancel_left directly to the hypothesis.",
            "autopsy": "Left cancellation is available for all lists; the shared prefix l is stripped without any length or decidable-equality assumption.",
            "intuition": "Removing the same prefix leaves equal remainders.",
        },
        {
            "reasoning": "With l = [], m = [0], n = [], the equation m = n becomes [0] = [], which is false.",
            "method": "Instantiate at Nat, [], [0], []; decide refutes [0] = [].",
            "autopsy": "Without the append equation, m and n are unconstrained, so distinct lists immediately violate the conclusion.",
            "intuition": "Arbitrary remainders need not match.",
        },
    ),
    pair(
        "append-nil-right",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["m = []"],
        0,
        "l ++ m = l",
        "by intro α l m h; rw [h, List.append_nil]",
        {"l": "[]", "m": "[0]"},
        {
            "reasoning": "If m is empty, appending it to l leaves l unchanged.",
            "method": "Substitute m = [] and use List.append_nil.",
            "autopsy": "The hypothesis identifies the right summand with nil, after which the right-identity lemma closes the equation.",
            "intuition": "Appending nothing changes nothing.",
        },
        {
            "reasoning": "At l = [] and m = [0], [] ++ [0] is [0], not [].",
            "method": "Instantiate at Nat, [], and [0]; decide finds the concrete inequality.",
            "autopsy": "Deleting m = [] allows a nonempty right summand to enlarge the list, contradicting the equality with l.",
            "intuition": "A nonempty suffix does not disappear.",
        },
    ),
    pair(
        "append-mem-left",
        [("α", "Type"), ("x", "α"), ("l", "List α"), ("m", "List α")],
        ["x ∈ l"],
        0,
        "x ∈ l ++ m",
        "by intro α x l m h; exact List.mem_append.mpr (Or.inl h)",
        {"x": "0", "l": "[]", "m": "[]"},
        {
            "reasoning": "Every member of the left summand remains a member after appending another list on the right.",
            "method": "Use List.mem_append.mpr with the left disjunct Or.inl.",
            "autopsy": "The membership hypothesis directly selects the left branch of the append membership equivalence.",
            "intuition": "Appending more items cannot eject existing ones.",
        },
        {
            "reasoning": "At x = 0, l = [], m = [], the conclusion 0 ∈ [] ++ [] is false.",
            "method": "Instantiate at Nat, 0, [], [] and decide the membership in the empty concatenation.",
            "autopsy": "Without x ∈ l, nothing guarantees x occurs in the combined list; an empty witness refutes the claim.",
            "intuition": "A concatenation has no automatic passengers.",
        },
    ),
    pair(
        "append-mem-right-excl",
        [("α", "Type"), ("x", "α"), ("l", "List α"), ("m", "List α")],
        ["x ∉ l", "x ∈ l ++ m"],
        0,
        "x ∈ m",
        "by intro α x l m hnot hmem; rw [List.mem_append] at hmem; exact hmem.resolve_left hnot",
        {"x": "0", "l": "[0]", "m": "[]"},
        {
            "reasoning": "If x occurs in l ++ m but not in l, then it must occur in the right summand m.",
            "method": "Rewrite the membership in the append with List.mem_append and resolve the left disjunct using x ∉ l.",
            "autopsy": "Excluding l removes the left branch, so the only surviving source of membership is m.",
            "intuition": "Searching a concatenation that misses the left part must hit the right part.",
        },
        {
            "reasoning": "Take x = 0, l = [0], m = []. Then 0 ∈ [0] ++ [] holds, but 0 ∈ [] is false.",
            "method": "Specialize to Nat, 0, [0], [] and let decide verify the premise and reject the conclusion.",
            "autopsy": "Deleting x ∉ l lets the membership live entirely in the left summand, so the conclusion about m fails.",
            "intuition": "Finding an item in a concatenation does not force it into the right half.",
        },
    ),
    pair(
        "append-take-left",
        [("α", "Type"), ("l", "List α"), ("m", "List α"), ("n", "Nat")],
        ["n ≤ l.length"],
        0,
        "(l ++ m).take n = l.take n",
        "by intro α l m n h; exact List.take_append_of_le_length h",
        {"l": "[0]", "m": "[1]", "n": "2"},
        {
            "reasoning": "When n is at most the length of l, taking n items from l ++ m only draws from l, so it equals l.take n.",
            "method": "Apply List.take_append_of_le_length with the bound n ≤ l.length.",
            "autopsy": "The bound ensures the prefix stays inside l, so the appended m never affects the first n entries.",
            "intuition": "A short prefix never reaches the appended part.",
        },
        {
            "reasoning": "At l = [0], m = [1], n = 2, the left take yields [0, 1] while l.take 2 yields [0].",
            "method": "Instantiate at Nat, [0], [1], 2 and decide the unequal list literals.",
            "autopsy": "With n ≤ l.length deleted, n may exceed l's length and the take crosses into m, invalidating the equality.",
            "intuition": "If the prefix is longer than the left list, it spills into the appended tail.",
        },
    ),
    pair(
        "append-drop-left",
        [("α", "Type"), ("l", "List α"), ("m", "List α"), ("n", "Nat")],
        ["n ≤ l.length"],
        0,
        "(l ++ m).drop n = l.drop n ++ m",
        "by intro α l m n h; exact List.drop_append_of_le_length h",
        {"l": "[0]", "m": "[1]", "n": "2"},
        {
            "reasoning": "Dropping n items from l ++ m with n ≤ l.length stays within l and leaves l.drop n followed by m.",
            "method": "Use List.drop_append_of_le_length with the hypothesis n ≤ l.length.",
            "autopsy": "The bound prevents the drop from consuming any of m, so the suffix splits cleanly as drop n l ++ m.",
            "intuition": "A drop inside the left part leaves the right part untouched.",
        },
        {
            "reasoning": "At l = [0], m = [1], n = 2, dropping 2 from [0, 1] gives [] while [] ++ [1] gives [1].",
            "method": "Specialize to Nat, [0], [1], 2 and refute the resulting list equality with decide.",
            "autopsy": "Without n ≤ l.length, the drop can pass the boundary into m, so removing l's suffix loses part of m as well.",
            "intuition": "Dropping too far reaches into the appended list.",
        },
    ),
    pair(
        "append-eq-left-nil",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["l ++ m = l"],
        0,
        "m = []",
        "by intro α l m h; exact List.append_cancel_left (by simpa using h : l ++ m = l ++ [])",
        {"l": "[]", "m": "[0]"},
        {
            "reasoning": "If l ++ m = l, then m must be empty, because append cancellation with l ++ [] shows m = [].",
            "method": "Rewrite the goal of append cancellation to l ++ m = l ++ [] and apply List.append_cancel_left.",
            "autopsy": "Adding the empty suffix turns the equation into a standard cancellation instance, avoiding any induction on l.",
            "intuition": "A suffix that changes nothing has to be empty.",
        },
        {
            "reasoning": "At l = [] and m = [0], the conclusion [0] = [] is false.",
            "method": "Instantiate at Nat, [], [0]; decide rejects the claimed emptiness of m.",
            "autopsy": "Deleting l ++ m = l allows m to carry elements, and the empty prefix cannot absorb them.",
            "intuition": "Nothing can absorb a nonempty tail.",
        },
    ),
    pair(
        "append-take-sat-right",
        [("α", "Type"), ("l", "List α"), ("m", "List α"), ("n", "Nat")],
        ["m.length ≤ n"],
        0,
        "(l ++ m).take (l.length + n) = l ++ m",
        "by intro α l m n h; rw [List.take_append]; have h1 : l.length ≤ l.length + n := Nat.le_add_right l.length n; rw [List.take_of_length_le h1, Nat.add_sub_cancel_left, List.take_of_length_le h]",
        {"l": "[]", "m": "[0]", "n": "0"},
        {
            "reasoning": "Taking length(l) + n items from l ++ m keeps all of l and takes n items from m; when n ≥ m.length, that recovers all of l ++ m.",
            "method": "Expand with List.take_append, simplify the left take using its length bound, cancel subtraction, then saturate the right take.",
            "autopsy": "The two take bounds enter separately: the left bound is automatic, and m.length ≤ n makes the second take return m.",
            "intuition": "Enough take capacity captures the whole concatenation.",
        },
        {
            "reasoning": "At l = [], m = [0], n = 0, the left side takes 0 items and yields [] while the right side is [0].",
            "method": "Test Nat, [], [0], 0 and let decide reject [] = [0].",
            "autopsy": "Without m.length ≤ n, n can be too small to capture m, so the prefix of l ++ m is shorter than the whole list.",
            "intuition": "A zero-sized allowance cannot copy a nonempty tail.",
        },
    ),
    pair(
        "append-drop-boundary",
        [("α", "Type"), ("l", "List α"), ("m", "List α"), ("n", "Nat")],
        ["n = l.length"],
        0,
        "(l ++ m).drop n = m",
        "by intro α l m n h; rw [h]; exact List.drop_left",
        {"l": "[]", "m": "[1]", "n": "1"},
        {
            "reasoning": "Dropping exactly length(l) items from l ++ m skips precisely l and returns m.",
            "method": "Substitute n = l.length and apply the core List.drop_left lemma.",
            "autopsy": "The boundary equation aligns the drop count with l's exact size, so the drop starts at the beginning of m.",
            "intuition": "Cutting at the seam leaves the appended part intact.",
        },
        {
            "reasoning": "At l = [], m = [1], n = 1, the left drop gives [] while m is [1].",
            "method": "Instantiate at Nat, [], [1], 1 and refute the equality by decide.",
            "autopsy": "Deleting n = l.length lets the drop count miss the seam; dropping one item from [1] destroys m.",
            "intuition": "A misplaced cut eats part of the suffix.",
        },
    ),
    pair(
        "take-saturation",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["l.length ≤ n"],
        0,
        "l.take n = l",
        "by intro α l n h; exact List.take_of_length_le h",
        {"l": "[0]", "n": "0"},
        {
            "reasoning": "If n is at least l.length, all of l fits in the first n positions, so taking n returns l.",
            "method": "Apply List.take_of_length_le directly to l.length ≤ n.",
            "autopsy": "The bound ensures take does not truncate; the core saturation lemma handles the finite list without induction.",
            "intuition": "Asking for more items than exist returns everything.",
        },
        {
            "reasoning": "At l = [0], n = 0, l.take 0 is [] rather than [0].",
            "method": "Instantiate at Nat, [0], 0 and decide rejects [] = [0].",
            "autopsy": "Removing l.length ≤ n allows n to be smaller than the list length, so take truncates and the equality fails.",
            "intuition": "A short take cannot recover a longer list.",
        },
    ),
    pair(
        "take-length",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["n ≤ l.length"],
        0,
        "(l.take n).length = n",
        "by intro α l n h; rw [List.length_take, Nat.min_eq_left h]",
        {"l": "[]", "n": "1"},
        {
            "reasoning": "If n does not exceed l's length, taking n items yields exactly n items.",
            "method": "Rewrite with List.length_take and simplify min n l.length using Nat.min_eq_left h.",
            "autopsy": "The bound makes n the smaller argument of min, so the minimum collapses to n.",
            "intuition": "Below the list's size, take returns the full quota.",
        },
        {
            "reasoning": "At l = [], n = 1, the take has length 0, contradicting length 1.",
            "method": "Instantiate at Nat, [], 1 and decide reject the length equality.",
            "autopsy": "Without n ≤ l.length, take is capped by the shorter list, so its length cannot always reach n.",
            "intuition": "You cannot take more entries than the list holds.",
        },
    ),
    pair(
        "take-zero",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["n = 0"],
        0,
        "l.take n = []",
        "by intro α l n h; rw [h]; rfl",
        {"l": "[0]", "n": "1"},
        {
            "reasoning": "When n = 0, taking zero items always returns the empty list.",
            "method": "Substitute n = 0 and close by rfl.",
            "autopsy": "The hypothesis fixes the count at zero, so the definition reduces take 0 l to [] immediately.",
            "intuition": "Taking none gives nothing.",
        },
        {
            "reasoning": "With l = [0], n = 1, l.take 1 is [0], not [].",
            "method": "Specialize to Nat, [0], 1; decide refutes the empty equality.",
            "autopsy": "Deleting n = 0 frees the count to be positive, and taking one item from [0] produces a nonempty list.",
            "intuition": "One taken item is not an empty result.",
        },
    ),
    pair(
        "take-take",
        [("α", "Type"), ("l", "List α"), ("n", "Nat"), ("k", "Nat")],
        ["k ≤ n"],
        0,
        "(l.take n).take k = l.take k",
        "by intro α l n k h; rw [List.take_take, Nat.min_eq_left h]",
        {"l": "[0]", "n": "0", "k": "1"},
        {
            "reasoning": "When k ≤ n, taking the first k items of an already truncated prefix of length n equals taking the first k items of the original list.",
            "method": "Rewrite with List.take_take and collapse min k n to k using Nat.min_eq_left h.",
            "autopsy": "The inequality makes the inner truncation irrelevant: k is the smaller bound in the minimum.",
            "intuition": "The first k of the first n is simply the first k when k fits inside n.",
        },
        {
            "reasoning": "At l = [0], n = 0, k = 1, the left side is ([0].take 0).take 1 = [], but the right side is [0].",
            "method": "Instantiate at Nat, [0], 0, 1 and decide disposes of the unequal lists.",
            "autopsy": "Without k ≤ n, the outer take can ask for more elements than the inner take kept, so the two results differ.",
            "intuition": "Looking past a truncated prefix misses items.",
        },
    ),
    pair(
        "take-nil-nonempty",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["l ≠ []", "l.take n = []"],
        0,
        "n = 0",
        "by intro α l n hne hnil; exact (List.take_eq_nil_iff.mp hnil).resolve_right hne",
        {"l": "[]", "n": "1"},
        {
            "reasoning": "If l is nonempty and l.take n is empty, then n must be zero; a positive take from a nonempty list is nonempty.",
            "method": "Extract n = 0 ∨ l = [] from List.take_eq_nil_iff and resolve away l = [] using l ≠ [].",
            "autopsy": "The nonempty premise eliminates the list-empty branch of the take-empty characterization, leaving n = 0.",
            "intuition": "A nonempty list can vanish under take only because the quota is zero.",
        },
        {
            "reasoning": "Take l = [], n = 1: l.take n = [] is true, but n = 0 is false.",
            "method": "Instantiate the residual implication at Nat, [], 1 and decide checks the premise true and conclusion false.",
            "autopsy": "Deleting l ≠ [] permits the empty-list branch of take_eq_nil_iff, so a positive n can still have an empty take.",
            "intuition": "An empty source excuses any positive take count.",
        },
    ),
    pair(
        "take-self-bound",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["l.take n = l"],
        0,
        "l.length ≤ n",
        "by intro α l n h; have hle := List.length_take_le n l; rwa [h] at hle",
        {"l": "[0]", "n": "0"},
        {
            "reasoning": "If taking n items returns the whole list l, then l's length cannot exceed n; otherwise the take would be shorter.",
            "method": "Combine the length of l.take n = l with List.length_take_le n l to derive l.length ≤ n.",
            "autopsy": "Substituting l for l.take n in the universal take-length bound transfers the bound directly to l.",
            "intuition": "Keeping the whole list proves the requested prefix was long enough.",
        },
        {
            "reasoning": "At l = [0], n = 0, the length condition becomes 1 ≤ 0, which is false.",
            "method": "Instantiate at Nat, [0], 0 and decide refutes 1 ≤ 0.",
            "autopsy": "Without l.take n = l there is no link forcing n to cover the list, so a zero quota contradicts the bound on a singleton.",
            "intuition": "A shorter quota cannot contain the whole list.",
        },
    ),
    pair(
        "take-length-mono",
        [("α", "Type"), ("l", "List α"), ("n", "Nat"), ("m", "Nat")],
        ["n ≤ m"],
        0,
        "(l.take n).length ≤ (l.take m).length",
        "by intro α l n m h; rw [List.length_take, List.length_take]; omega",
        {"l": "[0, 1]", "n": "2", "m": "0"},
        {
            "reasoning": "If n ≤ m, the length of l.take n is at most the length of l.take m because both counts are minima with l.length.",
            "method": "Rewrite both sides with List.length_take and close the resulting min inequality by omega.",
            "autopsy": "Monotonicity of min in its first argument preserves n ≤ m even after sharing the same length bound.",
            "intuition": "A larger take quota never shortens the result.",
        },
        {
            "reasoning": "At l = [0, 1], n = 2, m = 0, the left length is 2 and the right length is 0, so 2 ≤ 0 fails.",
            "method": "Test Nat, [0, 1], 2, 0 and decide rejects the length inequality.",
            "autopsy": "Deleting n ≤ m allows n to exceed m, so a bigger take overtakes the smaller one and reverses the length comparison.",
            "intuition": "Bigger quotas can produce longer prefixes.",
        },
    ),
    pair(
        "take-strict-length",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["n < l.length"],
        0,
        "(l.take n).length < l.length",
        "by intro α l n h; rw [List.length_take, Nat.min_eq_left (Nat.le_of_lt h)]; exact h",
        {"l": "[]", "n": "0"},
        {
            "reasoning": "When n is strictly less than l.length, taking n items yields a list of length exactly n, which is strictly shorter than l.",
            "method": "Rewrite with List.length_take, collapse min n l.length to n via Nat.min_eq_left, and reuse h.",
            "autopsy": "The strict inequality supplies the non-strict side for min and keeps n below l.length in the final comparison.",
            "intuition": "A partial take is strictly shorter than the full list.",
        },
        {
            "reasoning": "At l = [], n = 0, the take length is 0 and the original length is 0, so 0 < 0 fails.",
            "method": "Instantiate at Nat, [], 0 and decide refutes 0 < 0.",
            "autopsy": "Without n < l.length, the take can cover the entire list, removing the strict drop in length.",
            "intuition": "Taking everything is not strictly shorter.",
        },
    ),
    pair(
        "drop-saturation",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["l.length ≤ n"],
        0,
        "l.drop n = []",
        "by intro α l n h; exact List.drop_of_length_le h",
        {"l": "[0]", "n": "0"},
        {
            "reasoning": "If n is at least l.length, dropping n items empties the list.",
            "method": "Apply List.drop_of_length_le to l.length ≤ n.",
            "autopsy": "Once the drop count reaches the list's size, the core saturation lemma returns nil directly.",
            "intuition": "Skipping past the end leaves nothing.",
        },
        {
            "reasoning": "At l = [0], n = 0, dropping 0 preserves [0], not [].",
            "method": "Instantiate at Nat, [0], 0 and decide rejects [0] = [].",
            "autopsy": "Deleting l.length ≤ n allows dropping too few items, leaving a nonempty remainder.",
            "intuition": "A zero drop does not erase a singleton.",
        },
    ),
    pair(
        "drop-length-split",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["n ≤ l.length"],
        0,
        "l.length = n + (l.drop n).length",
        "by intro α l n h; rw [List.length_drop, Nat.add_sub_of_le h]",
        {"l": "[0]", "n": "2"},
        {
            "reasoning": "If n ≤ l.length, the length of l is n plus the length of l.drop n, because the dropped prefix has length n.",
            "method": "Rewrite the drop length using List.length_drop and cancel subtraction with Nat.add_sub_of_le h.",
            "autopsy": "The bound ensures Nat subtraction l.length - n is exact, so adding n back restores l.length.",
            "intuition": "Dropped prefix plus remaining suffix makes the whole length.",
        },
        {
            "reasoning": "At l = [0], n = 2, the right side is 2 + 0 = 2 while the left length is 1.",
            "method": "Test Nat, [0], 2 and decide rejects 1 = 2 + 0.",
            "autopsy": "Without n ≤ l.length, subtraction truncates at zero, so n + (l.length - n) overshoots l.length.",
            "intuition": "Over-dropping breaks the length accounting.",
        },
    ),
    pair(
        "drop-zero",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["n = 0"],
        0,
        "l.drop n = l",
        "by intro α l n h; rw [h]; rfl",
        {"l": "[0]", "n": "1"},
        {
            "reasoning": "When n = 0, dropping zero items returns l unchanged.",
            "method": "Substitute n = 0 and finish with rfl.",
            "autopsy": "The zero count is definitionally neutral for drop, so no further list reasoning is required.",
            "intuition": "Skipping nothing keeps everything.",
        },
        {
            "reasoning": "At l = [0], n = 1, dropping one item yields [], not [0].",
            "method": "Instantiate at Nat, [0], 1 and decide refutes [] = [0].",
            "autopsy": "Without n = 0, a positive drop removes a prefix and changes the list.",
            "intuition": "Skipping one item changes a singleton.",
        },
    ),
    pair(
        "drop-length-mono",
        [("α", "Type"), ("l", "List α"), ("n", "Nat"), ("m", "Nat")],
        ["n ≤ m"],
        0,
        "(l.drop m).length ≤ (l.drop n).length",
        "by intro α l n m h; rw [List.length_drop, List.length_drop]; omega",
        {"l": "[0, 1]", "n": "2", "m": "0"},
        {
            "reasoning": "If n ≤ m, dropping m items leaves no more elements than dropping n items, since the suffix after m is contained in the suffix after n.",
            "method": "Rewrite both lengths with List.length_drop and let omega handle the subtractions under n ≤ m.",
            "autopsy": "The order n ≤ m is preserved by subtraction from l.length, giving the reversed length inequality.",
            "intuition": "Dropping more can only leave less.",
        },
        {
            "reasoning": "At l = [0, 1], n = 2, m = 0, the left side has length 2 while the right side has length 0, so 2 ≤ 0 fails.",
            "method": "Specialize to Nat, [0, 1], 2, 0 and decide rejects the comparison.",
            "autopsy": "Deleting n ≤ m allows m to be smaller than n, so l.drop m is actually larger than l.drop n.",
            "intuition": "When the drop counts are unordered, the remaining lengths can flip.",
        },
    ),
    pair(
        "drop-self-nonempty",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["l ≠ []", "l.drop n = l"],
        0,
        "n = 0",
        "by intro α l n hne heq; have hlen := congrArg List.length heq; rw [List.length_drop] at hlen; have hpos : 0 < l.length := List.length_pos_iff.mpr hne; omega",
        {"l": "[]", "n": "1"},
        {
            "reasoning": "On a nonempty list, l.drop n = l forces n = 0, since a positive drop strictly shortens a nonempty list.",
            "method": "Take lengths of the equality, rewrite by List.length_drop, note 0 < l.length from nonemptiness, and finish with omega.",
            "autopsy": "The nonempty hypothesis makes l.length positive, preventing the truncation equation l.length - n = l.length from being satisfied by an empty list.",
            "intuition": "Only dropping nothing leaves a nonempty list intact.",
        },
        {
            "reasoning": "At l = [], n = 1, l.drop 1 = [] equals l, yet 1 = 0 is false.",
            "method": "Instantiate at Nat, [], 1; decide confirms [] = [] and refutes 1 = 0.",
            "autopsy": "Deleting l ≠ [] lets the empty list satisfy drop n l = l for every n, breaking the conclusion n = 0.",
            "intuition": "An empty list is unchanged no matter how much you drop.",
        },
    ),
    pair(
        "drop-nil-bound",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["l.drop n = []"],
        0,
        "l.length ≤ n ∧ l.take n = l",
        "by intro α l n h; have hle := List.drop_eq_nil_iff.mp h; exact ⟨hle, List.take_of_length_le hle⟩",
        {"l": "[0]", "n": "0"},
        {
            "reasoning": "If dropping n items empties l, then n covers l.length, so taking n items must return all of l.",
            "method": "Read l.length ≤ n from List.drop_eq_nil_iff, then apply List.take_of_length_le to saturate the take.",
            "autopsy": "The empty-drop bound both states the length inequality and feeds the saturation lemma for take.",
            "intuition": "Skipping the whole list means taking enough items to keep it all.",
        },
        {
            "reasoning": "At l = [0], n = 0, the first conjunct 1 ≤ 0 is false and the second also fails because take 0 gives [].",
            "method": "Test Nat, [0], 0 and let decide reject 1 ≤ 0 ∧ [0].take 0 = [0].",
            "autopsy": "Without l.drop n = [] nothing forces n to cover l, so both the length bound and full take fail on [0].",
            "intuition": "A remaining item shows the skip was too short and the take too small.",
        },
    ),
    pair(
        "drop-comp-sub",
        [("α", "Type"), ("l", "List α"), ("k", "Nat"), ("n", "Nat")],
        ["k ≤ n"],
        0,
        "(l.drop k).drop (n - k) = l.drop n",
        "by intro α l k n h; rw [List.drop_drop, Nat.add_sub_of_le h]",
        {"l": "[0, 1]", "k": "2", "n": "0"},
        {
            "reasoning": "If k ≤ n, dropping k items and then n - k more is the same as dropping n items at once.",
            "method": "Rewrite with List.drop_drop and replace k + (n - k) by n using Nat.add_sub_of_le h.",
            "autopsy": "The inequality k ≤ n makes the subtraction n - k exact, so the two drop counts add to n.",
            "intuition": "Two consecutive skips total one larger skip.",
        },
        {
            "reasoning": "At l = [0, 1], k = 2, n = 0, the left side drops everything but the right side leaves [0, 1].",
            "method": "Instantiate at Nat, [0, 1], 2, 0 and let decide evaluate both nested drops.",
            "autopsy": "Deleting k ≤ n permits n - k to truncate to 0 while k already exceeds the list length, so the composed drop is over-aggressive.",
            "intuition": "Subtracting a larger count from a smaller one loses information.",
        },
    ),
    pair(
        "drop-injective-bounded",
        [("α", "Type"), ("l", "List α"), ("n", "Nat"), ("m", "Nat")],
        ["n ≤ l.length", "m ≤ l.length", "l.drop n = l.drop m"],
        0,
        "n = m",
        "by intro α l n m hn hm heq; have hlen := congrArg List.length heq; rw [List.length_drop, List.length_drop] at hlen; omega",
        {"l": "[0]", "n": "2", "m": "1"},
        {
            "reasoning": "Within the list's valid drop range n, m ≤ l.length, equal suffixes l.drop n and l.drop m force n = m.",
            "method": "Apply congrArg List.length to the drop equality, rewrite both length_drop equations, and solve with omega using both bounds.",
            "autopsy": "The two bounds keep Nat subtraction exact, so equal remaining lengths translate into n = m.",
            "intuition": "In-range suffixes identify how many items were skipped.",
        },
        {
            "reasoning": "Take l = [0], n = 2, m = 1: both drops are [], and 1 ≤ 1, but 2 = 1 is false.",
            "method": "Instantiate at Nat, [0], 2, 1; decide verifies m ≤ l.length and the equal drops while refuting n = m.",
            "autopsy": "Deleting n ≤ l.length lets n run past the end where all large n behave like n = length, destroying injectivity against the valid m = 1.",
            "intuition": "Past the end, every excessive drop looks the same.",
        },
    ),
    pair(
        "drop-positive-length",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["n < l.length"],
        0,
        "0 < (l.drop n).length",
        "by intro α l n h; rw [List.length_drop]; omega",
        {"l": "[]", "n": "0"},
        {
            "reasoning": "Dropping fewer than l.length items leaves a nonempty suffix, so its length is positive.",
            "method": "Rewrite the goal using List.length_drop and solve the subtraction inequality with omega.",
            "autopsy": "The strict bound n < l.length guarantees a positive natural difference after dropping n.",
            "intuition": "Leaving at least one item means the suffix has positive size.",
        },
        {
            "reasoning": "At l = [], n = 0, the dropped list has length 0, so 0 < 0 is false.",
            "method": "Specialize to Nat, [], 0 and decide refutes the strict positivity.",
            "autopsy": "Deleting n < l.length permits dropping the whole empty list, where no items remain to contribute length.",
            "intuition": "An empty list leaves no positive remainder.",
        },
    ),
    pair(
        "drop-empty-stable",
        [("α", "Type"), ("l", "List α"), ("n", "Nat"), ("k", "Nat")],
        ["l.drop n = []"],
        0,
        "l.drop (n + k) = []",
        "by intro α l n k h; rw [List.drop_eq_nil_iff] at h ⊢; omega",
        {"l": "[0]", "n": "0", "k": "0"},
        {
            "reasoning": "If dropping n items already empties l, then dropping n + k items also leaves [].",
            "method": "Convert the hypothesis and goal via List.drop_eq_nil_iff, then finish l.length ≤ n + k with omega.",
            "autopsy": "The empty-drop characterization turns the statement into a monotonicity fact about the bound on l.length.",
            "intuition": "Once the list is gone, skipping further still leaves nothing.",
        },
        {
            "reasoning": "At l = [0], n = 0, k = 0, dropping 0 leaves [0], not [].",
            "method": "Instantiate at Nat, [0], 0, 0 and decide rejects [0] = [].",
            "autopsy": "Without l.drop n = [] there is no prior emptying, and a zero extra drop on [0] preserves the element.",
            "intuition": "Nothing guarantees emptiness before the extra skip.",
        },
    ),
    pair(
        "length-zero-nil",
        [("α", "Type"), ("l", "List α")],
        ["l.length = 0"],
        0,
        "l = []",
        "by intro α l h; exact List.eq_nil_of_length_eq_zero h",
        {"l": "[0]"},
        {
            "reasoning": "A list whose length is zero has no elements, so it is the empty list.",
            "method": "Apply List.eq_nil_of_length_eq_zero to the length hypothesis.",
            "autopsy": "The length-zero condition leaves no room for a cons cell, and the core lemma extracts l = [] directly.",
            "intuition": "Zero size means nothing is there.",
        },
        {
            "reasoning": "At l = [0], the conclusion [0] = [] is false.",
            "method": "Specialize to Nat and [0], then decide rejects the equality.",
            "autopsy": "Deleting l.length = 0 leaves the length unconstrained, so a singleton contradicts the asserted emptiness.",
            "intuition": "Nonempty lists need not be empty.",
        },
    ),
    pair(
        "append-length-zero",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["(l ++ m).length = 0"],
        0,
        "l.length = 0 ∧ m.length = 0",
        "by intro α l m h; simp only [List.length_append] at h; exact ⟨by omega, by omega⟩",
        {"l": "[0]", "m": "[]"},
        {
            "reasoning": "If the concatenated list l ++ m has length zero, both summand lengths must be zero because lengths add.",
            "method": "Expand the hypothesis with List.length_append and split l.length + m.length = 0 using omega.",
            "autopsy": "The length equation l.length + m.length = 0 forces both nonnegative summands to vanish, producing the two zero-length facts.",
            "intuition": "A zero-length concatenation gives zero size to both sides.",
        },
        {
            "reasoning": "At l = [0] and m = [], the first conjunct says 1 = 0, which fails.",
            "method": "Test Nat, [0], [] and decide rejects the length conjunction 1 = 0 ∧ 0 = 0.",
            "autopsy": "Deleting (l ++ m).length = 0 allows l to carry an element, so l.length need not vanish.",
            "intuition": "One nonempty piece gives positive length.",
        },
    ),
    pair(
        "append-length-cancel",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["(l ++ m).length = l.length"],
        0,
        "m.length = 0",
        "by intro α l m h; simp only [List.length_append] at h; omega",
        {"l": "[]", "m": "[0]"},
        {
            "reasoning": "If appending m to l does not change the total length, then m contributes zero length.",
            "method": "Rewrite List.length_append in the hypothesis and derive m.length = 0 with omega.",
            "autopsy": "The equation l.length + m.length = l.length cancels l.length and leaves m.length equal to zero.",
            "intuition": "A suffix invisible to length must have size zero.",
        },
        {
            "reasoning": "At l = [] and m = [0], the conclusion becomes 1 = 0, which is false.",
            "method": "Instantiate at Nat, [], [0] and decide refutes m.length = 0.",
            "autopsy": "Without the equal-length equation a singleton suffix still contributes length one, so zero length is not forced.",
            "intuition": "Length cancellation needs the length equation.",
        },
    ),
    pair(
        "append-nil-length",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["m = []"],
        0,
        "(l ++ m).length = l.length",
        "by intro α l m h; rw [h, List.append_nil]",
        {"l": "[]", "m": "[0]"},
        {
            "reasoning": "When m is empty, appending it to l adds no length, so (l ++ m).length = l.length.",
            "method": "Substitute m = [] and simplify with List.append_nil.",
            "autopsy": "The empty-summand equation reduces the concatenation to l before lengths are compared.",
            "intuition": "Appending an empty list adds zero entries.",
        },
        {
            "reasoning": "At l = [] and m = [0], (l ++ m).length is 1 while l.length is 0.",
            "method": "Specialize to Nat, [], [0]; decide rejects 1 = 0.",
            "autopsy": "Deleting m = [] allows a nonempty m to increase the length of the concatenation.",
            "intuition": "A nonempty suffix contributes length.",
        },
    ),
    pair(
        "length-drop-split",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["l.length ≤ m.length"],
        0,
        "l.length + (m.drop l.length).length = m.length",
        "by intro α l m h; rw [List.length_drop, Nat.add_sub_of_le h]",
        {"l": "[0, 1]", "m": "[]"},
        {
            "reasoning": "If l.length ≤ m.length, the length of l plus the length of m after dropping l.length entries equals m.length.",
            "method": "Rewrite (m.drop l.length).length using List.length_drop and close with Nat.add_sub_of_le h.",
            "autopsy": "The bound makes the subtraction m.length - l.length exact, so adding l.length recovers m.length.",
            "intuition": "Dropping a prefix as long as l splits m's length exactly.",
        },
        {
            "reasoning": "At l = [0, 1] and m = [], the left side is 2 + 0 = 2 while m.length is 0.",
            "method": "Instantiate at Nat, [0, 1], [] and decide rejects 2 = 0.",
            "autopsy": "Without l.length ≤ m.length, the drop count exceeds m's length, subtraction truncates to zero, and the accounting overshoots.",
            "intuition": "A prefix longer than the whole list cannot be accounted for.",
        },
    ),
    pair(
        "append-length-subst",
        [("α", "Type"), ("l", "List α"), ("m", "List α"), ("n", "Nat")],
        ["l.length = n"],
        0,
        "(l ++ m).length = n + m.length",
        "by intro α l m n h; rw [List.length_append, h]",
        {"l": "[]", "m": "[0]", "n": "5"},
        {
            "reasoning": "If l.length = n, then appending m produces length n + m.length by substitution into length_append.",
            "method": "Rewrite (l ++ m).length with List.length_append, then substitute l.length = n.",
            "autopsy": "The hypothesis replaces l.length by n in the additivity identity, so the arithmetic side matches exactly.",
            "intuition": "Relabeling the left length relabels the total.",
        },
        {
            "reasoning": "At l = [], m = [0], n = 5, the left length is 1 while the right side is 6.",
            "method": "Test Nat, [], [0], 5 and decide rejects 1 = 6.",
            "autopsy": "Deleting l.length = n disconnects n from l, so an arbitrary n = 5 makes n + m.length differ from (l ++ m).length.",
            "intuition": "An unrelated label gives the wrong total.",
        },
    ),
    pair(
        "reverse-length-eq",
        [("α", "Type"), ("l", "List α"), ("m", "List α")],
        ["l.length = m.length"],
        0,
        "l.reverse.length = m.reverse.length",
        "by intro α l m h; rw [List.length_reverse, List.length_reverse, h]",
        {"l": "[]", "m": "[0]"},
        {
            "reasoning": "If l and m have equal lengths, their reversals also have equal lengths because reverse preserves length.",
            "method": "Rewrite both sides with List.length_reverse and then apply the hypothesis l.length = m.length.",
            "autopsy": "The premise aligns the original lengths after both reverse-length rewrites strip the reversals.",
            "intuition": "Equal-sized lists keep equal sizes when mirrored.",
        },
        {
            "reasoning": "At l = [] and m = [0], the reversed lengths are 0 and 1, so equality fails.",
            "method": "Specialize to Nat, [], [0] and decide rejects the reversed length equality.",
            "autopsy": "Without l.length = m.length the lists may have different sizes, and reversal cannot change that discrepancy.",
            "intuition": "Different sizes stay different under reversal.",
        },
    ),
    pair(
        "take-succ-positive-length",
        [("α", "Type"), ("l", "List α"), ("n", "Nat")],
        ["n < l.length"],
        0,
        "0 < (l.take (n + 1)).length",
        "by intro α l n h; rw [List.length_take, Nat.min_eq_left (Nat.succ_le_of_lt h)]; omega",
        {"l": "[]", "n": "0"},
        {
            "reasoning": "If n < l.length, then taking n + 1 items yields a nonempty list of positive length because n + 1 ≤ l.length.",
            "method": "Rewrite with List.length_take, set min (n + 1) l.length to n + 1 via Nat.min_eq_left (Nat.succ_le_of_lt h), and finish with omega.",
            "autopsy": "The strict bound gives room for one more item, making the minimum equal the positive count n + 1.",
            "intuition": "Having more elements than a take count ensures at least one is kept.",
        },
        {
            "reasoning": "At l = [], n = 0, taking 1 item gives length 0, so positivity fails.",
            "method": "Evaluate the claim at Nat, [], and 0; decide reduces 0 < ([].take 1).length to False.",
            "autopsy": "Deleting n < l.length lets the take count exceed the empty list's length, so the result remains empty.",
            "intuition": "You cannot take a positive item from nothing.",
        },
    ),
    pair(
        "mem-cons-ne",
        [("α", "Type"), ("x", "α"), ("y", "α"), ("l", "List α")],
        ["x ≠ y", "x ∈ y :: l"],
        0,
        "x ∈ l",
        "by intro α x y l hne hmem; rw [List.mem_cons] at hmem; exact hmem.resolve_left hne",
        {"x": "0", "y": "0", "l": "[]"},
        {
            "reasoning": "If x is in y :: l and x differs from y, the membership must come from the tail l.",
            "method": "Rewrite the membership with List.mem_cons and resolve x = y ∨ x ∈ l using x ≠ y.",
            "autopsy": "The disequality eliminates the head case, leaving only the tail membership branch.",
            "intuition": "A non-head element of a cons list lives in the tail.",
        },
        {
            "reasoning": "At x = 0, y = 0, l = [], 0 ∈ 0 :: [] is true, but 0 ∈ [] is false.",
            "method": "Instantiate at Nat, 0, 0, []; decide verifies membership in [0] and refutes membership in [].",
            "autopsy": "Deleting x ≠ y permits x to equal the head, so membership can come from y instead of l.",
            "intuition": "An element matching the head need not appear in the tail.",
        },
    ),
    pair(
        "mem-empty",
        [("α", "Type"), ("x", "α"), ("l", "List α")],
        ["l = []"],
        0,
        "x ∉ l",
        "by intro α x l h; rw [h]; simp",
        {"x": "0", "l": "[0]"},
        {
            "reasoning": "If l is empty, no x can be a member of l.",
            "method": "Rewrite l to [] in the goal and simplify the empty membership.",
            "autopsy": "The equality identifies l with nil, and the membership proposition reduces to False.",
            "intuition": "The empty list contains nothing.",
        },
        {
            "reasoning": "At x = 0 and l = [0], the conclusion 0 ∉ [0] is false because 0 is the sole element.",
            "method": "Test Nat, 0, [0] and decide refutes the nonmembership.",
            "autopsy": "Deleting l = [] allows a singleton list containing x, directly contradicting nonmembership.",
            "intuition": "A list containing x refutes x's absence.",
        },
    ),
    pair(
        "mem-take-bound",
        [("α", "Type"), ("x", "α"), ("l", "List α"), ("n", "Nat")],
        ["l.length ≤ n", "x ∈ l"],
        0,
        "x ∈ l.take n",
        "by intro α x l n hlen hmem; rw [List.take_of_length_le hlen]; exact hmem",
        {"x": "1", "l": "[0, 1]", "n": "1"},
        {
            "reasoning": "If n is at least l.length, l.take n = l, so any member of l is a member of l.take n.",
            "method": "Rewrite the goal's l.take n to l using List.take_of_length_le with the length bound, then reuse x ∈ l.",
            "autopsy": "The bound makes take return all of l, transferring membership without changing the element.",
            "intuition": "A full take contains everything from the original.",
        },
        {
            "reasoning": "At x = 1, l = [0, 1], n = 1, we have 1 ∈ l but 1 ∉ l.take 1 = [0].",
            "method": "Instantiate at Nat, 1, [0, 1], 1; decide confirms 1 ∈ [0, 1] and refutes 1 ∈ [0].",
            "autopsy": "Deleting l.length ≤ n allows the take to be a proper prefix that misses the member 1.",
            "intuition": "A partial take can leave elements behind.",
        },
    ),
    pair(
        "mem-take-drop",
        [("α", "Type"), ("x", "α"), ("l", "List α"), ("n", "Nat")],
        ["x ∈ l", "x ∉ l.take n"],
        0,
        "x ∈ l.drop n",
        "by intro α x l n hmem hnot; have hsplit : x ∈ l.take n ++ l.drop n := (by rw [List.take_append_drop]; exact hmem); rw [List.mem_append] at hsplit; exact hsplit.resolve_left hnot",
        {"x": "0", "l": "[]", "n": "0"},
        {
            "reasoning": "If x is in l but not in the prefix l.take n, then by the take/drop split x must be in the suffix l.drop n.",
            "method": "Split l as l.take n ++ l.drop n via List.take_append_drop, rewrite membership with List.mem_append, and resolve the take branch with x ∉ l.take n.",
            "autopsy": "The split representation covers all of l, and excluding the take side pushes x into the drop side.",
            "intuition": "Anything skipped by the taken prefix lies in the remaining suffix.",
        },
        {
            "reasoning": "At x = 0, l = [], n = 0, 0 ∉ [].take 0 holds, but 0 ∈ [].drop 0 is false.",
            "method": "Instantiate at Nat, 0, [], 0; decide verifies the nonmembership premise and refutes the drop membership.",
            "autopsy": "Deleting x ∈ l removes the reason the element must be somewhere in the split; the empty list satisfies nonmembership on the take side yet contains nothing in the drop side.",
            "intuition": "Not being in the prefix does not create an element in the suffix.",
        },
    ),
    pair(
        "mem-cons-of-eq",
        [("α", "Type"), ("x", "α"), ("y", "α"), ("l", "List α")],
        ["x = y"],
        0,
        "x ∈ y :: l",
        "by intro α x y l h; rw [h]; simp",
        {"x": "0", "y": "1", "l": "[]"},
        {
            "reasoning": "If x equals y, then x is a member of y :: l by being the head element.",
            "method": "Substitute x = y and simplify membership in y :: l.",
            "autopsy": "Rewriting x to y turns the goal into immediate membership of the head, closed by simp.",
            "intuition": "An element equal to the head belongs to the cons list.",
        },
        {
            "reasoning": "At x = 0, y = 1, l = [], the conclusion 0 ∈ 1 :: [] is false.",
            "method": "Instantiate at Nat, 0, 1, [] and decide rejects membership in [1].",
            "autopsy": "Deleting x = y allows x to differ from the head, so membership in y :: l is not guaranteed.",
            "intuition": "An unrelated value need not appear in the list.",
        },
    ),
    pair(
        "mem-append-decomp",
        [("α", "Type"), ("x", "α"), ("l", "List α"), ("a", "List α"), ("b", "List α")],
        ["l = a ++ b", "x ∈ l"],
        0,
        "x ∈ a ∨ x ∈ b",
        "by intro α x l a b hl hx; rw [hl] at hx; exact List.mem_append.mp hx",
        {"x": "0", "l": "[0]", "a": "[]", "b": "[]"},
        {
            "reasoning": "If l is decomposed as a ++ b and x is in l, then x lies in a or in b.",
            "method": "Rewrite x ∈ l by l = a ++ b and apply the forward direction of List.mem_append.",
            "autopsy": "The decomposition lets List.mem_append translate membership in the whole list into a disjunction over the two parts.",
            "intuition": "An item in a concatenation comes from one of its halves.",
        },
        {
            "reasoning": "At x = 0, l = [0], a = [], b = [], x ∈ l holds but 0 ∈ [] ∨ 0 ∈ [] is false.",
            "method": "Specialize to Nat, 0, [0], [], []; decide verifies 0 ∈ [0] and refutes both empty memberships.",
            "autopsy": "Deleting l = a ++ b disconnects l from a and b, so l can contain x while the two alleged parts are empty.",
            "intuition": "Knowing x is in l says nothing about unrelated a and b.",
        },
    ),
    pair(
        "mem-drop-contrapositive",
        [("α", "Type"), ("x", "α"), ("l", "List α"), ("n", "Nat")],
        ["x ∉ l"],
        0,
        "x ∉ l.drop n",
        "by intro α x l n hnot hmem; exact hnot (List.mem_of_mem_drop hmem)",
        {"x": "0", "l": "[0]", "n": "0"},
        {
            "reasoning": "If x is not in l, then x cannot be in l.drop n because every element of a drop is an element of the original list.",
            "method": "Assume x ∈ l.drop n and contradict x ∉ l using List.mem_of_mem_drop.",
            "autopsy": "The subset property of drop maps any hypothetical membership in the dropped suffix back into l, closing the contradiction.",
            "intuition": "Removing a prefix cannot introduce new elements.",
        },
        {
            "reasoning": "At x = 0, l = [0], n = 0, the conclusion 0 ∉ [0].drop 0 reduces to 0 ∉ [0], which is false.",
            "method": "Instantiate at Nat, 0, [0], 0 and decide refutes the nonmembership after evaluation.",
            "autopsy": "Deleting x ∉ l leaves no exclusion; the singleton l contains 0 and drop 0 retains it.",
            "intuition": "Without an absence premise, the original list may contain x.",
        },
    ),
]


def render_target(binders, hyps, conc):
    bs = " ".join(f"({name} : {typ})" for name, typ in binders)
    if hyps:
        return f"∀ {bs}, " + " → ".join(hyps + [conc])
    return f"∀ {bs}, {conc}"


def substitute(text, witness):
    for key, value in witness.items():
        pattern = r"(?<![A-Za-z0-9_])" + re.escape(key) + r"(?![A-Za-z0-9_])"
        text = re.sub(pattern, value, text)
    return text


def make_broken_proof(item):
    remaining = [h for i, h in enumerate(item["hyps"]) if i != item["drop"]]
    args = [item["witness"][name] for name, _ in item["binders"] if name != "α"]
    application = " ".join(["h", "Nat"] + args)
    if remaining:
        application += "".join(" (by decide)" for _ in remaining)
    concrete_conclusion = substitute(item["conc"], item["witness"])
    return (
        f"by intro h; have hc := {application}; "
        f"exact (by decide : ¬ ({concrete_conclusion})) hc"
    )


claims = []
for item in pairs:
    base = item["base"]
    proven_target = render_target(item["binders"], item["hyps"], item["conc"])
    remaining = [h for i, h in enumerate(item["hyps"]) if i != item["drop"]]
    broken_target = render_target(item["binders"], remaining, item["conc"])
    claims.append(
        {
            "id": base + "-proven",
            "target": proven_target,
            "verdict": "PROVEN",
            "proof": item["proof"],
            "reasoning": item["proven"]["reasoning"],
            "method": item["proven"]["method"],
            "autopsy": item["proven"]["autopsy"],
            "intuition": item["proven"]["intuition"],
        }
    )
    claims.append(
        {
            "id": base + "-deleted",
            "target": broken_target,
            "verdict": "BROKEN",
            "proof": make_broken_proof(item),
            "reasoning": item["broken"]["reasoning"],
            "method": item["broken"]["method"],
            "autopsy": item["broken"]["autopsy"],
            "intuition": item["broken"]["intuition"],
        }
    )


required = ("id", "target", "verdict", "proof", "reasoning", "method", "autopsy", "intuition")
assert len(claims) == 100
assert len({c["id"] for c in claims}) == len(claims)
assert len({c["target"] for c in claims}) == len(claims)
assert all(tuple(c) == required for c in claims)
assert all(c["verdict"] in {"PROVEN", "BROKEN"} for c in claims)
for field in ("reasoning", "method", "autopsy", "intuition"):
    values = [c[field] for c in claims]
    assert len(values) == len(set(values)), f"duplicate {field}"
    assert all(isinstance(v, str) and v.strip() for v in values)
for c in claims:
    assert not re.search(r"\b(import|theorem|lemma|def|axiom|sorry|admit|example|unsafe|native_decide)\b", c["proof"])

# Compile every claim as a standalone Lean 4.37.1 core term and inspect axioms.
lean_lines = ["set_option linter.unusedVariables false", ""]
for index, claim in enumerate(claims, 1):
    proposition = claim["target"]
    if claim["verdict"] == "BROKEN":
        proposition = f"¬ ({proposition})"
    name = f"check_{index:03d}"
    lean_lines.append(f"theorem {name} : {proposition} := {claim['proof']}")
    lean_lines.append(f"#print axioms {name}")
    lean_lines.append("")

with tempfile.TemporaryDirectory(prefix="listlean-") as tmp:
    path = Path(tmp) / "Check.lean"
    path.write_text("\n".join(lean_lines))
    result = subprocess.run(
        ["lean", "+v4.37.1", str(path)],
        capture_output=True,
        text=True,
        timeout=180,
    )
if result.returncode != 0:
    sys.stderr.write(result.stdout)
    sys.stderr.write(result.stderr)
    raise SystemExit(f"Lean verification failed with exit {result.returncode}")

axiom_lines = [line for line in result.stdout.splitlines() if line.strip()]
assert len(axiom_lines) == len(claims), (len(axiom_lines), len(claims), result.stdout[:500])
allowed = {"propext", "Classical.choice", "Quot.sound"}
for index, (claim, line) in enumerate(zip(claims, axiom_lines), 1):
    name = f"check_{index:03d}"
    assert line.startswith(f"'{name}'"), line
    if "does not depend on any axioms" not in line:
        deps = line.split("[", 1)[1].rsplit("]", 1)[0].strip()
        deps = set() if not deps else {d.strip() for d in deps.split(",")}
        assert deps <= allowed, (claim["id"], line)

with (OUT / "claims.jsonl").open("w", encoding="utf-8") as handle:
    for claim in claims:
        handle.write(json.dumps(claim, ensure_ascii=False) + "\n")

proven = sum(c["verdict"] == "PROVEN" for c in claims)
broken = sum(c["verdict"] == "BROKEN" for c in claims)
print(f"claims={len(claims)} proven={proven} broken={broken}")
