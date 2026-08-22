# ☁️ Azure **Sentinel Threat Intelligence Platforms Data Connector** Terraform Module — ⚠️ DEPRECATED

> Enables the platform threat-intelligence upload path for a Microsoft Sentinel workspace (`azurerm_sentinel_data_connector_threat_intelligence`). **Microsoft deprecated this connector and it stopped collecting data in June 2026** — the replacement is the Threat Intelligence Upload Indicators API, which needs no data connector, so there is no successor module. See [`DEPRECATED.md`](./DEPRECATED.md). Targets `hashicorp/azurerm ~> 4.0`.

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform)](https://developer.hashicorp.com/terraform)
[![Provider](https://img.shields.io/badge/azurerm-~%3E%204.0-0078D4?logo=microsoftazure)](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
[![Module](https://img.shields.io/badge/module-v1.0.0-1F6FEB)](https://github.com/microsoftexpert/terraform-azurerm-sentinel-data-connector-threat-intelligence)
[![Type](https://img.shields.io/badge/type-standalone-8957E5)](https://github.com/microsoftexpert/terraform-azurerm-sentinel-data-connector-threat-intelligence)
[![Resources](https://img.shields.io/badge/1%20resource%20%2F%204%20inputs-2E7D32)](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/sentinel_data_connector_threat_intelligence)
[![Caveat](https://img.shields.io/badge/stopped%20collecting%20data%20June%202026-B00020)](./DEPRECATED.md)
[![Status](https://img.shields.io/badge/status-deprecated-8A1C1C)](./DEPRECATED.md)

## 🧩 Overview

> ### ⚠️ Read this before anything else
>
> | Milestone | Date |
> |---|---|
> | Connector deprecated and **stops collecting data** | **June 2026** — elapsed |
> | Sentinel's Azure portal experience retires | **31 March 2027** |
>
> Microsoft: *"This data connector will be deprecated and will stop collecting data in June 2026. We
> recommend transitioning to the new Threat Intelligence Upload Indicators API data connector as soon as
> possible to ensure uninterrupted data collection."*
>
> **The connector can still be created, and it collects nothing.** The apply succeeds, the resource is real
> and present in state, and nothing in Terraform, the provider or the plan reports the difference — the
> provider schema does not flag this resource as deprecated either. **There is no successor module**: the
> replacement upload API requires no data connector at all, so the migration path leaves Terraform. See
> [`DEPRECATED.md`](./DEPRECATED.md) for the sequence, and note that this module deliberately adds **no new
> validation**, because a `validation {}` failure blocks `terraform destroy` and destroy is now the point.

- 🔎 **Enables the platform threat-intelligence path** for the workspace, so uploaded indicators land
  where detections can match against them.
- 🔴 **`lookback_date` defaults to `1970-01-01T00:00:00Z`, so the first sync reaches back to the epoch** —
  the same trap the TAXII connector carries, and one its pair sibling **cannot** have because there the
  field is required.
- ⚠️ **And it is force-new**, unlike the TAXII connector's equivalent — so changing it costs a gap in
  collection *and* a fresh import.
- ⚠️ **`tenant_id` looks like a cross-tenant switch and is not.** Omit it.
- 🔴 **Nothing is updatable.** Every argument is force-new.
- 🔗 **It is one of the threat-intelligence alert rule's possible upstreams.**
- 🔒 No credential is accepted and none is emitted.

> 💡 **Why it matters:** Four arguments, and one optional default that quietly reaches back to 1970. Its pair sibling is
structurally identical and cannot make that mistake, because there the same field is required — which is
the clearest illustration in this family of what a required argument is worth.

> ### 📅 Azure portal retirement - March 31, 2027
>
> Microsoft states that **after March 31, 2027, Microsoft Sentinel will no longer be supported in the Azure
> portal and will be available only in the Microsoft Defender portal**, and that customers using Microsoft
> Sentinel in the Azure portal will be redirected to the Defender portal. Since July 2025 many new customers
> are onboarded and redirected to the Defender portal automatically.
>
> **This does not change what this module manages.** `azurerm_sentinel_*` are ARM resources and Terraform
> talks to ARM, not to a portal, so these resources continue to exist and stay manageable from code across
> that date. What moves is the management *experience* - runbooks, screenshots, analyst training, and any
> procedure that ends in a human clicking through Sentinel in the Azure portal. Plan that transition on its
> own schedule; this module emits `management_moves_to_the_defender_portal` so the date reaches plan
> output and inventory reports rather than living only in documentation.
>
> Reference: <https://learn.microsoft.com/azure/sentinel/overview#microsoft-sentinel-in-the-azure-portal-retirement-timeline>

## ❤️ Support this project

If this module saves you time, please consider supporting its continued development:

- ⭐ **Star** the repository on GitHub.
- 🤝 Connect on **LinkedIn**: [linkedin.com/in/microsoftexpert](https://linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee**: [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

---

## 🗺️ Where this fits in the family

```mermaid
flowchart LR
  law["terraform-azurerm-log-analytics-workspace: every connector writes into this workspace, and its RETENTION bounds how far back any detection built on the data can look"]
  onboard["terraform-azurerm-sentinel-log-analytics-workspace-onboarding: THE GATE. No connector works until Sentinel is onboarded, and DESTROYING IT OFFBOARDS SENTINEL."]
  wsid["and every connector takes log_analytics_workspace_id FROM THAT MODULE'S workspace_id OUTPUT, not from the workspace module's id - same string, but reading it through the onboarding module is what makes Terraform ORDER ONBOARDING FIRST"]
  clones["THE NINE TENANT-SCOPED CONNECTORS, all with an IDENTICAL three-argument shape: name, workspace, and an optional tenant_id. NOTHING is updatable, so every argument is force-new and the schema omits the update timeout."]
  list["azure-active-directory. azure-advanced-threat-protection. dynamics-365. microsoft-defender-advanced-threat-protection. microsoft-threat-protection. office-365-project. office-atp. office-irm. office-power-bi."]
  tenant["AND tenant_id IS A TRAP: it is optional and computed, so it defaults to the running account's tenant - and the provider states that ONLY the same tenant is allowed, because cross-tenant collection IS NOT SUPPORTED. An argument that looks like it enables multi-tenant collection and does not."]
  preview["all nine sit on a PREVIEW API version, which is worth knowing before depending on their argument surface"]
  others["THE OTHER NINE CONNECTORS ARE NOT CLONES: azure-security-center and iot take a SUBSCRIPTION id instead. microsoft-cloud-app-security and office-365 carry per-stream TOGGLES. microsoft-threat-intelligence and threat-intelligence take a LOOKBACK DATE. aws-cloud-trail and aws-s3 take an AWS ROLE ARN. threat-intelligence-taxii takes a URL, a collection and CREDENTIALS."]
  rules["AND CONNECTORS ARE THE UPSTREAM THAT DECIDES WHETHER A DETECTION CAN FIRE AT ALL"]
  ms["terraform-azurerm-sentinel-alert-rule-ms-security-incident: its product_filter takes LEGACY product names, and three of them map exactly onto connectors in this batch - Azure Advanced Threat Protection, Microsoft Defender Advanced Threat Protection, and Office 365 Advanced Threat Protection."]
  sched["terraform-azurerm-sentinel-alert-rule-scheduled and -nrt: a query against a table no connector is filling DEPLOYS CLEANLY AND NEVER FIRES"]
  anom["terraform-azurerm-sentinel-alert-rule-anomaly-built-in: emits required_data_connector, which is Microsoft's own statement of which connectors its detection needs. Cross-check it against what is actually deployed."]
  silent["SO THE FAMILY RISK IS THE SAME ONE AS THE ALERT RULES, ARRIVING FROM UPSTREAM: a perfectly configured detection with no connector behind it is SILENT, and silence is indistinguishable from the good outcome."]

  law -->|"id"| onboard
  onboard -->|"workspace_id"| wsid
  wsid -->|"log_analytics_workspace_id"| clones
  wsid -->|"log_analytics_workspace_id"| others
  clones -->|"which nine"| list
  tenant -->|"read this first"| clones
  preview -->|"stability"| clones
  clones -->|"fills tables"| rules
  others -->|"fills tables"| rules
  rules -->|"product_filter upstream"| ms
  rules -->|"query tables"| sched
  rules -->|"required_data_connector"| anom
  silent -->|"the shared failure mode"| rules

  classDef me fill:#0078D4,stroke:#004578,color:#fff;
  classDef keystone fill:#004578,stroke:#001f3f,color:#fff;
  classDef sib fill:#eef2f7,stroke:#b8c4d0,color:#1b1b1b;
  class onboard keystone;
  class clones me;
  class law,wsid,list,tenant,preview,others,rules,ms,sched,anom,silent sib;
```

## 🧬 What this module builds

```mermaid
flowchart TB
  pair["TWO CONNECTOR MODULES SHARE THIS EXACT SHAPE: microsoft-threat-intelligence and threat-intelligence. name, log_analytics_workspace_id, an optional tenant_id, and a LOOKBACK DATE. So this diagram is the same in both READMEs."]
  diff["BUT ONE FIELD DIFFERS IN A WAY THAT MATTERS MORE THAN ANY OTHER DIFFERENCE IN THIS FAMILY: on microsoft-threat-intelligence the lookback is REQUIRED, and on threat-intelligence it is OPTIONAL and DEFAULTS TO THE UNIX EPOCH."]
  trap["so threat-intelligence carries the same trap as the TAXII connector: leave the lookback unset and the first poll imports EVERYTHING the feed has ever published - a real one-off ingestion bill that arrives without warning"]
  saved["AND ITS SIBLING CANNOT MAKE THAT MISTAKE, because the provider makes the field REQUIRED there. A required argument is doing the job a warning would otherwise have to do, which is worth noticing when the two resources look otherwise identical."]
  rfc["both are validated for RFC 3339 shape with can(timeadd), because a PROVIDER schema check only fires against a literal in a resource block and does not reach through a module boundary. NOTE what is NOT true: an unparseable value does not fall back to the epoch. The provider discards the parse error and would send Go zero time, 0001-01-01, and the schema validator makes that path unreachable anyway. The epoch matters only as the OPTIONAL side default."]
  fnew["AND UNLIKE THE TAXII CONNECTOR, THE LOOKBACK HERE IS FORCE-NEW. Changing it destroys and recreates the connector, so you get a GAP in collection AND a fresh import from the new date - two costs from one edit."]
  nothing["in fact NOTHING is updatable on either resource: every argument is force-new and the schema OMITS the update timeout, so writing update into the resource's timeouts block fails at plan"]
  tenant["tenant_id is optional, computed and force-new, and the provider states that ONLY THE SAME TENANT IS ALLOWED because cross-tenant collection is not supported - so the computed default is the only workable value. Omit it."]
  ws["log_analytics_workspace_id wants the workspace's ARM RESOURCE ID, wired from the ONBOARDING module's workspace_id output so Terraform orders onboarding first. A bare GUID is rejected at plan time."]
  ti["AND THE INDICATORS THESE BRING IN ARE WHAT THE THREAT-INTELLIGENCE ALERT RULE MATCHES AGAINST. That rule supplies none of its own, so these connectors are exactly the upstream whose absence makes it a detection that CANNOT FIRE while looking perfectly healthy."]
  this["one of the two lookback-scoped threat-intelligence connector modules"]
  keystone["the azurerm_sentinel_data_connector resource for that one feed, named this"]

  pair -->|"but"| diff
  diff -->|"so"| trap
  trap -->|"whereas"| saved
  saved -->|"and"| rfc
  rfc -->|"validated"| this
  fnew -->|"in fact"| nothing
  nothing -->|"lifecycle"| this
  tenant -->|"posture"| this
  ws -->|"wiring"| this
  ti -->|"why it matters"| this
  this -->|"brings threat-intelligence indicators in"| keystone

  classDef me fill:#0078D4,stroke:#004578,color:#fff;
  classDef keystone fill:#004578,stroke:#001f3f,color:#fff;
  classDef sib fill:#eef2f7,stroke:#b8c4d0,color:#1b1b1b;
  class this me;
  class keystone keystone;
  class pair,diff,trap,saved,rfc,fnew,nothing,tenant,ws,ti sib;
```

> ℹ️ **That diagram is shared with `terraform-azurerm-sentinel-data-connector-microsoft-threat-intelligence`**, deliberately: within this pair the schema, the
> lifecycle and the failure modes are identical. What differs is which data arrives — and, for the
> lookback pair, one field's required-ness, which example 3 is about.

**Resource inventory**

| Resource | Count | Notes |
|---|---|---|
| `azurerm_sentinel_data_connector_threat_intelligence.this` | 1 | The keystone. Four arguments, none updatable. |
| `timeouts` block | 0..1 | **Create, read and delete only** — there is no update operation. |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| `hashicorp/azurerm` | `~> 4.0` |
| Azure resource provider | **`Microsoft.SecurityInsights`** on a Log Analytics workspace — **a preview API version** |
| Provider block | **None in this module.** The caller configures `provider "azurerm"`, including the mandatory `features {}` block, and supplies authentication. |

**Schema notes that bite** — confirmed against the live provider schema and its documentation:

- 🔴 **`lookback_date` is OPTIONAL and defaults to `1970-01-01T00:00:00Z`.** Its pair sibling requires
  the equivalent field, so this trap exists here and not there.
- ⚠️ **And it is force-new**, unlike the TAXII connector's `lookback_date`, which updates in place.
- **`tenant_id` is optional, computed and force-new**, and restricted to the running account's tenant.
- **The argument is plain `lookback_date`** — shorter than the sibling's
  `microsoft_emerging_threat_feed_lookback_date`, and not interchangeable with it.
- 🔴 **Every argument is force-new**, and the schema omits the `update` timeout — so every change is a
  destroy-and-recreate, which for a connector is a **gap in collection**.
- ⚠️ **An `update` key passed to this module's `timeouts` variable is silently discarded**, not rejected.
- **The Resource ID ends `/dataConnectors/<name>`** under the workspace.
- **No `tags`.** Tag the workspace.
- **`lifecycle` is not valid inside a `module` block**, so a caller cannot add `prevent_destroy`.

## 🔑 Required Azure RBAC Roles / Permissions

| Operation | Role | Scope |
|---|---|---|
| Creating or deleting a data connector | **Microsoft Sentinel Contributor** | the resource group containing the Log Analytics workspace, or the workspace |
| Reading connectors | **Microsoft Sentinel Reader** | the same scope |

`Contributor` or `Owner` at the same scope also work, and are broader than needed.

> ℹ️ No product-side licence or tenant setting is documented for this connector. What it does need is
> something *uploading* indicators — see example 2.

## Azure Prerequisites

- The Log Analytics workspace **already onboarded to Microsoft Sentinel** — wire
  `log_analytics_workspace_id` from that module's `workspace_id` output so Terraform orders the two
  correctly.
- **Something that actually uploads indicators.** This connector enables the path; it does not populate
  it. Without an upload integration or manually-created indicators there is nothing to match against.
- **A deliberate `lookback_date`.** The default reaches back to 1970.
- **Retention long enough to be useful.** Sentinel has no storage of its own, so the workspace's
  retention bounds what any detection on this data can look back at.

## 📁 Module Structure

```
terraform-azurerm-sentinel-data-connector-threat-intelligence/
├── providers.tf   # required_version + the pinned azurerm provider. No provider block.
├── variables.tf   # name, log_analytics_workspace_id, lookback_date, tenant_id,
#                  # timeouts
├── main.tf        # the keystone, one resource
├── outputs.tf     # id first, then the distinctive facts, then the constant posture flags
├── README.md      # this document
├── SCOPE.md       # the cross-module contract
├── DEPRECATED.md  # the retirement dates, what still works, and the migration sequence
├── LICENSE        # MIT
└── .gitignore
```

## ⚙️ Quick Start

```hcl
provider "azurerm" {
  features {}
}

module "dc_ti" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-sentinel-data-connector-threat-intelligence.git?ref=v1.0.0"

  name = "threat-intelligence"

  # ⚠️ From the ONBOARDING module, not the workspace module. See example 1.
  log_analytics_workspace_id = module.sentinel.workspace_id

  # 🔴 SET THIS. The default is 1970-01-01T00:00:00Z — see example 3.
  lookback_date = "2026-06-01T00:00:00Z"

  # tenant_id deliberately omitted — only the running account's tenant is supported.
}
```

> ℹ️ The caller configures the provider, its authentication, and the mandatory `features {}` block. This module declares none of them.

> ⚠️ Read example 3 before your first apply — the lookback default reaches back to the epoch, and it is force-new so it is expensive to correct.

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| `name` | `string` | caller — an ARM name, force-new |
| `log_analytics_workspace_id` | `string` | the Sentinel onboarding module → **`workspace_id`** |
| `lookback_date` | `string` | caller — **set it**; the default is the epoch |
| `tenant_id` | `string` | **omit it** |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | The connector's Resource ID. | review, imports |
| `name` | The ARM name. Force-new. | review |
| `log_analytics_workspace_id` | The workspace it writes into. Force-new. | review |
| `lookback_date` | How far back the first sync reached. Force-new. | **cost review** |
| `pulled_entire_history` | Derived — whether the epoch default was left in place. | **cost review** |
| `tenant_id` | Computed when omitted. | review |
| `collects` | A constant naming what arrives. | **coverage review** |
| `is_upstream_of_detections` | Always `true`. | **dependency review** |

> No credential is accepted and none is emitted.

## 📚 Example Library

<details><summary><strong>1 · ⚠️ Wire the workspace from the onboarding module</strong></summary>

```hcl
# ✅ This creates the dependency edge.
log_analytics_workspace_id = module.sentinel.workspace_id
```

```hcl
# ⚠️ Identical string. No dependency on onboarding.
log_analytics_workspace_id = module.law.id
```

> 💡 **Both carry the same value**, so both work once Sentinel is onboarded. The difference is
ordering: reading it through the onboarding module makes Terraform onboard Sentinel *before* creating this
connector, and a connector created against a workspace that is not yet a Sentinel workspace fails at
apply.

> ⚠️ And note what the field is not:

```hcl
# ❌ Rejected at plan time.
log_analytics_workspace_id = azurerm_log_analytics_workspace.example.workspace_id
```

> 🔴 `azurerm_log_analytics_workspace` exports **both** an `id` and an attribute literally named
`workspace_id`. This argument wants the ARM Resource ID; the similarly-named attribute is the customer
GUID.
</details>

<details><summary><strong>2 · 🔌 What this connector actually brings in</strong></summary>

```text
Enables:  the platform THREAT-INTELLIGENCE path for this workspace,
          so uploaded indicators land where detections can match them
```

> ⚠️ **This connector enables a path; it does not populate it.** Indicators reach the workspace through
an upload integration, or by being created directly as threat-intelligence indicators — both separate
things. Without one of those, this connector is correct and there is nothing to match against.

> 💡 **Which distinguishes it from its pair sibling.** That one brings Microsoft's own emerging-threat
feed — actual indicators, from Microsoft. This one opens the door for whatever *you* upload.

> ℹ️ **And from the TAXII connector**, which actively polls a named third-party server. All three feed the
same alert rule and are complementary rather than alternatives.

> ⚠️ So the coverage question for this module is not "is it connected?" but "what is uploading?" — and
that has no Terraform answer here.
</details>

<details><summary><strong>3 · 🔴 The lookback defaults to the epoch — and its sibling cannot make that mistake</strong></summary>

```text
THIS module:                                   OPTIONAL, defaults to 1970-01-01T00:00:00Z
  lookback_date

Its pair sibling (microsoft-threat-intelligence):   REQUIRED, no default
  microsoft_emerging_threat_feed_lookback_date
```

> 🔴 **Leave it unset and the first sync reaches back to 1970**, importing everything available — a
substantial one-off ingestion event that arrives without warning, because nothing about the configuration
looks unusual.

> ✅ **Its pair sibling cannot do this**, because the provider makes the equivalent field required. Two
structurally identical resources, and the only difference is the one that protects you — which is the
clearest illustration in this family of what a required argument is worth.

> 💡 **So set it.** Something recent is the usual choice:

```hcl
lookback_date = "2026-06-01T00:00:00Z"
```

> ⚠️ **Validated for RFC 3339 shape — and here is what that check actually buys.** The provider applies
its own RFC 3339 validator, but a provider schema check fires only against a literal in a resource block and
does not reach through a module boundary, so this module's own condition is the only offline check a caller
gets. It is *not* true that an unparseable value falls back to the epoch: the provider discards the parse
error and the value that would survive is Go's zero time, `0001-01-01T00:00:00Z`, and the schema validator
makes that path unreachable anyway. **The epoch arrives from omitting the argument, not from mistyping it**,
and `pulled_entire_history` is emitted so the state review can see which way it went:

```hcl
output "check" { value = module.dc_ti.pulled_entire_history } # expect false
```

> 🔴 **And because the field is force-new, correcting it later is expensive** — a gap in collection plus a
fresh import from the new date (example 4). Get it right the first time.
</details>

<details><summary><strong>4 · ⚠️ The lookback is FORCE-NEW here — unlike on the TAXII connector</strong></summary>

```text
This module:            lookback_date  FORCE-NEW
The TAXII connector:    lookback_date                 UPDATES IN PLACE
```

> ⚠️ **So changing the lookback costs twice.** It destroys and recreates the connector, which is a **gap
in collection** (example 8) — and then the fresh connector imports from the new date, which is a second
ingestion event.

> 💡 Which makes the lookback a decision to get right before the first apply rather than one to tune
afterwards. Compare the TAXII connector, where the same field is an ordinary in-place edit.

> ℹ️ **Validated for RFC 3339 shape** using the `can(timeadd(..., "0s"))` technique this suite uses for
timestamp inputs:

```text
Error: Invalid value for variable

  lookback_date must be a valid RFC 3339 timestamp, for
  example 2026-06-01T00:00:00Z.
```

> ⚠️ `01/06/2026` is the mistake this catches. A date in almost any other format is rejected at plan
rather than producing whatever the service makes of it.
</details>

<details><summary><strong>5 · ⚠️ `tenant_id` looks like a cross-tenant switch and is not</strong></summary>

```hcl
# ✅ Recommended: omit it.
# tenant_id = ...
```

> ⚠️ **The provider states the restriction plainly:** only the same tenant as the running account is
allowed, because cross-tenant collection is not supported yet. The field is optional and computed, so
**omitting it resolves to that same tenant** — the only value that can work.

> 💡 **So omitting it is strictly better than setting it.** An explicit value adds a way to be wrong
without adding a capability, and because the field is force-new, correcting a wrong one is a gap in
collection.

> ℹ️ **The restriction is documented, not enforced.** This module cannot see which tenant the running
account belongs to, so a validation would either be wrong or reject legal input. The GUID *shape* is
checked and the restriction is stated.

> 💡 The same field, with the same non-capability, appears on nine other connectors in this family — it
is the family's most consistent trap.
</details>

<details><summary><strong>6 · 🔗 This is the threat-intelligence alert rule's missing upstream</strong></summary>

```text
THIS CONNECTOR                      the threat-intelligence ALERT RULE
   brings indicators in       ->       matches log data against them
                                       and supplies NONE of its own
```

> 🔴 **The `sentinel-alert-rule-threat-intelligence` module cannot fire without a feed like this one.**
With no indicator source it is a detection that cannot produce anything, and nothing about it looks wrong —
every field set, `is_active` true, and nothing to match against.

> ⚠️ **And the silence is indistinguishable from the good outcome.** "No indicator matches" is what you
hope to see, so a rule with an empty indicator set looks exactly like a healthy quiet period.

> 💡 So the check after the first apply is upstream: are indicators arriving? The Sentinel
threat-intelligence blade answers it; Terraform cannot.

> ℹ️ **Three modules in this suite can feed that rule** — this one, its pair sibling, and the TAXII
connector for third-party feeds. They are complementary rather than alternatives: this one opens the platform upload path, its sibling brings Microsoft's own feed, and
> TAXII polls third-party servers. Running all three is normal.
</details>

<details><summary><strong>7 · ⚠️ A preview API version</strong></summary>

```text
This resource's ARM API version is a PREVIEW version.
```

> ⚠️ **Worth knowing before depending on the argument surface.** Preview API versions can change
behaviour between provider releases in ways a stable version would not, and this family has already seen
that churn: the Fusion alert rule's `name` argument is deprecated and removed in provider v5.0.

> 💡 **Note that the TAXII connector is documented against a stable API version as well**, making it the
exception among the eighteen. If you are choosing where to invest first, that is a small point in its
favour.

> ℹ️ This library pins `azurerm ~> 4.0` precisely so that a provider upgrade is a deliberate, per-module
decision rather than something that happens on a `terraform init`.
</details>


<details><summary><strong>8 · 🔴 Nothing is updatable — and that means gaps</strong></summary>

```text
Force-new: name  log_analytics_workspace_id  lookback_date  tenant_id
Updatable: nothing
```

```hcl
timeouts = { create = "30m", read = "5m", delete = "30m" } # ✅
```

> 🔴 **Every change to this connector is a destroy-and-recreate**, and for a connector that is not a
metadata edit — it is a **gap in collection**. Whatever would have been ingested between the destroy and
the create is simply absent from the workspace, and **no detection built on the table will report the
hole.**

> ⚠️ So a rename — the most innocuous-looking change imaginable — costs data. Settle `name` before the
first apply.

> ℹ️ **Writing `update` into the resource's own timeouts block fails at plan**, because the provider's
schema omits it. But note the asymmetry:

```hcl
timeouts = { create = "30m", update = "30m" } # ⚠️ the `update` key is SILENTLY DISCARDED
```

> ⚠️ **Terraform's object-type conversion drops attributes this variable's type does not declare**, so a
four-field timeouts block copied from a sibling module applies three fields and warns about nothing. It is
the one place in this module where a wrong input produces no error at all.

> 💡 A caller cannot add `prevent_destroy` (`lifecycle` is not valid inside a `module` block). A
`CanNotDelete` lock at the workspace scope is the available control.
</details>

<details><summary><strong>9 · What a review should assert</strong></summary>

```hcl
output "dc_ti_review" {
  value = {
    id       = module.dc_ti.id
    collects = module.dc_ti.collects       # what arrives
    upstream = module.dc_ti.is_upstream_of_detections # always true
    lookback = module.dc_ti.lookback_date
    whole    = module.dc_ti.pulled_entire_history # expect false
    tenant   = module.dc_ti.tenant_id
  }
}
```

> 🔒 **`collects` is the line that makes a coverage review possible.** A Resource ID and an ARM name say
nothing about the data; this output names it, so a list of connectors reads as a list of what you can
detect on.

> 🔴 **`whole` is the assertion worth encoding.** `true` means the epoch default was left in place and
everything available was imported — occasionally intended, usually an oversight, and invisible everywhere
else. Note its pair sibling needs no such flag, because there the field is required.

> ℹ️ `upstream` is a constant. It is in the outputs so that "what goes quiet if we remove this?" has an
answer in the state review rather than only in this document.
</details>

<details><summary><strong>10 · Importing a connector that already exists</strong></summary>

```bash
terraform import 'module.dc_ti.azurerm_sentinel_data_connector_threat_intelligence.this' \
  "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-sentinel/providers/Microsoft.OperationalInsights/workspaces/law-sentinel-prod/providers/Microsoft.SecurityInsights/dataConnectors/threat-intelligence"
```

> 💡 **Importing is usually the right move.** Connectors are normally enabled from the Sentinel
data-connectors gallery, and since every argument is force-new, creating a duplicate in Terraform rather
than adopting the existing one means deleting and recreating — a gap in collection.

> ⚠️ **Match `name` exactly.** It is the last segment of the Resource ID, it is force-new, and a mismatch
proposes a replacement rather than an error.

> ⚠️ **Restate the lookback date to match** before the first plan. It is force-new, so a mismatch
> proposes a replacement — a gap in collection plus a fresh import (example 4). And an unstated value
> defaults to the epoch, so omitting it is not neutral here.

> ℹ️ **Leave `tenant_id` unset.** It is computed, so an omitted argument matches the imported value.


> 💡 Import, confirm an **empty** plan, and only then change anything.
</details>

<details><summary><strong>11 · What a destroy actually removes</strong></summary>

```text
terraform destroy on this module:
  removes the connector    ->  collection STOPS
                           ->  the workspace, its tables and existing data SURVIVE
                           ->  every rule built on this data stays valid and goes SILENT
```

> ℹ️ **Existing data is not deleted.** The workspace keeps whatever was already ingested, subject to
retention — so a destroy is not data loss, it is the end of new data.

> 🔴 **But the detections do not fail; they go quiet.** Nothing in Azure raises an alert for "a table
stopped filling", and a rule with no results looks exactly like a rule with nothing to report.

> ⚠️ **And re-creating the connector does not backfill.** The gap between destroy and create is
permanent.

> 💡 So the order for a deliberate removal is: decide what detections depend on this data, say so out
loud, then remove the connector. If the intent is only "stop managing this with Terraform", the operation
you want is `terraform state rm`, which leaves collection running.
</details>

<details><summary><strong>12 · 🏗️ End-to-end composition</strong></summary>

```hcl
provider "azurerm" {
  features {}
}

module "rg" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-resource-group.git?ref=v1.0.0"

  name     = "rg-sentinel-prod"
  location = "eastus"
}

module "law" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-log-analytics-workspace.git?ref=v1.0.0"

  name                = "law-sentinel-prod"
  resource_group_name = module.rg.name
  location            = module.rg.location
  sku                 = "PerGB2018"
  retention_in_days   = 90
}

# ── The gate ───────────────────────────────────────────────────
module "sentinel" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-sentinel-log-analytics-workspace-onboarding.git?ref=v1.0.0"

  workspace_id = module.law.id
}

# ── THE CONNECTOR: opens the platform upload path (example 2) ────────────
module "dc_ti" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-sentinel-data-connector-threat-intelligence.git?ref=v1.0.0"

  name                       = "threat-intelligence"
  log_analytics_workspace_id = module.sentinel.workspace_id

  # SET, not defaulted — the default reaches back to 1970 (example 3). Force-new (example 4).
  lookback_date = "2026-06-01T00:00:00Z"

  # tenant_id omitted (example 5).
}

# ── Microsoft's own feed alongside it — complementary, not an alternative ────
module "dc_ms_ti" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-sentinel-data-connector-microsoft-threat-intelligence.git?ref=v1.0.0"

  name                       = "microsoft-threat-intelligence"
  log_analytics_workspace_id = module.sentinel.workspace_id

  # REQUIRED there, which is why that module needs no epoch-default flag (example 3).
  microsoft_emerging_threat_feed_lookback_date = "2026-06-01T00:00:00Z"
}

# ── The rule that matches against whatever indicators arrive ─────────────
module "rule_ti_matching" {
  source = "git::https://github.com/microsoftexpert/terraform-azurerm-sentinel-alert-rule-threat-intelligence.git?ref=v1.0.0"

  name                       = "ti-map-ip-to-signin"
  log_analytics_workspace_id = module.sentinel.workspace_id
  alert_rule_template_guid   = var.ti_template_guid

  # Orders creation only — it cannot make indicators exist (example 6).
  depends_on = [module.dc_ti, module.dc_ms_ti]
}

resource "azurerm_management_lock" "sentinel" {
  name       = "sentinel-no-delete"
  scope      = module.law.id
  lock_level = "CanNotDelete"
  notes      = "Deleting connectors leaves gaps in collection that nothing reports"
}

output "collection_posture" {
  value = {
    collects = module.dc_ti.collects
    lookback = module.dc_ti.lookback_date
    whole    = module.dc_ti.pulled_entire_history # expect false

    # Active, which is necessary and NOT sufficient — it needs indicators.
    rule_active = module.rule_ti_matching.is_active
  }
}
```

> 🔒 What the composition gets right: a deliberate lookback rather than the epoch default, both indicator sources declared because they are complementary, `tenant_id` omitted, and the alert rule depending on both with the limits of `depends_on` documented.

> ⚠️ What no plan will tell you: whether anything is actually uploading indicators to the platform path this connector opens, or whether any have arrived.

> 💡 `whole` is the line that saves money. And remember this connector opens a path rather than filling it — the coverage question is what uploads.
</details>

## 📥 Inputs

| Input | Type | Default | Notes |
|---|---|---|---|
| `name` | `string` | — | **Required.** Force-new. ⚠️ A rename costs data. |
| `log_analytics_workspace_id` | `string` | — | **Required.** Force-new. Shape-validated; **from the onboarding module**. |
| `lookback_date` | `string` | `null` → **epoch** | 🔴 **Set it.** RFC 3339, validated. Force-new. |
| `tenant_id` | `string` | `null` | Force-new, computed. ⚠️ **Omit it.** |
| `timeouts` | `object(...)` | `null` | **Create, read, delete only** — there is no update operation. |

There is **no `tags` variable** — the provider exposes none on Sentinel data connectors.

<details><summary><strong>Full schemas</strong></summary>

```hcl
# See variables.tf — the distinctive checks are quoted in the examples above.
```
</details>

## 🧾 Outputs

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

> 🔒 No credential is accepted and none is emitted.

## 🧠 Architecture Notes

- **The epoch default is treated as the module's headline cost**, and its sibling's required field is used
  to make the point concrete: two structurally identical resources where the only difference is the one that
  prevents an expensive mistake. That comparison is more useful than a warning on its own.

- **`pulled_entire_history` is emitted here and deliberately not on the sibling.** A derived flag earns its
  place when it can be `true`; on a resource where the provider forbids the epoch, the same flag would
  always read `false` and imply a risk that does not exist.

- **The RFC 3339 check is mirrored from the provider because a provider check does not cross a module
  boundary.** The schema applies its own RFC 3339 validator, but that fires only against a literal in a
  resource block; called as a module, this variable's condition is the only offline check there is. It is
  *not* mirrored because a bad value "falls back to the epoch" — the provider discards the parse error and
  would send Go's zero time, `0001-01-01T00:00:00Z`, and the schema validator makes that unreachable. The
  epoch comes from **omitting** the argument.

- **The "opens a path rather than filling it" distinction leads the data example.** This connector's
  coverage question is not "is it connected?" but "what is uploading?", which is unusual enough among the
  eighteen to be worth stating before anything else.

- **The force-new lookback is contrasted with the TAXII connector's updatable one**, because the same
  conceptual field has different lifecycles across the family and only one of them makes a correction
  cheap.

- **`collects` is emitted as a constant string, which is unusual and earns its place.** A connector's
  Resource ID and ARM name say nothing about the data, and "what can we detect on?" is the question a
  coverage review actually asks.

- **`is_upstream_of_detections` is a constant `true` for the fact it makes visible**, not for the value.
  Destroying a connector breaks no rule's configuration and makes every rule built on its data permanently
  silent — an asymmetry the provider models nowhere.

- **`depends_on` is explicitly *not* recommended for the connector-to-rule relationship.** Creation order
  is not the problem: a rule created before its data simply finds nothing until data arrives.

- **The pair shares one shape diagram and one generated skeleton deliberately.** Within the pair the
  schema, lifecycle and failure modes are identical; inventing distinctions a reader would then have to
  check is worse than saying plainly that they are the same.

## 🧱 Design Principles

| Concern | Secure default (empty call) | Opt-out (caller must type it) |
|---|---|---|
| Unbounded first import | the epoch default documented in five places; `pulled_entire_history` emitted | leave it defaulted, knowingly |
| Unparseable timestamps | RFC 3339 validated, mirroring a provider check that does not cross a module boundary | — |
| Illusory capability | `tenant_id` recommended omitted | state it, knowingly |
| Silent collection gaps | the no-update-path consequence documented in four sections | — |
| Silently-dropped inputs | the `timeouts` `update`-key discard documented | — |
| Invisible coverage | `collects` emitted so a connector list reads as a capability list | — |
| Invisible dependencies | `is_upstream_of_detections` emitted | — |
| Wrong-value pastes | the workspace's GUID attribute rejected at plan | — |
| Destroy protection | a workspace-scope `CanNotDelete` lock recommended | destroy anyway, knowingly |
| Secrets | none accepted, none emitted | — |

- Before the first apply: set `lookback_date`. The default reaches back to 1970, and the field is force-new.
- Before relying on this connector: confirm something is actually uploading indicators.
- Before setting `tenant_id`: it cannot vary, so omitting it is strictly better.
- After the first apply: check indicators are arriving — the alert rule cannot tell you.

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the source to a tag — `?ref=v1.0.0` — never a branch.
- Plan-only from here. A human applies from CI.
- 🔴 **Any change is a destroy-and-recreate, and therefore a gap in collection.** Read plans carefully.
- ⚠️ **A destroy stops collection and leaves every dependent rule valid and silent.** Existing data survives.
- 🔴 **The lookback defaults to the epoch and is force-new** — set it before the first apply, because correcting it costs a gap plus a fresh import.
- ℹ️ **Prefer `terraform import`** over creating a connector that already exists in the portal.
- ℹ️ To stop managing without stopping collection, use `terraform state rm`.
- ℹ️ After the first apply, **confirm data is arriving** in the Sentinel data-connectors blade.

## 🧪 Testing

`terraform validate` and `terraform fmt -check` are the offline gate. They confirm:

- `log_analytics_workspace_id` is a `Microsoft.OperationalInsights/workspaces` ARM Resource ID — a bare GUID is rejected;
- `name` is non-empty;
- `lookback_date`, when set, is a valid RFC 3339 timestamp;
- `tenant_id`, when set, is a GUID;
- the `timeouts` variable's object type declares only `create`, `read` and `delete`;
- no output is sensitive, because nothing sensitive is accepted;
- the module declares no `provider` block.

> 💡 These were proved by evaluating the conditions in `terraform console` inside the module —
which **does** fire root-module variable validations, unlike `terraform validate` on a calling
configuration. A bare GUID in the workspace field and a `01/06/2026` lookback both fail; a set lookback
leaves `pulled_entire_history` reading `false`.

What only `plan` and `apply` exercise:

- whether the workspace exists and is onboarded to Sentinel;
- whether the identity holds Microsoft Sentinel Contributor.

What **no** Terraform command checks at any stage:

- 🔴 **whether anything is uploading indicators** to the path this connector opens;
- **whether any indicators have arrived**, and therefore whether the threat-intelligence alert rule can fire;
- **how much data the first sync will import** for a given lookback date.

## 💬 Example Output

```text
Outputs:

collects                   = "threat-intelligence indicators uploaded to the platform"
id                         = "/subscriptions/00000000-.../dataConnectors/threat-intelligence"
is_upstream_of_detections  = true
lookback_date              = "2026-06-01T00:00:00Z"
log_analytics_workspace_id = "/subscriptions/00000000-.../workspaces/law-sentinel-prod"
name                       = "threat-intelligence"
pulled_entire_history      = false
tenant_id                  = "00000000-0000-0000-0000-000000000000"
```

> ✅ **`pulled_entire_history = false`** — the lookback was set deliberately rather than left at the epoch
(example 3). This is the line that saves money.

> ℹ️ **Its pair sibling emits no such flag**, because there the field is required and the epoch cannot
happen.

> ⚠️ None of this tells you anything is uploading indicators (example 2).

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Plan rejects `log_analytics_workspace_id` | The workspace's `workspace_id` GUID attribute was passed. | Use the onboarding module's `workspace_id` (example 1). |
| A first apply fails saying the workspace is not onboarded | Nothing ordered onboarding first. | Wire from the onboarding module (example 1). |
| Plan rejects `lookback_date` | Not RFC 3339 — `01/06/2026` is the usual mistake. | Use `2026-06-01T00:00:00Z` (example 3). |
| An enormous ingestion event after the first apply | The epoch default. | Set `lookback_date`; check `pulled_entire_history` (example 3). |
| A lookback change proposed a replacement | It is force-new here, unlike on TAXII. | Expected — gap plus fresh import (example 4). |
| `Unsupported argument: microsoft_emerging_threat_feed_lookback_date` | The sibling module's field name was used. | Here it is plain `lookback_date` (example 3). |
| No indicators appear | This connector opens a path; something must upload. | Check what is uploading (example 2). |
| The threat-intelligence alert rule never fires | It has no indicators to match. | This connector is one of its upstreams (example 6). |
| A small edit shows a destroy and recreate | Every argument is force-new. | Expected — and it costs data (example 8). |
| An `update` timeout was ignored without error | The variable's object type silently discards it. | Use create/read/delete only (example 8). |
| The connector exists and no data arrives | See the prerequisites — most causes are outside this module. | Check the Sentinel data-connectors blade. |
| Detections built on this data never fire | The connector may be absent or not yet collecting. | Check here first, not the rule (example 9). |
| A duplicate connector was created instead of adopted | `name` is force-new, so a mismatch replaces. | Import the existing one (example 10). |
| Wanted `prevent_destroy` | `lifecycle` is not valid inside a `module` block. | Use a workspace-scope lock (example 8). |
| Wanted to tag this resource | The provider exposes no tags. | Tag the workspace. |

## 🔗 Related Docs

- [`azurerm_sentinel_data_connector_threat_intelligence`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/sentinel_data_connector_threat_intelligence) — provider documentation.
- [Microsoft Sentinel data connectors](https://learn.microsoft.com/azure/sentinel/connect-data-sources) — what connectors do, and the gallery this one appears in.
- [Threat intelligence platforms data connector](https://learn.microsoft.com/azure/sentinel/connect-threat-intelligence-tip) — the upload path this connector opens.
- [Microsoft Sentinel roles and permissions](https://learn.microsoft.com/azure/sentinel/roles) — the RBAC table above.
- Sibling modules: `terraform-azurerm-sentinel-log-analytics-workspace-onboarding`, its pair sibling `terraform-azurerm-sentinel-data-connector-microsoft-threat-intelligence`, the nine tenant-scoped connector clones, and the five substantive connectors (`...-aws-cloud-trail`, `...-aws-s3`, `...-threat-intelligence-taxii`, `...-microsoft-cloud-app-security`, `...-office-365`).
- [Understand threat intelligence in Microsoft Sentinel](https://learn.microsoft.com/azure/sentinel/understand-threat-intelligence) — Microsoft's statement that this connector is limited to indicators and is being deprecated.
- This module's [`DEPRECATED.md`](./DEPRECATED.md) — the retirement dates and the migration sequence.
- This module's [`SCOPE.md`](./SCOPE.md).

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
