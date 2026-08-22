# Enables the platform threat-intelligence upload path for a Microsoft Sentinel workspace.
#
# DEPRECATED. Microsoft deprecated this connector and it stopped collecting data in June 2026. The
# replacement is the Sentinel Threat Intelligence Upload Indicators API, which requires no data
# connector at all, so there is no successor module and the migration path leaves Terraform. The
# provider schema does not flag this resource as deprecated. See DEPRECATED.md. No new validation is
# added to this module: a failed validation blocks terraform destroy, and destroy is the remaining use.
#
# One of two threat-intelligence connectors sharing an identical shape. Nothing is updatable, so
# every change is a destroy-and-recreate — and for a connector that means a gap in collection.
resource "azurerm_sentinel_data_connector_threat_intelligence" "this" {
  name                       = var.name
  log_analytics_workspace_id = var.log_analytics_workspace_id

  # The lookback. FORCE-NEW here, unlike on the TAXII connector where it updates in place.
  lookback_date = var.lookback_date

  # Optional and computed; only the running account's tenant is supported. See variables.tf.
  tenant_id = var.tenant_id

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = try(timeouts.value.create, null)
      read   = try(timeouts.value.read, null)
      delete = try(timeouts.value.delete, null)
    }
  }
}
