# Data Model: Kubernetes Infrastructure

**Feature**: 001-kubernetes  
**Date**: 2026-01-01

## Entity Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                        Kubernetes Cluster                           │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐                 │
│  │  Namespace  │  │  Namespace  │  │  Namespace  │                 │
│  │   (dev)     │  │  (staging)  │  │   (prod)    │                 │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘                 │
│         │                │                │                         │
│  ┌──────▼──────────────────────────────────▼──────┐                │
│  │              Service Resources                  │                │
│  │  ┌──────────┐ ┌──────────┐ ┌──────────────┐   │                │
│  │  │Deployment│ │ Service  │ │ ConfigMap/   │   │                │
│  │  │          │◄┤          │ │ Secret       │   │                │
│  │  └────┬─────┘ └──────────┘ └──────────────┘   │                │
│  │       │                                        │                │
│  │  ┌────▼─────┐ ┌──────────┐ ┌──────────────┐   │                │
│  │  │   HPA    │ │   PDB    │ │ExternalSecret│   │                │
│  │  └──────────┘ └──────────┘ └──────────────┘   │                │
│  └────────────────────────────────────────────────┘                │
│                                                                     │
│  ┌────────────────────────────────────────────────┐                │
│  │           Cluster-Wide Resources               │                │
│  │  ┌──────────┐ ┌──────────┐ ┌──────────────┐   │                │
│  │  │ Ingress  │ │ Network  │ │   RBAC       │   │                │
│  │  │          │ │ Policy   │ │              │   │                │
│  │  └──────────┘ └──────────┘ └──────────────┘   │                │
│  └────────────────────────────────────────────────┘                │
└─────────────────────────────────────────────────────────────────────┘
```

## Entities

### 1. Namespace

**Purpose**: Logical isolation for environments and services

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | string | Yes | Environment identifier (dev, staging, prod) |
| labels | map | Yes | Standard labels for organization |
| annotations | map | No | Additional metadata |

**Validation Rules**:
- Name must match pattern: `^[a-z][a-z0-9-]*$`
- Must include standard labels: `app.kubernetes.io/part-of`, `environment`

**Relationships**:
- Contains: Deployments, Services, ConfigMaps, Secrets, NetworkPolicies

---

### 2. Deployment

**Purpose**: Manages pod replicas for a service

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | string | Yes | Service name |
| replicas | int | Yes | Number of pod replicas (default: 2) |
| image | string | Yes | Container image reference |
| resources.requests.cpu | string | Yes | CPU request (e.g., "100m") |
| resources.requests.memory | string | Yes | Memory request (e.g., "128Mi") |
| resources.limits.cpu | string | Yes | CPU limit (e.g., "500m") |
| resources.limits.memory | string | Yes | Memory limit (e.g., "512Mi") |
| ports | array | Yes | Container ports |
| env | array | No | Environment variables |
| envFrom | array | No | ConfigMap/Secret references |
| livenessProbe | object | Yes | Liveness probe configuration |
| readinessProbe | object | Yes | Readiness probe configuration |

**Validation Rules**:
- Resources requests MUST be defined (FR-003)
- Resources limits MUST be defined (FR-003)
- Liveness probe MUST be configured (FR-010)
- Readiness probe MUST be configured (FR-010)
- Image must use specific tag (no `latest`)

**State Transitions**:
```
Pending → Running → Succeeded
    ↓         ↓
  Failed   Failed
```

**Relationships**:
- References: ConfigMap, Secret, ExternalSecret
- Targeted by: Service, HPA, PDB

---

### 3. Service

**Purpose**: Internal load balancer for pod access

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | string | Yes | Service name (matches Deployment) |
| type | string | Yes | ClusterIP (internal) |
| ports | array | Yes | Port mappings |
| selector | map | Yes | Pod selector labels |

**Validation Rules**:
- Type MUST be ClusterIP for internal services
- Selector MUST match Deployment labels
- Port name MUST be defined for multi-port services

**Relationships**:
- Selects: Pods from Deployment
- Referenced by: Ingress, other Services

---

### 4. ConfigMap

**Purpose**: Non-sensitive configuration data

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | string | Yes | Configuration name |
| data | map | Yes | Key-value configuration |

**Validation Rules**:
- MUST NOT contain sensitive data (use ExternalSecret instead)
- Keys should follow naming convention: `UPPER_SNAKE_CASE`

**Relationships**:
- Referenced by: Deployment (envFrom or volume mount)

---

### 5. ExternalSecret

**Purpose**: Syncs secrets from AWS Secrets Manager

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | string | Yes | Secret name in cluster |
| secretStoreRef | object | Yes | Reference to SecretStore |
| target.name | string | Yes | Target Kubernetes Secret name |
| data | array | Yes | Secret key mappings |

**Validation Rules**:
- MUST reference a valid SecretStore
- Secret keys MUST exist in AWS Secrets Manager
- Refresh interval MUST be set (recommended: 1h)

**Relationships**:
- Creates: Secret
- Referenced by: Deployment

---

### 6. Ingress

**Purpose**: External access point with TLS termination

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | string | Yes | Ingress name |
| ingressClassName | string | Yes | "alb" for AWS ALB |
| annotations | map | Yes | ALB configuration |
| tls | array | Yes | TLS configuration |
| rules | array | Yes | Routing rules |

**Validation Rules**:
- TLS MUST be configured (FR-005)
- MUST route to api-gateway service only (FR-004)
- ALB annotations MUST include security group configuration

**Key Annotations**:
```yaml
alb.ingress.kubernetes.io/scheme: internet-facing
alb.ingress.kubernetes.io/target-type: ip
alb.ingress.kubernetes.io/certificate-arn: ${ACM_CERT_ARN}
alb.ingress.kubernetes.io/listen-ports: '[{"HTTPS":443}]'
alb.ingress.kubernetes.io/ssl-redirect: '443'
```

**Relationships**:
- Routes to: Service (api-gateway)

---

### 7. HorizontalPodAutoscaler (HPA)

**Purpose**: Auto-scaling based on metrics

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | string | Yes | HPA name |
| scaleTargetRef | object | Yes | Target Deployment |
| minReplicas | int | Yes | Minimum replicas (≥2) |
| maxReplicas | int | Yes | Maximum replicas |
| metrics | array | Yes | Scaling metrics |

**Validation Rules**:
- minReplicas MUST be ≥2 for high-availability
- MUST target CPU utilization (typically 70%)
- cooldownPeriod should be set appropriately

**Relationships**:
- Targets: Deployment

---

### 8. PodDisruptionBudget (PDB)

**Purpose**: Ensures availability during updates/maintenance

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | string | Yes | PDB name |
| minAvailable | int/string | Yes | Min available pods or percentage |
| selector | object | Yes | Pod selector |

**Validation Rules**:
- MUST be configured for all production deployments (FR-008)
- minAvailable SHOULD be ≥1 or 50%

**Relationships**:
- Selects: Pods from Deployment

---

### 9. NetworkPolicy

**Purpose**: Restricts pod-to-pod communication

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| name | string | Yes | Policy name |
| podSelector | object | Yes | Target pods |
| policyTypes | array | Yes | Ingress, Egress, or both |
| ingress | array | No | Allowed ingress rules |
| egress | array | No | Allowed egress rules |

**Validation Rules**:
- Default deny policy MUST exist per namespace (FR-006)
- Each service MUST have explicit allow rules
- DNS egress (port 53) MUST be allowed

**Relationships**:
- Applies to: Pods matching selector

---

## Service-Specific Configurations

| Service | Replicas | CPU Req/Lim | Mem Req/Lim | HPA | PDB |
|---------|----------|-------------|-------------|-----|-----|
| api-gateway | 2-10 | 200m/1000m | 256Mi/1Gi | Yes (70% CPU) | 50% |
| auth-service | 2-6 | 100m/500m | 128Mi/512Mi | Yes (70% CPU) | 50% |
| user-service | 2-6 | 100m/500m | 128Mi/512Mi | Yes (70% CPU) | 50% |
| notification-service | 1-3 | 50m/200m | 64Mi/256Mi | No | 1 |
| worker-service | 2-10 | 200m/1000m | 256Mi/1Gi | Yes (queue depth) | 50% |

## Label Standards

All resources MUST include these labels:

```yaml
labels:
  app.kubernetes.io/name: <service-name>
  app.kubernetes.io/instance: <release-name>
  app.kubernetes.io/version: <app-version>
  app.kubernetes.io/component: <component-type>
  app.kubernetes.io/part-of: unt-platform
  app.kubernetes.io/managed-by: kustomize
  environment: <dev|staging|prod>
```
