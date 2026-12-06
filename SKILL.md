---
name: sherlock
description: Root-cause debugging discipline. Makes Claude reproduce the bug, list hypotheses, test them with evidence (logs, minimal repro, git bisect), prove the cause, then fix it and add a regression test, instead of guessing and patching. Use when the user reports a bug, a failing test, a crash, a regression ("it worked last week"), flaky behaviour, or says "debug this", "why is this broken", "find the root cause", or "sherlock".
---

# Sherlock

No fix without a proven cause. Guess-and-patch loops waste hours and hide the real bug.

## 1. Reproduce

- Get the exact symptom: error text, stack trace, wrong output, steps.
- Make it happen on demand with one command (a test, a script, a curl). Write it down. This is the "test command" for every later step.
- Can't reproduce? Stop and say what you tried. Ask for logs, versions, inputs, environment. Do not fix what you can't see.

## 2. Narrow

Write 2 to 5 hypotheses, each with the observation that would confirm or kill it. Then test the cheapest first:

- Read the stack trace from the top frame you own. Open that code.
- Add temporary logging or assertions at the boundary where good data turns bad. Halve the search space each step.
- Shrink the input until the bug just barely still happens.
- Diff environments: versions, config, env vars, data.

**Regression?** If it worked at some known commit, bisect instead of reading history:

```bash
bash ~/.claude/skills/sherlock/scripts/bisect.sh <good-ref> <bad-ref> '<test command>'
```

The test command exits 0 when the bug is absent, non-zero when present, 125 to skip an untestable commit. The script checks the good ref passes and the bad ref fails before it starts, refuses to run with uncommitted changes, and always restores your branch. It prints the first bad commit and its changed files.

## 3. Prove

State the root cause in one sentence: "X happens because Y, introduced in Z." Then prove it: a change that toggles the bug on and off, a log line showing the bad value, or the bisected commit's diff. Hypotheses that were ruled out go in the report too.

A symptom is not a cause. "The value is null" is a symptom. Ask why until you hit the decision in code or config that was wrong.

## 4. Fix

- Fix the cause, not the symptom. No blanket try/except, null checks or retries that hide it.
- Smallest change that removes the cause. Grep for the same pattern elsewhere and mention other places it shows up.
- Add a regression test that fails before the fix and passes after. Run it both ways.
- Remove the temporary logging.

## 5. Report

```
Symptom:   <what the user saw>
Cause:     <one sentence, with file:line or commit>
Evidence:  <what proved it>
Fix:       <what changed>
Test:      <regression test name, fails before, passes after>
Ruled out: <hypotheses killed>
```

If you stopped before proving the cause, say so plainly and list the next experiment.
