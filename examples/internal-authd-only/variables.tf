variable "resource_group_name" {
  type        = string
  description = "Existing Azure Resource Group name."
}

variable "container_app_environment_id" {
  type        = string
  description = "Existing Azure Container App Environment resource ID."
}

variable "pass23_site_key" {
  type        = string
  description = "23Pass Site public key (pk_live_...)."
}

variable "pass23_secret_key" {
  type        = string
  sensitive   = true
  description = "23Pass Site secret key (prefer key_vault_secret_id in production)."
}
