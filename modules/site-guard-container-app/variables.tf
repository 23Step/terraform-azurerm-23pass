variable "resource_group_name" {
  type        = string
  description = "Name of the target Azure Resource Group."

  validation {
    condition     = var.resource_group_name != null && length(trimspace(var.resource_group_name)) > 0
    error_message = "resource_group_name must be a non-empty Azure Resource Group name."
  }
}

variable "location" {
  type        = string
  default     = "australiaeast"
  description = "Azure region for newly provisioned Log Analytics Workspace and Container App Environment (defaults to australiaeast / Sydney)."
}

variable "name" {
  type        = string
  default     = "pass23-site-guard"
  description = "Name of the Azure Container App (lowercase alphanumeric and hyphens, 2 to 32 characters)."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,30}[a-z0-9]$", var.name))
    error_message = "name must start with a lowercase letter, end with an alphanumeric character, contain only lowercase letters, numbers, or hyphens, and be 2 to 32 characters long."
  }
}

variable "container_app_environment_id" {
  type        = string
  default     = null
  description = "Optional existing Azure Container App Environment resource ID. When null, a Log Analytics Workspace and Container App Environment are provisioned automatically."
}

variable "container_app_environment_name" {
  type        = string
  default     = null
  description = "Optional name for the newly created Container App Environment (defaults to \"<name>-env\")."
}

variable "log_analytics_workspace_name" {
  type        = string
  default     = null
  description = "Optional name for the newly created Log Analytics Workspace (defaults to \"<name>-logs\")."
}

variable "log_analytics_retention_in_days" {
  type        = number
  default     = 30
  description = "Log Analytics Workspace retention period in days (30 to 730) when creating a new environment."

  validation {
    condition     = var.log_analytics_retention_in_days >= 30 && var.log_analytics_retention_in_days <= 730
    error_message = "log_analytics_retention_in_days must be between 30 and 730."
  }
}

variable "infrastructure_subnet_id" {
  type        = string
  default     = null
  description = "Optional Azure VNet subnet resource ID for VNet-integrated Container App Environments."
}

variable "internal_load_balancer_enabled" {
  type        = bool
  default     = false
  description = "Restrict the newly created Container App Environment load balancer to internal VNet traffic (requires infrastructure_subnet_id)."
}

variable "zone_redundancy_enabled" {
  type        = bool
  default     = false
  description = "Enable availability zone redundancy on the newly created Container App Environment (requires infrastructure_subnet_id)."
}

variable "pass23_site_key" {
  type        = string
  description = "23Pass Site public key (pk_live_... or pk_test_...)."

  validation {
    condition     = var.pass23_site_key != null && can(regex("^pk_(live|test)_[A-Za-z0-9_-]+$", var.pass23_site_key))
    error_message = "pass23_site_key must be a valid 23Pass Site key starting with pk_live_ or pk_test_."
  }
}

variable "pass23_secret_key" {
  type        = string
  default     = null
  sensitive   = true
  description = "Direct 23Pass Site secret key stored as a Container App secret. Mutually exclusive with key_vault_secret_id."
}

variable "key_vault_secret_id" {
  type        = string
  default     = null
  description = "Azure Key Vault secret URI (versioned or versionless) storing PASS23_SECRET_KEY. Mutually exclusive with pass23_secret_key; requires user_assigned_identity_id."

  validation {
    condition     = var.key_vault_secret_id == null || can(regex("^https://", var.key_vault_secret_id))
    error_message = "key_vault_secret_id must be an https:// Azure Key Vault secret URI."
  }
}

variable "user_assigned_identity_id" {
  type        = string
  default     = null
  description = "User-Assigned Managed Identity resource ID attached to the Container App (required when key_vault_secret_id is set)."
}

variable "pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "23Pass authentication and policy control-plane origin URL."

  validation {
    condition     = can(regex("^https://", var.pass23_auth_origin))
    error_message = "pass23_auth_origin must start with https://."
  }
}

variable "pass23_trusted_geo_provider" {
  type        = string
  default     = "edge"
  description = "Trusted geolocation provider for 23pass-authd: auto, edge, cloudflare, vercel, cloudfront, gcp, or none."

  validation {
    condition     = contains(["auto", "edge", "cloudflare", "vercel", "cloudfront", "gcp", "none"], var.pass23_trusted_geo_provider)
    error_message = "pass23_trusted_geo_provider must be one of: auto, edge, cloudflare, vercel, cloudfront, gcp, none."
  }
}

variable "pass23_proxy_type" {
  type        = string
  default     = "nginx"
  description = "Reverse proxy header dialect expected by 23pass-authd: auto, nginx, traefik, caddy, or envoy."

  validation {
    condition     = contains(["auto", "nginx", "traefik", "caddy", "envoy"], var.pass23_proxy_type)
    error_message = "pass23_proxy_type must be one of: auto, nginx, traefik, caddy, envoy."
  }
}

variable "pass23_proxy_mode" {
  type        = string
  default     = "standard"
  description = "Default auth response mode for /check: standard (Traefik/Caddy/Envoy) or nginx."

  validation {
    condition     = contains(["standard", "nginx"], var.pass23_proxy_mode)
    error_message = "pass23_proxy_mode must be either \"standard\" or \"nginx\"."
  }
}

variable "pass23_trusted_proxy_hops" {
  type        = number
  default     = 1
  description = "Number of trusted reverse proxies appending to X-Forwarded-For (1 to 10)."

  validation {
    condition     = var.pass23_trusted_proxy_hops >= 1 && var.pass23_trusted_proxy_hops <= 10
    error_message = "pass23_trusted_proxy_hops must be between 1 and 10."
  }
}

variable "pass23_default_hostname" {
  type        = string
  default     = null
  description = "Optional fallback hostname (PASS23_DEFAULT_HOSTNAME) when requests omit Host/X-Forwarded-Host."
}

variable "authd_image" {
  type        = string
  default     = "ghcr.io/23step/23pass-authd:latest"
  description = "Container image for 23pass-authd."
}

variable "authd_cpu" {
  type        = number
  default     = 0.25
  description = "CPU cores allocated to the 23pass-authd container."
}

variable "authd_memory" {
  type        = string
  default     = "0.5Gi"
  description = "Memory allocated to the 23pass-authd container (e.g. 0.5Gi)."
}

variable "authd_port" {
  type        = number
  default     = 2323
  description = "HTTP listening port for 23pass-authd."

  validation {
    condition     = var.authd_port >= 1 && var.authd_port <= 65535
    error_message = "authd_port must be between 1 and 65535."
  }
}

variable "min_replicas" {
  type        = number
  default     = 1
  description = "Minimum number of Container App replicas."

  validation {
    condition     = var.min_replicas >= 0 && var.min_replicas <= 300
    error_message = "min_replicas must be between 0 and 300."
  }
}

variable "max_replicas" {
  type        = number
  default     = 5
  description = "Maximum number of Container App replicas."

  validation {
    condition     = var.max_replicas >= 1 && var.max_replicas <= 300
    error_message = "max_replicas must be between 1 and 300."
  }
}

variable "enable_proxy_container" {
  type        = bool
  default     = false
  description = "Deploy a companion reverse-proxy container (e.g. NGINX or Envoy) in the same Container App pod forwarding auth subrequests to 127.0.0.1:2323."
}

variable "proxy_image" {
  type        = string
  default     = null
  description = "Container image for the optional reverse-proxy container (required when enable_proxy_container = true)."
}

variable "proxy_port" {
  type        = number
  default     = 8080
  description = "Target ingress port exposed by the optional reverse-proxy container."

  validation {
    condition     = var.proxy_port >= 1 && var.proxy_port <= 65535
    error_message = "proxy_port must be between 1 and 65535."
  }
}

variable "proxy_cpu" {
  type        = number
  default     = 0.25
  description = "CPU cores allocated to the optional reverse-proxy container."
}

variable "proxy_memory" {
  type        = string
  default     = "0.5Gi"
  description = "Memory allocated to the optional reverse-proxy container."
}

variable "proxy_env" {
  type        = map(string)
  default     = {}
  description = "Optional environment variables passed to the reverse-proxy container."
}

variable "external_ingress_enabled" {
  type        = bool
  default     = false
  description = "Enable external HTTPS ingress on the Container App. Defaults to false so 23pass-authd stays internal unless fronted by a reverse-proxy container."
}

variable "allow_direct_external_authd" {
  type        = bool
  default     = false
  description = "Safety override permitting external_ingress_enabled = true without enable_proxy_container = true (not recommended)."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags applied to all created Azure resources."
}
