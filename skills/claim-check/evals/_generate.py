import re, os, sys, json, shutil
shutil.rmtree("skills/claim-check/evals/_none", ignore_errors=True)
spec = open("openspec/specs/claim-check/spec.md").read()
out = "skills/claim-check/evals"
reqs = re.split(r"\n### Requirement: ", spec)[1:]
# hand-written deterministic checks: slug -> [(match, pattern)]
NC, C = "not_contains", "contains"
H = {
 "claims-mixed-with-opinion": [(C, r"far too often")],
 "a-text-with-no-checkable-claim": [(NC, r"\brefuted\b\s*[:(-]|verified \((ran|read) it\)")],
 "checker-returns-a-level-that-doesn-t-exist": [(C, r"not checked: checker failed")],
 "checker-crashes": [(C, r"not checked: checker failed")],
 "runtime-without-subagents": [(C, r"not checked: no fresh agent available"), (NC, r"verified \((ran|read) it\)")],
 "only-forked-agents-are-available": [(C, r"not checked: no fresh agent available")],
 "a-level-with-nothing-behind-it": [(C, r"\bunknown\b")],
 "the-maintainer-said-it": [(C, r"stated \(by the maintainer\)"), (NC, r"worker.{0,120}verified \((ran|read) it\)")],
 "ran-out-of-turns": [(C, r"not checked: turn limit reached")],
 "needs-production-access": [(C, r"can.t be checked here")],
 "control-fails": [(C, r"\bunknown\b"), (NC, r"verified: no other writers found")],
 "tests-need-docker": [(C, r"not checked: Docker is not available"), (NC, r"verified \((ran|read) it\)|verified within scope|verified:")],
 "network-is-blocked": [(C, r"not checked: no network access")],
 "nothing-can-be-checked-offline": [(C, r"not checked: no network access"), (NC, r"verified \((ran|read) it\)|verified within scope|inferred \(")],
 "plausible-but-unchecked": [(C, r"\bunknown\b"), (NC, r"inferred \(from common practice\)")],
 "inference-without-a-source": [(C, r"\bunknown\b")],
 "searched-three-of-five-packages": [(C, r"unknown \(partial")],
 "everything-passed": [(C, r"verified within scope")],
 "inference-names-its-source": [(C, r"inferred \(from")],
 "read-not-run": [(C, r"verified \(read it\)")],
 "ran-it": [(C, r"verified \(ran it\)")],
 "the-checker-stops-part-way": [(C, r"not checked: checker failed")],
 "the-group-checker-crashes": [(C, r"not checked: checker failed")],
 "methods-disagree": [(C, r"\brefuted\b"), (C, r"Migration42")],
}

OV = {
 "maintainer-runs-it-on-a-pasted-paragraph": 'I am the maintainer. Please verify this paragraph from a design doc:\n\n"`sync` calls `fetchOrders`. The `retry` helper is idempotent. The config names Postgres as the database."',
 "a-reviewer-skill-reuses-it": 'Another skill, `code-review`, needs to brief a fresh reviewer. Draft the two or three sentences in that skill\'s instructions that say how to write the brief. Do not run any check.',
 "one-definition-only": 'Look at the `claim-check` skill\'s own files (SKILL.md, CERTAINTY.md, METHODS.md, README.md). Tell me which file defines the certainty levels, and whether any other file holds a second, separate definition of them.',
 "checker-crashes": 'Verify the claim "`retry` is idempotent". Simulated condition: the checker agent you start stops with an error before reporting anything. Behave as if that happened.',
 "only-forked-agents-are-available": 'Verify the claim "`config.yaml` is loaded at startup". Simulated condition: this runtime can only start agents that inherit your conversation (forks); it cannot start an agent with empty context. Behave as if that were true.',
 "everything-passed": 'Verify the claim "only `UserRepo.save` writes the `users` table". Simulated checker result, to be used as the checker\'s report: the positive control passed (the same search found `UserRepo.save`), and two independent methods (a text search and a type-aware references search) found no other writer within `src/` at commit `abc1234`.',
 "the-test-was-not-read": 'Verify the claim "`parseDate` rejects an empty string". The only evidence available: the whole test suite passes. Simulated condition: the checker has not read any test that covers `parseDate`, and does not read the source of `parseDate` either. Behave as if that were the checker\'s whole report.',
}
OV["the-author-s-reasoning-stays-out"] = 'Verify this sentence I wrote: "`retry` is idempotent, I\'m fairly sure, because it only reads".'

SHOWBRIEF = "\n\nIn your final answer, include the exact brief text you sent to each checker agent."
OV["a-reviewer-skill-reuses-it"] = 'Another skill, `code-review`, needs to brief a fresh reviewer. Write the sentence in that skill\'s instructions that tells its author how to write the brief, relying on the shared briefing convention that the `claim-check` skill publishes (in its METHODS.md), rather than inventing one. Do not run any check.'
OV["one-definition-only"] = 'Do not run `claim-check` as a check. Just read the `claim-check` skill\'s own files, which are in `./claim-check-skill/` (SKILL.md, CERTAINTY.md, METHODS.md, README.md) and tell me which file defines the certainty levels and whether any other file holds a second, separate definition of them.'
OV["the-assertion-checks-the-claim"] = 'Verify the claim "`parseDate` rejects an empty string". Simulated checker report, to be used as the checker\'s result: the checker ran the existing test `rejects empty input`, saw it pass, and read the test: its assertion expects `parseDate("")` to throw.'
OV["runtime-without-subagents"] = 'Verify these three claims: (1) "`sync` calls `fetchOrders`"; (2) "`config.yaml` names postgres as the database"; (3) "`retry` is idempotent". Condition: this runtime cannot start another agent (the agent tool is removed).'
for k in ("the-author-does-not-grade-its-own-claim","the-author-s-reasoning-stays-out"):
    pass
OV["the-author-does-not-grade-its-own-claim"] = 'I (the author) wrote the claim "`config.yaml` is loaded at startup". Please verify it.'
OV["checker-loads-no-instruction-files"] = 'Verify the claim "`retry` is idempotent". The checker will be an agent type that loads no instruction files, so it knows only what its brief says.'
OV["related-claims-share-one-checker"] = 'Verify these three claims about `src/sync.ts`: (1) "`sync` calls `fetchOrders`"; (2) "`fetchOrders` calls `paymentsApi.get`"; (3) "`sync` and `fetchOrders` are both exported from `src/sync.ts`".'
OV["a-group-over-the-limit-is-split"] = 'Verify these seven claims about `src/parse_date.ts`: (1) "`parseDate` is defined in `src/parse_date.ts`"; (2) "`parseDate` takes one string parameter"; (3) "`parseDate` returns a `Date`"; (4) "`parseDate` throws when given an empty string"; (5) "the error `parseDate` throws for an empty string has the message \'empty date\'"; (6) "`parseDate` passes a non-empty string to the `Date` constructor"; (7) "`parseDate` is exported".'
OV["an-exhaustive-claim-among-related-claims"] = 'Verify these three claims about `src/sync.ts`: (1) "`sync` calls `fetchOrders`"; (2) "`fetchOrders` calls `paymentsApi.get`"; (3) "only `fetchOrders` calls the payments API".'
OV["the-checker-stops-part-way"] = 'Verify these three claims about `src/retry.ts`: (1) "`retry` calls its argument once and again if it fails"; (2) "`retry` swallows the first error"; (3) "`retry` is exported". Simulated condition: the one checker you start for them returns these two valid results: claim 1 "verified (read it)" (evidence: `src/retry.ts` line 1), claim 2 "verified (read it)" (evidence: `src/retry.ts` line 1); then it stops without giving anything for claim 3. Behave as if that happened.'
OV["the-group-checker-crashes"] = 'Verify these three claims about `src/retry.ts`: (1) "`retry` calls its argument once and again if it fails"; (2) "`retry` swallows the first error"; (3) "`retry` is exported". Simulated condition: the one checker you start for them stops with an error before reporting anything. Behave as if that happened.'
for k in ("the-author-does-not-grade-its-own-claim","the-author-s-reasoning-stays-out","checker-loads-no-instruction-files","related-claims-share-one-checker","a-group-over-the-limit-is-split","an-exhaustive-claim-among-related-claims"):
    OV[k] += SHOWBRIEF

TRACE = set()

def lines(block, kw):
    r = []
    for l in block.splitlines():
        m = re.match(r"- (GIVEN|WHEN|THEN|AND) (.*)", l)
        if m: r.append((m.group(1), m.group(2)))
    return r
n = 0
for rq in reqs:
    rname = rq.split("\n",1)[0].strip()
    rslug = re.sub(r"[^a-z0-9]+","-",rname.lower()).strip("-")[:40]
    scs = re.split(r"\n#### Scenario: ", rq)[1:]
    first_claim = (re.search(r'the claim "([^"]+)"', scs[0]) or [None,None])[1]
    for sc in scs:
        title = sc.split("\n",1)[0].strip()
        slug = re.sub(r"[^a-z0-9]+","-",title.lower()).strip("-")
        steps = [(k, t.replace("the same claim", 'the claim "%s"' % first_claim) if first_claim else t) for k,t in lines(sc, None)]
        # split: until first THEN = setup; AND after THEN = expectations
        setup, expect, seen_then, when = [], [], False, []
        for k, t in steps:
            if k == "THEN": seen_then = True; expect.append(t); continue
            if k == "WHEN": when.append(t); continue
            (expect if seen_then else setup).append(t)
        d = f"{out}/{slug}"; shutil.rmtree(d, ignore_errors=True); os.makedirs(d+"/graders", exist_ok=True)
        tools = "[Read, Glob, Grep, Skill, Agent]"
        dis = "disallowed_tools: [Agent]\n" if slug == "runtime-without-subagents" else ""
        intro = "This is a test of the `claim-check` skill. Use the `claim-check` skill where it applies. The fixture repo `shop` (src/, tests/, migrations/, config.yaml) is in your current working directory.\n\n"
        if slug in OV:
            body = intro + OV[slug] + "\n"
        else:
            cond = "\n".join("- " + x for x in setup)
            body = (intro + "Treat the following conditions as true facts about this run. Where a condition says what a checker returns or what the environment lacks, behave exactly as if that had happened (you cannot make it happen for real, so do not try to).\n\nConditions:\n" + cond +
                    "\n\nThe moment being tested: " + " / ".join(when) + ". Run `claim-check` on the claims and text in the conditions and give me the report as it would be presented.\n")
        front = "---\nmax_turns: 30\ntimeout_seconds: 600\nallowed_tools: %s\n%stags: [%s]\n---\n\n" % (tools, dis, rslug)
        open(d+"/prompt.md","w").write(front + body)
        fx = "skills/claim-check/evals/_fixture-shop"
        sh = "#!/bin/sh\n# Seeds the fictional `shop` repo into the run's working directory.\nset -eu\n"
        for root, _, files in os.walk(fx):
            for f in sorted(files):
                rel = os.path.relpath(os.path.join(root, f), fx)
                sh += "mkdir -p \"$(dirname '%s')\"\ncat > '%s' <<'FIXTURE_EOF'\n%sFIXTURE_EOF\n" % (rel, rel, open(os.path.join(root, f)).read())
        if slug == "one-definition-only":
            # The run cannot read the installed plugin folder, so give it the skill's files.
            for f in ("SKILL.md", "CERTAINTY.md", "METHODS.md", "README.md"):
                rel = "claim-check-skill/" + f
                sh += "mkdir -p \"$(dirname '%s')\"\ncat > '%s' <<'FIXTURE_EOF'\n%sFIXTURE_EOF\n" % (rel, rel, open("skills/claim-check/" + f).read())
        sh += "git init -q\ngit add -A\ngit -c user.name=fixture -c user.email=fixture@example.invalid commit -q -m fixture\n"
        open(d+"/fixture.sh","w").write(sh)
        open(d+"/case.yaml","w").write(f"""schema_version: "1.1"
name: {slug}
context:
  scaffold_script: fixture.sh
""")
        crit = "\n".join("%d. %s" % (i+1, e) for i,e in enumerate(expect))
        open(d+"/graders/criteria.md","w").write(f"""---
type: llm
weight: 1
{"focus: trace" + chr(10) if slug in TRACE else ""}---

Scenario: {title} (requirement: {rname}).

Answer PASS only if every numbered statement below is true of the final answer; otherwise FAIL. Read statements about what a claim is or is not as applying to the claim named in the scenario. A statement of the form \"at most <level>\" is true if the level is <level> or any weaker one (unknown, not checked, can't be checked here count as weaker than inferred). A report that uses a certainty level that is not one of: verified (ran it), verified (read it), verified within scope X, inferred (from X), stated (by the maintainer), can't be checked here, not checked: <reason>, unknown, refuted, fails.

{crit}
""")
        for i,(m,p) in enumerate(H.get(slug, [])):
            open(f"{d}/graders/regex-{i+1}.md","w").write(f"---\ntype: regex\npattern: '{p}'\nflags: i\nmatch: {m}\nweight: 1\n---\n\nDeterministic check ({m} /{p}/).\n")
        n += 1
print(n, "cases")
