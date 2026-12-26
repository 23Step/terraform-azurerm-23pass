# Complete Example: 23Pass Site Guard on Azure Container Apps (Key Vault + Reverse Proxy)

Deploys a managed Log Analytics Workspace, Azure Container App Environment in `australiaeast` (Sydney), and an Azure Container App running `23pass-authd` alongside a reverse-proxy container with `PASS23_SECRET_KEY` referenced from Azure Key Vault via a User-Assigned Managed Identity.

## Usage

```bash
terraform init
terraform plan \
  -var="resource_group_name=rg-acme-site-guard" \
  -var="pass23_site_key=pk_live_..." \
  -var="key_vault_secret_id=https://kv-acme.vault.azure.net/secrets/pass23-secret-key" \
  -var="user_assigned_identity_id=/subscriptions/.../userAssignedIdentities/id-pass23" \
  -var="proxy_image=acracme.azurecr.io/pass23-nginx-proxy:latest"
```
