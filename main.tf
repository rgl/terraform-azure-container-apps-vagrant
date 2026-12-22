# see https://github.com/hashicorp/terraform
terraform {
  required_version = "1.17.3"
  required_providers {
    # see https://github.com/hashicorp/terraform-provider-random
    # see https://registry.terraform.io/providers/hashicorp/random
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
    # see https://github.com/terraform-providers/terraform-provider-azurerm
    # see https://registry.terraform.io/providers/hashicorp/azurerm
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# NB you can test the relative speed from you browser to a location using https://azurespeedtest.azurewebsites.net/
# get the available locations with: az account list-locations --output table
variable "location" {
  type    = string
  default = "France Central" # see https://azure.microsoft.com/en-us/global-infrastructure/france/
}

# NB this name must be unique within the Azure subscription.
#    all the other names must be unique within this resource group.
variable "resource_group_name" {
  type    = string
  default = "rgl-terraform-container-apps-example"
}

# see https://registry.terraform.io/providers/hashicorp/azurerm/5.16.0/docs/data-sources/client_config
data "azurerm_client_config" "current" {
}

output "ip_address" {
  value = azurerm_container_app_environment.example.static_ip_address
}

output "fqdn" {
  value = azurerm_container_app.example.ingress[0].fqdn
}

output "url" {
  value = "https://${azurerm_container_app.example.ingress[0].fqdn}"
}

output "azure_container_apps_portal_url" {
  value = "https://containerapps.azure.com/environments/${data.azurerm_client_config.current.subscription_id}/${azurerm_container_app_environment.example.resource_group_name}/${azurerm_container_app_environment.example.name}"
}

# see https://registry.terraform.io/providers/hashicorp/azurerm/5.16.0/docs/resources/resource_group
resource "azurerm_resource_group" "example" {
  name     = var.resource_group_name # NB this name must be unique within the Azure subscription.
  location = var.location
}

# see https://registry.terraform.io/providers/hashicorp/azurerm/5.16.0/docs/resources/log_analytics_workspace
resource "azurerm_log_analytics_workspace" "example" {
  name                = "example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# see https://registry.terraform.io/providers/hashicorp/azurerm/5.16.0/docs/resources/container_app_environment
resource "azurerm_container_app_environment" "example" {
  name                = "example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  logs_destination    = "azure-monitor"

  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }
}

# see https://registry.terraform.io/providers/hashicorp/azurerm/5.16.0/docs/resources/monitor_diagnostic_setting
resource "azurerm_monitor_diagnostic_setting" "example" {
  name                       = "example"
  target_resource_id         = azurerm_container_app_environment.example.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.example.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# see https://registry.terraform.io/providers/hashicorp/azurerm/5.16.0/docs/resources/container_app
resource "azurerm_container_app" "example" {
  name                         = "example"
  container_app_environment_id = azurerm_container_app_environment.example.id
  resource_group_name          = azurerm_resource_group.example.name
  workload_profile_name        = "Consumption"
  revision_mode                = "Single"

  template {
    container {
      name    = "app"
      image   = "ruilopes/example-docker-buildx-go:v1.12.0"
      cpu     = 0.25
      memory  = "0.5Gi"
      command = ["/app/example-docker-buildx-go", "-listen", "0.0.0.0:8080"]
    }
  }

  ingress {
    external_enabled = true
    target_port      = 8080
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }
}
