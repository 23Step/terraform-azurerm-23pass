output "site_guard_container_app" {
  description = "Outputs from the site-guard-container-app submodule (null when enable_site_guard_container_app = false)."
  value = var.enable_site_guard_container_app ? {
    container_app_id             = module.site_guard_container_app[0].container_app_id
    container_app_name           = module.site_guard_container_app[0].container_app_name
    latest_revision_fqdn         = module.site_guard_container_app[0].latest_revision_fqdn
    ingress_fqdn                 = module.site_guard_container_app[0].ingress_fqdn
    container_app_environment_id = module.site_guard_container_app[0].container_app_environment_id
  } : null
}
