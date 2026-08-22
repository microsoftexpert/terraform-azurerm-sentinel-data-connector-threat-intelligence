variable "name" {
  type        = string
  description = <<-EOT
    The name of the data connector in ARM. Required and force-new.

    A rename is a destroy-and-recreate, and for a connector that means a gap in collection rather
    than a metadata edit. Settle it before the first apply.

    THE IMPORTER CHECKS THE CONNECTOR KIND, WHICH IS UNUSUAL AND WORTH RELYING ON. Every data
    connector in this family shares one ID shape — `.../dataConnectors/<name>` — and nothing in that ID
    says which kind of connector it is, so an ID alone cannot tell you whether it belongs to this module
    or to one of its seventeen siblings. The provider closes that gap: the importer is bound to this
    connector's own kind and asserts it before adopting the resource, so importing the wrong kind is
    refused rather than silently adopted into a module that would then plan a permanent diff.

    A rename is force-new like every other argument here, and on a connector that is not a metadata
    edit: the old connector is deleted before the new one is created, collection stops for the length of
    the apply, and on this connector the recreate also re-runs the initial import from the lookback date.
  EOT

  validation {
    condition     = length(var.name) > 0
    error_message = "name must not be empty. That is the whole of the provider's check on this field - it applies StringIsNotEmpty and nothing else, so there is no pattern, no length bound and no character restriction to mirror. This condition deliberately does NOT trim before measuring, so it accepts exactly what the provider accepts: a whitespace-only name is refused by ARM, not by this module. A module in sunset must not refuse anything the provider allows, because a failed validation blocks terraform destroy as well as apply."
  }

  validation {
    condition     = !startswith(lower(trimspace(var.name)), "/subscriptions/")
    error_message = "name is the connector's short ARM name, not a Resource ID. A value beginning with \"/subscriptions/\" is the whole connector ID; pass only its last segment. The provider would accept it - StringIsNotEmpty is satisfied by any non-empty string - and you would end up with a connector whose name is a Resource ID."
  }
}

variable "log_analytics_workspace_id" {
  type        = string
  description = <<-EOT
    The Log Analytics workspace this connector writes into. Required and force-new.

    Wire this from the Sentinel onboarding module's `workspace_id` output rather than from the
    workspace module's `id`. Both carry the same value, but reading it through the onboarding module
    makes Terraform order onboarding before this connector — and a connector created against a
    workspace that has not been onboarded fails at apply.

    It takes the workspace's ARM Resource ID. Note that `azurerm_log_analytics_workspace` also exports
    an attribute literally named `workspace_id`, which is the customer/GUID identifier and is not what
    belongs here — a bare GUID is rejected at plan time.
  EOT

  validation {
    condition = can(regex(
      "(?i)^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft[.]OperationalInsights/workspaces/[^/]+$",
    var.log_analytics_workspace_id))
    error_message = "log_analytics_workspace_id must be a complete Log Analytics workspace Resource ID, e.g. \"/subscriptions/<sub>/resourceGroups/<rg>/providers/Microsoft.OperationalInsights/workspaces/<name>\". The check is anchored at BOTH ends: the connector's own ID extends this path with /providers/Microsoft.SecurityInsights/dataConnectors/<name> and must not be accepted here. Prefer the Sentinel onboarding module's `workspace_id` output; a bare GUID is the workspace's customer ID and is a different thing entirely."
  }
}

variable "lookback_date" {
  type        = string
  default     = null
  description = <<-EOT
    How far back the first sync reaches, as an RFC 3339 timestamp. Leave unset for the provider's
    default of `1970-01-01T00:00:00Z`.

    READ THAT DEFAULT AGAIN. Unset means the first sync reaches back to 1970 and imports
    everything available — a substantial one-off ingestion event that arrives without warning, because
    nothing about the configuration looks unusual.

    This module's pair sibling cannot make that mistake, because there the equivalent field is
    REQUIRED. Two structurally identical resources, and the only difference is the one that protects
    you — which is worth knowing if you maintain both.

    And it is force-new, unlike the TAXII connector's `lookback_date`, which updates in place. So
    correcting this later costs a gap in collection AND a fresh import from the new date.

    Validated for RFC 3339 shape — and read what that check does and does not do, because an
    earlier version of this description got it wrong in two ways at once.

    The provider applies its own RFC 3339 validator to this field, so an unparseable literal written
    directly into a resource block is refused at `terraform validate`, before any Azure call. That
    provider check does NOT reach through a module boundary: called as a module, the validation below is
    the only offline check a caller gets, which is the whole reason it is mirrored here.

    WHAT IS NOT TRUE: an unparseable value does not "fall back to the epoch", and nothing about it is
    the service's doing. The provider's create function parses this string with Go's RFC 3339 parse and
    DISCARDS the error, so on a parse failure the value it would send is Go's ZERO time,
    `0001-01-01T00:00:00Z` — which is neither the Unix epoch nor this field's default. And the schema
    validator above makes that path unreachable from a configuration anyway. The epoch is relevant here
    for exactly one reason: it is the schema DEFAULT, applied when the argument is omitted.

    Set it. Something recent is the usual choice.
  EOT

  validation {
    condition     = var.lookback_date == null ? true : can(timeadd(var.lookback_date, "0s"))
    error_message = "lookback_date must be a valid RFC 3339 timestamp, for example 2026-06-01T00:00:00Z. The provider applies the same RFC 3339 check, but a provider schema check only fires against a literal in a resource block - through a module boundary this condition is the only offline check there is. Note that it is OMITTING the argument, not mistyping it, that selects 1970-01-01T00:00:00Z and imports everything available."
  }
}

variable "tenant_id" {
  type        = string
  default     = null
  description = <<-EOT
    The tenant this connector collects from. Optional, computed, and force-new — and this module
    recommends omitting it.

    It looks like a cross-tenant switch and is not: the provider states that only the same tenant
    as the running account is allowed, because cross-tenant collection is not supported yet. The
    computed default resolves to that same tenant, which is the only value that can work.

    So omitting it is strictly better than setting it — an explicit value adds a way to be wrong
    without adding a capability, and because the field is force-new, correcting a wrong one is a gap in
    collection.
  EOT

  validation {
    condition     = var.tenant_id == null || can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", coalesce(var.tenant_id, "x")))
    error_message = "tenant_id must be a GUID when set. Omit the argument entirely to use the running account's tenant, which is the only tenant this connector can collect from."
  }
}

variable "timeouts" {
  type = object({
    create = optional(string)
    read   = optional(string)
    delete = optional(string)
  })
  default     = null
  description = <<-EOT
    Operation timeouts.

    There is no `update` timeout, because there is no update operation: every argument is
    force-new, and the provider's schema omits the field — writing `update` into the resource's own
    timeouts block fails at `terraform validate`.

    But note what happens if you pass one HERE. This variable's object type declares only three
    attributes, and Terraform's object conversion SILENTLY DISCARDS an `update` key rather than
    rejecting it. So a timeouts block copied from a sibling module that does have four fields applies
    three of them and says nothing about the fourth.
  EOT

  validation {
    condition = var.timeouts == null || alltrue([
      for d in [
        try(var.timeouts.create, null),
        try(var.timeouts.read, null),
        try(var.timeouts.delete, null),
      ] : d == null || can(regex("^(0|([0-9]+([.][0-9]+)?[a-z]+)+)$", d))
    ])
    error_message = "Each timeout must be an unsigned Go duration string built from number+unit pairs using the ASCII units ns, us, ms, s, m or h - for example \"30m\", \"90s\" or \"1h30m\". A bare \"0\" is also accepted, because Go accepts it without a unit. A bare non-zero number (\"30\") or a spelled-out unit (\"30 minutes\") is not a duration."
  }
}

# There is no `tags` variable. The provider exposes none on Sentinel data connectors — tag the
# Log Analytics workspace instead.
