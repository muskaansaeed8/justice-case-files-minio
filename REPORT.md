# MinIO Security Audit & Remediation Report (`justice-case-files`)

## 1. Executive Summary
An automated security audit was performed on the `justice-case-files` MinIO bucket (`audit-bucket.sh`). Public anonymous read access was detected during the initial scan and immediately remediated. All IAM policies were verified against the roles map, and daily access is restricted to non-root IAM accounts.

## 2. Scan-and-Fix Findings

| Check | Initial Finding (`before.txt`) | Fix Applied | Verification (`after.txt`) |
| :--- | :--- | :--- | :--- |
| **Anonymous Policy** | Bucket anonymous policy set to `download` (public read). | Ran `mc anonymous set none local/justice-case-files`. | `Access permission for local/justice-case-files is set to none` |
| **Anonymous Read/Write** | Unauthenticated `GET` returned `HTTP 200` (exposed object listing). | Disabled anonymous policy; unauthenticated `PUT` already blocked (`403`). | `GET` and `PUT` both return `HTTP Status: 403` |
| **Policy Scope vs. Roles Map** | Audited custom policies against `docs/roles-map.md`. | Confirmed only `admin_user` holds full bucket access; `auditor_user` is strictly read-only (`s3:GetObject`, `s3:ListBucket`). | No non-admin policy exceeds the roles map. |
| **Root Account Usage** | `minioadmin` configured during initial Docker setup. | Provisioned dedicated IAM accounts via `setup-rbac.sh` for routine tasks. | `mc admin user list local` confirms active role-based accounts. |

## 3. After-Check Proof (Bucket Not Public)
```text
=== 1. Anonymous Bucket Policy Check ===
Access permission for `local/justice-case-files` is set to `none`

=== 2. Anonymous HTTP Read/List Check ===
HTTP Status: 403

=== 3. Anonymous HTTP Write Check ===
HTTP Status: 403
```
