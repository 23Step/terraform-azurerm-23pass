# Internal `23pass-authd` Only Example

Deploys an internal-only `23pass-authd` Container App inside an existing Azure Container App Environment so internal NGINX, Envoy, or API Gateway workloads can call `23pass-authd` over private environment networking without exposing port `2323` to the public internet.

## Usage

```bash
terraform init
terraform plan \
  -var="resource_group_name=rg-acme-apps" \
  -var="container_app_environment_id=/subscriptions/.../managedEnvironments/cae-acme" \
  -var="pass23_site_key=pk_live_..." \
  -var="pass23_secret_key=sk_live_..."
```
