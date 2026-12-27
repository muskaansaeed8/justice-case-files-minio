#!/bin/bash

# 1. Ensure bucket and test files exist across matter folders
mc mb local/justice-case-files --ignore-existing
echo "Matter 1001 confidential notes" | mc pipe local/justice-case-files/matter-1001/notes.txt
echo "Matter 1002 restricted brief" | mc pipe local/justice-case-files/matter-1002/brief.txt
echo "Client billing ledger 2026" | mc pipe local/justice-case-files/billing/ledger.txt

# 2. Create IAM policies in MinIO
mc admin policy create local lead-attorney-policy policies/lead-attorney-policy.json
mc admin policy create local paralegal-policy policies/paralegal-policy.json
mc admin policy create local auditor-policy policies/auditor-policy.json

# 3. Create MinIO users
mc admin user add local lead_attorney AttorneyPass123!
mc admin user add local paralegal_user ParalegalPass123!
mc admin user add local auditor_user AuditorPass123!

# 4. Attach policies to users
mc admin policy attach local lead-attorney-policy --user lead_attorney
mc admin policy attach local paralegal-policy --user paralegal_user
mc admin policy attach local auditor-policy --user auditor_user

echo "RBAC setup complete!"
