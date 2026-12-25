# DevSecOps Secure Pipeline Lab

A hands-on security engineering portfolio project demonstrating how infrastructure-as-code changes can be validated, scanned and rejected before deployment. The example uses an AWS S3 module; the CI pipeline runs without an AWS account, cloud credentials or infrastructure charges.

[![MIT licence](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE) · [GitHub Actions evidence](https://github.com/ApacheSBC/devsecops-secure-pipeline-lab/actions) · [Security policy](SECURITY.md)

## Scenario and objective

A fictional engineering team needs a private object-storage bucket. The challenge is to catch insecure Terraform changes and potential credential leaks before release, and retain reports that allow an engineer to investigate failures. This is a standalone demonstration, not a customer engagement or a production service.

## Architecture

```mermaid
flowchart LR
    A["Developer / pull request"] --> B["GitHub Actions"]
    B --> C["Terraform format, validate and mock plans"]
    B --> D["Trivy vulnerabilities and IaC"]
    B --> E["Gitleaks history and working tree"]
    C --> F{"Checks succeed?"}
    D --> F
    E --> F
    D --> R["SARIF reports + SPDX SBOM"]
    E --> R
    F -->|No| G["Investigate and remediate"]
    F -->|Yes| H["Ready for human review"]
    H -. "Design only; no apply" .-> I["Private AWS S3 + KMS"]
```

[Infrastructure architecture and trust boundaries](docs/architecture.md) · [Reproduction and troubleshooting](docs/runbook.md)

## Implemented controls

| Control | Implementation |
|---|---|
| Infrastructure validation | Terraform format, validate and mock-provider plan tests (no cloud API calls) |
| Misconfiguration and vulnerability gates | Trivy fails the job on HIGH or CRITICAL findings |
| Negative control | An ephemeral insecure Terraform fixture must generate a real HIGH/CRITICAL failure, proving the gate rejects it |
| Secret scanning | Gitleaks scans checked-out Git history and working tree; reports are redacted; findings fail CI |
| Evidence | SARIF security reports, negative-control JSON and a filesystem SPDX SBOM are uploaded as artifacts |
| Supply chain | GitHub Actions pinned to commit SHAs; scanner archives verified against pinned SHA-256 digests; Terraform/provider versions constrained |
| S3 configuration | Four public-access controls, ownership enforcement, versioning and KMS encryption with automatic key rotation |

## Run it

Prerequisites: Terraform 1.9.8, Git, and internet access to install the AWS provider (no AWS credentials). The CI workflows run on Linux x86_64; local scanner installation on other platforms should follow the official [Trivy](https://github.com/aquasecurity/trivy/releases) and [Gitleaks](https://github.com/gitleaks/gitleaks/releases) release instructions.

```bash
git clone https://github.com/ApacheSBC/devsecops-secure-pipeline-lab.git
cd devsecops-secure-pipeline-lab
terraform fmt -check -recursive terraform

cd terraform/envs/dev
terraform init -backend=false -input=false
terraform validate
terraform test

cd ../../modules/s3_static_site
terraform init -backend=false -input=false
terraform validate
terraform test
```

The mock plans assert planned resource configuration, not AWS runtime behavior. The negative control is generated in a temporary directory and never applied. Do not execute `terraform apply` for this lab.

## Evidence and how to interpret it

Open [Actions](https://github.com/ApacheSBC/devsecops-secure-pipeline-lab/actions) and select the run for the commit being reviewed. Each successful job is evidence only for that commit and its actual steps. Download its artifacts for individual scanner findings. A failed gate is a security finding to investigate, not proof that the pipeline is broken. A scanner error must also fail the job.

Historical screenshots (from the original lab, not proof of the current revision):

![Historical CI workflow runs](assets/ci-workflow-runs.png)

![Historical SPDX SBOM output](assets/sbom-spdx-output.png)

- [Historical CI security run](https://github.com/ApacheSBC/devsecops-secure-pipeline-lab/actions/runs/25043094749)
- [Historical Gitleaks failure](https://github.com/ApacheSBC/devsecops-secure-pipeline-lab/actions/runs/25043094568)
- [Remediation record and evidence checklist](docs/evidence.md)

## Scope and limitations

No live AWS deployment is claimed. The manual release rehearsal reruns mock planning only; it cannot provision resources. The S3 module name reflects the original lab, but no public static website is configured. The filesystem SBOM describes the scanned source/dependency inventory, not a complete deployed cloud inventory. A successful scan does not guarantee absence of all vulnerabilities. Branch protection and required checks are repository settings, not established by YAML alone; consult repository settings before treating these jobs as enforced merge controls. The mock provider cannot verify actual S3 access, KMS policies, availability or operational logging. Scanner database updates and provider downloads require network access.

## Repository layout

- `.github/workflows/` — security, secrets and Terraform workflows
- `terraform/envs/dev/` — example development configuration
- `terraform/modules/s3_static_site/` — reusable private storage module and security tests
- `scripts/` — checksum-pinned scanner installation and negative-control test
- `docs/` — architecture, runbook, evidence and original lab notes

Licensed under [MIT](LICENSE).
