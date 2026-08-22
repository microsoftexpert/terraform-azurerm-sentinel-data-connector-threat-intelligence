output "id" {
  value       = azurerm_sentinel_data_connector_threat_intelligence.this.id
  description = "The Resource ID of the data connector. Ends in `/dataConnectors/<name>` under the workspace."
}

output "name" {
  value       = azurerm_sentinel_data_connector_threat_intelligence.this.name
  description = "The connector's ARM name. Force-new — a rename is a gap in collection."
}

output "log_analytics_workspace_id" {
  value       = azurerm_sentinel_data_connector_threat_intelligence.this.log_analytics_workspace_id
  description = "The workspace this connector writes into. Force-new."
}

output "lookback_date" {
  value       = azurerm_sentinel_data_connector_threat_intelligence.this.lookback_date
  description = "How far back the first sync reached. `1970-01-01T00:00:00Z` means EVERYTHING available was imported — the provider's default, and a substantial one-off ingestion event. Force-new."
}

output "pulled_entire_history" {
  value       = coalesce(var.lookback_date, "1970-01-01T00:00:00Z") == "1970-01-01T00:00:00Z"
  description = "Derived, and the flag worth asserting on: whether the lookback was left at the epoch default, which imports everything available. `true` is occasionally intended and usually an oversight, and it is invisible in every other output. Note this module's pair sibling needs no such flag, because there the field is required."
}

output "tenant_id" {
  value       = azurerm_sentinel_data_connector_threat_intelligence.this.tenant_id
  description = "The tenant being collected from. Computed when the input was omitted, which is the recommended shape — only the running account's tenant is supported."
}

output "collects" {
  value       = "threat-intelligence indicators uploaded to the platform"
  description = "A constant naming what this connector brings into the workspace. Emitted because a Resource ID says nothing about the data, and what a connector feeds is the question a coverage review actually asks."
}

output "is_upstream_of_detections" {
  value       = true
  description = "Always true, and emitted because it is the fact most easily forgotten: detections built on this connector's tables cannot fire without it. A destroy here breaks no alert rule's configuration — it just makes those rules permanently silent, which looks identical to a quiet period."
}

# --- Facts verified in the provider source, consequential and inferable from nothing else -----------

output "every_argument_is_force_new" {
  value       = true
  description = "Always true. The resource declares no Update function at all - only Create, Read and Delete - so there is no in-place change of any kind. Renaming the connector, repointing it at another workspace, or correcting the lookback date all destroy and recreate it. For a data connector that is not a metadata edit: collection stops when the old one is deleted and resumes when the new one is created, and on this connector a recreate also re-runs the initial import from the lookback date."
}

output "import_checks_the_connector_kind" {
  value       = true
  description = "Always true. Every data connector in this family shares one ID shape - `.../dataConnectors/<name>` - with nothing in the ID naming the kind, so an ID alone cannot tell you which module a connector belongs to. The provider closes that gap: the importer is bound to this connector's specific kind and asserts it before adopting the resource, so importing the wrong kind is refused rather than silently adopted into a module that would then plan a permanent diff."
}

output "requires_the_workspace_to_be_sentinel_onboarded" {
  value       = true
  description = "Always true, and enforced by nothing offline. A data connector can only be created on a Log Analytics workspace that Sentinel has been onboarded onto; the provider does not check it and neither can this module. Wire `log_analytics_workspace_id` from the Sentinel onboarding module's own output rather than from the workspace module, so Terraform orders onboarding first - passing the workspace ID directly type-checks, plans cleanly, and fails at apply."
}

output "first_sync_volume_is_set_at_creation_and_immutable" {
  value       = true
  description = "Always true, and the fact most likely to cost money on this connector. The lookback date governs how much history the FIRST sync pulls in, it is force-new, and it cannot be adjusted afterwards without destroying and recreating the connector - which starts the import over from the new date. A lookback set too far back is a one-off ingestion event whose size is invisible in the plan and whose cost lands on the workspace's data-ingestion bill."
}

# --- Service lifecycle -----------------------------------------------------------------------------

output "management_moves_to_the_defender_portal" {
  value       = true
  description = "Always true, and a transition-planning fact rather than a Terraform one. Microsoft states that after March 31, 2027 Microsoft Sentinel will no longer be supported in the Azure portal and will be available only in the Microsoft Defender portal, and that customers using Microsoft Sentinel in the Azure portal will be redirected to the Defender portal; since July 2025 many new customers are onboarded and redirected there automatically. This changes the management EXPERIENCE, not the resources: azurerm_sentinel_* are ARM resources and Terraform talks to ARM rather than to a portal, so the resources this module manages continue to exist and stay manageable from code. What does change is everything that assumes the Azure portal - runbooks, screenshots, analyst training, and any procedure that ends in a human clicking through Sentinel in the Azure portal. Emitted as a constant because the date is invisible in state, is inferable from nothing else this module emits, and needs planning long before it arrives."
}

output "retirement_notice" {
  description = "A fixed reminder that this resource type is retiring, emitted so it appears in plan output and inventory reports rather than only in documentation."
  value       = "Sentinel Threat Intelligence Platforms data connector: DEPRECATED by Microsoft and stopped collecting data in June 2026. The replacement is the Sentinel Threat Intelligence Upload Indicators API, which requires no data connector at all - so there is no successor module in this suite and the migration leaves Terraform. See DEPRECATED.md. The provider schema does not flag this resource as deprecated."
}
