# Access Control Matrix - Justice & Co. Law Associates

| User / Role | Allowed Path (Prefix) | Allowed Permissions | Restricted Paths (Blocked) |
| :--- | :--- | :--- | :--- |
| **`paralegal`** | `justice-case-files/matter-1001/*` | List (`s3:ListBucket`), Read (`s3:GetObject`) | `matter-1002/*`, Upload (`PutObject`), Delete (`DeleteObject`) |
| **`attorney-lead`** | `justice-case-files/matter-1002/*` | List, Read, Write (`s3:PutObject`) | `matter-1001/*`, Delete (`s3:DeleteObject`) |
| **`admin`** | `justice-case-files/*` | Full Control (`s3:*`) | None |
