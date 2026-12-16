# meeting

A 1:1 meeting with Claude to debate one topic until a decision is reached, recording only what has been confirmed.

## What it does

1. **Open** — checks `meetings/` for an open meeting, creates `meetings/YYYY-MM-DD-topic.md`, states the goal, and sets an agenda of 3–6 questions that need a decision.
2. **Debate** — Claude acts as a sparring partner: takes a position, pushes back on weak points, and spells out trade-offs and assumptions.
3. **Record** — when a topic settles, Claude summarizes it and asks for confirmation. Only confirmed decisions and action items go into the file.
4. **Close** — finds the open meeting file, asks once about unconfirmed conclusions, fills in "Open questions", marks it `Status: closed`, and summarizes decisions, action items, and open questions in chat.

Claude replies and writes notes in the language you use.

## When it triggers

- Open: `/meeting <topic>` (in Claude Code: `/pskills:meeting`), "start a meeting about ...", "let's decide ... together", "เปิดประชุม", "มาประชุมเรื่อง...", or any clear request to talk something through to a decision and write it down.
- Close: `/meeting end`, "end the meeting", "ปิดประชุม", "จบประชุม", "พอแค่นี้ก่อน" while a meeting is open.

## Thinking principles

`references/thinking-toolkit.md` — Musk's first principles, 5-step algorithm, "the best part is no part" and idiot index, plus lessons from the PayPal Mafia (fraud as a moat, transaction costs, watching real behavior, distribution, winning a small market first, Thiel's 7 questions, launching early enough to be embarrassed, the one thing rule, barrels vs ammunition).
