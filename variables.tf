variable "lag" {
 description = <<-EOT
 Full argument set for a single f5os_lag resource — a Link Aggregation Group (LAG)
 interface on a VELOS chassis partition or an rSeries appliance. Fields map 1:1 onto
 the f5os_lag provider resource's real (flat) argument set:

 {
 name = string # required — LAG interface name
 lag_type = optional(string, "LACP") # "LACP" or "STATIC"; provider default is
 # "LACP" when omitted. Changing this value
 # after creation forces recreation of the
 # resource (provider-documented force-new).
 members = optional(set(string), []) # physical interface names bundled into this
 # LAG, e.g. "1.0" (rSeries) or "1/1.0" (VELOS
 # partition blade/port format). These
 # interfaces are owned by the sibling
 # terraform-f5os-interface module and referenced
 # here by name only. The provider requires
 # each member to already exist on the platform
 # and to carry no VLANs of its own — this is a
 # device-side check, not enforceable at
 # terraform validate time.
 mode = optional(string) # LACP mode (e.g. "ACTIVE"); only applicable
 # when lag_type = "LACP". The provider
 # documents no default value for this field.
 interval = optional(string) # LACP interval (e.g. "SLOW"); only applicable
 # when lag_type = "LACP". The provider
 # documents no default value for this field.
 native_vlan = optional(number) # untagged-traffic VLAN ID for this LAG,
 # 1-4094 (IEEE 802.1Q range). No default —
 # native VLAN membership is always explicit.
 trunk_vlans = optional(set(number), []) # tagged-traffic VLAN IDs for this LAG, each
 # 1-4094. Defaults to an empty set — there is
 # no "allow all VLANs" default; the caller must
 # explicitly list every trunk VLAN ID.
 }

 Note on mode/interval: the provider's Argument Reference documents these two fields as
 LACP-only with example values ("ACTIVE", "SLOW") but does not publish an exhaustive closed
 value set, so no validation{} block constrains their contents beyond the LACP-only
 applicability check below — confirm accepted values against the live provider docs or device
 before relying on a value outside the documented examples.
 EOT

 type = object({
 name = string
 lag_type = optional(string, "LACP")
 members = optional(set(string), [])
 mode = optional(string)
 interval = optional(string)
 native_vlan = optional(number)
 trunk_vlans = optional(set(number), [])
 })

 validation {
 condition = contains(["LACP", "STATIC"], var.lag.lag_type)
 error_message = "lag.lag_type must be one of: \"LACP\", \"STATIC\"."
 }

 validation {
 condition = (var.lag.native_vlan == null ||
 (var.lag.native_vlan >= 1 && var.lag.native_vlan <= 4094))
 error_message = "lag.native_vlan must be between 1 and 4094 (IEEE 802.1Q VLAN ID range)."
 }

 validation {
 condition = alltrue([for v in var.lag.trunk_vlans: v >= 1 && v <= 4094])
 error_message = "lag.trunk_vlans must each be between 1 and 4094 (IEEE 802.1Q VLAN ID range)."
 }

 validation {
 condition = (var.lag.lag_type == "LACP" ||
 (var.lag.mode == null && var.lag.interval == null))
 error_message = "lag.mode and lag.interval are only applicable when lag.lag_type = \"LACP\" — leave both null for a \"STATIC\" lag."
 }
}
