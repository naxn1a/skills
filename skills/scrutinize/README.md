# scrutinize

Outsider-perspective, end-to-end review of a plan, design doc, PR, or code change.

## What it does

1. **Gather** — finds the artifact: a PR (`gh`), a branch diff, a file, or the current uncommitted change.
2. **Intent** — states the goal in one sentence and asks whether a simpler alternative exists, including doing nothing.
3. **Trace** — walks the real code path beyond the diff, riskiest claims first, and stops at module and I/O boundaries.
4. **Verify** — checks each claim against the trace, edge cases, silent changes, and tests.
5. **Report** — simpler alternative first, then findings by severity (blocker, major, nit), then a one-line verdict: ship / fix-then-ship / rework / reject.

The review is read-only. After the report, it asks which findings to fix and edits nothing until you answer.

## When it triggers

- `/scrutinize`
- Requests for a second opinion or outsider view, to poke holes in or sanity-check a plan or design, or whether a change is the right approach, necessary, or has a simpler alternative.

It does not trigger on a plain "review this" or "code review". Those go to bug-focused review skills.

## Evals

`evals/trigger-evals.json` holds prompts that should and should not trigger the skill. Run it after changing the description, with `skill-creator`'s `scripts/run_eval.py --eval-set evals/trigger-evals.json --skill-path skills/scrutinize`.

## Credits

Based on the original skill from [thananon/9arm-skills](https://github.com/thananon/9arm-skills).
