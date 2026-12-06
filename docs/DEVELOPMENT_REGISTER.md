# NULL Platform — Development Register

Central register for the whole product. Updated at each phase boundary from
the component workstreams' reports. Statuses: not started | in progress |
done | blocked | deferred.

## Pre-AWS engineering baseline (2026-12-04 ET)

Current entry. Older entries below are historical and do not represent the
current source, tests, or production readiness.

| Repository | Audited main | What is present | Verified gap |
| --- | --- | --- | --- |
| [Frontend](https://github.com/nullitsm/nullitsm.github.io) | [89bb950](https://github.com/nullitsm/nullitsm.github.io/commit/89bb950f0d793d7319c583c044b62e06304487e7) | GitHub Pages demo, 21 HTML documents, two shared JS files, an invite-acceptance API path | Most app pages use embedded, divergent demo bootstraps. Sign-in uses browser session state. Tickets/detail and several operational screens use browser data; Command Center and CMDB do not call their embedded API client. No frontend test runner in the audited commit. |
| [API](https://github.com/nullitsm/null-itsm-api) | [2d0bff5](https://github.com/nullitsm/null-itsm-api/commit/2d0bff54e031ebef7d6e9320122dd52f27c76065) | FastAPI/PostgreSQL routes, migrations and tests for auth, roles, tenant isolation, ticketing, SLAs, workflows, catalog, endpoint records, patching, vulnerabilities, admin, reports, integrations and audit | Source existence is not browser integration or production validation. Live agents, signed update/artifact delivery, SSO session issuance, external adapter behavior, storage, and payment depend on additional code or environment evidence. Review egress policy before enabling tenant-configured external destinations. |
| [Platform](https://github.com/nullitsm/null-platform) | [1db8554](https://github.com/nullitsm/null-platform/commit/1db8554d18bd38e79f4e495b460e22d9e09ba81f) | Architecture, manifest, and register; no executable product | Agent, integrations, and infrastructure repository URLs returned 404 through the connector; access/existence is unverified. The API repo exists; previous notes calling it pending are obsolete. |

### Application evidence by workstream

| Workstream | Frontend baseline | Existing API foundation | Next verification |
| --- | --- | --- | --- |
| Identity and navigation | Browser-only sign-in and copied page guards; invite acceptance calls real API but hands off to demo Command Center | auth, organizations, roles, identity, users | Keep the verified local sign-in/ticket slice separate; connect invite completion, org admin and Command Center, with negative authorization tests. |
| Service desk | Tickets/detail, requests, changes, problems and catalog hold browser records or show static data | tickets, requests, notifications, sla, assignment_groups, catalog, workflows, changes, problems, portal | Wire ticket detail, ownership and assignment first, then SLA/workflow history, service requests and employee portal; verify tenant-specific actions and errors. |
| Knowledge and analytics | Knowledge Base starts empty; Analytics has static data and local CSV export | knowledge, reporting, dashboards, exports | Publish from persisted records, verify export permissions, paging, filtering and empty/error states. |
| Endpoint and vulnerability management | In-memory controls, local CMDB, and unavailable patch/vulnerability actions | agents, endpoints, assets, cmdb, patching, vulnerabilities | Verify authorized enrollment/inventory with a real disposable agent and signed artifacts before enabling actions. Verify authenticated result and audit trail. |
| Enterprise and platform admin | Users, tenants and audit views are local-only; settings lack durable integration | platform, audit, subscriptions, billing, integrations, webhooks, ops, apikeys | Verify admin grant/MFA boundaries and revocation, attach configured integrations only after destination restrictions, confirm append-only audit and disabled unconfigured providers. |
| Release and operations | GitHub Pages is a public demo; no deployed backend verified | Docker/CI/Terraform definitions tracked; latest CI is failing before test steps | Restore CI verification, reproducible migrations, isolated backup/restore, and a release checklist; leave AWS untouched. |

Source evidence: [frontend snapshot](https://github.com/nullitsm/nullitsm.github.io/tree/89bb950f0d793d7319c583c044b62e06304487e7), [API routers](https://github.com/nullitsm/null-itsm-api/tree/2d0bff54e031ebef7d6e9320122dd52f27c76065/app/routers), [API development register](https://github.com/nullitsm/null-itsm-api/blob/2d0bff54e031ebef7d6e9320122dd52f27c76065/docs/DEVELOPMENT_REGISTER.md). A route existing in source does not establish safe, complete or deployed behavior.

### Milestones and acceptance

| Milestone | Status | Evidence required to close |
| --- | --- | --- |
| M0: Audit the three repositories | Complete | Pinned snapshots and source findings above. |
| M1: Local sign-in and tickets | Verified in local browser preview | Browser exercises real login, org selection and MFA where required; ticket list/create persists against PostgreSQL; logout revokes session; unsupported demo actions are not available in API mode. |
| M2: Permissions and service desk | In progress | Ticket details, status/priority, assignment, history, replies, staff-only notes and organization removal verified. Continue queue, SLA, workflows, catalog and customer portal; hosted invite acceptance needs its deployed destination verified. |
| M3: Enterprise operations | Open | Connect admin, reporting, integrations and audit. Gate unreviewed external destinations and verify provider failures are explicit. |
| M4: Authorized endpoint lifecycle | Open | Verify authenticated enrollment, inventory and heartbeat, role-scoped patch approvals and compliant job/result audit on test devices; verify signing and key handling before any real rollout. |
| M5: Deployment readiness | Open | Validate local migrations, recovery/backup, secrets policy, CI gates, operational documentation and release configuration; no provisioning or cloud expenses. |

### Test and review ledger

- **Frontend:** local branch `dot/local-api-integration`, commit
  `4c620edf5ca8c4d2f00337e32b94e0d01ee94bc0`. Explicit loopback-only sign-in
  and Requests branch with no demo fallback. Chromium contract suite: **4
  passed** with intercepted API fixtures, including MFA/organization and
  password-change steps, permission-aware Requests, refresh, logout, and demo
  preservation. Separate browser smoke passed the unauthenticated redirect
  and legacy demo sign-in. Real PostgreSQL/Redis + FastAPI + Chromium
  verification passed single-org and MFA/multi-org flows, persisted ticket
  creation/reload, separate-org visibility denial, and API logout with refresh
  revocation. Standalone real smoke runner committed in `669c393`.
- **API baseline:** isolated PostgreSQL 16.16 and Redis 7.0.15,
  `bash scripts/run_tests_locked.sh -q` at `2d0bff5` exited 4 before test
  collection. Alembic 0001 tried to use current model metadata with missing
  mailbox OAuth table metadata. Separately, importing `app.main` failed on
  an empty-204 handler declaration under FastAPI 0.116.2. Local commits
  `0297ddb` (startup) and `b342b39` (migrations) restored startup, OpenAPI
  generation, an empty database upgrade to 0020 and a legacy 0019 upgrade
  that preserved an existing ticket. First full suite after repair:
  **380 passed / 10 failed**, with notification and platform assertions
  under investigation on that snapshot. A newer API main, [`2aa9f69`](https://github.com/nullitsm/null-itsm-api/commit/2aa9f691371be6bc07e5ad80e8e13660344aecd6), arrived during the work. It adds canonical tests and two verification scripts but still only includes migrations through 0019. Its unmodified suite repeated the 0001 setup failure. Carrying forward the two verified API startup/schema fixes while retaining all current upstream tests; the register's earlier passing counts are historical.
  See [API local setup](https://github.com/nullitsm/null-itsm-api/blob/2d0bff54e031ebef7d6e9320122dd52f27c76065/docs/DEV_SETUP.md).
- **API CI:** [run 47460807547](https://github.com/nullitsm/null-itsm-api/actions/runs/47460807547)
  failed at dependency installation and audit input, before pytest, lint,
  OpenAPI, backup/restore, Bandit or gitleaks. Workflow references absent
  `requirements.txt`, `scripts/check_openapi.py`,
  `scripts/test_backup_restore.sh`, and `.gitleaks.toml`. Its test script
  expects a repository-local venv, which the workflow does not create. No
  published commit superseded the partial upload at audit time. Recover the
  original inputs if available; otherwise repair CI on its own branch and
  preserve the intended release checks.
- **Post-audit upstream update:** API [`f13efd4`](https://github.com/nullitsm/null-itsm-api/commit/f13efd46f762232d83a36d08e55e809f8f08657d) restores the canonical migrations 0020–0025. Preserve these and canonical tests rather than publishing the earlier local fallback schema. Its [CI run](https://github.com/nullitsm/null-itsm-api/actions/runs/47461596610) still stops at missing `requirements.txt` before tests or scans. Rechecking only the remaining startup and historical migration repairs against the new head.
- **Latest verified baseline:** fresh API at [`37cefa2`](https://github.com/nullitsm/null-itsm-api/commit/37cefa2d6dfe077e06c32de7bb0a6175e256e345), using its upgraded package requirements, booted to migration 0025 without the earlier local recovery changes. The unmodified suite passed 492 tests with the backup test skipped; [API draft PR #1](https://github.com/nullitsm/null-itsm-api/pull/1) makes the helpers executable and the same local baseline then passed **493/493**, including a disposable PostgreSQL dump/restore. An independent probe confirmed restored data and row policy, but application-role grants were not restored; production recovery is not signed off. Legacy upgrade testing also found that an old ticket can keep its assignee but be labeled unassigned. Review a guarded state backfill separately.
- **Previous CI failure:** [run 47462032659](https://github.com/nullitsm/null-itsm-api/actions/runs/47462032659) on [`bceb9f2`](https://github.com/nullitsm/null-itsm-api/commit/bceb9f2b10b0be387a44f6a2af884ce0da68e8ec) used the newly uploaded lock. Install, lint, OpenAPI, pip-audit and Bandit passed; locked pytest could not find `.venv/bin/python`, and the organization-mode secret-scanning action requested a license. Fix runner setup and use a free, pinned secret scanner rather than buying a license or disabling the check.
- **CI repair:** [API draft PR #2](https://github.com/nullitsm/null-itsm-api/pull/2) restores the locked Python environment, PostgreSQL client verification and backup gate; it replaces the licensed action with a checksum-pinned CLI, default detection rules, redaction, and one verified localhost test fixture exception. The exact-lock local suite passed **493/493**, plus the standalone backup check, lint, OpenAPI and scanner checks. [Hosted run 47464907126](https://github.com/nullitsm/null-itsm-api/actions/runs/47464907126): both security and test jobs passed, including 493/493 hosted tests and the dedicated backup round trip.
- **Ticket details:** [frontend draft PR #3](https://github.com/nullitsm/nullitsm.github.io/pull/3) opens real ticket details and saves status/priority when the caller has update permission. Verified edits after reload in single-org and MFA/multi-org browser sessions, with normal list visibility denied to a separate organization. Hosted demo unchanged.
- **Technician assignment and history:** [frontend draft PR #4](https://github.com/nullitsm/nullitsm.github.io/pull/4) lists API-eligible technicians only, checks assign and reassign permissions, saves assignment with an optional reason, and shows server-provided history. Four browser contract tests and a fresh real PostgreSQL/API smoke passed in single-org and MFA/multi-org sessions, including persistence after reload.
- **Replies and staff-only notes:** [frontend PR #5](https://github.com/nullitsm/nullitsm.github.io/pull/5) and [API PR #3](https://github.com/nullitsm/null-itsm-api/pull/3). Real browser sessions backed by PostgreSQL verified ordinary replies from both roles, a staff-only note, and no private or duplicate entry in the requester’s timeline. All 17 workstream API tests and four browser contracts passed locally.
- **Technician removal:** [frontend PR #7](https://github.com/nullitsm/nullitsm.github.io/pull/7) adds the authorized Requests → Organization Users action with explicit confirmation and server protections. Four browser contracts and live removal of a disposable technician passed; the deactivated status persisted and no real memberships changed.
- **Invitation acceptance:** [frontend PR #6](https://github.com/nullitsm/nullitsm.github.io/pull/6) and [API PR #4](https://github.com/nullitsm/null-itsm-api/pull/4) normalize and verify local generated links. Real Chromium/PostgreSQL acceptance, three browser contracts and 49 backend tests passed. The public Pages route loads but does not provide the API at that origin. Exact recipient 404 remains unverified pending the deployed destination; no live changes or resends.
- **Reference design:** [frontend draft PR #2](https://github.com/nullitsm/nullitsm.github.io/pull/2) refines sign-in, Command Center, and six operations screens. The review is scoped to the application only. The review branch passed desktop/mobile browser checks and the real sign-in/MFA/ticket smoke against `37cefa2`. It uses existing photography, not original collage numbers or flattened page screenshots.
- Organization GitHub access now works. Frontend [draft PR #1](https://github.com/nullitsm/nullitsm.github.io/pull/1)
  contains the tested local slice (remote tree verified byte-for-byte against
  the local branch). The API recovery and platform register each have their
  own development branch; no changes have been merged.
- Do not merge into main without approval or provision AWS. The public demo
  is not evidence of an operational production platform.

## Components (historical)

| Component | Repo | Status |
| --- | --- | --- |
| Frontend (ITSM screens) | nullitsm/nullitsm.github.io | Live |
| Backend (FastAPI) | nullitsm/null-itsm-api | In progress (Phase 1) |
| Endpoint agent | nullitsm/null-endpoint-agent | Planned (Phase 3) |
| Integrations | nullitsm/null-integrations | Planned (Phase 4) |
| Infrastructure | nullitsm/null-infrastructure | Planned (Phase 1 as code only) |

## Frontend rounds (in flight, Nov 25, 2026)

| Feature | Implementation | Backend | Frontend | Security | Test | Deployment |
| --- | --- | --- | --- | --- | --- | --- |
| Ticket storage (browser persistence) | In progress | Browser localStorage | Tickets page | — | Local verify pending | Push pending |
| Ticket detail page (unified timeline, 4 ticket types) | In progress | Browser stores | New detail page | — | Local verify pending | Push pending |
| Users & Roles page | In progress | Browser store | New page | — | Local verify pending | Push pending |
| Endpoint Management module (16 System Manager screens, identity header) | Queued | Demo/simulated until agent | After ticket round | RBAC + action log | Pending | Pending |
| Light / Dark / System theme | Queued | — | After endpoint module | — | Pending | Pending |

## Phase 1 — Platform Foundation (backend repo, in progress)

| Feature | Implementation | Backend | Frontend | Security | Test | Deployment |
| --- | --- | --- | --- | --- | --- | --- |
| FastAPI app, versioned API, health checks, docs | In progress | In progress | — | — | Pending | Dev env pending |
| DB schema + RLS (orgs, users, memberships, roles, permissions, role_permissions, user_roles, invitations, sessions, audit_logs) | In progress | In progress | — | RLS | Pending | — |
| Auth (OIDC, MFA, recovery, invitations, sessions, refresh) | In progress | In progress | Deferred | — | Pending | Cognito: AWS approval needed |
| Organization management | In progress | In progress | Deferred | — | Pending | — |
| Users & Roles API | In progress | In progress | Deferred | Granular perms | Pending | — |
| Append-only audit logging | In progress | In progress | — | Immutable | Pending | — |
| Docker dev environment | In progress | In progress | — | — | Pending | — |
| AWS staging (ECS, RDS, Redis, S3, Cognito, CloudWatch, backups, CI/CD) | Not started | Code only | — | — | Backups untested | **Blocked: infrastructure approval** |
| Frontend integration (sign-in, Command Center, Settings, Users & Roles, API client, org context) | Deferred | Contract only | Deferred | — | Pending | After frontend rounds settle |

## Phases 2–5 (not started)

| Phase | Implementation | Backend | Frontend | Security | Test | Deployment |
| --- | --- | --- | --- | --- | --- | --- |
| 2 — Complete ITSM Engine | Not started | — | — | — | — | — |
| 3 — Endpoint and Security Engine | Not started | — | — | — | — | Agent repo to be created |
| 4 — Enterprise Operations | Not started | — | — | — | — | — |
| 5 — Commercial SaaS | Not started | — | — | — | — | Payments: provider + prod credentials approval needed |

## Outstanding dependencies

- AWS infrastructure approval (staging, Cognito, managed Postgres/Redis, S3,
  backups) — nothing provisioned until approved.
- Payment provider + production credentials approval (Phase 5).
- Frontend rounds to settle before backend frontend-integration work.
- GitHub remote for the backend repo (to be created when Phase 1 lands).
- Baseline frontend head: `be38333228373760cad736a876b8305c150c79f6`.

## Expanded scope — competitive gaps (Nov 25, 2026)

Added to the master build: make NULL commercially competitive with
ServiceNow, ManageEngine, and Jira Service Management.

| Requirement | Tier | Status |
| --- | --- | --- |
| Email-to-ticket and email notifications | Essential | Not started |
| Employee self-service portal | Essential | Not started |
| Advanced SLA and escalation engine | Essential | Not started |
| Asset lifecycle and software licensing | Essential | Not started |
| SAML, SCIM and directory integrations | Essential | Not started |
| Customer data import and export | Essential | Not started |
| Platform administration console | Essential | Not started |
| Subscription billing and usage metering | Essential | Not started |
| Backup and disaster recovery | Essential | Not started |
| Security testing and monitoring | Essential | Not started |
| Network operations and monitoring | Enterprise | Not started |
| Advanced workflow orchestration | Enterprise | Not started |
| On-call scheduling | Enterprise | Not started |
| Major incident management | Enterprise | Not started |
| Service dependency mapping | Enterprise | Not started |
| Advanced reporting and custom dashboards | Enterprise | Not started |
| API developer portal | Enterprise | Not started |
| Release management and feature flags | Enterprise | Not started |
| Customer support and status page | Enterprise | Not started |
| Compliance and evidence management | Enterprise | Not started |
| NULL Intelligence AI assistant | Differentiator | Not started |
| Threat intelligence workspace | Differentiator | Not started |
| Infrastructure intelligence and topology | Differentiator | Not started |
| Predictive operational analytics | Differentiator | Not started |
| Automated vulnerability correlation | Differentiator | Not started |
| Cross-module remediation orchestration | Differentiator | Not started |

Also in scope: GRC module (SOC 2 / ISO 27001 / NIST CSF / CIS mappings —
helps customers manage compliance, does NOT certify NULL), integration
framework (Entra ID, Intune, Greenbone, Defender, Slack, Teams, GitHub,
Power BI, SMTP, M365, Google Workspace, AD, LDAP, SNMP, webhooks, payments),
final navigation structure (Command Center, Service Management, IT
Operations, Security, Infrastructure, ITSM Workflows, Automation, Analytics,
Administration, Platform Management), and 12 personas with per-persona
workspaces and permissions.

## Administrative domain separation (Nov 25, 2026)

| Requirement | Status |
| --- | --- |
| Organization Users page (separate from Platform Admin Users) | In progress (frontend) |
| Platform Admin Users page | In progress (frontend) |
| Navigation split (Organization Administration / Platform Administration, platform group gated) | In progress (frontend) |
| Tenant Management page | In progress (frontend) |
| Platform Audit Logs page (append-only) | In progress (frontend) |
| Separate org vs platform permission namespaces | Complete (backend, Phase 1 — migrations 0002–0003, 54/54 tests passing, verified by parent Nov 25) |
| Backend enforcement of all restrictions | Complete (backend, Phase 1 — RLS + grant-scope + MFA step-up + support grants, live-boot verified Nov 25) |
| Migration strategy (no silent elevation, flag unclassifiable accounts) | Complete (backend, Phase 1 — documented in repo docs/SECURITY.md) |
| Security tests (tenant isolation, role separation, privilege boundaries) | Complete (backend, Phase 1 — 19 platform tests, 54/54 total passing) |

**Backend Phase 1 complete (Nov 25, 2026):** FastAPI modular monolith, PostgreSQL + RLS, Redis/Celery, OIDC-ready auth (local dev JWT; Cognito in production), Argon2id, TOTP MFA, 8-role org RBAC, two-domain org/platform model, append-only audit, docs (DATA_MODEL, API_CONTRACT §7.8 platform namespace, SECURITY, DECISIONS, FRONTEND_INTEGRATION, JS client). Repo `~/workspace/null-itsm-api/`, 7 commits, head `be836d0`; GitHub remote `nullitsm/null-itsm-api` being created and pushed by the parent. Docker NOT available in the VM — compose files are code-only; verification used local PostgreSQL 16 + Redis 7. AWS provisioning, Cognito, staging deployment all still gated on infrastructure approval; nothing provisioned, nothing spent. Phase 2 (ITSM engine + Tier 1: email-to-ticket, self-service portal, advanced SLA, SAML/SCIM, import/export) starts next.

## Unassigned request queue and SLA visibility (Dec 5, 2026)

- Draft [frontend PR #8](https://github.com/nullitsm/nullitsm.github.io/pull/8), stacked on #5: API-mode Requests shows the authenticated organization's unassigned queue, ordered by priority and fetched 50 rows at a time. It displays API-recorded deadlines and breach state. Assignment refreshes the queue; no changes to SLA policy or backend permissions.
- Verified four browser contracts and a separate Chromium run against disposable FastAPI, PostgreSQL and Redis: an employee requester could not open the queue, another organization could not see the ticket, response and resolution deadlines rendered, and assignment removed the ticket from the queue after reload.
- No main merge, exposure to real organizations, public deployment or AWS work. Command Center metrics remain the next independent candidate.

## Connected Command Center (Dec 5, 2026)

- Draft [frontend PR #9](https://github.com/nullitsm/nullitsm.github.io/pull/9), stacked on #8. API-mode Requests links to the same existing Command Center layout, which now displays real authorized ticket totals, priority breakdown, the unassigned queue snapshot, and the current user's assignments from the selected organization. Demo sessions and data remain separate; no privilege changes.
- Verified five Chromium regression tests and a separate Chromium/FastAPI/PostgreSQL/Redis run at API local commit `18d21d5`: created and assigned synthetic requests, checked real counts and assignment rows, confirmed isolation between two disposable organizations, verified requester restrictions, mobile navigation, sign-out, and rejection of a mismatched dashboard response.
- Still unavailable in this view: service health, change calendar, historical trends, average resolution time, and SLA compliance rates. No main merge, production changes, or AWS activity.

## Combined technician workflow (Dec 6, 2026)

- Draft [frontend PR #10](https://github.com/nullitsm/nullitsm.github.io/pull/10), paired with [API PR #5](https://github.com/nullitsm/null-itsm-api/pull/5), combines the invitation and removal controls with the current Requests queue and Command Center. Tested trees: frontend `3a5c1160501666bc28158613e9ee9e8f3f456741`, API `c534b7e29c7ffff203a388f85ded489f98727a77`.
- Verified with Chromium, FastAPI, disposable PostgreSQL and Redis: accept a generated invitation, sign in as the technician, assign a ticket from the unassigned queue, reload and see it on the technician dashboard, then remove the membership and verify the existing session loses API and browser access. Rechecked requester note privacy, organization isolation, dashboard authorization, and demo separation.
- The combined build passed 11 browser contract tests and all 493 locked backend tests locally. Backend warnings remain, including duplicate OpenAPI operation IDs; the test result is not a production release clearance.
- Existing remote invite recipients still need a reachable, API-backed workspace and an authorized release. The static public preview cannot accept real invitations. No real emails, memberships, deployments, main merges or AWS changes.

## Recovery permissions and zero-cost pilot (Dec 6, 2026)

- [API PR #6](https://github.com/nullitsm/null-itsm-api/pull/6) preserves backup access-control entries; disposable PostgreSQL 16 restored table and function grants, default privileges and tenant policies and passed the focused recovery round trip.
- [Frontend PR #11](https://github.com/nullitsm/nullitsm.github.io/pull/11) and [API PR #7](https://github.com/nullitsm/null-itsm-api/pull/7) prepare a separate HTTPS-only public pilot. The GitHub Pages demo stays disconnected. The public pilot has no open registration, no outbound mail, a narrow set of routes, and a separately verified application database role.
- Local TLS, Chromium, FastAPI, PostgreSQL and Redis: synthetic invite and sign-in, queue assignment, dashboard persistence, membership removal and revoked access passed. Unrelated routes stayed unavailable and invite values did not appear in normal API request logs.
- A Render free-tier pilot was chosen; provider account connection and provider-side database-role checks are pending. No AWS, billing, main merge, existing site change or public deployment.
