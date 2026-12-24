# Justice & Co. Law Associates - Case File Storage Lockdown (Task 1)

## Overview
This repository contains the configuration, IAM policy, sample files, and access verification evidence for locking down client case files in MinIO using least-privilege access controls.

## Setup Summary
1. **MinIO Deployment**: Deployed MinIO locally via Docker with dedicated root credentials.
2. **Bucket & Folder Structure**: Created the `justice-case-files` bucket with isolated matter folders (`matter-1001/` and `matter-1002/`) populated with non-sensitive dummy files.
3. **Least-Privilege IAM Policy**: Created `paralegal-policy.json` granting `s3:ListBucket` (scoped via `s3:prefix` condition) and `s3:GetObject` exclusively for `matter-1001/*`.
4. **User & MFA**: Provisioned the `paralegal` user, attached the read-only policy, and enabled Multi-Factor Authentication (MFA).

## Verification Results
- **Allowed Access (`matter-1001/`)**: Successfully listed `contract.txt` and `notes.txt`.
- **Blocked Access (`matter-1002/`)**: Returned `Access Denied`, confirming folder-level isolation.

See the `evidence/` directory for verification logs and MFA configuration screenshots.

## Note on MFA (Community Edition)
The latest MinIO Community Edition web console removes the legacy IAM/MFA UI panel in favor of CLI-based (mc) management. Access is enforced using dedicated strong credentials, private bucket access, and least-privilege JSON IAM policies.
