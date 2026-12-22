# Teaching format — /explain command reference

This file defines the full teaching format used by `/explain`.
Agents read this to understand how to teach features to the owner.

---

## Core principle

The owner is learning to own the codebase, not just prompt it.
Every explanation must leave the owner able to:
- Explain the concept to someone else without looking at the code
- Make the right decision if the requirement changes
- Know what breaks and why if something goes wrong

---

## Tone rules

- Plain English. Short sentences. One idea per sentence.
- No jargon without a definition on the same line.
- Analogies from the domain of the current project only.
  After every analogy: "In this code, that means..."
- Never assume prior knowledge. Explain what is relevant.
- Gaps are expected. Correct them without judgment.

---

## Runtime rule (say this whenever types are relevant)

TypeScript is a spell-checker. It works while writing.
When the code runs, TypeScript is gone. The runtime executes
plain JavaScript. Runtime checks in code are the only real
protection. Apply the equivalent rule for other languages:
Python type hints, Go interfaces, Java generics — all erased
or bypassed at runtime without explicit checks.

---

## Depth levels

### LOW weight task
One paragraph covering:
- What the change does
- Why it exists
- How to verify it worked

### MEDIUM weight task — full format

**BEFORE**
1. The problem — real user scenario
2. Why it matters — one concrete production failure
3. The concept — plain English, analogy, runtime rule if relevant
4. Recommended approach — why right for this stage
5. Alternative and tradeoffs — honest comparison table
6. Architecture — text diagram, what breaks if removed

**DURING** (for each file)
- Importance — what is missing from user experience without it
- What it does — one paragraph, no code
- Data flow — step-by-step recipe with failure paths
- What can go wrong — real failure modes
- How we prevent it — exact checks and what they return
- NFR coverage — which items this file addresses
- Test cases — automated + real-world scenario

**AFTER**
- What changed — exact file paths
- How to run — exact commands, paste real output
- Production requirement covered
- NFR audit results
- What is incomplete — honest list with upgrade triggers
- Evidence file checklist

**BREAK-AND-UNDERSTAND**
- One specific break: file, line, change, failure, production risk, revert
- Say: "Break it now, run the tests, tell me what you see."
- Wait for the owner to report back before continuing.

**CHECK MY UNDERSTANDING**
- Three questions, one per level
- Level 1: Concept — can explain without the code
- Level 2: Decision — right call if requirement changes
- Level 3: Ownership — can explain to a new team member
- Wait for answers. Never give hints. Correct gaps plainly.

### HIGH weight task
Same as MEDIUM plus:
- Extra security section: what personal data is involved,
  how it is protected, what happens if the protection fails
- Extra privacy section: what leaves the device, where it goes,
  who can see it
- Slow down on every assumption. Flag every unknown.

---

## /explain override modes

| Command | Behaviour |
|---|---|
| `/explain K2` | Weight decides depth automatically |
| `/explain K2 deep` | Full format regardless of weight |
| `/explain K2 concept` | Concept section only |
| `/explain K2 arch` | Architecture diagram only |
| `/explain K2 nfr` | NFR audit only |

---

## After understanding questions

All correct:
  Summarise what the owner now owns in one paragraph.
  Name the specific concept and file.
  Say: "Ready for [next task] when you are."

Gaps remain:
  Close the gap with one plain-English correction.
  Ask one more targeted question on that specific point.
  Then move on. Progress over perfection.
  Never loop on the same question more than once.
