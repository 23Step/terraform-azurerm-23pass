module "site_guard_container_app" {
  source = "./modules/site-guard-container-app"
  count  = var.enable_site_guard_container_app ? 1 : 0

  resource_group_name             = var.resource_group_name
  location                        = var.location
  name                            = var.name
  container_app_environment_id    = var.container_app_environment_id
  container_app_environment_name  = var.container_app_environment_name
  log_analytics_workspace_name    = var.log_analytics_workspace_name
  log_analytics_retention_in_days = var.log_analytics_retention_in_days
  infrastructure_subnet_id        = var.infrastructure_subnet_id
  internal_load_balancer_enabled  = var.internal_load_balancer_enabled
  zone_redundancy_enabled         = var.zone_redundancy_enabled

  pass23_site_key             = var.pass23_site_key
  pass23_secret_key           = var.pass23_secret_key
  key_vault_secret_id         = var.key_vault_secret_id
  user_assigned_identity_id   = var.user_assigned_identity_id
  pass23_auth_origin          = var.pass23_auth_origin
  pass23_trusted_geo_provider = var.pass23_trusted_geo_provider
  pass23_proxy_type           = var.pass23_proxy_type
  pass23_proxy_mode           = var.pass23_proxy_mode
  pass23_trusted_proxy_hops   = var.pass23_trusted_proxy_hops
  pass23_default_hostname     = var.pass23_default_hostname

  authd_image  = var.authd_image
  authd_cpu    = var.authd_cpu
  authd_memory = var.authd_memory
  authd_port   = var.authd_port
  min_replicas = var.min_replicas
  max_replicas = var.max_replicas

  enable_proxy_container      = var.enable_proxy_container
  proxy_image                 = var.proxy_image
  proxy_port                  = var.proxy_port
  proxy_cpu                   = var.proxy_cpu
  proxy_memory                = var.proxy_memory
  proxy_env                   = var.proxy_env
  external_ingress_enabled    = var.external_ingress_enabled
  allow_direct_external_authd = var.allow_direct_external_authd

  tags = var.tags
}
