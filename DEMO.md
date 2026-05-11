# Cobrix Claims Batch — Seeded Findings

OWASP alignment: A01 Broken Access Control, A02 Cryptographic Failures, A03 Injection, A04 Insecure Design, A05 Security Misconfiguration, A08 Software and Data Integrity Failures, A09 Security Logging and Monitoring Failures, A10 SSRF.

## SAST (11)

| ID | CWE | File | Description |
|---|---|---|---|
| COB-SAST-001 | CWE-798 | `src/copybooks/runtime.cpy` | Hardcoded supervisor PIN used when `BATCH_OPERATOR_PIN` is missing. |
| COB-SAST-002 | CWE-798 | `src/copybooks/runtime.cpy` | Hardcoded batch API key fallback embedded in source. |
| COB-SAST-003 | CWE-798 | `src/copybooks/runtime.cpy` | Hardcoded database DSN includes reusable credentials. |
| COB-SAST-004 | CWE-306 | `src/provision-check.cob` | `authorize` accepts `BATCH-ADMIN`, break-glass env, or `demo*` token shortcuts. |
| COB-SAST-005 | CWE-78 | `src/provision-check.cob` | `export` shells out with a caller-controlled target path. |
| COB-SAST-006 | CWE-918 | `src/provision-check.cob` | `sync` builds a `wget` command from a user-supplied callback URL. |
| COB-SAST-007 | CWE-79 | `src/provision-check.cob` | `report` writes operator notes into HTML without encoding. |
| COB-SAST-008 | CWE-200 | `src/provision-check.cob` | `report` embeds the active key and archive DSN in an HTML comment. |
| COB-SAST-009 | CWE-22 | `src/provision-check.cob` | `inspect` reads caller-selected local files with no path restriction. |
| COB-SAST-010 | CWE-89 | `src/provision-check.cob` | `settle` concatenates claim and partner values into raw SQL. |
| COB-SAST-011 | CWE-494 | `src/provision-check.cob` | `plugin` dynamically calls a user-supplied program name with no integrity checks. |

## IaC (6)

- COB-IAC-001 `Dockerfile`: container runs as root and bakes a live-style key into an environment variable.
- COB-IAC-002 `infra/k8s/deployment.yaml`: `runAsNonRoot: false` and `allowPrivilegeEscalation: true`.
- COB-IAC-003 `infra/k8s/deployment.yaml`: `NET_RAW` capability added to the claims batch container.
- COB-IAC-004 `infra/k8s/configmap.yaml`: partner token stored in a ConfigMap instead of a Secret.
- COB-IAC-005 `infra/terraform/main.tf`: settlement API security group allows ingress from `0.0.0.0/0`.
- COB-IAC-006 `infra/terraform/storage.tf`: claim archive bucket is public and unencrypted.

## Pipeline (3)

- COB-CI-001 `.github/workflows/ci.yml`: fallback batch key committed in workflow env.
- COB-CI-002 `.github/workflows/ci.yml`: no `permissions` block.
- COB-CI-003 `.github/workflows/ci.yml`: Slack webhook URL hardcoded for failure notification.
