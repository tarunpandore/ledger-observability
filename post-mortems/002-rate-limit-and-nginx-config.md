# Post-Mortem 002: Rate-Limit Saturation (429) & Nginx Config Guard

- **Date:** 2026-12-02 (~11:28:25 UTC)
- **Impact:** Burst traffic exceeded Nginx `limit_req` budget; invalid Nginx directive caught before reload.

## Observations
1. **Rate-Limit Drill (`5r/s`, `burst=10`, `nodelay`):**
   - Fired 25 sequential HTTPS requests to `https://localhost/health`.
   - **Result:** `13` requests succeeded (`200 OK`) and `12` excess burst requests were shed with **`429 Too Many Requests`**, protecting the upstream Node.js/MongoDB tier.
2. **Pre-Reload Config Check (`nginx -t`):**
   - Tested an invalid directive in `nginx.conf` against `nginx:1.27-alpine`.
   - **Result:** `nginx -t` exited non-zero with exact file and line diagnosis:
     `nginx: [emerg] unknown directive "invalid_directive" in /etc/nginx/nginx.conf:2`

## Action Items
- Keep `nginx -t` mandatory in CI (`.github/workflows/ci.yml`) and before any manual reload ([`runbooks/nginx-config-failure.md`](../runbooks/nginx-config-failure.md)).
- Tune `rate=5r/s` and `burst=10` per endpoint SLA before production traffic.
