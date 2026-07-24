# claude-mem

> Part of [**claude-skills**](https://github.com/wjb127/claude-skills) — install everything with `/plugin marketplace add wjb127/claude-skills`

**A Claude Code skill for per-project external memory — split your project knowledge into bite-sized markdown chapters, recall only what you need.**

**프로젝트별 외장 기억소 Claude Code 스킬 — 프로젝트 지식을 작은 마크다운 챕터로 쪼개 저장하고, 필요한 챕터만 호출.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude_Code-skill-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![No API key](https://img.shields.io/badge/API_key-not_required-green)](#)

---

## Why claude-mem? / 왜 claude-mem인가?

Claude Code has a finite context window. Every session, you re-read CLAUDE.md, re-grep the codebase, re-discover the same gotchas. That's wasted tokens — and worse, wasted attention.

Claude Code의 컨텍스트 윈도우는 유한합니다. 매 세션마다 CLAUDE.md를 다시 읽고, 코드베이스를 다시 grep하고, 같은 함정을 다시 발견합니다. 토큰 낭비이자 더 큰 문제는 주의력 낭비입니다.

**claude-mem** is an external index built on the filesystem:

**claude-mem**은 파일시스템에 구축하는 외장 인덱스입니다:

- Split project knowledge into **8KB chapters** under `memory/`
- Smart auto-router on `/mem` — first call inits, next call saves, idle session catches up
- **Recall by keyword** instead of reading everything (`/mem recall "auth"` → opens 1-2 files)
- Auto-registered in `.gitignore` so secrets/notes stay local
- Stop hook suggests `/mem save` after ≥30 lines changed (optional)

- 프로젝트 지식을 **8KB 챕터**로 쪼개 `memory/` 폴더에 저장
- `/mem` 스마트 자동 라우터 — 첫 호출은 init, 다음은 save, 유휴 세션은 catchup
- 전체 읽기 대신 **키워드로 호출** (`/mem recall "인증"` → 1-2개 파일만 펴짐)
- `.gitignore` 자동 등록으로 비밀번호/메모가 로컬에만 머무름
- 변경 30라인 이상 시 Stop hook이 `/mem save` 제안 (선택)

```
/mem                        # smart router (init / save / catchup, picks one)
/mem save "deployment flow" # explicit save
/mem recall "auth"          # keyword-pinpoint recall
/mem visualize              # ASCII map of all memory chapters
/mem update "tenant"        # stale-detect against current code
```

That's the whole interface. / 인터페이스는 이게 전부입니다.

---

## The Mental Model / 정확한 mental model

**This is not memory in the human sense.** It is a structured external index that survives between sessions.

**사람의 기억과는 다릅니다.** 세션 사이를 살아남는 구조화된 외장 인덱스입니다.

| | Human memory | claude-mem |
|---|---|---|
| Update | Automatic, integrated | Explicit `save` / `update` |
| Storage | Neural, lossy | Filesystem, lossless |
| Recall | Associative | Keyword grep |
| Stale risk | Self-correcting | High — must `/mem update` |
| Best for | Tacit knowledge | Explicit project facts |

| | 사람 기억 | claude-mem |
|---|---|---|
| 갱신 | 자동 통합 | 명시적 `save` / `update` |
| 저장 | 신경망, 손실 가능 | 파일시스템, 무손실 |
| 회상 | 연상 기반 | 키워드 grep |
| Stale 위험 | 자가 보정 | 높음 — `/mem update` 필요 |
| 적합 용도 | 암묵지 | 명시적 프로젝트 사실 |

> Treat memory chapters as **"snapshots that need refresh"**, not **"the truth right now"**. Use `/mem update` regularly.
>
> 메모 챕터는 **"갱신이 필요한 스냅샷"**이지 **"지금 이 순간의 진실"**이 아닙니다. `/mem update` 주기적으로 사용.

---

## Installation / 설치

### 1. Drop the skill into Claude Code's skills directory

```bash
mkdir -p ~/.claude/skills
git clone https://github.com/wjb127/claude-mem.git ~/.claude/skills/mem
```

Or copy manually: place `SKILL.md` at `~/.claude/skills/mem/SKILL.md` and `scripts/*` at `~/.claude/skills/mem/scripts/`.

또는 수동: `SKILL.md`를 `~/.claude/skills/mem/SKILL.md`에, `scripts/*`를 `~/.claude/skills/mem/scripts/`에 배치.

### 2. (Optional) Enable auto-suggest Stop hook / (선택) 자동 제안 Stop hook 활성

```bash
chmod +x ~/.claude/skills/mem/scripts/*.sh
~/.claude/skills/mem/scripts/install-stop-hook.sh
```

Requires `jq` (`brew install jq` on macOS).

### 3. Restart Claude Code / Claude Code 재시작

The `/mem` skill is now available globally. Memory chapters are saved per-project under `<project>/memory/`.

`/mem` 스킬이 글로벌로 사용 가능합니다. 메모 챕터는 프로젝트별로 `<project>/memory/`에 저장됩니다.

---

## Usage / 사용법

### First call — auto-init / 첫 호출 — 자동 init

```
$ cd ~/Project/new-project
> /mem
✓ memory/ created
✓ .gitignore updated
✓ README.md skeleton written
✓ Next /mem will auto-save your work
```

### Subsequent calls — auto-save / 그 다음 호출 — 자동 save

```
> /mem
✓ Analyzed last conversation: "server deployment flow"
✓ Saved: memory/01-server-deployment.md (3.2 KB)
✓ README index updated
```

### Clean session — auto-catchup / 작업 없음 — 자동 catchup

```
$ claude   # new session
> /mem
[ memory/README.md output — quick reference + file index ]
```

### Pinpoint recall / 핀포인트 호출

```
> /mem recall "kakao login"
[ opens memory/07-auth-providers.md only — other files untouched ]
```

### Visualize / 한눈에 시각화

```
> /mem visualize
gym-manage-landing-v2/memory/
│
├─ 🍎 iOS / Submission
│   ├─ 01-ios-app-deployment.md     identifiers, accounts, build flow
│   ├─ 02-apple-iap-incident.md     ★ ongoing Apple Support case
│   └─ 03-revenuecat.md             payment sheet, pre-review checklist
│
├─ 🏗 Infrastructure
│   ├─ 04-operation-upgrade.md      idempotency, Sentry release
│   └─ 05-multitenant.md            tenant_id, NULL handling
...
```

---

## Subcommands / 서브커맨드

| Command | What it does | 동작 |
|---|---|---|
| `/mem` | Smart auto-router (init / save / catchup) | 스마트 자동 라우터 |
| `/mem init` | Force-initialize memory/ | 강제 초기화 |
| `/mem save <topic>` | Save with explicit topic name | 주제명으로 저장 |
| `/mem recall <keyword>` | Grep-based pinpoint recall | 키워드 핀포인트 호출 |
| `/mem update <pattern>` | Stale-detect against code | 코드와 비교, stale 감지 |
| `/mem visualize` | ASCII map of all chapters | 전체 챕터 시각화 |
| `/mem split <file>` | Split oversized file | 큰 파일 분할 |
| `/mem index` | Regenerate README index | README 인덱스 재생성 |
| `/mem rm <file>` | Delete with confirmation | 확인 후 삭제 |

---

## File Format / 파일 형식

Each chapter follows a template:

각 챕터는 템플릿을 따릅니다:

```markdown
# <Title>

**최종 갱신**: 2026-05-26

<One-line summary — what this document is about>

**언제 펴볼지**: <when to open this file — keywords for grep>

## ...
## 같이 보면 좋은 문서

- `XX-other.md` — cross-reference
```

Files are named `NN-<kebab-case>.md` (`01-deployment.md`, `02-auth.md`, etc.).

파일명은 `NN-<kebab-case>.md` 형식 (`01-deployment.md`, `02-auth.md`).

---

## Safety / 안전장치

| Safeguard | What it prevents | 방지하는 것 |
|---|---|---|
| 8KB size gate | Context window compact triggers | compact 트리거 |
| Auto `.gitignore` | Secrets leaking to public repos | 비밀번호 노출 |
| Keyword recall (not full read) | Token explosion | 토큰 폭주 |
| Delete confirmation | Accidental loss | 실수 삭제 |
| Split preserves backup | Information loss | 정보 손실 |

---

## Auto-suggest Stop Hook / 자동 제안 Stop hook

When enabled, after every Claude Code turn:

활성화하면 Claude Code의 매 turn 종료 후:

1. Check if in a git repo (skip if not) / git 저장소인지 확인 (아니면 skip)
2. Count changed lines since last commit / 마지막 commit 이후 변경 라인 수 측정
3. If ≥ 30 lines and ≥ 5 min since last save → inject hint / 30라인 이상 + 마지막 save 후 5분 경과 → 힌트 주입
4. Toggle off: `touch ~/.claude/.mem-autosuggest-off` / 끄려면

---

## Limitations / 한계

Honest disclaimer. / 솔직한 면책:

1. **Stale risk**: chapters drift from reality unless you run `/mem update`. / `/mem update` 없으면 stale 위험.
2. **Local-only by default**: `.gitignore` excludes `memory/` for security. / `.gitignore` 처리되어 다른 기기 미동기.
3. **Meta cost**: writing/managing memory costs tokens. Worth it only when revisit frequency ≥ write cost. / 작성 비용 < 재방문 빈도일 때만 손익.
4. **Not real memory**: this is an external file index, not weight-level recall. Treat accordingly. / 외장 파일 인덱스, 가중치 수준 회상 아님.

If you need cross-machine memory, commit `memory/` explicitly (remove from .gitignore first) — but **only after auditing for secrets**.

기기 간 동기화 필요하면 `memory/`를 명시적으로 commit (먼저 .gitignore에서 제거) — 단 **비밀번호 검토 후**.

---

## Inspired By / 참고

- [Claude Code Skills documentation](https://docs.anthropic.com/en/docs/claude-code)
- The same author's [codex-image](https://github.com/wjb127/codex-image) — paired AI tooling pattern.
- Notion / Obsidian — the human equivalent.

---

## License / 라이선스

MIT — see [LICENSE](LICENSE).

---

## Contributing / 기여

Issues and PRs welcome. Korean or English both fine.

이슈와 PR 환영합니다. 한국어/영어 둘 다 OK.
