# oyd-exercise-3-3 — EKS Module

Exercise 3.3 (Optional, 1 extra point) — *Optimizaciones y Desempeño*, Session 3, May 2026.

Provisions a minimal Amazon EKS cluster using the community Terraform module and deploys a Python health-check API with two endpoints.

## Application contract

| Endpoint | Method | Response |
|---|---|---|
| `/health` | GET | `{"status":"ok","compute":"eks"}` |
| `/echo` | POST | Request body JSON with `"compute":"eks"` appended |

## Repository layout

```
.
├── app/                        # Python HTTP server + Dockerfile
├── infra/
│   ├── modules/eks_cluster/    # Reusable EKS Terraform module
│   └── envs/dev/dev.tfvars     # Dev environment values
├── k8s/                        # Kubernetes manifests
└── evidence/                   # Deployment screenshots and curl output
```

## Prerequisites

- Terraform CLI >= 1.8
- AWS CLI v2 configured with credentials for EKS, IAM, and EC2
- `kubectl` installed
- Docker Desktop running
- AWS region: `us-west-2`

Verify credentials before applying:

```sh
aws sts get-caller-identity
```

## Setup

### 1. Build and push the container image

```sh
# Build for arm64 to match t4g nodes
docker buildx create --use --name ex33-builder
docker buildx build --platform linux/arm64 \
  -t esaban22/ex33-health-api:1.0.0 \
  --push app/
```

### 2. Initialize and apply Terraform

```sh
cd infra/
terraform init
terraform plan  -var-file=envs/dev/dev.tfvars
terraform apply -var-file=envs/dev/dev.tfvars
# Cluster creation takes approximately 12–18 minutes
```

If `terraform init` fails with "no module terraform-aws-modules/eks", run:

```sh
terraform init -upgrade
```

### 3. Update kubeconfig and verify nodes

```sh
aws eks update-kubeconfig \
  --region us-west-2 \
  --name $(terraform output -raw cluster_name)

kubectl get nodes -o wide
# At least one node must show STATUS = Ready before proceeding
```

### 4. Apply Kubernetes manifests

```sh
kubectl apply -f k8s/

# Wait for pods
kubectl get pods -n ex33 -w

# Wait for NLB hostname (2–3 minutes)
kubectl get svc -n ex33
```

### 5. Test the application

```sh
NLB=$(kubectl get svc health-api -n ex33 \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

curl http://${NLB}/health
# Expected: {"status":"ok","compute":"eks"}

curl -X POST http://${NLB}/echo \
  -H "Content-Type: application/json" \
  -d '{"message":"hello"}'
# Expected: {"compute":"eks","message":"hello"}
```

## Cleanup

> **Important:** Always delete Kubernetes resources _before_ running `terraform destroy`.
> Terraform does not manage the NLB created by the Service controller — if the NLB
> exists when destroy runs, the VPC teardown may hang indefinitely.

```sh
# 1. Remove Kubernetes resources (this triggers AWS to delete the NLB)
kubectl delete -f k8s/

# 2. Wait ~60 seconds for the NLB to be fully removed, then destroy infra
cd infra/
terraform destroy -var-file=envs/dev/dev.tfvars
```

## Evidence

### Cluster nodes — `kubectl get nodes -o wide`

![EKS nodes Ready](evidence/eks-nodes.png)

### Endpoint verification — curl output

See [`evidence/curl-output.txt`](evidence/curl-output.txt) for full curl output of both endpoints.
