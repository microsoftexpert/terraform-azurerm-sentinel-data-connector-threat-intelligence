# SCOPE — terraform-azurerm-sentinel-data-connector-threat-intelligence

## Design intent

**DEPRECATED.** Microsoft deprecated this connector, which stopped collecting data in June 2026; the
replacement is the Threat Intelligence Upload Indicators API, which requires no data connector and therefore
has no successor module in this suite. The provider schema flags nothing. This module is retained so an
existing connector stays describable and removable from code, and it carries no new validation, because a
failed validation blocks `terraform destroy` and destroy is the remaining use. See `DEPRECATED.md`.

Enables the platform threat-intelligence upload path for a Microsoft Sentinel workspace.

It is one of a pair of lookback-scoped connectors whose schema, lifecycle and failure modes are identical; what differs is which data arrives. The pair sibling is `terraform-azurerm-sentinel-data-connector-microsoft-threat-intelligence`.

A data connector is the upstream that decides whether a detection can fire, and the provider models no relationship between the two — so this module's documentation carries that asymmetry rather than leaving it to be discovered.

## In scope

- `azurerm_sentinel_data_connector_threat_intelligence` — a single resource named `this`.

## Out of scope / consumed by id

- **The Log Analytics workspace and its Sentinel onboarding.** Separate modules; consumed by ID.
- **The detections built on this connector's data.** Analytics rules are separate resources, and the
  provider models no relationship between a rule and the connector feeding it.
- **What actually supplies the indicators.** This connector brings a feed in or opens a path; the
  indicators themselves come from elsewhere.
- **The detections that match against them.** The threat-intelligence alert rule is a separate
  resource, and it supplies no indicators of its own.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `name` | `string` | caller — an ARM name, force-new |
| `log_analytics_workspace_id` | `string` | the Sentinel onboarding module → **`workspace_id`** |
| `lookback_date` | `string` | caller — **set it**; the default is the epoch |
| `tenant_id` | `string` | **omit it** |
| `timeouts` | `object(...)` | caller — create, read, delete only |

> ⚠️ **Take the workspace ID from the onboarding module's `workspace_id` output**, not from the
> workspace module's `id`: both carry the same value, but the former creates the dependency edge that
> makes Terraform onboard Sentinel before creating the connector.

## 🔑 Required Azure RBAC Roles / Permissions

| Operation | Role | Scope |
|---|---|---|
| Creating or deleting a data connector | **Microsoft Sentinel Contributor** | the resource group containing the Log Analytics workspace, or the workspace |
| Reading connectors | **Microsoft Sentinel Reader** | the same scope |

`Contributor` or `Owner` at the same scope also work, and are broader than needed.

> ℹ️ No product-side licence or tenant setting is documented for this connector. What it does need is
> something *uploading* indicators — see example 2.

## Azure Prerequisites

- The Log Analytics workspace **already onboarded to Microsoft Sentinel**.
- **Something that actually uploads indicators.** This connector enables the path; it does not populate
  it. Without an upload integration or manually-created indicators there is nothing to match against.
- **A deliberate `lookback_date`.** The default reaches back to 1970.
- **Workspace retention long enough to be useful for the data.** Sentinel has no storage of its own, so
  retention bounds both what a detection can look back at and what an analyst can investigate afterwards.

## Emits

| Output | Description | Kind |
|---|---|---|
| `id` | The Resource ID of the data connector | Passthrough |
| `name` | The connector's ARM name | Passthrough |
| `log_analytics_workspace_id` | The workspace this connector writes into | Passthrough |
| `lookback_date` | How far back the first sync reached | Passthrough |
| `pulled_entire_history` | Derived, and the flag worth asserting on: whether the lookback was left at the epoch default, which imports everything available | Passthrough |
| `tenant_id` | The tenant being collected from | Passthrough |
| `collects` | A constant naming what this connector brings into the workspace | Derived |
| `is_upstream_of_detections` | Always true, and emitted because it is the fact most easily forgotten: detections built on this connector's tables cannot fire without it | Constant |
| `every_argument_is_force_new` | Always true | Constant |
| `import_checks_the_connector_kind` | Always true | Constant |
| `requires_the_workspace_to_be_sentinel_onboarded` | Always true, and enforced by nothing offline | Constant |
| `first_sync_volume_is_set_at_creation_and_immutable` | Always true, and the fact most likely to cost money on this connector | Constant |
| `management_moves_to_the_defender_portal` | Always true - Sentinel's Azure portal experience retires 2027-03-31 and moves to the Microsoft Defender portal; the ARM resources are unaffected | Constant |
| `retirement_notice` | A fixed string carrying the deprecation: this connector stopped collecting data in June 2026, the replacement upload API needs no connector, and the provider schema flags nothing | Constant |

> No secret is accepted and none is emitted.

## The asymmetry this module sits on

A connector is the upstream that decides whether a detection can fire, and the provider models no
relationship between the two. So destroying this connector **breaks no alert rule's configuration** —
every rule stays valid, enabled and apparently healthy, and goes permanently quiet. A rule with no data
is indistinguishable from a rule with nothing to report.

`is_upstream_of_detections` is emitted as a constant `true` for exactly that reason, and `depends_on` is
deliberately **not** recommended: creation order is not the problem, since a rule created before its data
simply finds nothing until data arrives. The dependency is operational, not ordering.

## Provider gotchas

- 🔴 **`lookback_date` is OPTIONAL and defaults to `1970-01-01T00:00:00Z`.** Its pair sibling requires
- the equivalent field, so this trap exists here and not there.
- ⚠️ **And it is force-new**, unlike the TAXII connector's `lookback_date`, which updates in place.
- **`tenant_id` is optional, computed and force-new**, and restricted to the running account's tenant.
- **The argument is plain `lookback_date`** — shorter than the sibling's
- `microsoft_emerging_threat_feed_lookback_date`, and not interchangeable with it.
- **Nothing is updatable.** Every argument is force-new and the schema omits the `update` timeout, so
  writing `update` into the resource's own timeouts block fails at plan.
- ⚠️ **But an `update` key passed to this module's `timeouts` VARIABLE is silently discarded**, not
  rejected — Terraform's object-type conversion drops attributes the declared type does not carry.
- 🔴 **So every change is a destroy-and-recreate, and for a connector that is a gap in collection.**
- **The API version is a preview one.**
- **No `tags`.** Tag the workspace.
- **`lifecycle` is not valid inside a `module` block**, so a caller cannot add `prevent_destroy`.
- 📅 **Azure portal retirement - March 31, 2027.** Microsoft states that after that date Microsoft Sentinel
  will no longer be supported in the Azure portal and will be available only in the Microsoft Defender
  portal, with Azure portal users redirected there; since July 2025 many new customers are onboarded and
  redirected automatically. This changes the management experience, not the resources: these are ARM
  resources and Terraform talks to ARM, so what this module manages continues to exist and stays manageable
  from code. `management_moves_to_the_defender_portal` is emitted so the date reaches a plan.

## Design decisions

- Per this module suite's single-primary-resource convention, the resource is named `this`.
- **`log_analytics_workspace_id` is shape-validated and a bare GUID rejected**, because
  `azurerm_log_analytics_workspace` exports an attribute of the same name carrying the wrong value.
- **`collects` is emitted as a constant string.** A Resource ID says nothing about what data a connector
  brings, and that is the question a coverage review actually asks.
- **`is_upstream_of_detections` is emitted as a constant `true`**, because destroying a connector breaks
  no rule's configuration and makes every rule built on its data permanently silent.
- **The pair shares one generated shape and one shape diagram deliberately.** Within a pair the schema,
  the lifecycle and the failure modes are identical; differentiating the documentation beyond what
  actually differs would invent distinctions a reader would then have to check.
- **The lookback's RFC 3339 check uses `can(timeadd(..., "0s"))`** — the same technique this suite
  uses for timestamp inputs elsewhere. It mirrors the provider's own RFC 3339 validator, which fires only
  against a literal in a resource block and so does not reach a caller through a module boundary. It is not
  there because a bad value "becomes the epoch": the provider discards the parse error and would send Go's
  zero time, `0001-01-01T00:00:00Z`, and the schema validator makes that path unreachable. The epoch is the
  schema default, selected by omitting the argument.
