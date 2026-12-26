# Changelog

All notable changes to `terraform-azurerm-23pass` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-26

### Added

- Root module composing `site-guard-container-app` behind `enable_site_guard_container_app`.
- `modules/site-guard-container-app`: Deploys `ghcr.io/23step/23pass-authd:latest` on Azure Container Apps (default region `australiaeast` Sydney) with optional Log Analytics Workspace and Container App Environment provisioning, mutually exclusive Azure Key Vault secret reference or direct secret validation, `/readyz` and `/healthz` probes, locked proxy mode (`PASS23_LOCK_PROXY_MODE = "true"`), optional reverse-proxy sidecar container, and safe internal-only ingress defaults.
- Standalone runnable examples under `examples/complete` and `examples/internal-authd-only`.
- GitHub Actions CI running `terraform fmt -check`, `terraform validate`, `tflint`, and OpenTofu validation.
