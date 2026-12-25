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
   mc cp sample-files/contract.txt local/justice-case-files/matter-1002/
   mc cp sample-files/notes.txt local/justice-case-files/matter-1002/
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
