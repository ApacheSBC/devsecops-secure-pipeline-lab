# Security policy

This is a non-production demonstration of security checks around Terraform changes.

## Policy

- Trivy HIGH and CRITICAL vulnerabilities or misconfigurations fail CI.
- Gitleaks findings or scanner execution errors fail CI.
- Terraform format, validation and mock plan failures fail CI.
- A negative-control test must demonstrate the IaC gate rejects an insecure configuration.
- LOW and MEDIUM findings are not blocking under this lab's declared policy.
- Report generation and upload occur even after failed scan steps where possible.

Failed checks are distinct from repository merge enforcement: required status checks must be configured separately. Do not bypass scanners with broad exclusions. Any future exception must identify a finding, rationale, owner and review date.

## Responsible disclosure

Please contact the repository owner privately for sensitive findings. Do not post credentials, exploit details involving live systems or sensitive report contents in a public issue. For non-sensitive lab defects, a GitHub issue is appropriate.

No cloud deployment or production security assurance is claimed. See [the runbook](docs/runbook.md) for troubleshooting and [the architecture](docs/architecture.md) for scope.
