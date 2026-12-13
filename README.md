# Azure AKS DevSecOps Platform (`az-aks-devsecops-platform`)

End-to-end DevSecOps reference platform built on **Azure Kubernetes Service (AKS)** over a 7-day build cycle—combining Terraform infrastructure-as-code, OIDC-authenticated CI with Trivy vulnerability scanning, passwordless Azure Workload Identity + Key Vault secret access, GitOps progressive delivery with **Argo CD** and **Argo Rollouts**, Kubernetes security guardrails, and controlled break/fix resilience testing.

---
[![Architecture diagram of nithinpuvvadi/az-aks-devsecops-platform](https://gitdiagram.com/nithinpuvvadi/az-aks-devsecops-platform/diagram.png)](https://gitdiagram.com/nithinpuvvadi/az-aks-devsecops-platform?utm_source=readme&utm_medium=picture)

## Architecture Overview

```text
Developer Push (GitHub)
        │
        ▼
GitHub Actions CI (OIDC -> Azure, no stored cloud secrets)
  ├── Build non-root Python/Gunicorn container image
  ├── Trivy filesystem & image vulnerability scan
  └── Push signed/tagged image to Azure Container Registry (ACR)
        │
        ▼
GitOps Control Plane (Argo CD on AKS v1.36.6)
  └── Reconciles k8s/prodpulse/ -> Argo Rollouts (Canary Strategy)
        │
        ▼
Workload Namespace (`prodpulse`)
  ├── Pod Security: non-root, RuntimeDefault seccomp, drop ALL caps, no privilege escalation
  ├── Identity: `prodpulse-api-sa` + Azure Workload Identity -> Azure Key Vault
  ├── Network: `prodpulse-api-netpol` (least-privilege ingress/egress NetworkPolicy)
  └── Services: `prodpulse-api-active` & `prodpulse-api-preview` (`/healthz`)

---

## Detailed Documentation

* [Architecture & Deployment Flows](docs/architecture.md) — End-to-end CI/CD, GitOps sync, and Argo Rollouts canary workflow.
* [Defense-in-Depth Security Controls](docs/security-controls.md) — OIDC, Azure Workload Identity, pod `securityContext`, RBAC audit, and `NetworkPolicy`.
* [Operational Lessons & Break/Fix Runbook](docs/operations-and-runbook.md) — Single-node `maxPods` troubleshooting (`Too many pods`) and Day 7 self-healing verification.
