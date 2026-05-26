# memory/

External memory managed by `/mem` skill. Topic-split markdown files.
Recall only the chapter you need → save context window.

Registered in `.gitignore` — does not go to git.

## Quick Reference

- Entry point: https://example.com
- Deploy: Vercel (`vercel --prod`)
- Repo: https://github.com/example/my-project

## File Index

### 🚀 Deployment / Infra
| File | When to open |
|---|---|
| `01-deployment.md` | New release / staging issue / env var check |

### 🔐 Auth / Security
| File | When to open |
|---|---|
| `02-auth-providers.md` | New OAuth provider / login bug / token refresh |

### 🚨 Gotchas
| File | When to open |
|---|---|
| `03-gotchas.md` | Stuck debugging / sanity check / "why doesn't this work?" |

## Usage

- Restore context: `/mem catchup` (or `/mem`)
- Keyword search: `/mem recall <keyword>`
- New memo: `/mem save <topic>`
- Visualize: `/mem visualize`
