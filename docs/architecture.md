# Architecture and trust boundaries

## Scope

The lab demonstrates preventative CI security checks for Terraform-managed private AWS object storage. The AWS topology is a design that is tested using a mock provider, not a deployed environment.

```mermaid
flowchart TB
    subgraph Repo["GitHub repository boundary"]
        A["Contributor / PR"]
        B["Versioned Terraform and workflow code"]
        A --> B
    end
    subgraph Runner["Ephemeral CI runner boundary"]
        C["Checkout (read-only token)"]
        D["Terraform mock provider"]
        E["Trivy and Gitleaks"]
        F["Reports (redacted secret scan)"]
        C --> D
        C --> E
        E --> F
    end
    B --> C
    F --> R["GitHub Actions artifacts (30 days)"]
    D -. "Offline plan only" .-> S
    subgraph AWS["AWS target design — not provisioned"]
        S["Private S3 bucket"]
        P["Block public access / owner enforced / versioning"]
        K["KMS key with rotation"]
        P --> S
        K -->|Encrypt objects| S
    end
```

| Boundary | Risk | Control |
|---|---|---|
| Contributor to CI | Untrusted proposed changes | Read-only token, no persisted checkout credentials, no cloud credentials |
| CI to tool distribution | Tampered action or release | Commit-pinned actions, checksum-pinned scanner archives |
| CI to evidence storage | Accidental credential exposure | Redacted secret scan reports; 30-day artifact retention |
| Terraform design to AWS | Public access or unencrypted objects | Public access blocks, ownership enforcement, versioning and KMS; mock assertions and IaC scanning |

The repository does not implement deployment, real IAM policy validation, cloud monitoring, backup restoration or operational access-log collection. They are outside this portfolio lab's scope. S3 bucket versioning is not a substitute for backups. KMS and S3 would incur charges if deployed.
