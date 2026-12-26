output "container_app_id" {
  description = "Resource ID of the deployed 23Pass Site Guard Azure Container App."
  value       = azurerm_container_app.this.id
}

output "container_app_name" {
  description = "Name of the deployed 23Pass Site Guard Azure Container App."
  value       = azurerm_container_app.this.name
}

output "latest_revision_fqdn" {
  description = "FQDN of the latest Azure Container App revision."
  value       = azurerm_container_app.this.latest_revision_fqdn
}

output "ingress_fqdn" {
  description = "Ingress FQDN assigned to the Azure Container App."
  value       = azurerm_container_app.this.ingress[0].fqdn
}

output "container_app_environment_id" {
  description = "Resource ID of the Azure Container App Environment hosting the Container App."
  value       = local.effective_env_id
}
