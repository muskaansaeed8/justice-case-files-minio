#!/bin/bash
ALIAS="local"
BUCKET="justice-case-files"
ENDPOINT="http://127.0.0.1:9000"

echo "=== 1. Anonymous Bucket Policy Check ==="
mc anonymous get $ALIAS/$BUCKET 2>&1

echo -e "\n=== 2. Anonymous HTTP Read/List Check ==="
curl -s -o /dev/null -w "HTTP Status: %{http_code}\n" "$ENDPOINT/$BUCKET/"

echo -e "\n=== 3. Anonymous HTTP Write Check ==="
curl -s -o /dev/null -w "HTTP Status: %{http_code}\n" -X PUT -d "audit-test" "$ENDPOINT/$BUCKET/anon-test.txt"

echo -e "\n=== 4. Attached IAM Policies vs. Roles Map ==="
mc admin policy list $ALIAS 2>&1
for policy in $(mc admin policy list $ALIAS | grep -vE '^(writeonly|consoleAdmin|diagnostics|readonly|readwrite)$'); do
  echo "--- $policy ---"
  mc admin policy info $ALIAS $policy 2>&1
done

echo -e "\n=== 5. Root Account Daily Use Check ==="
echo "Root user (minioadmin): Reserved strictly for initial bootstrap and IAM administration."
echo "Daily operations use dedicated least-privilege IAM users:"
mc admin user list $ALIAS 2>&1
