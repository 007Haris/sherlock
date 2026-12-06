# Sherlock

A Claude Code skill that makes Claude debug like a detective, not a slot machine.

Without it, AI debugging often goes: guess, patch, "try now", repeat. Sherlock makes Claude reproduce the bug first, test hypotheses against evidence, prove the root cause, then fix it and add a regression test. For regressions it bisects git history automatically.

## Install

```bash
git clone https://github.com/007Haris/sherlock ~/.claude/skills/sherlock
```

Restart Claude Code. Needs only `bash` and `git`.

## Use

Just describe the bug: "the login test fails since yesterday", "why does this crash on empty input", "find the root cause". Or say "sherlock".

Claude works through five steps: **Reproduce → Narrow → Prove → Fix → Report**, and ends with:

```
Symptom:   checkout total is 0 for discounted carts
Cause:     applyDiscount() returns a ratio, caller treats it as amount (src/cart.ts:88, commit 3f2a1c9)
Evidence:  bisect + log of discount=0.15 passed as price
Fix:       multiply price by (1 - ratio)
Test:      cart.test.ts "discounted total" fails before, passes after
Ruled out: currency rounding, stale cache
```

## Bisect helper

```bash
bash ~/.claude/skills/sherlock/scripts/bisect.sh v1.2.0 main 'npm test -- cart'
```

- Checks the good ref passes and the bad ref fails before it starts.
- Refuses to run with uncommitted changes.
- Always resets bisect and returns you to your branch, even on errors.
- Works across git versions (reads `refs/bisect/bad`, not message text).

## Test

```bash
bash tests/run.sh
```

## License

MIT
