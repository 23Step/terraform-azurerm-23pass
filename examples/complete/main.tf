module "pass23_azure" {
  source = "../.."

  enable_site_guard_container_app = true
  resource_group_name             = var.resource_group_name
  location                        = var.location
  name                            = "pass23-site-guard"

  pass23_site_key             = var.pass23_site_key
  key_vault_secret_id         = var.key_vault_secret_id
  user_assigned_identity_id   = var.user_assigned_identity_id
  pass23_trusted_geo_provider = "edge"
  pass23_proxy_type           = "nginx"
  pass23_proxy_mode           = "nginx"
  pass23_trusted_proxy_hops   = 1

  enable_proxy_container   = true
  proxy_image              = var.proxy_image
  proxy_port               = 8080
  external_ingress_enabled = true

  min_replicas = 2
  max_replicas = 10

  tags = {
    environment = "production"
    managed_by  = "terraform"
    service     = "23pass-site-guard"
  }
}
