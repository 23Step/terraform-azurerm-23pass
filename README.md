# Terraform & OpenTofu Module: Microsoft Azure (`azurerm`) for 23Pass Site Guard

[![CI](https://github.com/23Step/terraform-azurerm-23pass/actions/workflows/ci.yml/badge.svg)](https://github.com/23Step/terraform-azurerm-23pass/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Official **Terraform** and **OpenTofu** module for deploying **[23Pass™ Site Guard](https://23pass.com.au/site-guard)** (Zero-Code Route Guard via `23pass-authd`) on **Microsoft Azure Container Apps** (`hashicorp/azurerm` v4.x), defaulting to `australiaeast` (Sydney).

> **Azure Compute vs. Microsoft Entra ID — Which 23Step Module Do I Need?**
>
> - **`23Step/terraform-azurerm-23pass`** *(this repo)*: Deploys **Azure compute infrastructure** for **Site Guard (Route Guard)** — running the hardened `ghcr.io/23step/23pass-authd` auth sidecar on **Azure Container Apps** with Azure Key Vault secret references and optional reverse-proxy sidecar containers.
> - **[`23Step/terraform-azuread-23pass`](https://github.com/23Step/terraform-azuread-23pass)**: Configures **Microsoft Entra ID** identity & access — External Authentication Methods (EAM) 3FA/4FA, secretless Dashboard SSO (WIF/SAML) for 23Pass, 23Verify & 23Vault, 9 App Roles, My Apps tiles, and break-glass-safe Conditional Access.
> - **[`23Step/23pass-m365`](https://github.com/23Step/23pass-m365)**: Official PowerShell module, GDAP multi-tenant scripts, and CIPP templates for MSPs deploying Microsoft 365 & Entra ID without Terraform.

## Submodules

| Module | Registry Source | What It Provisions |
| --- | --- | --- |
| **Root (all-in-one)** | `23Step/23pass/azurerm` | Composes `site-guard-container-app` behind `enable_site_guard_container_app` |
| **Site Guard Container App** | `23Step/23pass/azurerm//modules/site-guard-container-app` | Hardened `23pass-authd` Azure Container App with optional Log Analytics Workspace + Container App Environment, Azure Key Vault secret reference or direct secret validation, `/readyz` & `/healthz` probes, and optional reverse-proxy sidecar container |

## Quick Start

### 1. Internal `23pass-authd` Sidecar with Azure Key Vault (Recommended)

```hcl
module "site_guard" {
  source  = "23Step/23pass/azurerm//modules/site-guard-container-app"
  version = "~> 1.0"

  resource_group_name = azurerm_resource_group.app.name
  location            = "australiaeast"
  name                = "pass23-authd"

  pass23_site_key           = var.pass23_site_key
  key_vault_secret_id       = azurerm_key_vault_secret.pass23_secret_key.versionless_id
  user_assigned_identity_id = azurerm_user_assigned_identity.pass23.id

  pass23_trusted_geo_provider = "edge"
  pass23_proxy_type           = "nginx"
  pass23_proxy_mode           = "nginx"
  external_ingress_enabled    = false
}
```

### 2. All-in-One Reverse-Proxy + `23pass-authd` Container App

```hcl
module "pass23_azure" {
  source  = "23Step/23pass/azurerm"
  version = "~> 1.0"

  enable_site_guard_container_app = true
  resource_group_name             = azurerm_resource_group.app.name
  location                        = "australiaeast"
  name                            = "pass23-site-guard"

  pass23_site_key           = var.pass23_site_key
  key_vault_secret_id       = azurerm_key_vault_secret.pass23_secret_key.versionless_id
  user_assigned_identity_id = azurerm_user_assigned_identity.pass23.id

  enable_proxy_container   = true
  proxy_image              = "myregistry.azurecr.io/pass23-nginx-proxy:latest"
  proxy_port               = 8080
  external_ingress_enabled = true
}
```

## Security Highlights

- **Internal-only default**: `external_ingress_enabled` defaults to `false`, and a lifecycle precondition prevents exposing `23pass-authd` directly on external ingress without a reverse-proxy container (`enable_proxy_container = true`).
- **State-free secrets via Key Vault**: Provide `key_vault_secret_id` + `user_assigned_identity_id` (`Key Vault Secrets User`) so `PASS23_SECRET_KEY` never enters Terraform state. Input preconditions enforce specifying **exactly one** of `key_vault_secret_id` or `pass23_secret_key`.
- **Locked proxy mode**: `PASS23_LOCK_PROXY_MODE = "true"` is always set so untrusted `?mode=` query parameters cannot alter auth behavior.
- **Health probes**: Configured with HTTP `readiness_probe` (`GET /readyz`) and `liveness_probe` (`GET /healthz`) on port `2323`.
- **Sydney default**: Defaults to `australiaeast` (Sydney) for Australian data residency.

## Requirements

| Name | Version |
| --- | --- |
| `terraform` / `tofu` | `>= 1.6.0` |
| `hashicorp/azurerm` | `>= 4.0.0, < 5.0.0` |

## Examples

- [`examples/complete`](examples/complete) — Full Azure Container Apps deployment with Key Vault secret reference, reverse-proxy sidecar container, and external HTTPS ingress
- [`examples/internal-authd-only`](examples/internal-authd-only) — Minimal internal-only `23pass-authd` deployment inside an existing Container App Environment

## Testing & CI Security

- **Local unit & guardrail tests**: Run `terraform init -backend=false && terraform test` (or `tofu test`) to validate Key Vault + User-Assigned Managed Identity wiring, `australiaeast` defaults, `PASS23_LOCK_PROXY_MODE = "true"`, optional proxy sidecar wiring, and negative `expect_failures` security guardrails.
- **Fork-safe CI + runtime E2E (`.github/workflows/ci.yml`)**: Runs with zero secrets, `permissions: { contents: read }`, `persist-credentials: false`, and SHA-pinned Actions. Includes `e2e-authd-runtime`, launching the real read-only `ghcr.io/23step/23pass-authd:latest` container against a local mock policy server to verify `/healthz`, `/readyz`, `/check`, `/_23pass_auth_nginx`, locked proxy mode, and spoofed header stripping.
- **Maintainer-only live Azure sandbox E2E (`.github/workflows/e2e-live.yml`)**: Manual `workflow_dispatch`-only workflow restricted to `main` and the protected `e2e-sandbox` Environment using keyless Azure OIDC (`azure/login`), provisioning ephemeral `e2e-<run_id>` Container App resources in `australiaeast`, verifying zero drift, and always tearing down via `terraform destroy`.

## 23Step Official Terraform & OpenTofu Modules

| Repository | Registry Source | Site Guard (Route Guard) | 3FA Login & Enterprise SSO |
| --- | --- | --- | --- |
| [`23Step/terraform-azuread-23pass`](https://github.com/23Step/terraform-azuread-23pass) | `23Step/23pass/azuread` | — *(see `azurerm`)* | Entra ID EAM 3FA/4FA, secretless WIF/SAML SSO, 9 App Roles, My Apps tiles, Conditional Access |
| [`23Step/terraform-cloudflare-23pass`](https://github.com/23Step/terraform-cloudflare-23pass) | `23Step/23pass/cloudflare` | Customer-owned Edge Worker (`@23pass/node`) + custom domains / routes | Cloudflare Zero Trust Access OIDC IdP (`pkce_enabled = true`) + policies & apps |
| [`23Step/terraform-aws-23pass`](https://github.com/23Step/terraform-aws-23pass) | `23Step/23pass/aws` | ECS Fargate `23pass-authd` proxy sidecar + Secrets Manager | AWS Cognito User Pool OIDC IdP + app client |
| [`23Step/terraform-google-23pass`](https://github.com/23Step/terraform-google-23pass) | `23Step/23pass/google` | Sydney Cloud Run v2 `23pass-authd` sidecar/service + Secret Manager | GCP Identity Platform / Firebase Auth OIDC IdP |
| [`23Step/terraform-azurerm-23pass`](https://github.com/23Step/terraform-azurerm-23pass) | `23Step/23pass/azurerm` | Azure Container Apps `23pass-authd` sidecar + Key Vault | — *(see `azuread`)* |
| [`23Step/terraform-kubernetes-23pass`](https://github.com/23Step/terraform-kubernetes-23pass) | `23Step/23pass/kubernetes` | Hardened `23pass-authd` Deployment, Service, PDB, NetworkPolicy + NGINX/Traefik/Envoy-Istio wiring | — |
| [`23Step/terraform-okta-23pass`](https://github.com/23Step/terraform-okta-23pass) | `23Step/23pass/okta` | — | Okta OIDC/SAML Dashboard SSO, 9 RBAC groups, bookmark tiles + upstream OIDC 3FA IdP & discovery routing |
| [`23Step/terraform-auth0-23pass`](https://github.com/23Step/terraform-auth0-23pass) | `23Step/23pass/auth0` | — | Auth0 Enterprise OIDC connection + Node 22 Post-Login Action enforcing `kyc_strength`, country & FIDO2 hardware keys |
| [`23Step/terraform-keycloak-23pass`](https://github.com/23Step/terraform-keycloak-23pass) | `23Step/23pass/keycloak` | — | Keycloak (`keycloak/keycloak`) OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream OIDC broker with claim mappers |
| [`23Step/terraform-pingone-23pass`](https://github.com/23Step/terraform-pingone-23pass) | `23Step/23pass/pingone` | — | PingOne OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream external OIDC 3FA IdP |

## Security & License

- See [SECURITY.md](SECURITY.md) for responsible disclosure.
- Licensed under the [MIT License](LICENSE).
