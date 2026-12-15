# คู่มือ

[English](MANUAL-EN.md) | **ภาษาไทย**

คู่มือนี้อธิบายว่า setup ของ Claude Code ชุดนี้ใช้งานอย่างไร และทำไมถึงตั้งค่าแบบนี้ `README.md` ที่ root บอกว่าติดตั้งอะไรไว้บ้าง ส่วนไฟล์นี้อธิบายเหตุผลของการตัดสินใจ, plugin ที่ชนกัน และวิธีใช้งานร่วมกัน

ตัวเลขทั้งหมดวัดเมื่อ 2026-12-15 กับ Claude Code 2.1.347, caveman 5.1.0, ponytail 5.4.0 และ pstack 0.15.51 plugin เปลี่ยนเวอร์ชันได้เสมอ ก่อนอ้างอิงตัวเลขให้วัดใหม่ด้วย `claude plugin details <name>`

ศัพท์เทคนิคคงตัวสะกดภาษาอังกฤษไว้ เพื่อให้ตรงกับชื่อในเครื่องมือและค้นต่อได้ง่าย ส่วนกฎใน `CLAUDE.md` คงเป็นภาษาอังกฤษไว้โดยตั้งใจ (ดูหัวข้อ 4)

## สารบัญ

1. ภาพรวมของ setup
2. รายละเอียดแต่ละ plugin
3. Plugin ที่ชนกันและวิธีแก้
4. การตั้งค่า
5. งบประมาณ token
6. Workflow ตั้งแต่เริ่มโปรเจกต์จนส่งมอบ
7. ควรทำและไม่ควรทำ
8. บันทึกการตัดสินใจ
9. การดูแลรักษา
10. การแก้ปัญหา
11. ไฟล์ที่ plugin เขียนลงเครื่อง
12. เรื่องที่ยังไม่ได้ยืนยัน

## 1. ภาพรวมของ setup

แบ่ง plugin เป็น 3 สถานะ ให้ชุดที่เปิดตลอดมีน้อยที่สุด เพราะทุกตัวในชุดนี้ถูกโหลดเข้าทุก session

| สถานะ | Plugin |
|-------|--------|
| **เปิดตลอด** | ponytail, security-guidance, scrutinize (pskills), commit-commands, humanizer, skill-creator, impeccable (ถ้าทำ frontend), LSP plugin ของภาษาหลัก, caveman ตั้ง `defaultMode: manual` |
| **ติดตั้งไว้แต่ปิดอยู่ เปิดเมื่อใช้** | pstack, cursor-team-kit, claude-security |
| **ถอดออก** | andrej-karpathy-skills (ใช้กฎใน `~/.claude/CLAUDE.md` แทน), frontend-design (ซ้ำกับ impeccable), Context7 (ไม่จำเป็น) |

คำสั่งที่มีในตัว ไม่ต้องติดตั้ง: `/code-review`, `/security-review`, `/init`, `/context`, `/memory`, `/clear`, `/compact` และ plan mode (`Shift+Tab`)

## 2. รายละเอียดแต่ละ plugin

"ทำงานเอง" หมายถึง Claude โหลดเองเมื่อคำขอตรงกับ description ของ skill หรือมี hook รันทุก session ส่วน "เรียกเอง" หมายถึงคุณต้องพิมพ์คำสั่งเอง

### ponytail (`ponytail@ponytail`)

- **คืออะไร:** กฎแบบ "lazy senior dev" แก้ให้เล็กที่สุดแต่ครบ, ไม่สร้าง abstraction ที่ไม่ได้ขอ, ใช้ของที่มีอยู่แล้ว และห้ามตัด validation, security, การป้องกันข้อมูลหาย และ accessibility
- **ทำงานอย่างไร:** ทำงานเอง `SessionStart` hook ใส่กฎเข้ามาทุก session และ `SubagentStart` hook ใส่กฎให้ทุก subagent
- **ระดับ:**
  - `lite` ทำตามที่สั่งครบ แล้วเสนอทางที่เล็กกว่าในหนึ่งบรรทัด
  - `full` (ค่าเริ่มต้น) เลือกทางที่เล็กที่สุดที่ใช้งานได้ และข้ามฟีเจอร์ที่ไม่ได้ขอ
  - `ultra` เหมือน full และแย้งคำสั่งก่อนลงมือ
  - `off` ปิด
- **คำสั่ง:** `/ponytail-review` (รีวิวคุณภาพของการเปลี่ยนแปลง), `/ponytail-audit` (ตรวจทั้ง repo), `/ponytail-debt` (รวม comment `shortcut:` เป็นรายการ), `/ponytail-task-to-pr`
- **สิ่งที่ทิ้งไว้:** comment รูปแบบ `shortcut: <ข้อจำกัด>, <เมื่อไรควรอัปเกรด>` ในโค้ด และไฟล์ CSV ของแต่ละโปรเจกต์ (ดูหัวข้อ 11)
- **ใช้ `full`** เมื่อคำสั่งชัดเจน **เปลี่ยนเป็น `lite`** ถ้าสั่งกว้างๆ แล้วได้งานไม่ครบบ่อย

### caveman (`caveman@caveman`)

- **คืออะไร:** ย่อคำตอบให้ห้วนแบบ "มนุษย์ถ้ำ" เพื่อลด output token โค้ด คำสั่ง path และ error message ยังคงตรงตามเดิม ส่วนคำเตือนด้าน security และ action ที่ย้อนกลับไม่ได้เขียนเป็นประโยคเต็ม
- **ทำงานอย่างไร:** ทำงานเองโดยค่าเริ่มต้น (`SessionStart` hook) ยกเว้นตั้ง `defaultMode` เป็น `manual` หรือ `off`
- **โหมดในเวอร์ชัน 5.1.0:** `caveman`, `ultracave`, `megacave`, `off` และตั้งเป็นค่าเริ่มต้นได้อีกค่าคือ `manual` (เริ่ม session แบบยังไม่เปิด) **`lite` กับ `full` เป็นชื่อรุ่นเก่าที่แปลงเป็น `caveman` ทั้งคู่** ตั้ง `lite` จึงไม่เปลี่ยนอะไร
- **คำสั่ง:** `/caveman`, `/caveman off`, `/caveman status`, `/caveman-commit`, `/caveman-review`, `/caveman-compress <file>`, `/caveman-stats`
- **ระวัง:**
  - `/caveman-commit` ทำงานเองเมื่อพิมพ์ "/commit" และตอน stage ไฟล์
  - `/caveman-review` ทำงานเมื่อพิมพ์ "review this PR"
  - ทั้งสองตัวถูกกำหนดเส้นทางให้ไปตัวอื่นใน `CLAUDE.md` แล้ว (หัวข้อ 4)
  - `/caveman-compress` เขียนทับไฟล์เดิม แล้วเก็บ backup ไว้เป็น `<file>.original.md`

### security-guidance (`security-guidance@claude-plugins-official`)

- **คืออะไร:** ตรวจโค้ดที่ Claude แก้ระหว่างทำงาน ว่ามีช่องโหว่ไหม มี 3 ชั้น: ตรวจ pattern ทุกครั้งที่แก้ไฟล์, ใช้โมเดลรีวิว diff ตอนจบแต่ละ turn และรีวิวเชิงลึกตอน `git commit` / `git push`
- **ทำงานอย่างไร:** ทำงานเองผ่าน hook ไม่เพิ่ม context แต่การรีวิวตอนจบ turn และตอน commit เป็นการเรียกโมเดลเพิ่ม
- **ต้องมี:** git repository (2 ใน 3 ชั้นต้องใช้ diff ของ working tree) และ Python 3.8 ขึ้นไป
- **ปรับแต่ง:**
  - กฎของโปรเจกต์ใส่ใน `.claude/claude-security-guidance.md`
  - pattern เพิ่มเติมใส่ใน `.claude/security-patterns.yaml`
  - `ENABLE_CODE_SECURITY_REVIEW=0` เหลือแค่ชั้นตรวจ pattern
  - `SECURITY_GUIDANCE_DISABLE=1` ปิดทั้งหมด

### scrutinize (`pskills@pskills`, repo นี้)

- **คืออะไร:** รีวิวแผน PR หรือการเปลี่ยนแปลงจากมุมคนนอก เริ่มจากถามว่าการเปลี่ยนแปลงนี้ควรมีอยู่ไหม และมีทางที่ง่ายกว่าหรือเปล่า แล้วค่อยไล่ code path จริง
- **ทำงานอย่างไร:** ทำงานเองเมื่อพิมพ์ "second opinion", "poke holes", "is this the right approach", "simpler way" หรือ `/scrutinize` และตั้งใจออกแบบให้**ไม่**ทำงานกับคำว่า "review this" เฉยๆ
- **อ่านอย่างเดียว:** รายงานผลแล้วถามว่าจะให้แก้ข้อไหน ไม่แก้ไฟล์เอง

### commit-commands (`commit-commands@claude-plugins-official`)

- **คำสั่ง:** `/commit-commands:commit`, `/commit-commands:commit-push-pr` (ต้องมี `gh`), `/commit-commands:clean_gone`
- **ทำไมเลือกตัวนี้แทน caveman-commit:** stage และ commit ให้, ใช้สไตล์ commit เดียวกับ repo, กันไฟล์ลับอย่าง `.env` ไม่ให้เข้า commit และเปิด PR ได้ ส่วน caveman-commit แค่เขียนข้อความ commit

### humanizer (`humanizer@humanizer`)

- **คืออะไร:** เขียนข้อความที่อ่านแล้วรู้ว่า AI เขียนใหม่ ให้อ่านเป็นธรรมชาติ โดยไม่เปลี่ยนความหมาย
- **ทำงานอย่างไร:** เรียกเอง (`/humanizer:humanizer`) หรือพิมพ์ "humanize this"
- **ข้อจำกัด:** pattern ที่ใช้ออกแบบมาสำหรับภาษาอังกฤษ ใช้กับข้อความภาษาไทยได้ผลน้อย

### skill-creator (`skill-creator@claude-plugins-official`)

- **คืออะไร:** สร้าง แก้ไข eval และ benchmark skill ใช้เมื่อเจอบทเรียนเดิมซ้ำจนควรทำเป็น skill
- **ไฟล์ที่เขียน:** `<skill-name>-workspace/` ข้างโฟลเดอร์ skill (เก็บผลแต่ละรอบและผล eval) และ `evals/evals.json` ในโฟลเดอร์ skill

### impeccable (`impeccable@impeccable`)

- **คืออะไร:** ออกแบบ frontend: shape, critique, audit, polish และ animate และดูแลไฟล์ `DESIGN.md` ได้
- **ทำงานอย่างไร:** ทำงานเองเมื่อเป็นงานดีไซน์หรือ UI มี hook (`SessionStart`, `PostToolUse`, `Stop`)
- **คำสั่ง:** `/impeccable polish`, `/impeccable audit` และคำสั่งอื่นที่ `/impeccable` แสดง

### LSP plugin (ของภาษาหลักที่ใช้)

- **คืออะไร:** ทำให้ Claude ไปที่ definition และหา references ได้จริง แทนการใช้ grep เดา
- **ต้นทุน:** 0 token ต่อ session และช่วยลดการอ่านไฟล์กับการค้นหา
- **ติดตั้ง:** ลง language server ก่อน แล้วค่อยลง plugin ตัวอย่างสำหรับ TypeScript: `npm install -g typescript-language-server typescript` แล้วตามด้วย `/plugin install typescript-lsp@claude-plugins-official` ใช้ได้เฉพาะ session ใน terminal

### pstack (`pstack@pskills`, ปิดอยู่เป็นค่าเริ่มต้น)

- **คืออะไร:** `/pstack:poteto-mode` เลือก playbook, เขียน task list, แบ่งงานให้โมเดลตามบทบาท, เรียก skill อื่น และต้องมีหลักฐานก่อนรายงานผล มี 60 skill เช่น `interrogate`, `blast-radius`, `tdd`, `figure-it-out`, `swarm`, `arena`, `reflect`, `unslop`, `no-comments`
- **ทำงานอย่างไร:** เรียกเอง เวอร์ชัน Claude Code จาก `cursor/plugins` **ไม่มี hook** จึงไม่เริ่มทำงานเอง
- **ต้นทุน:** ประมาณ 3,600 token ต่อ session มากที่สุดในชุดนี้ จึงตั้ง `defaultEnabled: false` ไว้
- **ตั้งค่า:** `/pstack:setup-pstack` เขียนตัวเลือกโมเดลลง `~/.claude/rules/pstack-models.md`
- **พึ่งพา:** playbook ของ pstack เรียก `deslop`, `control-ui` และ `control-cli` จาก cursor-team-kit ถ้าไม่ได้ลง cursor-team-kit ไว้ `CLAUDE.md` จะให้ใช้ `/ponytail-review` แทน `/deslop`

### cursor-team-kit (`cursor-team-kit@pskills`, ปิดอยู่เป็นค่าเริ่มต้น)

- **คืออะไร:** 18 skill และ 2 agent จาก workflow ภายในของทีม Cursor เช่น `verify-this`, `control-ui`, `control-cli`, `deslop`, `fix-ci`, `loop-on-ci`, `get-pr-comments`, `make-pr-easy-to-review`, `review-and-ship`, `what-did-i-get-done`
- **ทำงานอย่างไร:** 16 skill ทำงานเอง มีแค่ `pr-review-canvas` และ `thermo-nuclear-code-quality-review` ที่ต้องเรียกเอง
- **ใช้ไม่ได้ใน Claude Code:**
  - rules แบบ `.mdc`
  - `workflow-from-chats` เพราะอ่านแชทของ Cursor
  - agent `ci-watcher` ใช้ค่าตั้งที่มีเฉพาะใน Cursor (`model: fast`, `is_background`)
- **ต้องมี:** `gh` สำหรับ skill ด้าน CI และ PR
- **เรียกด้วยชื่อเต็ม** เช่น `/cursor-team-kit:deslop` เพราะหลาย skill ทำงานซ้อนกับ commit-commands และ ponytail-review

### claude-security (`claude-security@claude-plugins-official`, ปิดอยู่เป็นค่าเริ่มต้น)

- **คืออะไร:** ใช้หลาย agent สแกนช่องโหว่ทั้ง repo, คัดกรอง finding ที่มีอยู่แล้ว, ทำ threat model, วิเคราะห์ attack surface และมี GitHub Action สำหรับรีวิว PR
- **ต้นทุน:** ประมาณ 1,525 token ต่อ session, มี 17 agent และ 5 hook หนักเกินกว่าจะเปิดไว้ตลอดสำหรับงานที่ทำเป็นครั้งคราว
- **ไฟล์ที่เขียน:** `CLAUDE-SECURITY-<timestamp>/` เก็บ finding และ patch

## 3. Plugin ที่ชนกันและวิธีแก้

| คู่ที่ชน | ปัญหา | วิธีแก้ |
|---------|-------|--------|
| karpathy กับ ponytail | karpathy บอกว่า "ถ้าไม่ชัดให้ถาม" แต่ ponytail บอกว่า "ถ้าสั่งกว้างๆ ให้ทำเวอร์ชันเล็กสุด" Claude จะทำตามตัวที่อยู่ใน context ตอนนั้น และกฎเรื่องความเรียบง่ายก็ซ้ำกัน | ถอด karpathy ออก เก็บเฉพาะกฎที่ไม่ซ้ำไว้ใน `CLAUDE.md` และระบุว่ากฎเหล่านั้นมาก่อน ponytail |
| caveman กับ humanizer และ caveman กับเอกสาร | caveman ย่อทุกอย่าง รวมถึง README และข้อความใน PR | กฎใน `CLAUDE.md`: ข้อความที่คนจะอ่านต้องเขียนเป็นประโยคเต็ม ถ้ายังห้วนอยู่ ให้ `/caveman off` ก่อนเขียน |
| ponytail-review, caveman-review และ review-and-ship | คำว่า "review this PR" ตรงกับหลาย skill | `CLAUDE.md` กำหนดว่า "review this" ไปที่ ponytail-review ตัวอื่นใช้เมื่อเรียกชื่อเท่านั้น |
| scrutinize กับ ponytail-review | "is this overkill?" ตรงกับทั้งสองตัว | กำหนดว่า "ควรทำไหม" และ "มีทางที่ง่ายกว่าไหม" ไปที่ scrutinize ส่วน "ถูกต้องไหม" ไปที่ ponytail-review |
| caveman-commit กับ commit-commands | caveman-commit ทำงานเมื่อพิมพ์ "/commit" และตอน stage ไฟล์ | กำหนดว่า commit ใช้ `/commit-commands:commit` ส่วน caveman-commit ใช้เมื่อเรียกชื่อเท่านั้น |
| frontend-design กับ impeccable | ทั้งสองตัวทำงานเมื่อเป็นงาน UI | เก็บ impeccable ถอด frontend-design ออก ถ้าทำ frontend ไม่บ่อยและอยากได้ตัวเบา ให้เลือกกลับกัน |
| pstack, ponytail และ caveman | กฎ 3 ชุดดึงไปคนละทางตอนวางแผน | pstack ปิดไว้เป็นค่าเริ่มต้นและต้องเรียกเอง ระหว่างที่ poteto-mode วางแผน อาจ `/caveman off` ไว้ก่อน |

## 4. การตั้งค่า

### `~/.claude/CLAUDE.md` (ระดับ user ใช้กับทุกโปรเจกต์)

ใส่ไฟล์นี้ในโฟลเดอร์ `.claude` ที่ home ของคุณ ไม่ใช่ `.claude/` ในโปรเจกต์ เพราะกฎเหล่านี้อ้างถึง plugin ที่ลงไว้ในเครื่องคุณ ซึ่งเพื่อนร่วมทีมอาจไม่ได้ลง ถ้ามีไฟล์อยู่แล้วให้ต่อท้าย อย่าเขียนทับ แล้วเช็คด้วย `/memory` ว่าโหลดแล้ว

```markdown
## Coding rules (override ponytail where they conflict)
- If a request can be read more than one way, or a wrong guess is costly to undo, state the readings and ask before coding. Only build the smallest version when the request is clear but broad.
- Touch only what the task needs. Mention unrelated dead code; don't delete it unless asked.
- Bug fix: when the project has tests, write a failing test that reproduces it first, then fix.
- For new features and refactors, work in this order: question the requirement, remove what isn't needed, simplify, then speed up, and automate last. Never optimize or automate something that shouldn't exist.

## Honesty and verification
- Never invent APIs, flags, file paths, config keys or versions. Check the code, docs or --help first; if you can't check, say it's unverified.
- If you're unsure, say so and mark guesses as guesses. Don't state them as facts.
- Don't say something works until you've run it (tests, build or the command). If you couldn't run it, say so.
- Report errors, failures and skipped steps plainly. Never weaken a test, skip it, or swallow an error to make things pass.
- After two failed attempts at the same problem, stop and explain what you tried and what you think is wrong, instead of trying random changes.

## Subagents
- Spawn the `code-reviewer` and `caveman:cavecrew-reviewer` agents only when the user names them. Don't pick them on your own for a review request.

## Writing for people
- README, docs, PR descriptions, emails and anything a person will read outside this chat: full, natural sentences, even when caveman is on.

## Skill routing
- "review this" / "code review": use ponytail-review. Use caveman-review only when asked by name.
- "should we do this" / "second opinion" / "simpler way": use scrutinize. If scrutinize isn't installed, use ponytail-review.
- Commits: use /commit-commands:commit. Use caveman-commit only when asked by name.

## pstack
- If a pstack playbook says to run /deslop and cursor-team-kit isn't installed, run /ponytail-review on the diff instead.
```

ถ้าต้องการให้ตอบเป็นภาษาไทย เพิ่มบรรทัดนี้:

```markdown
- Reply in Thai. Keep code, commands, commit messages and technical terms in English.
```

**ความหมายของแต่ละกฎ**

**Coding rules** (กฎ 3 ข้อแรกมาจาก karpathy-skills และระบุไว้ว่ามาก่อน ponytail)
1. ถ้าคำสั่งตีความได้หลายแบบ หรือถ้าเดาผิดแล้วแก้กลับยาก ให้บอกว่าตีความได้แบบไหนบ้างแล้วถามก่อนเขียนโค้ด ทำเวอร์ชันเล็กสุดเฉพาะเมื่อคำสั่งชัดแต่กว้าง
2. แก้เฉพาะส่วนที่งานต้องการ ถ้าเจอ dead code ที่ไม่เกี่ยวให้บอก แต่อย่าลบเว้นแต่จะสั่ง
3. เวลาแก้บั๊ก ให้เขียน test ที่ fail เพราะบั๊กนั้นก่อน แล้วค่อยแก้
4. สำหรับฟีเจอร์ใหม่และ refactor ให้ทำตามลำดับ: ตั้งคำถามกับ requirement → ตัดสิ่งที่ไม่จำเป็น → ทำให้ง่าย → ทำให้เร็ว → ทำอัตโนมัติเป็นขั้นสุดท้าย ห้าม optimize หรือทำอัตโนมัติกับสิ่งที่ไม่ควรมีอยู่ ข้อนี้มาจาก 5-step algorithm ของ Musk เก็บไว้เฉพาะเรื่อง*ลำดับ* และตัดประโยค "ถ้าตัดแล้วไม่ต้องเติมกลับอย่างน้อย 10% แปลว่ายังตัดไม่พอ" ทิ้ง เพราะไม่เหมาะกับ agent ที่แก้โค้ดของคุณ

**Honesty and verification** (กันความผิดพลาด 5 แบบที่ทั้งสอง plugin ไม่ได้ครอบคลุม)
1. ห้ามแต่งชื่อ API, flag, path, config key หรือเวอร์ชันขึ้นมาเอง ให้เช็คจากโค้ด เอกสาร หรือ `--help` ก่อน ถ้าเช็คไม่ได้ให้บอกว่ายังไม่ได้ยืนยัน
2. ถ้าไม่แน่ใจให้บอก และติดป้ายว่าอันไหนเป็นการเดา อย่าพูดเหมือนเป็นข้อเท็จจริง
3. ห้ามบอกว่าใช้ได้จนกว่าจะได้รันจริง (test, build หรือคำสั่ง) ถ้ารันไม่ได้ให้บอก
4. รายงาน error, สิ่งที่ล้มเหลว และขั้นที่ข้ามไปตรงๆ ห้ามลดเงื่อนไข test, ข้าม test หรือจับ error แล้วเงียบ เพื่อให้ดูเหมือนผ่าน
5. ถ้าแก้ปัญหาเดิมไม่ได้ 2 ครั้ง ให้หยุด แล้วอธิบายว่าลองอะไรไปและคิดว่าปัญหาอยู่ตรงไหน แทนการลองแก้มั่วไปเรื่อยๆ

**Writing for people:** README, เอกสาร, คำอธิบาย PR, อีเมล และอะไรก็ตามที่คนจะอ่านนอกแชท ต้องเขียนเป็นประโยคเต็มที่อ่านเป็นธรรมชาติ แม้ caveman เปิดอยู่ ใส่ไว้เพื่อกันไม่ให้ caveman ย่อเอกสารจนอ่านไม่รู้เรื่อง

**Skill routing:** ให้คำขอที่กำกวมมีปลายทางเดียว skill ทุกตัวยังเรียกด้วยชื่อตรงๆ ได้เสมอ
- "review this" หรือ "code review" → ponytail-review ส่วน caveman-review ใช้เมื่อเรียกชื่อเท่านั้น
- "ควรทำไหม", "ขอความเห็นอีกมุม" หรือ "มีทางที่ง่ายกว่าไหม" → scrutinize
- commit → `/commit-commands:commit` ส่วน caveman-commit ใช้เมื่อเรียกชื่อเท่านั้น

**pstack:** ถ้า playbook ของ pstack สั่งให้รัน `/deslop` แต่ไม่ได้ลง cursor-team-kit ให้ใช้ `/ponytail-review` ตรวจ diff แทน ใช้เฉพาะเมื่อไม่ได้ลง cursor-team-kit

**ทำไมกฎเป็นภาษาอังกฤษ:** กฎและ description ของ plugin ทุกตัวเป็นภาษาอังกฤษ Claude จะจับคู่กฎกับ skill ได้ตรงกว่า

### `CLAUDE.md` ของแต่ละโปรเจกต์

รัน `/init` ครั้งเดียวต่อโปรเจกต์ แล้วตัดให้เหลือแค่สิ่งที่ Claude เดาเองไม่ได้ เช่น คำสั่ง build, test, lint และ convention ของทีม ไฟล์นี้โหลดทุก session จึงควรสั้น

### caveman: `~/.config/caveman/config.json`

```json
{ "defaultMode": "manual" }
```

`manual` ไม่ใส่กฎเข้ามาตอนเริ่ม session จะเหลือแค่รายชื่อ skill (~1,370 token) เปิดใช้ด้วย `/caveman` ถ้ามีการตั้งค่าหลายที่ จะใช้ตามลำดับนี้ (บนสุดมาก่อน): `CAVEMAN_DEFAULT_MODE`, `.caveman/config.json` หรือ `.caveman.json` ใน repo, แล้วจึงเป็นไฟล์นี้

### ponytail: `~/.config/ponytail/config.json`

```json
{ "defaultMode": "full" }
```

`full` เป็นค่าเริ่มต้นอยู่แล้ว จะสร้างไฟล์นี้ก็ต่อเมื่ออยากเปลี่ยน env `PONYTAIL_DEFAULT_MODE` มาก่อนไฟล์นี้ ส่วนตัวเลือกของ plugin (task board, webhook) ตั้งได้ที่ `/plugin configure ponytail@ponytail`

### Marketplace (`.claude-plugin/marketplace.json`)

- plugin ของ Cursor ดึงจาก `cursor/plugins` ผ่าน source แบบ `git-subdir` ไม่มีโค้ดถูกก๊อปมาไว้ใน repo นี้
- ใส่ `"defaultEnabled": false` ให้ `pstack` และ `cursor-team-kit` แล้ว ติดตั้งเสร็จจะอยู่ในสถานะปิด (ทดสอบแล้ว)
- อย่าใส่ `version` ใน `plugin.json` ของ repo นี้ ถ้าใส่เลขเวอร์ชันไว้ เครื่องที่ติดตั้งแล้วจะใช้โค้ดเก่าต่อไปจนกว่าจะเปลี่ยนเลข ถ้าไม่ใส่ จะอัปเดตตาม commit เอง

## 5. งบประมาณ token

token ของ plugin ที่เปิดตลอดถูกส่งไปกับทุก request ระบบ prompt cache ช่วยให้ส่วนที่ซ้ำราคาถูกลงมาก แต่ยังกินพื้นที่ context และเพิ่มขึ้นตามจำนวน subagent

ต้นทุนต่อ session ของแต่ละ plugin ได้จาก `claude plugin details` รวมกับข้อความที่ hook ใส่เข้ามาซึ่งวัดจริง (ประมาณ 4 ตัวอักษรต่อ 1 token)

| Plugin | token ต่อ session | หมายเหตุ |
|--------|-------------------|---------|
| pstack | ~3,600 | description ของ 60 skill |
| caveman | ~1,370 + hook ~1,200 | ส่วน hook ไม่โหลดถ้าตั้ง `manual` |
| ponytail | ~560 + hook ~1,300 | บวกอีก ~750 ต่อ subagent ตั้ง `lite` ประหยัดได้แค่ ~80 |
| claude-security | ~1,525 | บวก 5 hook |
| pr-review-toolkit | ~1,600 | ไม่ได้ติดตั้ง |
| cursor-team-kit | ~900 | |
| impeccable | ~250 | บวก hook |
| scrutinize | ~170 | |
| humanizer | ~160 | |
| skill-creator | ~90 | |
| commit-commands | ~70 | |
| andrej-karpathy-skills | ~70 | ~630 เมื่อ skill ถูกโหลด ถอดออกแล้ว |
| frontend-design | ~60 | ถอดออกแล้ว |
| code-review plugin | ~15 | ไม่ได้ติดตั้ง `/code-review` ในตัวใช้แทนได้ |
| security-guidance | 0 | แต่เรียกโมเดลเพิ่มแทน |
| LSP plugins | 0 | |

- เปิดทุกตัว: ประมาณ 11,300 token ก่อนคุณจะพิมพ์อะไร
- ชุดที่แนะนำ: ประมาณ 3,900 token

นิสัยการใช้งานที่ประหยัดได้มากกว่าการเลือก plugin:

1. `/clear` ระหว่างงาน หนึ่งงานต่อหนึ่ง session
2. `/compact` ใน session ยาว ก่อนที่ context จะเต็ม
3. ให้ subagent สำรวจโค้ด ไฟล์ที่อ่านจะไม่เข้ามาใน context หลัก แต่ ponytail เพิ่ม ~750 token ต่อ subagent
4. เลือกโมเดลตามงานด้วย `/model` ถ้าใช้ pstack ให้กำหนดโมเดลตามบทบาทใน `/pstack:setup-pstack`
5. ทำ `CLAUDE.md` ทั้งสองไฟล์ให้สั้น
6. เขียนคำสั่งให้ชัด ponytail ประหยัดได้มากที่สุดกับงานที่มี spec ชัด ถ้าคำสั่งกำกวม ต้องแก้หลายรอบจนเสียมากกว่าที่ประหยัดได้
7. ดูว่ามีอะไรโหลดอยู่ด้วย `/context` และดูต้นทุนของแต่ละ plugin ด้วย `claude plugin details <name>`

## 6. Workflow ตั้งแต่เริ่มโปรเจกต์จนส่งมอบ

เปิด plugin ตัวหนักเฉพาะช่วงที่ใช้ งานแก้เล็กๆ ใช้แค่ช่วง 3 ถึง 5

| ช่วง | เป้าหมาย | เครื่องมือ | เปิดเพิ่ม |
|------|---------|-----------|----------|
| 0. ตั้งโปรเจกต์ | ให้ Claude รู้จักโปรเจกต์ | `/init`, LSP | |
| 1. Requirement | ตัดสินว่าอะไรไม่ต้องทำ | `/scrutinize docs/brief.md`, `/ponytail ultra` | |
| 2. Design | วางแผนก่อนเขียนโค้ด | plan mode, `/pstack:poteto-mode`, `/impeccable shape`, `threat-model`, `/scrutinize docs/design.md` | pstack, claude-security (ระบบที่มีข้อมูลอ่อนไหว) |
| 3. Build | ทำทีละชิ้นเล็ก หนึ่งชิ้นต่อหนึ่ง session | ponytail, security-guidance, `/impeccable polish`, เขียน test ก่อนแก้บั๊ก | pstack (งานใหญ่) |
| 4. Verify | พิสูจน์ว่าใช้ได้จริง | `/ponytail-review`, `/security-review`, `/pstack:blast-radius`, `/pstack:interrogate`, `/cursor-team-kit:verify-this`, `/cursor-team-kit:control-ui` | cursor-team-kit (ตรวจ UI) |
| 5. PR | ทำให้รีวิวง่าย | `/commit-commands:commit-push-pr`, `/caveman off` แล้ว `/humanizer:humanizer` สำหรับคำอธิบาย PR, `/cursor-team-kit:make-pr-easy-to-review` | |
| 6. CI และ feedback | CI ผ่าน และแก้ตามรีวิวครบ | `/cursor-team-kit:fix-ci`, `/cursor-team-kit:loop-on-ci`, `/cursor-team-kit:get-pr-comments`, `/commit-commands:clean_gone` | cursor-team-kit |
| 7. ส่งมอบ | ปลอดภัยและมีเอกสาร | `/claude-security`, `/ponytail-debt` เขียนลง `PONYTAIL-DEBT.md`, humanizer สำหรับเอกสาร, `/cursor-team-kit:what-did-i-get-done` | claude-security |
| 8. ทบทวน | เปลี่ยนบทเรียนเป็นกฎ | `/pstack:reflect`, skill-creator, `CLAUDE.md` | pstack |

เปิดหรือปิด plugin:

```bash
claude plugin enable pstack@pskills     # แล้วรัน /reload-plugins ใน session ที่เปิดอยู่
claude plugin disable pstack@pskills
```

รีวิว 3 แบบ ตอบ 3 คำถาม:

| คำถาม | เครื่องมือ |
|-------|-----------|
| ควรมีสิ่งนี้ไหม มีทางที่ง่ายกว่าไหม | scrutinize |
| ถูกต้องไหม ปลอดภัยไหม เขียนเกินจำเป็นไหม | ponytail-review |
| มีช่องโหว่ไหม | `/security-review`, security-guidance และ claude-security ก่อน release |

## 7. ควรทำและไม่ควรทำ

**ควรทำ**

- เปิด plugin กฎการเขียนโค้ดไว้ตัวเดียว (ponytail) กฎเพิ่มเติมใส่ใน `CLAUDE.md` และเขียนให้ชัดว่าข้อไหนมาก่อน
- ใช้ scrutinize ตัด scope ตั้งแต่ช่วง requirement และ design ได้ผลมากกว่ารีวิวตอนท้าย
- รันจริงก่อนเชื่อว่าใช้ได้ และอ่าน diff เองในงานสำคัญ
- เปิด pstack, cursor-team-kit และ claude-security เฉพาะช่วงที่ใช้
- เรียก skill ที่ทำงานซ้อนกันด้วยชื่อเต็ม (`/<plugin>:<skill>`)
- ใช้ humanizer กับทุกอย่างที่คนจะอ่าน และปิด caveman ก่อน
- ทำให้ `scripts/install-plugins.sh` ตรงกับตาราง Community ใน README เสมอ
- เปิด auto-update ของ marketplace `pskills` (`/plugin` → Marketplaces) เพราะ marketplace ที่ไม่ใช่ของ Anthropic ปิดไว้เป็นค่าเริ่มต้น
- อ่าน `SKILL.md` ก่อนติดตั้ง skill โดยเฉพาะจาก repo community ที่มีคนใช้น้อย

**ไม่ควรทำ**

- อย่าเปิดกฎสองชุดที่ขัดกัน (karpathy กับ ponytail) โดยไม่ระบุว่าชุดไหนมาก่อน
- อย่าตั้ง caveman เป็น `lite` เพราะคิดว่าจะเบาลง ในเวอร์ชัน 5.1.0 ค่านี้เหมือนค่าเริ่มต้นทุกอย่าง
- อย่าเปิด pstack ไว้ตลอด เพราะกิน token ต่อ session มากที่สุด
- อย่าติดตั้ง pskills ทั้งแบบ plugin และผ่าน `npx skills` จะได้ scrutinize ซ้ำสองชุด
- อย่า fork `cursor/plugins` ให้ใช้ source แบบ `git-subdir` แทน (หัวข้อ 8)
- อย่าใส่กฎระดับ user เหล่านี้ใน `.claude/CLAUDE.md` ของโปรเจกต์ที่ commit เข้า git เพราะเพื่อนร่วมทีมอาจไม่ได้ลง plugin เหล่านี้
- อย่าให้ agent "ตัดจนต้องเติมกลับ 10%" กฎนี้เหมาะกับทีมคน
- อย่าติดตั้ง security marketplace ทั้งชุดเพื่อ audit นานๆ ครั้ง ให้ติดตั้งเฉพาะ skill ที่ต้องใช้

## 8. บันทึกการตัดสินใจ

| การตัดสินใจ | เหตุผล | ทางเลือกที่ไม่เลือก |
|------------|-------|-------------------|
| ใช้ ponytail เป็นกฎการเขียนโค้ดที่เปิดตลอด | ผลประหยัดที่วัดได้มากกว่า และมีเครื่องมือ review, audit และ debt | karpathy: วัดแล้วได้ผลน้อยกว่า (ถูกลง 3–10%, คุณภาพเท่าเดิมหรือลดลงเล็กน้อยใน benchmark หนึ่ง) และชนกับ ponytail ส่วนการเปิดทั้งสองตัว ทำให้ได้คำสั่งที่ขัดกัน |
| ลด karpathy เหลือ 3 บรรทัดใน `CLAUDE.md` | เก็บ "ถามเมื่อกำกวม", แก้เฉพาะจุด และเขียน test ก่อนแก้บั๊ก ใช้ ~200 token แทน ~630 และไม่ชนกัน | เก็บ plugin ไว้ |
| caveman ตั้ง `manual` | ไม่ต้องโหลด ~1,200 token ตอนเริ่ม session เปิดเฉพาะ session ยาว | `lite`: เหมือน `caveman` ในเวอร์ชัน 5.1.0 |
| ponytail ตั้ง `full` | ประหยัดได้มากที่สุดเมื่อคำสั่งชัด `lite` แทบไม่ลด context | `lite` ทุกงาน: คุ้มเฉพาะงานที่คำสั่งกำกวมหรือยังสำรวจอยู่ |
| ทำ marketplace เองด้วย `git-subdir` แทนการ fork | ไม่ต้องมี bot sync, ไม่ติด merge conflict กับ `.claude-plugin/marketplace.json` ของ upstream และได้เวอร์ชันล่าสุดเสมอ ทดสอบแล้วติดตั้งได้ทั้งสองตัว | fork `cursor/plugins` (sync ติด conflict), fork ของคนอื่น `kdoroszewicz/cursor-plugins-claude` (เนื้อหาเหมือนกัน แต่ตามหลัง upstream) |
| pstack และ cursor-team-kit ตั้ง `defaultEnabled: false` | ประหยัด ~4,500 token ต่อ session ทดสอบแล้ว ติดตั้งเสร็จอยู่ในสถานะปิด | เปิดตลอด |
| cursor-team-kit เป็นตัวเลือก | pstack ใช้แค่ 3 จาก 18 skill และใช้ `/ponytail-review` แทน `deslop` ได้ | บังคับติดตั้ง |
| claude-security ปิดไว้เป็นค่าเริ่มต้น | ~1,525 token และ 5 hook สำหรับงานที่ทำแค่ก่อน release | เปิดตลอด |
| เลือก impeccable แทน frontend-design | ครอบคลุมกว่า (critique, audit, polish, animate, agent) | ลงทั้งสองตัว (ทำงานซ้อนกัน) |
| ไม่ใช้ Context7 | ไม่จำเป็น โควตาฟรี 1,000 ครั้งต่อเดือน และการค้นแต่ละครั้งเพิ่มเอกสารเข้า context | ติดตั้งพร้อมกฎจำกัดการใช้ |
| ไม่ใช้ Trail of Bits marketplace | เครื่องมือ security ของ official ครอบคลุมงานแอปทั่วไปแล้ว Trail of Bits คุ้มเฉพาะงาน audit เชิงลึก | อาจลงทีหลังเฉพาะ `supply-chain-risk-auditor` |
| หลักของ Musk: ใช้แค่เรื่องลำดับ | ลำดับ (ตั้งคำถาม, ตัด, ทำให้ง่าย, ทำให้เร็ว, ทำอัตโนมัติ) เหมาะกับ agent ที่ชอบทำอัตโนมัติเร็วเกินไป | ใช้ทั้งหมด รวมถึงการตัดอย่างรุนแรง |
| กฎใน `CLAUDE.md` เป็นภาษาอังกฤษ | ตรงกับกฎภาษาอังกฤษของ plugin | กฎภาษาไทย |

## 9. การดูแลรักษา

- **การอัปเดต:** plugin ของ Cursor ตาม upstream เสมอ cursor-team-kit อัปเดตตาม commit ของ upstream ส่วน pstack อัปเดตตาม `version` ของตัวเอง pskills อัปเดตตาม commit ของ repo นี้ ตราบใดที่ `plugin.json` ไม่มี `version`
- **ด่านตรวจก่อนรับอัปเดต (ไม่บังคับ):** ถ้าอยากอนุมัติทุกการเปลี่ยนแปลงจาก upstream ให้ล็อก `sha` ในทุก entry ที่เป็น `git-subdir` แล้วใช้ GitHub Action รายสัปดาห์เปิด PR เพื่อเลื่อน `sha` ไปตัวล่าสุด merge PR = ยอมรับอัปเดต ต้องเปิด "Allow GitHub Actions to create and approve pull requests" ในการตั้งค่า repo ด้วย
- **เพิ่ม plugin:** เพิ่มในตารางของ README และใน `scripts/install-plugins.sh` เช็คต้นทุนด้วย `claude plugin details` เช็คว่าคำที่ทริกเกอร์ไปชนกับ routing rules หรือไม่ และอัปเดตตารางในคู่มือนี้
- **ถอด plugin:** ลบออกจาก README, สคริปต์, routing rules และคู่มือนี้
- **วัดใหม่** หลัง plugin อัปเดตครั้งใหญ่ ชื่อโหมดเคยเปลี่ยนมาแล้ว (`lite`/`full` ของ caveman)
- **การใช้กับ agent อื่น:** skill (`SKILL.md`) ใช้กับ agent อื่นได้ แต่ hook, MCP server และคำสั่งของ plugin ใช้ไม่ได้ ถ้าจะแชร์ skill ให้เก็บต้นฉบับไว้ใน `.agents/skills/` แล้ว symlink `.claude/skills` ไปที่นั่น หรือใช้ `npx skills` เช็ค symlink ด้วย `ls -la ~/.claude/skills`

## 10. การแก้ปัญหา

| อาการ | สาเหตุ | วิธีแก้ |
|------|-------|--------|
| caveman แจ้ง "packages it lists were not installed ... yarn or pnpm lockfile" | Claude Code ติดตั้ง dependency ของ plugin จาก `bun.lock`, `package-lock.json` หรือ `npm-shrinkwrap.json` เท่านั้น yarn และ pnpm ถูกข้ามเพื่อความปลอดภัย | hook หลักเป็น Node ธรรมดาและยังทำงานได้ เช็คด้วย `/caveman status` ปล่อยไว้ได้ ยกเว้นต้องใช้ฟีเจอร์ MCP หรือ proxy ของ caveman แจ้งผู้พัฒนาให้แนบ lockfile ของ npm หรือ bun |
| "userConfig options not yet set" (ponytail, claude-security) | ค่าตั้งเสริมของ plugin ที่ยังไม่ได้ตั้ง | `/plugin configure <plugin>` ถ้าต้องการ ไม่ตั้งก็ได้ |
| กฎใน `CLAUDE.md` เหมือนไม่มีผล | ไฟล์ไม่ถูกโหลด หรือ session เก่ายังไม่โหลดใหม่ | ใช้ `/memory` ดูไฟล์ที่โหลดอยู่ แล้วเปิด session ใหม่ |
| skill ผิดตัวทำงาน | description ของหลาย skill ทับกัน | เรียกด้วยชื่อเต็ม แล้วเพิ่ม routing ใน `CLAUDE.md` |
| plugin ไม่ได้รับการแก้ไขล่าสุด | ล็อก `version` ไว้ หรือปิด auto-update | ลบ `version` หรือเปลี่ยนเลข แล้วรัน `/plugin marketplace update pskills` และ `/reload-plugins` |
| marketplace แบบ private ไม่อัปเดตเองเบื้องหลัง | git ต้องถามรหัส ซึ่งทำไม่ได้ในเบื้องหลัง | `gh auth login` แล้วตามด้วย `gh auth setup-git` |
| `validate` เตือนว่า "CLAUDE.md at the plugin root is not loaded" | `CLAUDE.md` ของ repo นี้มีไว้ใช้ตอนแก้ repo ไม่ใช่เนื้อหาของ plugin | เป็นเรื่องปกติ ไม่ต้องแก้ |
| context เต็มเร็วผิดปกติ | เปิด plugin ตลอดหลายตัวเกินไป | ดูด้วย `/context` แล้วปิดตัวที่ช่วงงานนี้ไม่ได้ใช้ |

## 11. ไฟล์ที่ plugin เขียนลงเครื่อง

`~` คือโฟลเดอร์ home (บน macOS คือ `/Users/<you>`) กด `Cmd+Shift+.` ใน Finder เพื่อแสดงโฟลเดอร์ที่ซ่อนอยู่

| Path | เขียนโดย |
|------|---------|
| `~/.claude/plugins/` (`cache/`, `marketplaces/`, `data/`, `installed_plugins.json`, `known_marketplaces.json`) | Claude Code |
| `~/.claude/settings.json` (`enabledPlugins`, `extraKnownMarketplaces`) | Claude Code |
| `~/.claude/.caveman-active` | caveman (โหมดปัจจุบัน) |
| `<file>.original.md` ข้างไฟล์ต้นฉบับ | `/caveman-compress` |
| `~/.config/caveman/config.json` | คุณ (ไม่บังคับ) |
| `~/.config/ponytail/config.json` | คุณ (ไม่บังคับ) |
| `~/.config/ponytail/band/<project>.csv` | ponytail หลังจบทุก turn เมื่อเปิดตัวเลือก task board ไว้ |
| comment `shortcut:` ในโค้ด | ponytail |
| `PONYTAIL-DEBT.md` | `/ponytail-debt` เฉพาะเมื่อสั่ง |
| `~/.claude/rules/pstack-models.md` | `/pstack:setup-pstack` |
| log การตัดสินใจแบบ TSV | pstack `show-me-your-work` (ยังไม่ได้ยืนยันตำแหน่ง) |
| `~/.claude/security/agent-sdk-venv` | security-guidance ตอนใช้ครั้งแรก |
| `.claude/claude-security-guidance.md`, `.claude/security-patterns.yaml` | คุณ (ไม่บังคับ) |
| `CLAUDE-SECURITY-<timestamp>/` | claude-security |
| `<skill-name>-workspace/`, `evals/evals.json` | skill-creator |

แนะนำให้เพิ่มใน `.gitignore` ของโปรเจกต์:

```gitignore
*.original.md
CLAUDE-SECURITY-*/
.claude/claude-security-guidance.local.md
```

## 12. เรื่องที่ยังไม่ได้ยืนยัน

ยังไม่ได้ทดสอบ ควรเช็คก่อนเชื่อ:

- Claude ทำตามกฎ "Writing for people" ทุกครั้งหรือไม่ตอนที่ caveman เปิดอยู่
- routing rules ใช้ได้ดีแค่ไหนเมื่อพิมพ์คำขอเป็นภาษาไทย
- caveman ประหยัด token ได้เท่าไรเมื่อตอบเป็นภาษาไทย
- ชื่อเรียกที่ถูกต้องของบาง skill ใน impeccable และ claude-security (พิมพ์ `/` ตามด้วยชื่อ plugin เพื่อดูรายการ)
- `show-me-your-work` ของ pstack เขียน log TSV ไว้ที่ไหน
- hook ของ impeccable และ claude-security ทำอะไรใน session ที่ไม่ได้ใช้ plugin นั้น