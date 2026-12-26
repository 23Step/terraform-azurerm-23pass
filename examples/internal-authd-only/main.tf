module "site_guard" {
  source = "../../modules/site-guard-container-app"

  resource_group_name          = var.resource_group_name
  container_app_environment_id = var.container_app_environment_id
  name                         = "pass23-authd"

  pass23_site_key             = var.pass23_site_key
  pass23_secret_key           = var.pass23_secret_key
  pass23_trusted_geo_provider = "edge"
  pass23_proxy_type           = "envoy"
  pass23_proxy_mode           = "standard"
  external_ingress_enabled    = false
}
