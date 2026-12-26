locals {
  create_environment = var.container_app_environment_id == null
  effective_env_id   = var.container_app_environment_id != null ? var.container_app_environment_id : azurerm_container_app_environment.this[0].id
  effective_env_name = coalesce(var.container_app_environment_name, "${var.name}-env")
  effective_law_name = coalesce(var.log_analytics_workspace_name, "${var.name}-logs")

  has_direct_secret = var.pass23_secret_key != null && var.pass23_secret_key != ""
  has_kv_secret     = var.key_vault_secret_id != null && var.key_vault_secret_id != ""
  secret_name       = "pass23-secret-key"

  authd_base_env = concat(
    [
      {
        name  = "NODE_ENV"
        value = "production"
      },
      {
        name  = "PORT"
        value = tostring(var.authd_port)
      },
      {
        name  = "PASS23_SITE_KEY"
        value = var.pass23_site_key
      },
      {
        name  = "PASS23_AUTH_ORIGIN"
        value = var.pass23_auth_origin
      },
      {
        name  = "PASS23_TRUSTED_GEO_PROVIDER"
        value = var.pass23_trusted_geo_provider
      },
      {
        name  = "PASS23_PROXY_TYPE"
        value = var.pass23_proxy_type
      },
      {
        name  = "PASS23_PROXY_MODE"
        value = var.pass23_proxy_mode
      },
      {
        name  = "PASS23_LOCK_PROXY_MODE"
        value = "true"
      },
      {
        name  = "PASS23_TRUSTED_PROXY_HOPS"
        value = tostring(var.pass23_trusted_proxy_hops)
      },
    ],
    var.pass23_default_hostname != null && var.pass23_default_hostname != "" ? [
      {
        name  = "PASS23_DEFAULT_HOSTNAME"
        value = var.pass23_default_hostname
      }
    ] : []
  )
}

resource "azurerm_log_analytics_workspace" "this" {
  count = local.create_environment ? 1 : 0

  name                = local.effective_law_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_analytics_retention_in_days
  tags                = var.tags
}

resource "azurerm_container_app_environment" "this" {
  count = local.create_environment ? 1 : 0

  name                           = local.effective_env_name
  location                       = var.location
  resource_group_name            = var.resource_group_name
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.this[0].id
  infrastructure_subnet_id       = var.infrastructure_subnet_id
  internal_load_balancer_enabled = var.infrastructure_subnet_id != null ? var.internal_load_balancer_enabled : null
  zone_redundancy_enabled        = var.infrastructure_subnet_id != null ? var.zone_redundancy_enabled : null
  tags                           = var.tags
}

resource "azurerm_container_app" "this" {
  name                         = var.name
  container_app_environment_id = local.effective_env_id
  resource_group_name          = var.resource_group_name
  revision_mode                = "Single"
  tags                         = var.tags

  dynamic "identity" {
    for_each = var.user_assigned_identity_id != null ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = [var.user_assigned_identity_id]
    }
  }

  secret {
    name                = local.secret_name
    value               = local.has_kv_secret ? null : var.pass23_secret_key
    key_vault_secret_id = local.has_kv_secret ? var.key_vault_secret_id : null
    identity            = local.has_kv_secret ? var.user_assigned_identity_id : null
  }

  template {
    min_replicas = var.min_replicas
    max_replicas = var.max_replicas

    container {
      name   = "pass23-authd"
      image  = var.authd_image
      cpu    = var.authd_cpu
      memory = var.authd_memory

      dynamic "env" {
        for_each = local.authd_base_env
        content {
          name  = env.value.name
          value = env.value.value
        }
      }

      env {
        name        = "PASS23_SECRET_KEY"
        secret_name = local.secret_name
      }

      readiness_probe {
        transport               = "HTTP"
        port                    = var.authd_port
        path                    = "/readyz"
        initial_delay           = 5
        interval_seconds        = 10
        timeout                 = 3
        failure_count_threshold = 3
        success_count_threshold = 1
      }

      liveness_probe {
        transport               = "HTTP"
        port                    = var.authd_port
        path                    = "/healthz"
        initial_delay           = 10
        interval_seconds        = 15
        timeout                 = 3
        failure_count_threshold = 3
      }
    }

    dynamic "container" {
      for_each = var.enable_proxy_container ? [1] : []
      content {
        name   = "ingress-proxy"
        image  = var.proxy_image
        cpu    = var.proxy_cpu
        memory = var.proxy_memory

        dynamic "env" {
          for_each = var.proxy_env
          content {
            name  = env.key
            value = env.value
          }
        }
      }
    }
  }

  ingress {
    external_enabled           = var.external_ingress_enabled
    allow_insecure_connections = false
    target_port                = var.enable_proxy_container ? var.proxy_port : var.authd_port
    transport                  = "auto"

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  lifecycle {
    precondition {
      condition     = (local.has_direct_secret ? 1 : 0) + (local.has_kv_secret ? 1 : 0) == 1
      error_message = "Exactly one of pass23_secret_key or key_vault_secret_id must be provided."
    }

    precondition {
      condition     = !local.has_kv_secret || (var.user_assigned_identity_id != null && var.user_assigned_identity_id != "")
      error_message = "user_assigned_identity_id is required when key_vault_secret_id is specified."
    }

    precondition {
      condition     = !var.enable_proxy_container || (var.proxy_image != null && var.proxy_image != "")
      error_message = "proxy_image must be specified when enable_proxy_container = true."
    }

    precondition {
      condition     = !var.external_ingress_enabled || var.enable_proxy_container || var.allow_direct_external_authd
      error_message = "Refusing to expose 23pass-authd directly on external ingress without a reverse-proxy container. Set enable_proxy_container = true (recommended), keep external_ingress_enabled = false, or explicitly set allow_direct_external_authd = true."
    }
  }
}
