# NULL Platform — Development Register

Central register for the whole product. Updated at each phase boundary from
the component workstreams' reports. Statuses: not started | in progress |
done | blocked | deferred.

## Components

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

## Endpoint console scope (Dec 8, 2026)

The console has two distinct navigation groups, preserving the existing ITSM
shell. Use a compact enterprise sidebar, a workspace title and filters, and
data tables with a device detail drawer. On narrow screens the navigation
collapses and the table can scroll without moving the whole page. Do not
replace operational tables with marketing cards.

### Endpoint Security

| Workspace | First useful view | Dependency |
| --- | --- | --- |
| Patch and update management | Update inventory, affected devices, rollout status | Signed update catalog and approved endpoint management provider |
| Endpoint detection and response | Provider alerts, severity, device, and evidence timeline | EDR provider, read-only first |
| Vulnerability remediation | Findings imported from approved sources, affected assets, owners, and remediation status | Finding import and device identity mapping |
| Next-gen antivirus | Protection health, signature freshness, and provider events | Antivirus provider |
| Browser security | Managed browser policy and compliance status | Managed browser inventory and policy provider |
| Application control & privilege management | Application policy and elevation review queue | Approved policy and privilege provider |
| Data security | Policy coverage and provider-reported DLP events | DLP provider; no collection of file contents by default |
| Zero Trust Network Access | Access policy and posture decisions reported by the provider | ZTNA and identity provider |

### Endpoint Management

| Workspace | First useful view | Dependency |
| --- | --- | --- |
| Asset management | Searchable device inventory and device detail | Tenant-scoped inventory feed |
| Application distribution | Approved catalog and deployment status | Signed packages and existing deployment provider |
| Digital employee experience | Device performance and reliability trends | Approved telemetry with retention and privacy controls |
| Remote access and troubleshooting | Device support eligibility and consent/session history | Approved support provider; no unattended access by default |
| Mobile device management | Enrollment and policy compliance | MDM provider |
| OS imaging and deployment | Approved image catalog and deployment status | Imaging provider and approved rollout process |
| Configuration management | Baselines, compliance, and drift | Policy provider and device inventory |
| Reporting and auditing | Filtered operational reports and action history | Server-enforced report and audit permissions |

### First implementation slice and release gates

1. Map existing screens to these groups and reuse their components and routes.
2. Wire Asset management and Patch and update management as read-only views
   once inventory and patch sources are verified. Keep real data, no records,
   stale data, missing integration, and access denied visually distinct.
3. Verify tenant isolation and role-specific visibility in the API and UI,
   empty and error states, keyboard navigation, and mobile table behavior.
4. Gate provider-backed changes separately. Enforce permissions, approvals,
   and audit logging server-side; render progress only from actual job state.
   Show unsupported workspaces as unavailable, not as working controls or
   fake results.

Scope recorded for review; this entry does not certify that any endpoint
provider, agent workflow, or production capability is live.
