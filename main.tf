# Keystone resource: a single f5os_lag Link Aggregation Group interface on a VELOS chassis
# partition or rSeries appliance. f5os_lag exposes no nested/repeating blocks in the live
# provider schema, so this renders as a flat, total pass-through of var.lag — no dynamic{}
# blocks and no try() are needed because there is no optional nested object whose absence
# could make a field reference fail; every field below is a top-level attribute of a required
# object, guaranteed present (possibly null) by variables.tf's optional(...) typing.
resource "f5os_lag" "this" {
 name = var.lag.name
 lag_type = var.lag.lag_type
 members = var.lag.members
 mode = var.lag.mode
 interval = var.lag.interval
 native_vlan = var.lag.native_vlan
 trunk_vlans = var.lag.trunk_vlans
}
