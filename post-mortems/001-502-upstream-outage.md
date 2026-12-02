# Post-Mortem 001: Simulated Upstream Outage (502 Bad Gateway)

- **Date / Duration:** 2026-12-02 (11:27:55 UTC – 11:28:24 UTC, ~29s total)
- **Severity:** Sev 1 (Simulated complete API outage)
- **Impact:** 100% of external HTTPS traffic to `https://localhost/*` returned `502 Bad Gateway` while `api` was stopped.

## Timeline (UTC)
- **11:27:40–11:27:50:** Baseline healthy (`blackbox_health`, `nginx`, `node`, `prometheus` all `up`; `/health` returning `200` in `rt=0.002s`).
- **11:27:55:** `api` container stopped (`docker compose stop api`).
- **11:27:57:** `curl -k -i https://localhost/health` returned `HTTP/1.1 502 Bad Gateway`. Nginx logged:
  `[error] 35#35: *29 api could not be resolved (3: Host not found)` (`rt=3.991`).
- **11:28:09:** Prometheus rule `ApiHealthProbeDown` (`probe_success == 0 for 10s`) fired and routed to Alertmanager (`state: active`).
- **11:28:18:** Mitigation applied (`docker compose start api`).
- **11:28:24:** `https://localhost/health` returned `200 OK` (`{"status":"ok","db":"connected","uptime":6}`).

## Root Cause
The `backend-ledger` upstream container (`api`) was stopped, removing its Docker DNS entry (`api:3000`) and causing Nginx to return `502 Bad Gateway`.

## What Went Well
- Blackbox Exporter detected the outage within 5s, and `ApiHealthProbeDown` fired in Alertmanager after the 10s threshold.
- Nginx stayed online using `resolver 127.0.0.11 valid=10s` and immediately resumed routing once `api` restarted.

## Action Items
- Documented triage steps in [`runbooks/502-bad-gateway.md`](../runbooks/502-bad-gateway.md).
- Keep `restart: unless-stopped` and a container `HEALTHCHECK` on `api` in production.
