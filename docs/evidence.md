# Remediation record and verification

## Original baseline

The original main-branch review identified report-only Trivy scans, incorrect working directories for Terraform, best-effort planning, an apply placeholder and broken README screenshot links.

Historical CI security and Terraform plan runs reported success on 28 April 2026; those results do not prove a real deployment or fail-closed gates. The Gitleaks run failed on the same day. Its job logs are no longer available, so the exact cause cannot be established.

| Finding | Remediation in this revision | Verification |
|---|---|---|
| Trivy reported findings without failure | Explicit HIGH/CRITICAL exit code; report upload independent of scan outcome | CI scan steps and negative-control JSON |
| Missing proof that gates reject unsafe changes | Ephemeral insecure S3 fixture and assertion of qualifying failed findings | Negative-control step |
| Best-effort Terraform plan and wrong working directory | Root/module validation and mock-provider plan tests | Terraform test steps |
| No real apply implementation | Manual, cloud-free release rehearsal; no deployment claim | Workflow contents |
| Gitleaks workflow failure | Explicit CLI, checked-out Git history and working-tree scanning, redacted reports | New secret scan workflow result; old failure cause unverified |
| Broken or outdated presentation | Correct screenshot paths, scoped README, diagrams and runbook | Reviewed repository documents |
| S3 lab security baseline | Ownership controls, customer-managed KMS encryption and rotation added | IaC scan and mock assertions |

## Evidence checklist

For the specific commit under review, check the [Actions page](https://github.com/ApacheSBC/devsecops-secure-pipeline-lab/actions):
- CI Security: Trivy vulnerability and misconfiguration results, negative-control JSON, SPDX SBOM.
- Secret Scanning: history and working-tree scan reports.
- Terraform: format, validation, development mock plan and S3 security tests.

Record results only after they are available. This record does not claim that a new workflow passed or that cloud infrastructure was deployed. Historical evidence files are preserved as historical context.
