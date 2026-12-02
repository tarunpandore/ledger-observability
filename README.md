# ledger-observability

Production-style reverse proxy and observability stack around [`backend-ledger`](https://github.com/tarunpandore/backend-ledger), combining **Nginx (TLS + rate limiting)**, **Prometheus**, **Blackbox Exporter**, **Node Exporter**, **Alertmanager**, and **Grafana** at **\$0 cloud cost**.

## Architecture
```
[ Client / curl ]
       │ HTTPS (:443, TLS)
       ▼
[ Nginx Reverse Proxy ] ──► /stub_status ──► [ nginx-exporter ]
       │                                              │
       ├──► http://api:3000 (backend-ledger)          │
       │         │                                    ▼
       │         ▼                             [ Prometheus ] ──► [ Alertmanager ]
       │    [ mongo:7 (rs0) ]                         │
       │                                              ▼
[ blackbox-exporter ] ──► probes https://nginx/health  [ Grafana (:3001) ]
```

## Quick Start
```bash
bash scripts/gen-certs.sh
docker compose up -d
```
- **API via Nginx HTTPS:** `curl -k https://localhost/health`
- **Prometheus:** `http://localhost:9090`
- **Alertmanager:** `http://localhost:9093`
- **Grafana (`admin`/`admin`):** `http://localhost:3001` (pre-loaded **Golden Signals** dashboard)

## Failure Drills, Runbooks & Post-Mortems
- [`runbooks/502-bad-gateway.md`](runbooks/502-bad-gateway.md) — Diagnosing `502 Bad Gateway` when `api` is down (`ApiHealthProbeDown` alert + Nginx `error.log`).
- [`runbooks/nginx-config-failure.md`](runbooks/nginx-config-failure.md) — Catching broken upstream/TLS directives with `nginx -t` before reload.
- [`post-mortems/001-502-upstream-outage.md`](post-mortems/001-502-upstream-outage.md) — Recorded `502` outage drill: Alertmanager `ApiHealthProbeDown` fired in ~14s, recovered in ~6s after `docker compose start api`.
- [`post-mortems/002-rate-limit-and-nginx-config.md`](post-mortems/002-rate-limit-and-nginx-config.md) — Recorded rate-limit drill (25 rapid requests: `13` × `200`, `12` × `429`) and `nginx -t` syntax failure check.

## CI Validation
GitHub Actions validates every push with:
- `shellcheck scripts/*.sh`
- `docker compose config -q`
- `nginx -t`
- `promtool check config` & `promtool check rules`

## Cost & Teardown
- **Cost:** `$0` (runs locally in Docker Desktop).
- **Teardown:** `docker compose down -v`
