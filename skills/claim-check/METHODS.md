# Checking method

General method for checking claims. It applies to any repo. Other skills cite it
as "`claim-check`'s method" (checking) or "`claim-check`'s briefing convention" (the
section on briefing).

## Briefing convention

When you brief an agent to check or review something:

- Give it the claim or claims, and the reference to check it against (repo, commit, paths,
  environment limits such as "no network").
- Never give it the author's conclusion, reasoning or confidence. Strip phrases
  like "I'm fairly sure" and "because it only reads".
- Ask it to find evidence **against** each claim, and to report each claim
  separately with its own evidence.
- Use a fresh agent that inherits none of the author's context. A forked agent
  that inherits the conversation is not fresh.
- Put the full text of the certainty levels (`CERTAINTY.md`) in the brief
  itself. The checker may load no instruction files.
- Tell it the answer format: for each claim, one level from the list, with its
  evidence.

## Exhaustive claims

A claim is exhaustive if it says "only", "never", "all", "nothing", or means the
same ("the config is read in one place"). An empty search result proves nothing
until the search is shown to work.

1. **Positive control.** Run the exact search you will rely on against a known
   instance of what you look for, and see it found. A broad search that finds
   the instance does not vouch for a narrower search you never tested. If the
   control fails, the claim is **unknown** and the report says the control failed.
   For "nothing calls X": first run the same search for a symbol known to be
   called.
2. **Two independent methods.** Two methods are independent if they can fail for
   different reasons. A text search and a type-aware references search are
   independent. Reading the code and running it are independent. Two text
   searches with different patterns are one method. With one method, there is no
   "verified" level, and the report says only one method ran. If the methods
   disagree, the claim is **refuted**, citing the counter-example.
3. **Scope.** State what was searched (paths, tracked or untracked files,
   commit) and what was not (vendored code, queries built at runtime). The
   best result is **verified within scope X**.

## Passing tests as evidence

A passing test verifies a behaviour claim only if the checker read it and its
assertion checks that behaviour: "verified (ran it)". A test that passes but
asserts something else, or a suite passing with no test read, is at most
"inferred (from test X passing)" or "inferred (from the test suite passing)".

## A check that cannot run

Report "not checked: <reason>". Do not replace it with a weaker check (reading
test files instead of running them) and do not answer from training data.

## Lessons

When a check teaches something that applies to any repo (for example, searching
a symbol by name misses calls made through reflection), propose it as a change
to this file. Do not leave it only in one run's report.
