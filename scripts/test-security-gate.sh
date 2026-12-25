#!/usr/bin/env bash
# Run only against an ephemeral, intentionally insecure fixture. Never deploy it.
set -euo pipefail
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p reports
cat > "$tmp/main.tf" <<'HCL'
resource "aws_s3_bucket" "insecure_fixture" {
  bucket = "portfolio-insecure-fixture-never-deploy"
}
resource "aws_s3_bucket_public_access_block" "insecure_fixture" {
  bucket                  = aws_s3_bucket.insecure_fixture.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
HCL
rc=0
trivy config --severity HIGH,CRITICAL --exit-code 1 --format json --output reports/negative-control.json "$tmp" || rc=$?
if [[ "$rc" -ne 1 ]]; then
  echo "Expected a vulnerability-policy rejection (exit 1), got $rc" >&2
  exit 1
fi
# A scanner crash may also exit 1. Require a real HIGH/CRITICAL failure in JSON.
python3 - <<'PY'
import json
from pathlib import Path
report = json.loads(Path("reports/negative-control.json").read_text())
findings = [
    m for r in report.get("Results", [])
    for m in r.get("Misconfigurations", []) or []
    if m.get("Severity") in {"HIGH", "CRITICAL"} and m.get("Status") == "FAIL"
]
if not findings:
    raise SystemExit("No HIGH/CRITICAL failed misconfiguration in negative control")
print(f"Negative control rejected; {len(findings)} qualifying finding(s).")
PY
