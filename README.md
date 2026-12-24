What This Project Is & Real-Time Use Cases
What it does: Delivers a complete, multi-environment 3-tier e-commerce storefront (srinutechguru_ecommerce) provisioned by Terraform, built with multi-stage non-root Docker images (srinutechguru/cap01-frontend:v1.0.0, srinutechguru/cap01-backend:v1.0.0), scanned by SonarQube SAST and Trivy, archived to Nexus, and promoted across 6 isolated Kubernetes environments (dev → qa → perf → uat → pre-prod → prod).

Real-Time Use Cases:

Online retail and course storefronts (such as srinutechguru.com).

High-traffic SaaS order management systems requiring autoscaling (HPA) and safe rollouts (PDB).

Multi-environment enterprise release trains and zero-downtime EKS migrations


Local (feature branch -> main) ──▶ GitHub (srinutechguru/p11-cap01-enterprise-ecommerce-3tier)
                                            │
                                            ▼ (Webhook / Poll)
                              Jenkins Controller (:8080)
  ┌─────────────────────────────────────────┼─────────────────────────────────────────┐
  │ 1. Checkout & Unit Tests                │ 2. SonarQube SAST (:9000) + Quality Gate│
  │ 3. Package & Upload to Nexus (:8081)    │ 4. Multi-Stage Docker Build + Trivy     │
  │ 5. Push to Docker Hub (srinutechguru/*) │ 6. Kustomize (dev→qa→perf→uat→pre-prod→ │
  │                                         │    prod) + ArgoCD ApplicationSet        │
  └─────────────────────────────────────────┴─────────────────────────────────────────┘
                                            │
        ┌───────────────────────────────────┴───────────────────────────────────┐
        ▼                                                                       ▼
Method 1: Local Mac mini (OrbStack + KinD CKA)            Method 2: AWS Cloud (Terraform IaC)
  ├── Terraform (kubernetes provider: 6 namespaces)         ├── Terraform (VPC + EKS + RDS MySQL)
  ├── Frontend: Nginx non-root (:8080)                      ├── AWS ALB Ingress (Public Subnets)
  ├── Backend:  Node.js 20 API (:5000, /health, /metrics)   ├── EKS Node Group (Private Subnets)
  └── Database: MySQL 8.0 + PVC                             └── Amazon RDS MySQL 8.0 (Private)

p11-cap01-enterprise-ecommerce-3tier/
├── terraform/
│   ├── method1-local-kind/
│   │   ├── versions.tf
│   │   ├── main.tf
│   │   └── outputs.tf
│   └── method2-aws-eks/
│       ├── versions.tf
│       ├── variables.tf
│       ├── vpc-eks-rds.tf
│       └── outputs.tf
├── app/
│   ├── frontend/
│   │   ├── Dockerfile
│   │   ├── nginx.conf
│   │   └── index.html
│   └── backend/
│       ├── Dockerfile
│       ├── package.json
│       └── server.js
├── database/
│   └── init.sql
├── k8s/
│   ├── base/
│   │   ├── kustomization.yaml
│   │   ├── mysql.yaml
|   |   ├── init.sql
│   │   ├── backend.yaml
│   │   └── frontend.yaml
│   └── overlays/
│       ├── dev/kustomization.yaml
│       ├── qa/kustomization.yaml
│       ├── perf/
│       │   ├── kustomization.yaml
│       │   └── hpa.yaml
│       ├── uat/kustomization.yaml
│       ├── pre-prod/
│       │   ├── kustomization.yaml
│       │   └── pdb.yaml
│       └── prod/
│           ├── kustomization.yaml
│           ├── hpa.yaml
│           ├── pdb.yaml
│           └── ingress-alb.yaml
├── argocd/
│   └── applicationset.yaml
├── scripts/
│   ├── build-and-load.sh
│   ├── promote.sh
│   ├── validate.sh
│   └── autofix.sh
├── docs/
│   ├── local_instructions_execution_validation.txt
│   ├── aws_terraform_execution_validation.txt
│   ├── jenkins_instructions_execution_validation.txt
│   └── jenkins.gitops_instructions_execution_validation.txt
├── sonar-project.properties
├── .env.example
├── .gitignore
├── .gitignore.example
├── Jenkinsfile
├── Jenkinsfile.gitops
└── README.md


# p11-cap01-enterprise-ecommerce-3tier

Production-grade **3-Tier Enterprise E-Commerce Platform** (Nginx non-root frontend + Node.js 20 API with `/health` & `/metrics` + MySQL 8.0 / Amazon RDS) provisioned with **Terraform** (both **Method 1: Local KinD `cka`** and **Method 2: AWS EKS**), **Kustomize 6-environment overlays (`dev` → `prod`)**, **ArgoCD `ApplicationSet`**, and **Jenkins dual CI/CD pipelines**.

## Quick Start (Method 1: Local KinD)
```bash
cp .env.example .env
chmod +x scripts/*.sh
./scripts/autofix.sh
./scripts/validate.sh
cd terraform/method1-local-kind && terraform init && terraform apply -auto-approve && cd ../..
./scripts/build-and-load.sh v1.0.0
kubectl apply -k k8s/overlays/dev
