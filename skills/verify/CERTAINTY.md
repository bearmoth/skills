# Certainty levels

Every claim gets exactly one of these levels. This file is the only definition
of them. Other skills cite it as "`verify`'s certainty levels".

| Level | Means |
|---|---|
| **verified (ran it)** | A command, probe or test was executed and its output showed the claim holds. A passing existing test counts only if the checker read it and its assertion checks the claimed behaviour. |
| **verified (read it)** | The checker read the code or text that establishes the claim, but did not execute it. |
| **verified within scope X** | The most an exhaustive claim ("only", "never", "all", "nothing", or the same meaning) can get. X names what was searched: paths, tracked or not, commit. It also names what was not covered. |
| **inferred (from X)** | A conclusion from something weaker than the claim itself. X must name what it was inferred from, such as a function name and its call sites, a README, a test passing. That named source is the evidence the rule below asks for. "Common practice" is not a source. |
| **stated (by the maintainer)** | The maintainer said it and nothing has checked it. It is never shown as verified. |
| **can't be checked here** | No check is possible from this environment (for example, it needs production access). |
| **not checked: \<reason\>** | A check was possible but did not run this time (no network, no Docker, turn limit reached, checker failed, no fresh agent available). |
| **unknown** | The default. Also covers a check that ran and settled nothing, and any level the evidence rule below strips. Partial work is **unknown (partial: …)**, naming what was not covered. |
| **refuted** | Evidence shows the claim is false. |

Standard reasons, worded exactly like this so reports stay comparable (name the
missing thing in the same form for others): "not checked: Docker is not
available", "not checked: no network access", "not checked: no fresh agent
available", "not checked: checker failed", "not checked: turn limit reached".

## Evidence rule

A "verified", "refuted" or "inferred" level must cite the evidence it rests on:
a file and line, a command, or an output. If it does not, the level is
**unknown**. An "inferred" level with no named source is also **unknown**.

## Report order

Refuted, unknown, not checked, can't be checked here, stated, inferred, verified.
Within a level, keep the order of the original text.

A report where every claim is "unknown" or "not checked: …" is a finished,
successful report. Never upgrade a claim to make a report look more useful.
