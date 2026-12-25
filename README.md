# Justice & Co. Law Associates - Case File Storage Lockdown (Task 1)

## Overview
This repository contains the configuration, IAM policy, sample files, and access verification evidence for locking down client case files in MinIO using least-privilege access controls.

## Reproducible Setup Commands

### 1. MinIO Deployment (Docker)
```bash
docker run -d --name minio \
  -p 9000:9000 -p 9001:9001 \
  -e "MINIO_ROOT_USER=minioadmin" \
  -e "MINIO_ROOT_PASSWORD=<ROOT_PASSWORD>" \
  minio/minio server /data --console-address ":9001"

mc alias set myminio http://127.0.0.1:9000 minioadmin '<ROOT_PASSWORD>'
```

### 2. Bucket, Folder Structure & Sample Files
```bash
mc mb myminio/justice-case-files

mc cp sample-files/contract.txt myminio/justice-case-files/matter-1001/
mc cp sample-files/notes.txt myminio/justice-case-files/matter-1001/
mc cp sample-files/* myminio/justice-case-files/matter-1002/
```

### 3. Least-Privilege IAM Policy (`paralegal-policy.json`)
```bash
mc admin policy create myminio paralegal-readonly paralegal-policy.json
```

### 4. Provision `paralegal` User & Attach Policy
```bash
mc admin user add myminio paralegal '<PARALEGAL_STRONG_PASSWORD>'
mc admin policy attach myminio paralegal-readonly --user paralegal
```

## Authentication & MFA Note
Standalone MinIO Community Edition uses CLI-based (`mc`) IAM management and does not include a built-in TOTP/MFA UI panel (native MFA in MinIO requires an external OpenID Connect/LDAP identity provider). Because this local deployment uses standalone MinIO IAM, account security is enforced using a high-entropy secret key (`>= 16` mixed characters), private bucket access, and least-privilege prefix-scoped JSON IAM policies.

## Verification Results
- **Allowed Access (`matter-1001/`):** Successfully listed `contract.txt` and `notes.txt`.
- **Blocked Access (`matter-1002/`):** Returned `Access Denied`, confirming folder-level isolation.

See `evidence/task1-access-test.txt` for the complete CLI verification log.
