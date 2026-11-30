---
name: verify
description: Check claims and report how certain each one is. Splits a text into claims, has a fresh agent try to refute each, and labels every claim with a certainty level. Use when the maintainer asks to check or verify something, and on your own before stating an exhaustive claim ("only", "never", "all", "nothing") about code as fact.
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

## 2. Check each claim with a fresh agent

For each claim that is not just "stated":

- Start a **fresh** agent (a new, empty-context subagent, not a fork), of a type
  that has the tools the check needs (a shell, if the claim must be run). If none
  can be started, report every claim as "not checked: no fresh agent available".
  Never check the claims yourself instead, and never use a forked agent's answer.
- Brief it following the briefing convention in `METHODS.md`: the claim and the
  reference only, never your reasoning or confidence, an instruction to refute,
  and the full text of `CERTAINTY.md` pasted into the brief.
- If the check cannot run (no network, no Docker, no access), the level is
  "not checked: <reason>" or "can't be checked here". Do not substitute a
  weaker check, and do not answer from memory.
- If you run out of turns, claims not yet checked are
  "not checked: turn limit reached". Partly checked ones are
  "unknown (partial: …)".

## 3. Validate what comes back

Do not pass the checker's answer through unexamined:

- Crash, no result, or a level not in `CERTAINTY.md` (such as "probably true"):
  "not checked: checker failed". Never "unknown" on the strength of a check that
  never finished.
- A verified, refuted or inferred level with no cited evidence: "unknown". An
  inference with no named source: "unknown".
- A passing test counts as "verified (ran it)" only per `METHODS.md`.
- Exhaustive claims: no "verified" without a passed positive control that used
  the same search, and two independent methods. At best
  "verified within scope X". Name the methods and the scope. A failed control is
  "unknown" and the report says so. Methods that disagree: "refuted".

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
