# Defense-in-Depth Security Controls

## 1. Zero-Secret Cloud Authentication
* **CI Pipeline:** GitHub Actions uses federated OIDC (`id-token: write`) to obtain short-lived Azure tokens—zero long-lived service principal secrets stored in GitHub.
* **Workload Identity:** `prodpulse-api-sa` is federated to an Azure Managed Identity with least-privilege RBAC access to Azure Key Vault (`kv-devsecops-dev-8dyzb1`), eliminating static Kubernetes `Secret` manifests for cloud credentials.

## 2. Container & Pod Hardening (`k8s/prodpulse/rollout.yaml`)
* `runAsNonRoot: true` (executes as unprivileged application UID)
* `allowPrivilegeEscalation: false`
* `capabilities.drop: ["ALL"]`
* `seccompProfile.type: RuntimeDefault`

## 3. Kubernetes RBAC & Network Segmentation
* **RBAC:** Verified via `kubectl auth can-i --list --as=system:serviceaccount:prodpulse:prodpulse-api-sa` that the application ServiceAccount holds zero custom `Role` or `RoleBinding` mutation permissions inside `prodpulse`.
* **NetworkPolicy (`k8s/prodpulse/networkpolicy.yaml`):** `prodpulse-api-netpol` restricts ingress and egress traffic paths to explicitly permitted endpoints.
