# Runbook: Backend Ledger 502 Bad Gateway

- **Alert:** `ApiHealthProbeDown` (`probe_success{job="blackbox_health"} == 0`)
- **Impact:** All HTTPS requests to `https://localhost/*` return `502 Bad Gateway` from Nginx.

## 1. Check & Triage
```bash
docker compose ps
docker compose logs --tail=50 nginx
docker compose logs --tail=50 api
```
Look for `connect() failed (111: Connection refused) while connecting to upstream` in Nginx `error.log`.

## 2. Mitigate / Fix
```bash
# Confirm MongoDB replica set is healthy first
docker compose ps mongo

# Restart or bring up the API container
docker compose up -d api
```

## 3. Verify Recovery
```bash
curl -k -i https://localhost/health
# Expect HTTP/1.1 200 OK {"status":"ok","db":"connected",...}
```
