variable "resource_group_name" {
  type        = string
  description = "Existing Azure Resource Group name."
}

variable "location" {
  type        = string
  default     = "australiaeast"
  description = "Azure region (defaults to australiaeast / Sydney)."
}

variable "pass23_site_key" {
  type        = string
  description = "23Pass Site public key (pk_live_...)."
}

variable "key_vault_secret_id" {
  type        = string
  description = "Azure Key Vault secret URI holding PASS23_SECRET_KEY."
}

variable "user_assigned_identity_id" {
  type        = string
  description = "User-Assigned Managed Identity ID with Key Vault Secrets User permission."
}

variable "proxy_image" {
  type        = string
  description = "Container image for the NGINX or Envoy reverse-proxy fronting upstream services."
}
