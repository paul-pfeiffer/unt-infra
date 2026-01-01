# UNT Infrastructure Constitution

## Core Principles

### I. Infrastructure as Code

All infrastructure MUST be defined in code:
- Terraform for cloud resources
- Kubernetes manifests for container orchestration
- No manual changes in production
- All changes via version-controlled PR

**Rationale**: IaC provides reproducibility, auditability, and disaster recovery capability.

### II. Environment Parity

All environments MUST be structurally identical:
- Dev, staging, and production use same Terraform modules
- Only configuration values differ (scale, secrets)
- Changes tested in lower environments before production

**Rationale**: Reduces "works on my machine" issues and deployment surprises.

### III. Security First

Security MUST be built into infrastructure:
- Secrets in secret management (never in code)
- Network policies restrict pod communication
- RBAC for all Kubernetes access
- TLS everywhere
- Regular security scanning of images

**Rationale**: Security vulnerabilities at infrastructure level affect all services.

### IV. Observability

All infrastructure MUST be observable:
- Metrics exported to Prometheus
- Logs aggregated centrally
- Alerts for critical conditions
- Dashboards for operational visibility

**Rationale**: Can't fix what you can't see.

### V. Cost Awareness

Resources MUST be right-sized:
- Resource requests/limits defined for all pods
- Auto-scaling configured where applicable
- Unused resources cleaned up
- Cost monitoring and alerts

**Rationale**: Cloud costs can grow quickly without oversight.

## Technology Stack

### Required Technologies

- **Cloud Provider**: AWS, GCP, or Azure (TBD)
- **IaC**: Terraform
- **Container Orchestration**: Kubernetes
- **CI/CD**: GitHub Actions
- **Secret Management**: AWS Secrets Manager / GCP Secret Manager
- **Monitoring**: Prometheus, Grafana
- **Logging**: Loki or ELK

### Repository Structure

```text
unt-infra/
├── terraform/
│   ├── modules/
│   │   ├── kubernetes/
│   │   ├── database/
│   │   ├── networking/
│   │   └── messaging/
│   ├── environments/
│   │   ├── dev/
│   │   ├── staging/
│   │   └── production/
│   └── backend.tf
│
├── kubernetes/
│   ├── base/                    # Kustomize base
│   │   ├── services/
│   │   └── infrastructure/
│   └── overlays/
│       ├── dev/
│       ├── staging/
│       └── production/
│
├── docker/
│   ├── Dockerfile.backend
│   ├── Dockerfile.mobile-web
│   └── docker-compose.local.yml
│
└── scripts/
    └── setup/
```

## Development Workflow

### Change Process

1. Create PR with infrastructure changes
2. Terraform plan runs automatically
3. Review plan output
4. Approval required from infrastructure owner
5. Merge triggers apply to dev
6. Promote to staging after validation
7. Promote to production with approval

### Quality Gates

- [ ] Terraform validate passes
- [ ] Terraform fmt check passes
- [ ] tfsec security scan passes
- [ ] Cost estimate reviewed
- [ ] Plan reviewed and approved

## Governance

This constitution governs all infrastructure code and changes. Amendments require written proposal and maintainer approval.

**Version**: 1.0.0 | **Ratified**: 2025-12-31 | **Last Amended**: 2025-12-31
