output "internal_ingress_fqdn" {
  description = "Internal Azure Container App Environment FQDN for calling 23pass-authd."
  value       = module.site_guard.ingress_fqdn
}

output "container_app_id" {
  description = "Resource ID of the internal 23pass-authd Container App."
  value       = module.site_guard.container_app_id
}
