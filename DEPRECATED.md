# ⚠️ DEPRECATED — `terraform-azurerm-sentinel-data-connector-threat-intelligence`

This module manages the **Threat Intelligence Platforms** data connector
(`azurerm_sentinel_data_connector_threat_intelligence`) for Microsoft Sentinel. Microsoft has deprecated the
connector and it has **already stopped collecting data**.

| Milestone | Date |
|---|---|
| Connector deprecated and **stops collecting data** | **June 2026** — elapsed |
| Sentinel's Azure portal experience retires; management moves to the Microsoft Defender portal | **31 March 2027** |

Microsoft's wording, verbatim:

> This data connector will be deprecated and will stop collecting data in June 2026. We recommend
> transitioning to the new Threat Intelligence Upload Indicators API data connector as soon as possible to
> ensure uninterrupted data collection.

— <https://learn.microsoft.com/azure/sentinel/connect-threat-intelligence-tip>

> this data connector is limited to only indicators and is being deprecated

— <https://learn.microsoft.com/azure/sentinel/understand-threat-intelligence>

## What this means in practice

- 🔴 **The connector can still be created, and it collects nothing.** The deprecation date has passed, so a
  successful apply produces a resource that is real, present in state, and inert. Nothing in Terraform, the
  provider or the plan reports that.
- 🔴 **The provider schema flags nothing.** `azurerm_sentinel_data_connector_threat_intelligence` is not
  marked `deprecated` in the pinned `~> 4.0` schema, and no argument carries a deprecation string. This is
  the fourth confirmed case in this library of a service retired or deprecated by Microsoft while the
  provider schema says nothing at all — the schema's `deprecated` flag is necessary evidence, never
  sufficient.
- ⚠️ **A silent collection gap is the failure mode, and it looks like a quiet period.** Every detection
  built on the indicators this connector used to deliver stays valid, enabled and apparently healthy, and
  goes permanently quiet. That is what `is_upstream_of_detections` is emitted for.
- ℹ️ **`lookback_date` no longer buys anything.** It governed how much history the first sync pulled; with
  collection stopped there is no sync to govern. The `pulled_entire_history` flag is retained for existing
  state rather than for new decisions.
- ✅ **Destroy is safe and is the intended path off this module.** The delete is a single ARM call against
  the connector; it removes no indicator that was already ingested and no workspace data.

## Use instead

**There is no sibling module to point at, and that is the substance of the migration rather than a gap in
this library.** The replacement is the Sentinel **Threat Intelligence Upload Indicators API**, and Microsoft
is explicit that it *does not require a data connector*: indicators are submitted directly to the API by
whatever produces them. There is consequently no ARM resource for it, no `azurerm_*` resource to wrap, and
nothing for a Terraform module to manage.

So the migration path leaves Terraform. What replaces this module is not another module — it is an
application, a pipeline or a threat-intelligence platform integration authenticating to the upload API and
posting indicators. Terraform's remaining role is the surrounding estate: the workspace, the Sentinel
onboarding, the Entra ID application or managed identity the uploader authenticates as, and the role
assignment that lets it write.

The pieces of that which *are* Terraform-shaped are already in this library:

```hcl
module "law" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-log-analytics-workspace.git?ref=v1.0.0"
  # ...
}

module "sentinel" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-sentinel-log-analytics-workspace-onboarding.git?ref=v1.0.0"

  workspace_id = module.law.id
}

# The identity your uploader authenticates as, and the grant that lets it write indicators.
module "uploader_identity" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-user-assigned-identity.git?ref=v1.0.0"
  # ...
}
```

If you want indicators declared *in* Terraform rather than pushed by a pipeline,
`terraform-azurerm-sentinel-threat-intelligence-indicator` manages individual indicators as ARM resources.
That is a different model with different trade-offs — it is state-managed rather than streamed, and it does
not scale to a feed — so treat it as an alternative worth considering, not as a drop-in replacement for a
connector.

## Why this module still exists

Existing estates need to remain describable in code until they are gone. A connector created before the
deprecation is still a real ARM resource under the workspace, and deleting this module from the library
would leave anyone holding one unable to see it, plan against it, or remove it cleanly from the same place
the rest of their Sentinel estate is declared.

It is not accepting new features. It carries **no new validation**, deliberately: a module whose only
remaining use is `terraform destroy` must not add a way to block that destroy, and every `validation {}`
block blocks destroy exactly as it blocks apply.

## Migrating

1. Stand up the upload path first — the identity, the grant, and the uploader itself — and confirm
   indicators are arriving in the workspace.
2. Confirm the detections that consume those indicators are matching again. This is the step that is easy to
   skip and expensive to skip, because a silent detection looks identical to a quiet one.
3. Only then remove this module's block and apply the destroy.

There is nothing to import, migrate or move at the Terraform level: the two paths do not share a resource,
and no provider operation converts one into the other.

⚠️ Do not remove this module's block before step 2. The connector has already stopped collecting, so
destroying it costs nothing further — but leaving it in place also costs nothing, and it is the only record
in state that the old path existed.

## Removal from this library

This module will be retained until the library's consumers confirm no managed connectors remain. Fixes are
limited to what is needed to keep an existing estate manageable and to keep this document accurate.
