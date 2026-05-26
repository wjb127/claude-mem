# Deployment Flow

**최종 갱신**: 2026-05-26

How this project ships to production. Vercel + GitHub Actions + a small smoke check.

**언제 펴볼지**: New release / staging issue / env var check / "where do I deploy?"

## TL;DR

```
git push origin main → GitHub Actions runs test → Vercel auto-deploys preview → manual promote to production
```

## Commands

```bash
# Local build verification
pnpm build

# Deploy preview manually
vercel

# Deploy to production
vercel --prod

# View deployment logs
vercel logs
```

## Environment Variables (Vercel)

Set via `printf "%s" "value" | vercel env add KEY production`:

| Key | Scope | Notes |
|---|---|---|
| `DATABASE_URL` | server-only | Postgres connection |
| `NEXT_PUBLIC_API_URL` | public | API base URL |
| `STRIPE_SECRET_KEY` | server-only | Payment processing |

> ⚠️ `printf` not `echo` — echo adds newline that corrupts the value.

## Smoke Check

After every deploy, hit these URLs:

- `https://example.com/` → expect 200
- `https://example.com/api/health` → expect `{"status":"ok"}`
- `https://example.com/api/db-check` → expect `{"connected":true}`

## Rollback

```bash
# Find previous deployment
vercel ls

# Promote previous deployment
vercel promote <deployment-url>
```

## 같이 보면 좋은 문서

- `03-gotchas.md` — Vercel env var quirks
