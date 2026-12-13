# Architecture & Deployment Flows

## 1. Platform Components
* **Infrastructure Layer (`terraform/environments/dev/`):** Provisions Azure Kubernetes Service (AKS `v1.36.6`), Azure Container Registry (ACR) with admin user disabled, Azure Key Vault, and Managed Identity federation.
* **CI & Supply Chain (`.github/workflows/ci-day3.yml`):** Authenticates to Azure via OpenID Connect (OIDC) without static credentials, builds a multi-stage non-root Python/Gunicorn image (`app/Dockerfile`), scans with Trivy, and pushes immutable SHA-tagged images to ACR.
* **GitOps Control Plane (`k8s/argocd/prodpulse-app.yaml`):** Argo CD continuously reconciles `k8s/prodpulse/` against cluster state.
* **Progressive Delivery (`k8s/prodpulse/rollout.yaml` & `services.yaml`):** Argo Rollouts orchestrates multi-step Canary releases, splitting traffic between `prodpulse-api-active` and `prodpulse-api-preview`.

## 2. End-to-End Flow
1. **Code Commit:** A push to `main` triggers GitHub Actions CI.
2. **Build & Gate:** The container image is built using a non-root user and scanned via Trivy before pushing to ACR.
3. **GitOps Sync:** Argo CD detects manifest/image updates and syncs `prodpulse-api` in the `prodpulse` namespace.
4. **Canary Verification:** Argo Rollouts shifts traffic incrementally while liveness/readiness probes validate `/healthz` (`200 OK`).
