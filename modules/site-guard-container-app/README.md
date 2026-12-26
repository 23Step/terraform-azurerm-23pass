# 23Pass Site Guard on Azure Container Apps

Deploys **[`23pass-authd`](https://github.com/23Step/23pass-authd)** (`ghcr.io/23step/23pass-authd:latest`) on **Azure Container Apps** (default region `australiaeast`, Sydney) for zero-code **23Pass Site Guard** protection of Azure web apps, internal tools, and APIs.

## Features

- **Bring-your-own or managed environment**: Pass an existing `container_app_environment_id`, or leave it `null` to provision a dedicated `azurerm_log_analytics_workspace` and `azurerm_container_app_environment` automatically.
- **Mutually exclusive secret handling**: Supports Azure Key Vault references (`key_vault_secret_id` + `user_assigned_identity_id`, recommended) or a direct Container App secret (`pass23_secret_key`), enforced by Terraform lifecycle preconditions so exactly one is provided.
- **Hardened runtime defaults**:
  - `PASS23_LOCK_PROXY_MODE = "true"` locked at container level
  - `PASS23_TRUSTED_GEO_PROVIDER = "edge"` by default
  - HTTP `readiness_probe` (`GET /readyz`) and `liveness_probe` (`GET /healthz`) on port `2323`
  - `external_ingress_enabled = false` by default, blocking direct external exposure of `23pass-authd` unless fronted by `enable_proxy_container = true`
- **Optional reverse-proxy sidecar**: Enable `enable_proxy_container = true` with your NGINX, Envoy, or Caddy image to front upstream services and call `23pass-authd` over loopback (`127.0.0.1:2323`).

## Usage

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

  pass23_proxy_type = "nginx"
  pass23_proxy_mode = "nginx"
}
```
