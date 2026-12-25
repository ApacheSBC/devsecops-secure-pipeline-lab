# Security pipeline runbook

## Reviewing a proposed change

1. Open a pull request and inspect the Actions jobs attached to its commit.
2. Confirm Terraform validation and both mock-provider test suites finish successfully.
3. Confirm Trivy vulnerability/configuration scans and the negative control complete. The test intentionally submits an insecure local file; the expected rejection is verified from its JSON report.
4. Confirm Gitleaks history and working-tree checks complete.
5. Download the artifacts and review the reported findings before approving the change. Reports are retained for 30 days.

## Troubleshooting

| Situation | Response |
|---|---|
| Terraform format, init or validation fails | Correct formatting, provider resolution or invalid configuration. Do not suppress the failure. |
| Mock test fails | Compare the expected storage security controls with the planned resource configuration. |
| Trivy flags HIGH/CRITICAL | Inspect SARIF for the check ID and affected file. Fix and rerun. |
| Trivy cannot download its advisory database | Investigate availability or connectivity; this is a failed check, not a clean scan. |
| Negative control unexpectedly passes or lacks a real finding | Treat the gate as unproven and inspect scan configuration. |
| Gitleaks detects a potential secret | Do not copy it into issues or logs. Investigate privately; revoke/rotate real credentials, then address repository history through a separately authorised process. |
| No artifacts available | Check job logs, retention and report-generation steps. A missing report is not evidence of security. |

## Local scanner checks (Linux x86_64)

From the repository root:

```bash
bash scripts/install-scanner.sh trivy
bash scripts/install-scanner.sh gitleaks
export PATH="$HOME/.local/bin:$PATH"
mkdir -p reports
trivy fs --scanners vuln --severity HIGH,CRITICAL --exit-code 1 --format sarif --output reports/trivy-fs.sarif .
trivy config --severity HIGH,CRITICAL --exit-code 1 --format sarif --output reports/trivy-iac.sarif terraform
trivy fs --format spdx-json --output reports/sbom.spdx.json .
bash scripts/test-security-gate.sh
gitleaks git --log-opts="HEAD" --redact=100 --report-format sarif --report-path reports/gitleaks-history.sarif .
gitleaks dir --redact=100 --report-format sarif --report-path reports/gitleaks-tree.sarif .
```

Do not publish reports containing sensitive metadata without checking their contents. Scanner databases change over time, so record the commit, tool versions, date and result when discussing evidence.

The manual release rehearsal only checks mock Terraform plans. Actual apply, credentials, approvals and paid infrastructure are outside the lab.
