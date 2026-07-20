# SCOPE.md — terraform-f5os-lag

> Lightweight standalone-module scope, per this module suite's SCOPE.md standard (composite/aggregation
> modules carry the full 9-section contract; standalone modules carry this reduced form).

## Design intent

Manages a single Link Aggregation Group (LAG) interface (`f5os_lag`) on an F5OS platform — a
VELOS chassis partition or an rSeries appliance. A LAG bundles existing physical interfaces into
one logical link. This module owns only the LAG record itself. It does not own the member
physical interfaces (owned by `terraform-f5os-interface`) or the VLANs referenced by
`native_vlan`/`trunk_vlans` (owned by `terraform-f5os-vlan`) — both are consumed here by name/ID
only.

## In scope

- `f5os_lag` — single keystone resource, named `this`. No child collection: the live provider
  schema for `f5os_lag` is flat (no nested/repeating blocks), so there is nothing to `for_each`
  over inside this module's own boundary.

## Out of scope / consumed by name or ID

- Physical interfaces (`f5os_interface`, owned by `terraform-f5os-interface`) — referenced here only
  by name, via `lag.members` (e.g. `"1.0"` on an rSeries appliance, `"1/1.0"` blade/port format on
  a VELOS chassis partition).
- VLANs (`f5os_vlan`, owned by `terraform-f5os-vlan`) — referenced here only by numeric VLAN ID, via
  `lag.native_vlan` and `lag.trunk_vlans`.

## Consumes

| Input | Type | Source module |
|---|---|---|
| Member interface names | `set(string)`, via `lag.members` | `terraform-f5os-interface` (`name`/`id` output) |
| Native VLAN ID | `number`, via `lag.native_vlan` | `terraform-f5os-vlan` (VLAN ID output) |
| Trunk VLAN IDs | `set(number)`, via `lag.trunk_vlans` | `terraform-f5os-vlan` (VLAN ID output, one per referenced VLAN) |

## 🔑 Required F5OS User Role / Chassis Partition Access

**Operator** role — `operator` is a confirmed role example from `f5os_user`'s live schema — with
network-interface/LAG management privilege, scoped to the target chassis partition (VELOS) or the
appliance itself (rSeries). Administrator is not required for routine LAG lifecycle operations.
This module does not manage users or roles itself (see `terraform-f5os-user`); confirm the exact
privilege boundary against F5OS's live RBAC model before granting access, since the provider docs
describe `role` only as a free-form string with `admin`/`operator`/`user` as documented examples,
not an exhaustively published closed list.

## F5OS Prerequisites

- Applies identically to both platform contexts — a VELOS chassis partition and an rSeries
  appliance. The live `f5os_lag` schema carries no partition-specific or appliance-specific
  argument, so this module does not branch behavior by platform.
- Member interfaces listed in `lag.members` must already exist on the target platform and must
  not carry any VLAN configuration of their own — the provider enforces this at apply time
  against the live device; it is not and cannot be checked at `terraform validate` time.
- F5OS platform version: verify against the current `F5Networks/f5os` provider compatibility
  table before targeting a specific device firmware release — no specific minimum version is
  published in the `f5os_lag` resource doc itself, unlike some other F5OS resources.
- Referenced VLAN IDs (`native_vlan`, `trunk_vlans`) do not require a Terraform-level dependency
  on `terraform-f5os-vlan` (the field is a plain number/set of numbers, not a resource reference),
  but staging the VLANs first via that sibling module avoids configuration drift where the VLAN
  doesn't yet exist on the device.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Provider-internal unique identifier for the LAG interface | Root/composition modules needing to track this LAG's Terraform-side identity |
| `name` | LAG interface name, as configured on the F5OS platform | Sibling wiring/composition modules referencing this LAG by name (e.g. a future tenant-to-interface aggregation module) |
| `status` | Operational state of the LAG interface, as reported by F5OS | Monitoring/root-module health checks |

## Provider gotchas

- `lag_type` is force-new: changing `"LACP"` to `"STATIC"` (or back) after creation recreates the
  resource — the provider documents this explicitly.
- `mode` and `interval` are LACP-only; this module's own `variable "lag"` validation rejects a
  plan where either is set while `lag_type = "STATIC"`, before it ever reaches the provider.
- `members` must reference interfaces that carry no VLAN configuration of their own — stage
  `f5os_interface` resources without `native_vlan`/`trunk_vlans` if they are destined to become
  LAG members.
- `trunk_vlans` has no "allow all" default — every tagged VLAN ID must be listed explicitly (house
  secure-default: no implicit VLAN visibility).
- The provider's Argument Reference does not publish an exhaustive closed value set for `mode`
  or `interval` beyond its documented examples (`"ACTIVE"`, `"SLOW"`) — this module intentionally
  does not add a `validation{}` block constraining their contents to avoid rejecting a value the
  live device actually accepts; confirm accepted values against current provider docs or the
  target device before use.
