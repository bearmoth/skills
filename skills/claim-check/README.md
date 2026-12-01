# claim-check

Checks claims and reports how certain each one is. It splits a text into
claims, has fresh agents try to refute them (related claims share one agent, up
to five per agent), and labels each claim with a certainty level. "Unknown" and "not checked: <reason>" are valid results.

**When to use it:** to check a paragraph, a design doc, or a draft answer. The
model also uses it on its own before stating things like "only X writes Y".

**Invoke:** `/claim-check <text or claim>`, or ask the model to verify something.

**Writes:** nothing. It returns a report in the conversation.

**Files:** `CERTAINTY.md` defines the levels, `METHODS.md` the checking method
and briefing convention. Other skills cite both by the skill name `claim-check`.
The requirements are in `openspec/specs/claim-check/spec.md`; the evals are in
`skills/claim-check/evals/`.

**Test quality:** a "verified (ran it)" that rests on an existing test is only as strong as that test. Improving the tests, for example with mutation testing or parameterised and property-based tests, improves `claim-check`'s accuracy.

**Example:** `/claim-check sync calls fetchOrders, and fetchOrders is the only caller of the payments API`
gives two claims; the second is exhaustive, so it gets its own agent, a positive control and
two independent methods, and is reported at best as "verified within scope X".
