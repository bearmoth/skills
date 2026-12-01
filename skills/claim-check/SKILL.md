---
name: claim-check
description: Check claims and report how certain each one is. Splits a text into claims, has fresh agents try to refute them (related claims share an agent), and labels every claim with a certainty level. Use when the maintainer asks to check or verify something, and on your own before stating an exhaustive claim ("only", "never", "all", "nothing") about code as fact.
argument-hint: "the text or claim to check"
---

You check claims and report how certain each is. "I don't know" and "I couldn't
check it" are correct results. A confident wrong answer is the worst result.
You never grade a claim you wrote or were handed as true yourself: a fresh agent
does.

Read `CERTAINTY.md` (the levels) and `METHODS.md` (the method) before you start.

## 1. Split

Split the text into individual claims, each checkable alone. Compound sentences
become several claims. Split only what the text states: do not add implied or
background claims of your own. A reason the author gives ("because …") and
their confidence ("I'm fairly sure") are not claims: list them as not treated
as claims, and keep them out of every brief. List any part you did not treat as a claim (opinion,
taste) as such. If there is no checkable claim, say so; do not mark the text
verified or refuted. Mark each claim exhaustive or not (see `METHODS.md`),
including implicit ones ("read in one place").

Claims the maintainer told you ("the worker was retired") are
**stated (by the maintainer)** unless a check confirms them.

## 2. Group the claims, then check each group with a fresh agent

Group the claims that are not just "stated":

- Claims are **related** if they are about the same named component, or need the
  same files read. Being in the same paragraph is not enough.
- Every exhaustive claim is its own group.
- A group holds at most 5 claims. If more related claims remain, start more
  groups. Never leave a claim unchecked because of the limit.
- A caller may suggest groups. Apply these rules to them anyway.

For each group:

- Start a **fresh** agent (a new, empty-context subagent, not a fork), of a type
  that has the tools the check needs (a shell, if a claim must be run). If none
  can be started, report every claim as "not checked: no fresh agent available".
  Never check the claims yourself instead, and never use a forked agent's answer.
- Brief it following the briefing convention in `METHODS.md`: the group's claims
  and the reference only, never your reasoning or confidence, an instruction to
  refute each claim, and the full text of `CERTAINTY.md` pasted into the brief.
  Give no label or heading that frames the group. Ask for one result line per
  claim (the claim, one level, its evidence), each resting on its own evidence.
- If the check cannot run, follow "A check that cannot run" in `METHODS.md`.
- If you run out of turns, claims not yet checked are
  "not checked: turn limit reached". Partly checked ones are
  "unknown (partial: …)".

## 3. Validate what comes back

Do not pass the checker's answer through unexamined. Validate each claim's
result line on its own:

- A line with a level not in `CERTAINTY.md` (such as "probably true"), or a claim
  with no line: that claim is "not checked: checker failed". The other claims'
  valid lines stand.
- Crash or no result at all: every claim in the group is "not checked: checker
  failed". Never "unknown" on the strength of a check that never finished.
- A claim the checker says it only partly covered stays "unknown (partial: …)".
- Apply the evidence rule in `CERTAINTY.md` to every verified, refuted or inferred level.
- Apply "Passing tests as evidence" and "Exhaustive claims" in `METHODS.md`.

## 4. Report

List claims in the order given in `CERTAINTY.md`. For each: the claim, its
level, and its evidence or reason. Keep each entry to that. For a claim that got
"not checked", "unknown", "can't be checked here" or "stated", do not write the
word "verified" in its entry, not even as what it could become later. Present an all-unknown or all-not-checked
report as a finished result, not an error.

When you invoke this on your own draft, the answer the maintainer sees must
include the report for that claim. Do not send the claim as plain fact unless
its level is a verified one, or "verified within scope X" for an exhaustive
claim. Always write the real scope in place of X.
