# Tasks: Kubernetes Infrastructure

**Input**: Design documents from `/specs/001-kubernetes/`
**Prerequisites**: plan.md ✓, spec.md ✓, research.md ✓, data-model.md ✓, contracts/ ✓

**Tests**: No explicit test tasks requested. Validation via `terraform validate`, `tfsec`, and `kubectl --dry-run=server`.

**Organization**: Tasks grouped by user story to enable independent implementation and testing.

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1, US2, US3, US4)
- Exact file paths included in descriptions

## Path Conventions

Based on plan.md structure:
- **Terraform**: `terraform/modules/`, `terraform/environments/`
- **Kubernetes**: `kubernetes/base/`, `kubernetes/overlays/`, `kubernetes/infrastructure/`
- **Scripts**: `scripts/setup/`

---

## Phase 1: Setup (Project Initialization)

**Purpose**: Create project structure and initialize configuration

- [x] T001 Create root directory structure per plan.md in terraform/, kubernetes/, docker/, scripts/
- [x] T002 [P] Initialize Terraform backend configuration in terraform/backend.tf
- [x] T003 [P] Create .gitignore for Terraform state files and sensitive data
- [x] T004 [P] Create scripts/setup/validate-manifests.sh for Kustomize validation
- [x] T005 [P] Create docker/docker-compose.local.yml for local development

---

## Phase 2: Foundational (Terraform Infrastructure)

**Purpose**: AWS infrastructure that MUST be complete before ANY Kubernetes resources can be deployed

**⚠️ CRITICAL**: No Kubernetes work can begin until EKS cluster is provisioned

### Terraform Modules

- [x] T006 [P] Create VPC module in terraform/modules/vpc/main.tf with public/private subnets across 3 AZs
- [x] T007 [P] Create VPC module variables in terraform/modules/vpc/variables.tf
- [x] T008 [P] Create VPC module outputs in terraform/modules/vpc/outputs.tf
- [x] T009 [P] Create EKS module in terraform/modules/eks/main.tf with managed node groups
- [x] T010 [P] Create EKS module variables in terraform/modules/eks/variables.tf
- [x] T011 [P] Create EKS module outputs in terraform/modules/eks/outputs.tf
- [x] T012 [P] Create IAM module for IRSA in terraform/modules/iam/main.tf
- [x] T013 [P] Create IAM module variables in terraform/modules/iam/variables.tf
- [x] T014 [P] Create IAM module outputs in terraform/modules/iam/outputs.tf
- [x] T015 [P] Create Secrets module in terraform/modules/secrets/main.tf for AWS Secrets Manager structure
- [x] T016 [P] Create Secrets module variables in terraform/modules/secrets/variables.tf
- [x] T017 [P] Create Secrets module outputs in terraform/modules/secrets/outputs.tf

### Dev Environment

- [x] T018 Create dev environment main.tf in terraform/environments/dev/main.tf using all modules
- [x] T019 [P] Create dev environment variables in terraform/environments/dev/variables.tf
- [x] T020 [P] Create dev environment outputs in terraform/environments/dev/outputs.tf
- [x] T021 [P] Create dev environment tfvars in terraform/environments/dev/terraform.tfvars
- [ ] T022 Run terraform init and validate in terraform/environments/dev/
- [ ] T023 Run terraform plan for dev environment and review output
- [ ] T024 Apply Terraform to provision dev EKS cluster

**Checkpoint**: EKS cluster running, kubeconfig available - Kubernetes deployment can now begin

---

## Phase 3: User Story 1 - Deploy Backend Services (Priority: P1) 🎯 MVP

**Goal**: DevOps can deploy all backend microservices to Kubernetes with pods running successfully

**Independent Test**: Apply manifests with `kubectl apply -k kubernetes/overlays/dev` and verify all pods reach Running state

### Base Kustomize Structure

- [x] T025 [US1] Create base kustomization.yaml in kubernetes/base/kustomization.yaml
- [x] T026 [US1] Create namespace manifest in kubernetes/base/namespace.yaml with standard labels

### API Gateway Service

- [x] T027 [P] [US1] Create api-gateway kustomization in kubernetes/base/services/api-gateway/kustomization.yaml
- [x] T028 [P] [US1] Create api-gateway deployment in kubernetes/base/services/api-gateway/deployment.yaml per contracts/deployment.yaml
- [x] T029 [P] [US1] Create api-gateway service in kubernetes/base/services/api-gateway/service.yaml per contracts/service.yaml
- [x] T030 [P] [US1] Create api-gateway configmap in kubernetes/base/services/api-gateway/configmap.yaml per contracts/configmap.yaml
- [x] T031 [P] [US1] Create api-gateway external-secret in kubernetes/base/services/api-gateway/external-secret.yaml per contracts/external-secret.yaml
- [x] T032 [P] [US1] Create api-gateway pdb in kubernetes/base/services/api-gateway/pdb.yaml per contracts/pdb.yaml

### Auth Service

- [x] T033 [P] [US1] Create auth-service kustomization in kubernetes/base/services/auth-service/kustomization.yaml
- [x] T034 [P] [US1] Create auth-service deployment in kubernetes/base/services/auth-service/deployment.yaml
- [x] T035 [P] [US1] Create auth-service service in kubernetes/base/services/auth-service/service.yaml
- [x] T036 [P] [US1] Create auth-service configmap in kubernetes/base/services/auth-service/configmap.yaml
- [x] T037 [P] [US1] Create auth-service external-secret in kubernetes/base/services/auth-service/external-secret.yaml
- [x] T038 [P] [US1] Create auth-service pdb in kubernetes/base/services/auth-service/pdb.yaml

### User Service

- [x] T039 [P] [US1] Create user-service kustomization in kubernetes/base/services/user-service/kustomization.yaml
- [x] T040 [P] [US1] Create user-service deployment in kubernetes/base/services/user-service/deployment.yaml
- [x] T041 [P] [US1] Create user-service service in kubernetes/base/services/user-service/service.yaml
- [x] T042 [P] [US1] Create user-service configmap in kubernetes/base/services/user-service/configmap.yaml
- [x] T043 [P] [US1] Create user-service external-secret in kubernetes/base/services/user-service/external-secret.yaml
- [x] T044 [P] [US1] Create user-service pdb in kubernetes/base/services/user-service/pdb.yaml

### Notification Service

- [x] T045 [P] [US1] Create notification-service kustomization in kubernetes/base/services/notification-service/kustomization.yaml
- [x] T046 [P] [US1] Create notification-service deployment in kubernetes/base/services/notification-service/deployment.yaml
- [x] T047 [P] [US1] Create notification-service service in kubernetes/base/services/notification-service/service.yaml
- [x] T048 [P] [US1] Create notification-service configmap in kubernetes/base/services/notification-service/configmap.yaml
- [x] T049 [P] [US1] Create notification-service external-secret in kubernetes/base/services/notification-service/external-secret.yaml
- [x] T050 [P] [US1] Create notification-service pdb in kubernetes/base/services/notification-service/pdb.yaml

### Worker Service

- [x] T051 [P] [US1] Create worker-service kustomization in kubernetes/base/services/worker-service/kustomization.yaml
- [x] T052 [P] [US1] Create worker-service deployment in kubernetes/base/services/worker-service/deployment.yaml
- [x] T053 [P] [US1] Create worker-service service in kubernetes/base/services/worker-service/service.yaml
- [x] T054 [P] [US1] Create worker-service configmap in kubernetes/base/services/worker-service/configmap.yaml
- [x] T055 [P] [US1] Create worker-service external-secret in kubernetes/base/services/worker-service/external-secret.yaml
- [x] T056 [P] [US1] Create worker-service pdb in kubernetes/base/services/worker-service/pdb.yaml

### Cluster Infrastructure for Secrets

- [x] T057 [US1] Create External Secrets Operator namespace in kubernetes/infrastructure/external-secrets/namespace.yaml
- [x] T058 [US1] Create ClusterSecretStore for AWS SM in kubernetes/infrastructure/external-secrets/cluster-secret-store.yaml
- [x] T059 [US1] Create ESO kustomization in kubernetes/infrastructure/external-secrets/kustomization.yaml

### Dev Overlay

- [x] T060 [US1] Create dev overlay kustomization in kubernetes/overlays/dev/kustomization.yaml
- [x] T061 [P] [US1] Create dev-specific patches in kubernetes/overlays/dev/patches/ (replica counts, resource limits)
- [ ] T062 [US1] Validate manifests with kustomize build kubernetes/overlays/dev | kubectl apply --dry-run=server -f -
- [ ] T063 [US1] Deploy to dev cluster with kubectl apply -k kubernetes/overlays/dev
- [ ] T064 [US1] Verify all pods reach Running state with kubectl get pods -n dev

**Checkpoint**: All 5 services deployed and running in dev namespace - US1 complete and independently testable

---

## Phase 4: User Story 2 - Service Communication (Priority: P1)

**Goal**: Services can communicate with each other within the cluster via Kubernetes services

**Independent Test**: Exec into api-gateway pod and curl auth-service:80/health successfully

### Network Policies

- [x] T065 [US2] Create default-deny network policy in kubernetes/base/network-policies/default-deny.yaml per contracts/network-policy.yaml
- [x] T066 [P] [US2] Create allow-dns network policy in kubernetes/base/network-policies/allow-dns.yaml
- [x] T067 [P] [US2] Create api-gateway network policy in kubernetes/base/services/api-gateway/network-policy.yaml
- [x] T068 [P] [US2] Create auth-service network policy in kubernetes/base/services/auth-service/network-policy.yaml
- [x] T069 [P] [US2] Create user-service network policy in kubernetes/base/services/user-service/network-policy.yaml
- [x] T070 [P] [US2] Create notification-service network policy in kubernetes/base/services/notification-service/network-policy.yaml
- [x] T071 [P] [US2] Create worker-service network policy in kubernetes/base/services/worker-service/network-policy.yaml
- [x] T072 [US2] Create network-policies kustomization in kubernetes/base/network-policies/kustomization.yaml
- [x] T073 [US2] Update base kustomization to include network-policies in kubernetes/base/kustomization.yaml
- [ ] T074 [US2] Apply network policies to dev cluster and verify service-to-service calls work
- [ ] T075 [US2] Verify unauthorized pod-to-pod communication is blocked

**Checkpoint**: Network policies enforced, services communicate only via allowed paths - US2 complete

---

## Phase 5: User Story 3 - External Access (Priority: P1)

**Goal**: External traffic can reach the API Gateway via HTTPS with valid TLS certificate

**Independent Test**: curl https://api.dev.example.com/health returns 200 OK from outside cluster

### AWS Load Balancer Controller

- [x] T076 [US3] Create ALB Controller IAM role in terraform/modules/iam/alb-controller.tf
- [x] T077 [US3] Create ALB Controller namespace in kubernetes/infrastructure/aws-load-balancer-controller/namespace.yaml
- [x] T078 [US3] Create ALB Controller service account in kubernetes/infrastructure/aws-load-balancer-controller/service-account.yaml
- [x] T079 [US3] Create ALB Controller Helm values in kubernetes/infrastructure/aws-load-balancer-controller/values.yaml
- [x] T080 [US3] Create ALB Controller kustomization in kubernetes/infrastructure/aws-load-balancer-controller/kustomization.yaml
- [ ] T081 [US3] Deploy AWS Load Balancer Controller to cluster via Helm

### Ingress Configuration

- [x] T082 [US3] Create ACM certificate resource in terraform/modules/secrets/acm.tf
- [x] T083 [US3] Create Ingress manifest in kubernetes/base/services/api-gateway/ingress.yaml per contracts/ingress.yaml
- [x] T084 [US3] Update api-gateway kustomization to include ingress in kubernetes/base/services/api-gateway/kustomization.yaml
- [x] T085 [US3] Create dev overlay ingress patch with dev domain in kubernetes/overlays/dev/patches/ingress-patch.yaml
- [ ] T086 [US3] Apply ingress to dev cluster and verify ALB is provisioned
- [ ] T087 [US3] Verify external HTTPS access with valid TLS certificate

**Checkpoint**: External traffic routes to api-gateway via ALB with TLS - US3 complete

---

## Phase 6: User Story 4 - Auto-Scaling (Priority: P2)

**Goal**: Services scale automatically based on CPU utilization

**Independent Test**: Generate load on api-gateway, observe HPA scale pods from 2 to 4+

### HPA Configuration

- [x] T088 [P] [US4] Create api-gateway HPA in kubernetes/base/services/api-gateway/hpa.yaml per contracts/hpa.yaml
- [x] T089 [P] [US4] Create auth-service HPA in kubernetes/base/services/auth-service/hpa.yaml
- [x] T090 [P] [US4] Create user-service HPA in kubernetes/base/services/user-service/hpa.yaml
- [x] T091 [P] [US4] Create worker-service HPA in kubernetes/base/services/worker-service/hpa.yaml
- [x] T092 [US4] Update service kustomizations to include HPA resources
- [ ] T093 [US4] Apply HPAs to dev cluster
- [ ] T094 [US4] Verify HPA targets are correctly bound to deployments with kubectl get hpa -n dev
- [ ] T095 [US4] Load test api-gateway and verify pods scale up within 2 minutes
- [ ] T096 [US4] Verify pods scale down after load decreases (5 min cooldown)

**Checkpoint**: Auto-scaling operational for high-traffic services - US4 complete

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Monitoring, additional environments, documentation, and hardening

### Monitoring Stack

- [x] T097 [P] Create monitoring namespace in kubernetes/infrastructure/monitoring/namespace.yaml
- [x] T098 [P] Create kube-prometheus-stack Helm values in kubernetes/infrastructure/monitoring/kube-prometheus-stack/values.yaml
- [x] T099 Create monitoring kustomization in kubernetes/infrastructure/monitoring/kustomization.yaml
- [ ] T100 Deploy kube-prometheus-stack to cluster via Helm
- [x] T101 Create ServiceMonitor for each service in kubernetes/base/services/*/servicemonitor.yaml
- [ ] T102 Verify Prometheus scrapes all service metrics

### Additional Environments

- [x] T103 [P] Create staging environment Terraform in terraform/environments/staging/main.tf
- [x] T104 [P] Create staging environment variables in terraform/environments/staging/variables.tf
- [x] T105 [P] Create staging environment outputs in terraform/environments/staging/outputs.tf
- [x] T106 [P] Create production environment Terraform in terraform/environments/production/main.tf
- [x] T107 [P] Create production environment variables in terraform/environments/production/variables.tf
- [x] T108 [P] Create production environment outputs in terraform/environments/production/outputs.tf
- [x] T109 [P] Create staging overlay in kubernetes/overlays/staging/kustomization.yaml
- [x] T110 [P] Create production overlay in kubernetes/overlays/production/kustomization.yaml
- [x] T111 Create staging-specific patches in kubernetes/overlays/staging/patches/
- [x] T112 Create production-specific patches in kubernetes/overlays/production/patches/

### Scripts and Documentation

- [x] T113 [P] Create bootstrap-cluster.sh in scripts/setup/bootstrap-cluster.sh
- [x] T114 [P] Create base Dockerfile template in docker/Dockerfile.backend
- [ ] T115 Run tfsec security scan on all Terraform modules
- [ ] T116 Run kubesec scan on all Kubernetes manifests
- [ ] T117 Validate quickstart.md steps work end-to-end
- [x] T118 Update README with deployment instructions

---

## Dependencies & Execution Order

### Phase Dependencies

```
Phase 1: Setup
    ↓
Phase 2: Foundational (Terraform) ──── BLOCKS ALL K8S WORK
    ↓
┌───────────────────────────────────────────────────────────┐
│  Phase 3: US1 (Deploy Services) ─── MVP COMPLETE         │
│      ↓                                                    │
│  Phase 4: US2 (Service Communication)                    │
│      ↓                                                    │
│  Phase 5: US3 (External Access)                          │
│      ↓                                                    │
│  Phase 6: US4 (Auto-Scaling)                             │
└───────────────────────────────────────────────────────────┘
    ↓
Phase 7: Polish
```

### User Story Dependencies

| Story | Depends On | Can Start After |
|-------|------------|-----------------|
| US1 (Deploy Services) | Phase 2 (EKS cluster) | Terraform apply complete |
| US2 (Service Communication) | US1 (services exist) | Services deployed |
| US3 (External Access) | US1 (api-gateway exists) | API gateway deployed |
| US4 (Auto-Scaling) | US1 (deployments exist) | Services deployed |

### Within Each Phase

- Kustomization files before resource manifests
- Base resources before overlays
- Infrastructure components before service components
- Apply and verify before moving to next story

### Parallel Opportunities

**Phase 2 (Terraform modules)**: All module tasks T006-T017 can run in parallel

**Phase 3 (Service manifests)**: 
- All 5 services can be created in parallel (T027-T056)
- Each service's manifests (deployment, service, configmap, etc.) can run in parallel

**Phase 4 (Network policies)**:
- All service-specific policies (T067-T071) can run in parallel

**Phase 6 (HPAs)**:
- All HPA manifests (T088-T091) can run in parallel

**Phase 7**:
- Environment Terraform (T103-T108) can run in parallel
- Environment overlays (T109-T110) can run in parallel

---

## Parallel Example: User Story 1 Service Manifests

```bash
# All api-gateway manifests in parallel:
Task T028: "Create api-gateway deployment"
Task T029: "Create api-gateway service"  
Task T030: "Create api-gateway configmap"
Task T031: "Create api-gateway external-secret"
Task T032: "Create api-gateway pdb"

# All 5 services in parallel (after kustomizations):
Task T027-T032: api-gateway
Task T033-T038: auth-service
Task T039-T044: user-service
Task T045-T050: notification-service
Task T051-T056: worker-service
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001-T005)
2. Complete Phase 2: Foundational Terraform (T006-T024)
3. Complete Phase 3: User Story 1 (T025-T064)
4. **STOP and VALIDATE**: All pods running, can deploy new versions
5. Deploy/demo MVP - basic service deployment working

### Incremental Delivery

| Increment | Stories | Value Delivered |
|-----------|---------|-----------------|
| MVP | US1 | Services deploy and run |
| +Security | US1+US2 | Network isolation enforced |
| +External | US1+US2+US3 | Users can access platform |
| +Scale | All | Production-ready auto-scaling |

### Single Developer Timeline

- Phase 1-2: ~2 days (Terraform setup)
- Phase 3 (US1): ~2 days (5 services × ~2 hours each)
- Phase 4 (US2): ~1 day (network policies)
- Phase 5 (US3): ~1 day (ingress + ALB)
- Phase 6 (US4): ~0.5 day (HPAs)
- Phase 7: ~2 days (monitoring, additional envs)

**Total**: ~8-9 days for complete implementation

---

## Notes

- All Terraform changes require `terraform plan` review before apply
- All Kubernetes manifests should pass `kustomize build | kubectl apply --dry-run=server -f -`
- Commit after each logical group of tasks
- Use contracts/ templates as starting point for all manifests
- Follow label standards from data-model.md for all resources
- Resource requests/limits from data-model.md service-specific configurations table
