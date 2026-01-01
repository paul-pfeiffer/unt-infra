# UNT Platform Infrastructure

Production-ready Kubernetes infrastructure on AWS EKS for the UNT platform microservices.

## Overview

This repository contains Infrastructure as Code (IaC) for:
- **Terraform**: AWS resources (VPC, EKS, IAM, Secrets Manager)
- **Kubernetes**: Service manifests, network policies, and configurations
- **Docker**: Container build configurations

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                          AWS Cloud                               │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                         VPC                              │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │   │
│  │  │ Public      │  │ Public      │  │ Public      │     │   │
│  │  │ Subnet AZ-a │  │ Subnet AZ-b │  │ Subnet AZ-c │     │   │
│  │  │   (ALB)     │  │   (ALB)     │  │   (ALB)     │     │   │
│  │  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘     │   │
│  │         │                │                │             │   │
│  │  ┌──────▼──────┐  ┌──────▼──────┐  ┌──────▼──────┐     │   │
│  │  │ Private     │  │ Private     │  │ Private     │     │   │
│  │  │ Subnet AZ-a │  │ Subnet AZ-b │  │ Subnet AZ-c │     │   │
│  │  │  (EKS)      │  │  (EKS)      │  │  (EKS)      │     │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘     │   │
│  └─────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

## Services

| Service | Description | Port |
|---------|-------------|------|
| api-gateway | Entry point for external traffic | 8080 |
| auth-service | Authentication and authorization | 8081 |
| user-service | User management | 8082 |
| notification-service | Email and push notifications | 8083 |
| worker-service | Background job processing | - |

## Prerequisites

- AWS CLI v2
- Terraform >= 1.5
- kubectl >= 1.28
- Helm >= 3.12
- kustomize >= 5.0

## Quick Start

### 1. Configure AWS

```bash
aws configure
aws sts get-caller-identity
```

### 2. Deploy Infrastructure

```bash
cd terraform/environments/dev
terraform init
terraform plan
terraform apply
```

### 3. Bootstrap Cluster

```bash
./scripts/setup/bootstrap-cluster.sh dev
```

### 4. Verify Deployment

```bash
kubectl get pods -n dev
kubectl get ingress -n dev
```

## Directory Structure

```
.
├── terraform/
│   ├── modules/          # Reusable Terraform modules
│   │   ├── vpc/          # VPC and networking
│   │   ├── eks/          # EKS cluster
│   │   ├── iam/          # IAM roles (IRSA)
│   │   └── secrets/      # Secrets Manager
│   └── environments/     # Environment-specific configs
│       ├── dev/
│       ├── staging/
│       └── production/
├── kubernetes/
│   ├── base/             # Base Kustomize resources
│   │   ├── services/     # Service manifests
│   │   └── network-policies/
│   ├── infrastructure/   # Cluster components
│   │   ├── external-secrets/
│   │   ├── aws-load-balancer-controller/
│   │   └── monitoring/
│   └── overlays/         # Environment overlays
│       ├── dev/
│       ├── staging/
│       └── production/
├── docker/               # Dockerfile templates
└── scripts/              # Utility scripts
```

## Environments

| Environment | Purpose | Replicas | Resources |
|-------------|---------|----------|-----------|
| dev | Development and testing | 1 | Minimal |
| staging | Pre-production testing | 2 | Medium |
| production | Live traffic | 3+ | Full |

## Operations

### Deploy to an Environment

```bash
kubectl apply -k kubernetes/overlays/<env>
```

### View Logs

```bash
kubectl logs -f deployment/api-gateway -n <env>
```

### Scale a Service

```bash
kubectl scale deployment/api-gateway --replicas=5 -n <env>
```

### Access Grafana

```bash
kubectl port-forward svc/prometheus-grafana 3000:80 -n monitoring
# Open http://localhost:3000
```

## Security

- All secrets stored in AWS Secrets Manager
- Network policies enforce least-privilege communication
- IRSA for pod-level AWS permissions
- TLS termination at ALB with ACM certificates

## Documentation

- [Feature Specification](specs/001-kubernetes/spec.md)
- [Implementation Plan](specs/001-kubernetes/plan.md)
- [Quick Start Guide](specs/001-kubernetes/quickstart.md)
- [Data Model](specs/001-kubernetes/data-model.md)

## License

Proprietary - All rights reserved.
