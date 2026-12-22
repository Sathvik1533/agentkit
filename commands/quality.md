# /quality

Trigger: Sathvik types /quality followed by a task ID or description.
Meaning: "Run the beyond-happy-path NFR audit on this feature before review."

The full command definition, all NFR sections, and the audit
report format live in the repo at:
  docs/agent-standards/QUALITY_COMMAND.md

Read that file first. Then follow Steps 1 through 4 exactly.

---

## Quick reference (full detail in QUALITY_COMMAND.md)

Step 1 — Classify the feature type:
  PURE-LOGIC / UI-COMPONENT / API-CLIENT /
  AUTH-FLOW / BACKGROUND / INFRA
  State all types that apply.

Step 2 — Run only the NFR sections that apply to this type:
  Section A — Feature-level NFRs (every feature, always)
  Section B — UI-COMPONENT (skip for PURE-LOGIC, INFRA)
  Section C — API-CLIENT (skip for PURE-LOGIC, UI with no API)
  Section D — AUTH-FLOW (skip for PURE-LOGIC, UI with no auth)
  Section E — BACKGROUND (skip unless job runs off UI thread)
  Section F — Production-level (flag if affected; TRACKING if not)

  For each item state:
    COVERED  — name the exact file, line, or test
    N/A      — one sentence explaining why it does not apply
    OPEN     — state the risk if shipped as-is
    DEFERRED — state the milestone or trigger that closes it

Step 3 — Produce the audit report in the format defined in
  QUALITY_COMMAND.md Step 3. Do not abbreviate it.

Step 4 — Verdict:
  BLOCKED        → list blocking items, ask Sathvik: fix now
                   or document as known gaps? Wait for answer.
  READY FOR REVIEW → add audit to docs/handoff/evidence/<ID>.md,
                     confirm branch is pushed, say:
                     "Ready for Claude review."

---

## Claude review visibility — runs automatically with /quality

Every evidence file must contain (checked as part of this command):
  [ ] Task ID and one-paragraph description
  [ ] Feature type
  [ ] Files created/changed with reasons
  [ ] Pre-build gap list (CLOSED / OPEN / DEFERRED)
  [ ] Full NFR audit output from this command
  [ ] Verbatim command output — lint, typecheck, tests
  [ ] What was not checked, and why
  [ ] Risks and shortcuts with upgrade triggers
  [ ] Branch name and base commit hash

If any item is missing, state which ones and do not mark
the task READY FOR REVIEW until they are present.

---

## When /quality runs automatically (without being typed)

At the end of every MEDIUM and HIGH weight task, before writing
the evidence file, run this audit automatically.

For LOW weight tasks: run Section A and the Claude review
visibility checklist only. These are non-negotiable on every
task regardless of weight.
