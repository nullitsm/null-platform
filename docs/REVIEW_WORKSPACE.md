# Private NULL review workspace

This disposable workspace runs the tested technician workflow against real
PostgreSQL and Redis. It binds to loopback only, disables external mail and
integrations, and creates a synthetic owner rather than touching any live
organization. Restarting it starts fresh. Do not use production data or
forward these development ports to the Internet.

## Start it

Install Python 3.12, PostgreSQL 16 client and server utilities, and Redis 7.
Make `initdb`, `pg_ctl`, `psql`, and `redis-server` available on `PATH`.
Start from clean checkouts with no API `.env` file:

```sh
git clone --branch dot/technician-workflow-review https://github.com/nullitsm/null-itsm-api.git
git clone --branch dot/technician-workflow-review https://github.com/nullitsm/nullitsm.github.io.git
git -C null-itsm-api checkout --detach 2f85094bfb09fd08f1925f1c337bd49ab840ae86
git -C nullitsm.github.io checkout --detach 8a3392ab1b333fbd6a441db40bef170ac11a42ca
(cd null-itsm-api && python3.12 -m venv .venv && .venv/bin/python -m pip install -r requirements.txt)
./scripts/start-review-workspace.sh ./null-itsm-api ./nullitsm.github.io
```

Run those commands from this platform checkout. Use the sign-in URL from the
runner on the same computer and the generated owner login in its local
`review-login` file. Do not copy that login to Git or shared notes. The
runner waits for the database, cache, API and web page, then verifies the
owner can sign in and read the dashboard. Ctrl+C stops the four services and
removes the disposable workspace. Ports 8000, 8124, 55432 and 56379 must be free.

For a synthetic technician, use an `@example.com` address. Delivery stays
in the local outbox. Accept generated invites using a separate browser
profile on the same computer. Never send a loopback link to a remote recipient.

## Remote access is a separate release

The static GitHub Pages site cannot accept real invites, and this runner is
not a deployment. Remote technicians need an authorized HTTPS host with
an API-backed frontend, persistent PostgreSQL and Redis, and configured
mail delivery. The current review UI enables connected mode on loopback
only; staging needs a separately tested HTTPS frontend/API configuration.
Do not weaken the loopback guards or expose the local reviewer as a shortcut.

Review changes: [frontend PR #10](https://github.com/nullitsm/nullitsm.github.io/pull/10)
and [API PR #5](https://github.com/nullitsm/null-itsm-api/pull/5).
