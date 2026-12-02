# Runbook: Nginx Configuration Reload Failure

- **Symptom:** `docker compose restart nginx` fails or old config remains active.

## 1. Test Syntax Before Reloading
```bash
docker compose exec nginx nginx -t
```
`nginx -t` prints the exact file and line number of any syntax or missing certificate error.

## 2. Apply Safely
```bash
docker compose exec nginx nginx -s reload
```
