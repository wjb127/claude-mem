# OAuth Providers

**최종 갱신**: 2026-05-26

OAuth provider setup (Google, GitHub, Kakao). Token refresh strategy.

**언제 펴볼지**: New provider setup / login bug / token refresh failure / "why is auth slow?"

## Active Providers

| Provider | Client ID Env | Callback URL |
|---|---|---|
| Google | `GOOGLE_CLIENT_ID` | `/api/auth/callback/google` |
| GitHub | `GITHUB_CLIENT_ID` | `/api/auth/callback/github` |
| Kakao | `KAKAO_CLIENT_ID` | `/api/auth/callback/kakao` |

## Token Strategy

- Access token TTL: 1 hour
- Refresh token TTL: 30 days (rotating)
- Refresh trigger: 5 min before access token expires (background)

## Common Issues

### "redirect_uri_mismatch" on first call
Provider console has different callback URL from the env. Compare:
- Provider dashboard: `https://example.com/api/auth/callback/google`
- `.env`: `NEXTAUTH_URL=https://example.com`

Trailing slash matters on some providers.

### Kakao silently fails in production
Kakao OAuth requires HTTPS in production. `localhost` works in dev but breaks on first prod deploy.
Fix: use `https://` even in test environments.

## 같이 보면 좋은 문서

- `03-gotchas.md` — More auth-related traps
