#!/usr/bin/env bash
# Private, disposable review workspace. NEVER run this as an Internet service.
set -euo pipefail
umask 077
if [[ $# != 2 ]]; then
  echo "Usage: $0 /path/to/null-itsm-api /path/to/nullitsm.github.io" >&2
  exit 2
fi
API="$(cd "$1" && pwd -P)"
WEB="$(cd "$2" && pwd -P)"
PY="$API/.venv/bin/python"
[[ -x "$PY" && -f "$API/alembic.ini" && -f "$WEB/null-itsm-sign-in.html" ]] || {
  echo 'Missing review checkouts or the API virtual environment.' >&2; exit 2;
}
[[ ! -e "$API/.env" ]] || {
  echo 'Use a fresh API checkout without a .env file.' >&2; exit 2;
}
# Start the workspace without inheriting external NULL settings or integrations.
# This runner accepts only the disposable environment values defined below.
while IFS='=' read -r key _; do case "$key" in NULL_*) unset "$key";; esac; done < <(env)
for bin in initdb pg_ctl psql redis-server; do command -v "$bin" >/dev/null || {
  echo "Missing $bin; put PostgreSQL 16 and Redis 7 utilities on PATH." >&2; exit 2;
}; done
export NO_PROXY=127.0.0.1,localhost no_proxy=127.0.0.1,localhost AWS_EC2_METADATA_DISABLED=true
"$PY" - <<'PY'
import socket
for port in (8000, 8124, 55432, 56379):
    with socket.socket() as sock:
        try:
            sock.bind(("127.0.0.1", port))
        except OSError:
            raise SystemExit(f"Loopback port {port} is occupied. No services were started.")
PY
D="$(mktemp -d "${TMPDIR:-/tmp}/null-review-workspace.XXXXXX")"
PIDS=()
PG_STARTED=no
cleanup() {
  for pid in "${PIDS[@]}"; do kill "$pid" 2>/dev/null || true; done
  for pid in "${PIDS[@]}"; do wait "$pid" 2>/dev/null || true; done
  if [[ "$PG_STARTED" == yes ]]; then
    pg_ctl -D "$D/db" -m fast -w stop >/dev/null || { echo 'Database did not stop cleanly; review data retained.' >&2; return; }
  fi
  rm -rf -- "$D"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
random() { "$PY" -c 'import secrets; print(secrets.token_urlsafe(36))'; }
PGPASS="$(random)"
APPPASS="$(random)"
OWNPASS="$(random)"
printf '%s\n' "$PGPASS" > "$D/init-password"
pg_lib=()
if [[ -n "${PGSHAREDIR:-}" ]]; then pg_lib=(-L "$PGSHAREDIR"); fi
initdb -D "$D/db" "${pg_lib[@]}" -U postgres --auth=scram-sha-256 --pwfile="$D/init-password" --no-locale -E UTF8 >"$D/init.log" 2>&1 || { cat "$D/init.log" >&2; exit 1; }
rm -f "$D/init-password"
pg_ctl -D "$D/db" -l "$D/postgres.log" -o "-c listen_addresses=127.0.0.1 -c port=55432 -c unix_socket_directories=" -w start >/dev/null
PG_STARTED=yes
PGPASSWORD="$PGPASS" psql -X -h 127.0.0.1 -p 55432 -U postgres -d postgres -v ON_ERROR_STOP=1 >/dev/null <<SQL
CREATE USER null_owner WITH PASSWORD '$OWNPASS';
CREATE USER null_app WITH PASSWORD '$APPPASS';
CREATE DATABASE null_review OWNER null_owner;
GRANT CONNECT ON DATABASE null_review TO null_app;
SQL
unset PGPASS
redis-server --bind 127.0.0.1 --port 56379 --protected-mode yes --save '' --appendonly no --dir "$D" > "$D/redis.log" 2>&1 & PIDS+=("$!")

export NULL_ENV=development NULL_DEBUG=false NULL_EMAIL_PROVIDER=none NULL_SMTP_HOST="" NULL_S3_BUCKET=""
export NULL_APP_URL=http://127.0.0.1:8124 NULL_CORS_ORIGINS=http://127.0.0.1:8124
export NULL_REDIS_URL=redis://127.0.0.1:56379/0 NULL_CELERY_BROKER_URL=redis://127.0.0.1:56379/1 NULL_CELERY_RESULT_BACKEND=redis://127.0.0.1:56379/2
export NULL_DATABASE_OWNER_URL="postgresql+psycopg://null_owner:$OWNPASS@127.0.0.1:55432/null_review"
export NULL_DATABASE_URL="postgresql+psycopg://null_app:$APPPASS@127.0.0.1:55432/null_review"
export NULL_JWT_SECRET="$(random)"
export NULL_FIELD_ENCRYPTION_KEY="$("$PY" -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())')"
unset OWNPASS APPPASS
cd "$API"
"$PY" -m alembic upgrade head >"$D/migrations.log" 2>&1 || { echo 'Workspace migration failed.' >&2; exit 1; }
"$PY" -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --no-access-log >"$D/api.log" 2>&1 & PIDS+=("$!")
"$PY" -m http.server 8124 --bind 127.0.0.1 --directory "$WEB" >"$D/web.log" 2>&1 & PIDS+=("$!")
"$PY" - "$D" <<'PY'
import pathlib, secrets, sys, time
import httpx
data = pathlib.Path(sys.argv[1])
base = "http://127.0.0.1:8000"
sign_in = "http://127.0.0.1:8124/null-itsm-sign-in.html?api=1"
email = "workspace-owner@example.com"
password = "NullReview1!" + secrets.token_urlsafe(24)
with httpx.Client(timeout=3, trust_env=False) as client:
    for _ in range(60):
        try:
            ready = client.get(base + "/health/ready")
            if ready.status_code == 200 and ready.json().get("status") == "ok" and client.get(sign_in).status_code == 200:
                break
        except httpx.RequestError:
            pass
        time.sleep(0.25)
    else:
        raise SystemExit("Frontend or API dependencies failed readiness checks.")
    local_org = client.post(base + "/api/v1/auth/register", json={
        "org_name": "NULL Review Workspace", "org_email": email, "admin_name": "Review Owner",
        "admin_email": email, "password": password,
    })
    if local_org.status_code != 201:
        raise SystemExit(f"Private test organization setup failed (HTTP {local_org.status_code}).")
    session = client.post(base + "/api/v1/auth/login", json={"email": email, "password": password})
    if session.status_code != 200 or session.json().get("status") != "ok":
        raise SystemExit("The private test owner could not sign in.")
    dashboard = client.get(base + "/api/v1/dashboards/me",
                           headers={"Authorization": "Bearer " + session.json()["access_token"]})
    if dashboard.status_code != 200:
        raise SystemExit(f"Private dashboard was not available (HTTP {dashboard.status_code}).")
    (data / "review-login").write_text(f"{email}\n{password}\n")
    print(f"Private NULL Review Workspace ready: {sign_in}")
    print(f"Disposable owner login is stored locally at {data / 'review-login'}.")
    print("Keep this command running. Ctrl+C stops services and removes this disposable organization.", flush=True)
PY
# Exit and clean up if any of the foreground services stops.
for ((;;)); do
  for pid in "${PIDS[@]}"; do
    if ! kill -0 "$pid" 2>/dev/null; then echo 'A review workspace service exited.' >&2; exit 1; fi
  done
  sleep 1
done
