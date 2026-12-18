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

Only when you invoke it: `/scrutinize` (as a plugin: `/engineering:scrutinize`, or `/pskills:scrutinize` from the all-in-one plugin). Claude does not load it on its own (`disable-model-invocation: true`).

## Credits

Based on the original skill from [thananon/9arm-skills](https://github.com/thananon/9arm-skills).
