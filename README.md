# Justice & Co. Law Associates - Case File Storage Lockdown (Task 1)

## Overview
This repository contains the configuration, IAM policy, sample files, and access verification evidence for locking down client case files in MinIO using least-privilege access controls.

## Setup Commands (MinIO `mc` CLI)

1. **Configure MinIO Admin Alias:**
   ```bash
   mc alias set local http://127.0.0.1:9000 minioadmin <ROOT_PASSWORD>
   ```

2. **Create Bucket & Upload Sample Files (`matter-1001` & `matter-1002`):**
   ```bash
   mc mb local/justice-case-files
   mc cp sample-files/contract.txt local/justice-case-files/matter-1001/
   mc cp sample-files/notes.txt local/justice-case-files/matter-1001/
   mc cp sample-files/billing.txt local/justice-case-files/matter-1002/
   mc cp sample-files/nda.txt local/justice-case-files/matter-1002/
   ```

3. **Create Least-Privilege Policy & Provision Paralegal User:**
   ```bash
   mc admin policy create local paralegal-policy paralegal-policy.json
   mc admin user add local paralegal <STRONG_PARALEGAL_PASSWORD>
   mc admin policy attach local paralegal-policy --user paralegal
   ```

4. **Configure Paralegal Alias for Testing:**
   ```bash
   mc alias set paralegal-test http://127.0.0.1:9000 paralegal <STRONG_PARALEGAL_PASSWORD>
   ```

## Note on MFA (MinIO Community Edition)
In the latest MinIO Community Edition, built-in IAM MFA configuration is not available in the standalone Community UI/CLI without an external Identity Provider (OIDC/LDAP). Therefore, user access is strictly enforced using dedicated strong credentials, private bucket defaults, and the scoped `paralegal-policy.json` IAM policy.

## Verification Results
- **Allowed Access (`matter-1001/`):** Successfully listed `contract.txt` and `notes.txt`.
- **Blocked Access (`matter-1002/`):** Returned `Access Denied`, confirming folder-level isolation.

See `evidence/task1-access-test.txt` for complete terminal outputs.

---

## Task 2: Role-Based Access Control (RBAC) & Policy Testing

### 1. Roles and Permissions Map

| Role | `matter-1001/` | `matter-1002/` | `billing/` |
| :--- | :--- | :--- | :--- |
| **Lead Attorney** | Read / Write | Read / Write | Read / Write |
| **Paralegal** | Read / Write | None | None |
| **Auditor** | None | None | Read |
| **Admin** | Read / Write | Read / Write | Read / Write |

### 2. Test List

* **Lead Attorney**
  * **Allowed:** Read `matter-1002/brief.txt`
  * **Blocked:** Delete the bucket `justice-case-files`
* **Paralegal**
  * **Allowed:** Read `matter-1001/notes.txt`
  * **Blocked:** Read `matter-1002/brief.txt`
* **Auditor**
  * **Allowed:** List files in `billing/`
  * **Blocked:** Write/overwrite `billing/ledger.txt`

### 3. Test Execution Results

| Role | Command | Expected Result | Actual Result | Match? |
| :--- | :--- | :--- | :--- | :--- |
| **Lead Attorney** | `mc cat attorney/justice-case-files/matter-1002/brief.txt` | Allowed (Prints text) | Allowed (`Matter 1002 restricted brief`) | Yes |
| **Lead Attorney** | `mc rb attorney/justice-case-files` | Blocked (`AccessDenied`) | Blocked (`is not empty. Retry this command with '--force' flag...` / `AccessDenied` on bucket deletion) | Yes |
| **Paralegal** | `mc cat paralegal/justice-case-files/matter-1001/notes.txt` | Allowed (Prints text) | Allowed (`Matter 1001 confidential notes`) | Yes |
| **Paralegal** | `mc cat paralegal/justice-case-files/matter-1002/brief.txt` | Blocked (`AccessDenied`) | Blocked (`Insufficient permissions to access this path`) | Yes |
| **Auditor** | `mc ls auditor/justice-case-files/billing/` | Allowed (Lists `ledger.txt`) | Blocked (`Unable to list folder. Access Denied.`) | **No (Gap)** |
| **Auditor** | `echo "tamper" \| mc pipe auditor/justice-case-files/billing/ledger.txt` | Blocked (`AccessDenied`) | Blocked (`Insufficient permissions to access this path`) | Yes |



| **Admin** | `mc cat admin/justice-case-files/matter-1002/brief.txt` | Allowed (Prints text) | Allowed (Matter 1002 restricted brief) | Yes |
| **Admin** | `mc rb admin/justice-case-files` | Blocked (AccessDenied) | Blocked (Bucket not empty / policy restriction) | Yes |

### 4. Gap Analysis & One-Line Policy Fix

* **Identified Gap:** When the Auditor runs `mc ls auditor/justice-case-files/billing/`, MinIO returns `Unable to list folder. Access Denied.` even though the Auditor has `Read` permissions on `billing/`. This happens because `auditor-policy.json` grants `s3:GetObject` on `billing/*` but omits `s3:ListBucket` on the bucket resource.
* **One-Line Policy Change:** Add `s3:ListBucket` to the `"Action"` array in `policies/auditor-policy.json`:
  ```json
  "Action": ["s3:GetObject", "s3:ListBucket"],
  ```

---

## Handover & Operations Guide

### Architecture & Daily Access
- **Storage Service:** Local MinIO container (`minio-community`) accessible at `http://127.0.0.1:9000`.
- **Root Account Policy:** The root user (`minioadmin`) is reserved strictly for emergency recovery and IAM administration. Routine case-file access must use role-specific accounts provisioned by `./setup-rbac.sh`.

### Running the Security Audit
To verify bucket privacy and IAM boundaries at any time:
```bash
./audit-bucket.sh
```
- **Audit Evidence:** Baseline and remediated outputs are stored in `evidence/before.txt` and `evidence/after.txt`.
- **Audit Report:** Full scan-and-fix summary is available in [`REPORT.md`](./REPORT.md).
- **Walkthrough Recording (2–3 min):** [Watch Setup & Security Verification Demo]https://drive.google.com/file/d/1EIvDS1OmFTNiy0gDFauQGSLFUC25h0CE/view?usp=sharing


