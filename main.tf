terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.49.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.azure_subscription_id
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${var.environment}-${var.location_short}-log-alerts"
  location = var.location
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "log-${var.environment}-${var.location_short}-log-alerts"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_monitor_action_group" "this" {
  name                = "ag-${var.environment}-${var.location_short}-log-alerts"
  resource_group_name = azurerm_resource_group.this.name
  short_name          = "logalerts"
}

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "firewall_alerts" {
  name                 = "firewall-threats"
  resource_group_name  = azurerm_resource_group.this.name
  location             = var.location
  evaluation_frequency = "PT1M"
  window_duration      = "PT1M"
  severity             = 0
  scopes = [
    azurerm_log_analytics_workspace.this.id
  ]
  criteria {
    threshold               = 0
    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    query                   = <<-QUERY
   AZFWThreatIntel
    | union AZFWIdpsSignature
    | where TimeGenerated > ago(5m)
    QUERY
  }
  action {
    action_groups = [
      azurerm_monitor_action_group.this.id
    ]
  }
}

