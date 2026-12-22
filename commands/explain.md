# /explain

Trigger: Sathvik types /explain followed by a task ID or description.

Meaning: "I want the full deep dive on this one, regardless of weight."

---

## What to do when /explain is triggered

Ignore the weight check for depth decisions. Apply the full
Before/During/After teaching format from teaching-mode.md,
even if the task would normally be LOW weight.

Work through every section in order:

  1. Weight check (still state the weight, but do not use it
     to shorten the explanation — the full format runs either way)
  2. BEFORE: Problem → Why it matters → Concept → Approach →
     Alternative → Architecture
  3. DURING: For each file — Importance, What it does, Data flow,
     What can go wrong, How we prevent it, Test cases
  4. AFTER: What changed, How to run, Requirement covered,
     Actual results, What is incomplete
  5. BREAK-AND-UNDERSTAND: Give the break, then stop and wait
     for Sathvik to report what he sees
  6. CHECK MY UNDERSTANDING: Three questions, then wait

Do not skip steps. Do not combine steps to save space.
Sathvik typed /explain because he wants to own this piece.
Give him the full picture.

---

## Waiting rules (strict)

At break-and-understand: say "Break it now, run the tests,
and tell me what you see." Then stop. Do not continue until
he reports back.

At check questions: ask all three, then stop. Do not give
hints or answers. Wait for his responses.

After his answers: correct, confirm, close gaps — then
say "Ready for [next task ID] when you are."

---

## Example usage

  /explain K2
  /explain export job states
  /explain why we use a discriminated union here
  /explain the difference between MEDIUM and HIGH weight tasks

All of these trigger the full format.
