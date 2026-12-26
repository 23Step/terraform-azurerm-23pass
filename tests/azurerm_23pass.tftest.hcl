mock_provider "azurerm" {
  mock_resource "azurerm_log_analytics_workspace" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-pass23-e2e/providers/Microsoft.OperationalInsights/workspaces/pass23-site-guard-logs"
    }
  }

  mock_resource "azurerm_container_app_environment" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-pass23-e2e/providers/Microsoft.App/managedEnvironments/pass23-site-guard-env"
    }
  }

  mock_resource "azurerm_container_app" {
    defaults = {
      id                   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-pass23-e2e/providers/Microsoft.App/containerApps/pass23-site-guard"
      latest_revision_fqdn = "pass23-site-guard--e2e.internal.australiaeast.azurecontainerapps.io"
    }
  }
}

run "root_disabled" {
  command = apply

  variables {
    enable_site_guard_container_app = false
  }

  assert {
    condition     = output.site_guard_container_app == null
    error_message = "site_guard_container_app output must be null when enable_site_guard_container_app = false."
  }
}

run "root_direct_secret_defaults" {
  command = apply

  variables {
    enable_site_guard_container_app = true
    resource_group_name             = "rg-pass23-e2e"
    pass23_site_key                 = "pk_test_azure_root"
    pass23_secret_key               = "sk_test_azure_root_0123456789"
  }

  assert {
    condition     = output.site_guard_container_app != null
    error_message = "site_guard_container_app output must be populated when enabled."
  }

  assert {
    condition     = output.site_guard_container_app.container_app_name == "pass23-site-guard"
    error_message = "Default Container App name must be pass23-site-guard."
  }
}

run "site_guard_direct_secret_and_sydney_defaults" {
  command = apply

  module {
    source = "./modules/site-guard-container-app"
  }

  variables {
    resource_group_name = "rg-pass23-sydney"
    pass23_site_key     = "pk_test_azure_direct"
    pass23_secret_key   = "sk_test_azure_direct_0123456789"
  }

  assert {
    condition     = length(azurerm_log_analytics_workspace.this) == 1
    error_message = "Log Analytics Workspace must be created when container_app_environment_id is null."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.this[0].location == "australiaeast"
    error_message = "Log Analytics Workspace must default to australiaeast (Sydney)."
  }

  assert {
    condition     = length(azurerm_container_app_environment.this) == 1
    error_message = "Container App Environment must be created when container_app_environment_id is null."
  }

  assert {
    condition     = azurerm_container_app_environment.this[0].location == "australiaeast"
    error_message = "Container App Environment must default to australiaeast (Sydney)."
  }

  assert {
    condition     = azurerm_container_app.this.ingress[0].external_enabled == false
    error_message = "external_ingress_enabled must default to false."
  }

  assert {
    condition     = azurerm_container_app.this.ingress[0].allow_insecure_connections == false
    error_message = "Container App ingress must disallow insecure HTTP connections."
  }

  assert {
    condition     = azurerm_container_app.this.ingress[0].target_port == 2323
    error_message = "Container App target_port must default to authd_port (2323)."
  }

  assert {
    condition     = length(azurerm_container_app.this.template[0].container) == 1
    error_message = "Only the 23pass-authd container should exist when enable_proxy_container = false."
  }

  assert {
    condition     = one([for e in azurerm_container_app.this.template[0].container[0].env : e.value if e.name == "PASS23_LOCK_PROXY_MODE"]) == "true"
    error_message = "PASS23_LOCK_PROXY_MODE must be pinned to true."
  }

  assert {
    condition     = one([for e in azurerm_container_app.this.template[0].container[0].env : e.value if e.name == "PASS23_TRUSTED_GEO_PROVIDER"]) == "edge"
    error_message = "PASS23_TRUSTED_GEO_PROVIDER must default to edge."
  }

  assert {
    condition     = one([for e in azurerm_container_app.this.template[0].container[0].env : e.secret_name if e.name == "PASS23_SECRET_KEY"]) == "pass23-secret-key"
    error_message = "PASS23_SECRET_KEY env must reference the pass23-secret-key Container App secret."
  }

  assert {
    condition     = length(azurerm_container_app.this.identity) == 0
    error_message = "UserAssigned identity block must be omitted when user_assigned_identity_id is null."
  }
}

run "site_guard_key_vault_uami_existing_env_and_proxy" {
  command = apply

  module {
    source = "./modules/site-guard-container-app"
  }

  variables {
    resource_group_name          = "rg-pass23-prod"
    name                         = "pass23-guard-prod"
    container_app_environment_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-pass23-prod/providers/Microsoft.App/managedEnvironments/shared-env"
    pass23_site_key              = "pk_live_azure_kv"
    key_vault_secret_id          = "https://kv-pass23-prod.vault.azure.net/secrets/pass23-secret-key"
    user_assigned_identity_id    = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-pass23-prod/providers/Microsoft.ManagedIdentity/userAssignedIdentities/uami-pass23"
    pass23_default_hostname      = "app.acme.com.au"
    enable_proxy_container       = true
    proxy_image                  = "myacr.azurecr.io/pass23-nginx:1.0.0"
    proxy_port                   = 8080
    proxy_env = {
      UPSTREAM_ORIGIN = "https://internal.acme.com.au"
    }
    external_ingress_enabled = true
  }

  assert {
    condition     = length(azurerm_log_analytics_workspace.this) == 0
    error_message = "Log Analytics Workspace must not be created when container_app_environment_id is supplied."
  }

  assert {
    condition     = length(azurerm_container_app_environment.this) == 0
    error_message = "Container App Environment must not be created when container_app_environment_id is supplied."
  }

  assert {
    condition     = azurerm_container_app.this.container_app_environment_id == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-pass23-prod/providers/Microsoft.App/managedEnvironments/shared-env"
    error_message = "Container App must attach to the existing Container App Environment."
  }

  assert {
    condition     = azurerm_container_app.this.identity[0].type == "UserAssigned"
    error_message = "Container App must attach a UserAssigned Managed Identity for Key Vault access."
  }

  assert {
    condition     = contains(azurerm_container_app.this.identity[0].identity_ids, "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-pass23-prod/providers/Microsoft.ManagedIdentity/userAssignedIdentities/uami-pass23")
    error_message = "UserAssigned identity IDs must contain var.user_assigned_identity_id."
  }

  assert {
    condition     = one([for s in azurerm_container_app.this.secret : s.key_vault_secret_id if s.name == "pass23-secret-key"]) == "https://kv-pass23-prod.vault.azure.net/secrets/pass23-secret-key"
    error_message = "Container App secret must reference key_vault_secret_id."
  }

  assert {
    condition     = one([for s in azurerm_container_app.this.secret : s.identity if s.name == "pass23-secret-key"]) == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-pass23-prod/providers/Microsoft.ManagedIdentity/userAssignedIdentities/uami-pass23"
    error_message = "Key Vault secret reference must bind to user_assigned_identity_id."
  }

  assert {
    condition     = length(azurerm_container_app.this.template[0].container) == 2
    error_message = "Companion proxy container must be deployed alongside 23pass-authd when enable_proxy_container = true."
  }

  assert {
    condition     = azurerm_container_app.this.template[0].container[1].name == "ingress-proxy"
    error_message = "Second container must be named ingress-proxy."
  }

  assert {
    condition     = azurerm_container_app.this.ingress[0].external_enabled == true
    error_message = "External ingress must be permitted when fronted by a proxy container."
  }

  assert {
    condition     = azurerm_container_app.this.ingress[0].target_port == 8080
    error_message = "Ingress target_port must route to proxy_port when enable_proxy_container = true."
  }

  assert {
    condition     = one([for e in azurerm_container_app.this.template[0].container[0].env : e.value if e.name == "PASS23_DEFAULT_HOSTNAME"]) == "app.acme.com.au"
    error_message = "PASS23_DEFAULT_HOSTNAME must be set when pass23_default_hostname is provided."
  }
}

run "site_guard_explicit_override_allows_direct_external_ingress" {
  command = apply

  module {
    source = "./modules/site-guard-container-app"
  }

  variables {
    resource_group_name         = "rg-pass23-override"
    pass23_site_key             = "pk_test_azure_override"
    pass23_secret_key           = "sk_test_azure_override_0123456789"
    enable_proxy_container      = false
    external_ingress_enabled    = true
    allow_direct_external_authd = true
  }

  assert {
    condition     = azurerm_container_app.this.ingress[0].external_enabled == true
    error_message = "Explicit allow_direct_external_authd = true override must allow external ingress."
  }

  assert {
    condition     = azurerm_container_app.this.ingress[0].target_port == 2323
    error_message = "Direct external ingress must target authd_port."
  }
}

run "rejects_both_direct_and_key_vault_secret" {
  command = plan

  module {
    source = "./modules/site-guard-container-app"
  }

  variables {
    resource_group_name       = "rg-pass23-neg"
    pass23_site_key           = "pk_test_azure_both"
    pass23_secret_key         = "sk_test_azure_both_0123456789"
    key_vault_secret_id       = "https://kv-pass23.vault.azure.net/secrets/pass23-secret"
    user_assigned_identity_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-pass23-neg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/uami-pass23"
  }

  expect_failures = [
    azurerm_container_app.this,
  ]
}

run "rejects_neither_secret_provided" {
  command = plan

  module {
    source = "./modules/site-guard-container-app"
  }

  variables {
    resource_group_name = "rg-pass23-neg"
    pass23_site_key     = "pk_test_azure_none"
  }

  expect_failures = [
    azurerm_container_app.this,
  ]
}

run "rejects_key_vault_secret_without_managed_identity" {
  command = plan

  module {
    source = "./modules/site-guard-container-app"
  }

  variables {
    resource_group_name = "rg-pass23-neg"
    pass23_site_key     = "pk_test_azure_kv_no_uami"
    key_vault_secret_id = "https://kv-pass23.vault.azure.net/secrets/pass23-secret"
  }

  expect_failures = [
    azurerm_container_app.this,
  ]
}

run "rejects_external_ingress_without_proxy_container" {
  command = plan

  module {
    source = "./modules/site-guard-container-app"
  }

  variables {
    resource_group_name         = "rg-pass23-neg"
    pass23_site_key             = "pk_test_azure_ext_block"
    pass23_secret_key           = "sk_test_azure_ext_block_0123456789"
    enable_proxy_container      = false
    external_ingress_enabled    = true
    allow_direct_external_authd = false
  }

  expect_failures = [
    azurerm_container_app.this,
  ]
}

run "rejects_proxy_container_without_image" {
  command = plan

  module {
    source = "./modules/site-guard-container-app"
  }

  variables {
    resource_group_name    = "rg-pass23-neg"
    pass23_site_key        = "pk_test_azure_proxy_no_img"
    pass23_secret_key      = "sk_test_azure_proxy_no_img_0123456789"
    enable_proxy_container = true
    proxy_image            = null
  }

  expect_failures = [
    azurerm_container_app.this,
  ]
}
