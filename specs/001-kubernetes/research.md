# Research: Kubernetes Infrastructure

**Feature**: 001-kubernetes  
**Date**: 2026-01-01  
**Status**: Complete

## Research Tasks

### 1. Cloud Provider Selection

**Question**: Which cloud provider (AWS, GCP, Azure) for Kubernetes?

**Decision**: AWS with EKS (Elastic Kubernetes Service)

**Rationale**:
- Mature managed Kubernetes offering with strong ecosystem
- Native integration with AWS services (ALB, Secrets Manager, ACM)
- Broad adoption means better community support and documentation
- Cost-effective with Spot instances for non-critical workloads

**Alternatives Considered**:
- GCP GKE: Excellent Kubernetes support (Google created K8s), but smaller ecosystem
- Azure AKS: Good option but less mature tooling for IaC
- Self-hosted: Too much operational overhead for initial deployment

---

### 2. Ingress Controller Selection

**Question**: Which ingress controller for external traffic routing?

**Decision**: AWS Load Balancer Controller with ALB Ingress

**Rationale**:
- Native AWS integration eliminates extra components
- Built-in WAF and Shield integration for security
- Automatic TLS termination with ACM certificates
- Cost-effective (pay per ALB, not per ingress-nginx pod)

**Alternatives Considered**:
- nginx-ingress: More portable but requires additional management
- Traefik: Good features but less AWS-native
- Kong: Overkill for initial requirements

---

### 3. Secret Management Approach

**Question**: How to inject secrets from external secret manager into K8s?

**Decision**: External Secrets Operator (ESO) with AWS Secrets Manager

**Rationale**:
- Kubernetes-native approach (ExternalSecret CRDs)
- Automatic sync from AWS Secrets Manager
- Supports secret rotation without pod restart (with reloader)
- Well-maintained CNCF project

**Alternatives Considered**:
- AWS Secrets Store CSI Driver: Mounts as files only, less flexible
- Vault: Powerful but adds operational complexity
- SOPS with age: Good for GitOps but manual rotation

---

### 4. Service Mesh Decision

**Question**: Should we implement a service mesh for mTLS?

**Decision**: No service mesh initially; use Kubernetes Network Policies

**Rationale**:
- Network policies satisfy FR-006 (restrict pod-to-pod communication)
- Service mesh adds significant complexity and resource overhead
- Can be added later if mTLS requirement becomes mandatory
- Simpler observability without mesh sidecars initially

**Alternatives Considered**:
- Istio: Full-featured but heavy (300MB+ per sidecar)
- Linkerd: Lighter but still adds complexity
- Cilium with encryption: Middle ground, could revisit later

---

### 5. Backend Services Inventory

**Question**: What backend services need Kubernetes deployments?

**Decision**: Initial microservices based on typical platform architecture

**Services Identified**:
| Service | Port | Type | HPA Required |
|---------|------|------|--------------|
| api-gateway | 8080 | Deployment | Yes |
| auth-service | 8081 | Deployment | Yes |
| user-service | 8082 | Deployment | Yes |
| notification-service | 8083 | Deployment | No |
| worker-service | N/A | Deployment | Yes (queue-based) |

**Rationale**:
- API Gateway handles all external traffic (FR-004)
- Auth service for authentication/authorization
- User service for user management
- Notification service for emails/push (lower priority)
- Worker service for async jobs

**Note**: Actual services will be defined in backend repository; these are placeholders for K8s manifest templates.

---

### 6. Certificate Management

**Question**: How to manage TLS certificates for ingress?

**Decision**: AWS Certificate Manager (ACM) with ALB integration

**Rationale**:
- Free SSL certificates with automatic renewal
- Native ALB integration (no cert-manager needed)
- Managed service reduces operational burden
- Supports wildcard certificates

**Alternatives Considered**:
- cert-manager with Let's Encrypt: More portable but requires management
- Self-signed: Not suitable for production
- Purchased certificates: Unnecessary cost

---

### 7. Observability Stack Integration

**Question**: How to integrate Kubernetes monitoring with Prometheus?

**Decision**: kube-prometheus-stack with ServiceMonitor CRDs

**Rationale**:
- Complete monitoring solution (Prometheus, Alertmanager, Grafana)
- ServiceMonitor CRDs for automatic service discovery
- Pre-built dashboards for Kubernetes metrics
- Satisfies Constitution IV. Observability requirement

**Components**:
- Prometheus: Metrics collection and storage
- Alertmanager: Alert routing and deduplication
- Grafana: Dashboards and visualization
- Node Exporter: Host-level metrics
- kube-state-metrics: Kubernetes object metrics

**Alternatives Considered**:
- AWS CloudWatch Container Insights: Less flexible, vendor lock-in
- Datadog: Expensive at scale
- Self-assembled stack: More work, same result

---

## Summary of Decisions

| Topic | Decision | Confidence |
|-------|----------|------------|
| Cloud Provider | AWS (EKS) | High |
| Ingress | AWS ALB Controller | High |
| Secrets | External Secrets Operator + AWS SM | High |
| Service Mesh | None (Network Policies only) | Medium |
| Services | 5 initial microservices | Medium |
| Certificates | AWS ACM | High |
| Monitoring | kube-prometheus-stack | High |

## Outstanding Questions

None - all NEEDS CLARIFICATION items resolved.

## References

- [AWS EKS Best Practices](https://aws.github.io/aws-eks-best-practices/)
- [External Secrets Operator](https://external-secrets.io/)
- [AWS Load Balancer Controller](https://kubernetes-sigs.github.io/aws-load-balancer-controller/)
- [kube-prometheus-stack](https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack)
