# Gotchas — Repeated Traps

**최종 갱신**: 2026-05-26

A growing catalog of traps that bit us more than once. Read this when stuck.

**언제 펴볼지**: Stuck debugging / "why doesn't this work?" / sanity check before new feature.

## Build / TypeScript

### Framer Motion ease type error
```typescript
// ❌ TypeScript error
transition={{ ease: "easeOut" }}

// ✅
transition={{ ease: "easeOut" as const }}
```

### Missing "use client" with Swiper
Swiper components require `"use client"` at the top of the file. Build passes, runtime breaks.

## Vercel

### echo for env vars
```bash
# ❌ Adds newline → "value\n" → silent validation failure
echo "value" | vercel env add KEY production

# ✅ printf has no newline
printf "%s" "value" | vercel env add KEY production
```

### Domain redirects in code
Don't put domain redirects in `middleware.ts`. Use Vercel dashboard → Project Settings → Domains instead.

## Database

### NULL with .eq() in Supabase/PostgREST
```typescript
// ❌ Silent fail (= null is always false in SQL)
.eq('tenant_id', null)

// ✅
.is('tenant_id', null)
```

### Missing tenant_id in UNIQUE constraint
```sql
-- ❌ Multi-tenancy broken
UNIQUE (member_id, check_in_date)

-- ✅
UNIQUE (member_id, check_in_date, tenant_id)
```

## React / Next.js

### `type="number"` UX issue
```jsx
// ❌ Arrow buttons, can't delete the value
<input type="number" />

// ✅
<input
  type="text"
  inputMode="numeric"
  onChange={e => setValue(e.target.value.replace(/[^0-9]/g, ''))}
/>
```

## Auth

### "Hallucinated" import paths
LLM tools often invent these paths — they don't exist:

| ❌ Wrong | ✅ Correct |
|---|---|
| `import { getSession } from '@/lib/session'` | `import { getCurrentAdmin } from '@/lib/auth-utils'` |
| `import { getCurrentUser } from '@/lib/api/auth'` | `import { getCurrentAdmin } from '@/lib/auth-utils'` |

Grep before merging: `grep -r "@/lib/session\|@/lib/api/auth" --include="*.ts"`

## 같이 보면 좋은 문서

- `01-deployment.md` — Vercel env var details
- `02-auth-providers.md` — Auth setup
