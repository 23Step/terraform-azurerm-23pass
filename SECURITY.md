# Security Policy

## Reporting a Vulnerability

If you discover a security issue in `terraform-azurerm-23pass`, please report it privately rather than opening a public GitHub issue:

- **Email**: security@23step.com
- **Security Advisory**: Use GitHub's private vulnerability reporting on `23Step/terraform-azurerm-23pass`

Please include reproduction steps, affected module path/version, and potential impact. We aim to acknowledge reports within 2 business days.

## Security Design Principles

- **Internal-only by default**: `external_ingress_enabled` defaults to `false`, and a lifecycle precondition blocks exposing `23pass-authd` directly on external ingress without a reverse-proxy container (`enable_proxy_container = true`) unless explicitly overridden.
- **Azure Key Vault secret references**: Prefer `key_vault_secret_id` + a least-privilege User-Assigned Managed Identity (`Key Vault Secrets User`) so `PASS23_SECRET_KEY` never enters Terraform state.
- **Locked proxy mode**: `PASS23_LOCK_PROXY_MODE` is pinned to `"true"` on the `23pass-authd` container so untrusted `?mode=` query parameters cannot alter auth responses.
- **TLS-only ingress**: `allow_insecure_connections` is fixed to `false` on Azure Container Apps ingress.
- **Australian data residency default**: Defaults to `australiaeast` (Sydney) for newly provisioned Log Analytics Workspaces and Container App Environments.

## Testing & CI Security

- **Zero-secret fork-safe CI (`.github/workflows/ci.yml`)**: Runs exclusively on `push` (`main` / `v*` tags) and `pull_request` (never `pull_request_target`) with `permissions: { contents: read }`, `persist-credentials: false`, and zero cloud credentials. Executes `terraform fmt`, `terraform validate`, `tflint`, `terraform test`, `tofu test` (including negative security guardrail assertions), and a real read-only `23pass-authd` container runtime E2E job (`e2e-authd-runtime`).
- **Maintainer-only live Azure sandbox E2E (`.github/workflows/e2e-live.yml`)**: Triggered strictly via `workflow_dispatch` with `choice` inputs, guarded to `23Step` `refs/heads/main`, isolated inside the protected `e2e-sandbox` GitHub Environment, authenticated via keyless Azure OIDC (`id-token: write` scoped strictly to that job), and guaranteed to run `terraform destroy` via `if: always()`.
- **Supply-chain hardening**: Every GitHub Action in `.github/workflows/` is pinned to an immutable full commit SHA, and no untrusted `${{ ... }}` expressions are interpolated inside shell `run:` blocks.
