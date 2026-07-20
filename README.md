# 🔵 F5OS **LAG (Link Aggregation Group)** Terraform Module

> Manages a single `f5os_lag` Link Aggregation Group interface against the `F5Networks/f5os`
> provider (`~> 1.10`, verified current at v1.12.0) on a VELOS chassis partition or an rSeries
> appliance.

## Badge row

![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A51.12.0-7B42BC?style=flat-square)
![Provider](https://img.shields.io/badge/F5Networks%2Ff5os-~%3E1.10-E4002B?style=flat-square)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB?style=flat-square)
![Module Type](https://img.shields.io/badge/type-standalone-8957E5?style=flat-square)
![Resources](https://img.shields.io/badge/resources-1-2E7D32?style=flat-square)
![Posture](https://img.shields.io/badge/posture-plan--only-1B2A4A?style=flat-square)

---

## 🧩 Overview

- 🔗 Bundles existing physical interfaces into a single logical Link Aggregation Group (LAG)
 interface on the F5OS platform layer.
- ⚙️ Supports both LACP-negotiated LAGs (`lag_type = "LACP"`, the provider's own default) and
 static LAGs with no LACP negotiation (`lag_type = "STATIC"`).
- 🏷️ Carries explicit native (untagged) and trunk (tagged) VLAN assignment for the LAG interface
 — no implicit "allow all VLANs" behavior.
- 🖥️ Applies identically to a VELOS chassis partition and an rSeries appliance — the live
 `f5os_lag` schema has no partition-specific or appliance-specific argument.

> 💡 **Why it matters:** a LAG interface is the standard way to provide redundant, higher-bandwidth
> connectivity for the management or data-plane traffic that a tenant workload later depends on.
> Getting `lag_type`, VLAN assignment, and member-interface state right *before* a tenant is
> deployed on top avoids a disruptive LAG rebuild later — `lag_type` changes force resource
> recreation.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

Sibling family: **networking** (`terraform-f5os-interface`, `terraform-f5os-vlan`, `terraform-f5os-lag`).
This module (red) sits between the interfaces it bundles and the platform it configures; VLANs
referenced here are owned by a sibling module and also feed the tenant module downstream.

```mermaid
flowchart LR
 IFACE["terraform-f5os-interface<br/>(physical interfaces)"]:::sibling
 VLAN["terraform-f5os-vlan<br/>(VLAN IDs)"]:::sibling
 LAG["terraform-f5os-lag<br/>(this module)"]:::this
 PLATFORM["F5OS platform<br/>(VELOS chassis partition or rSeries appliance)"]:::target
 TENANT["terraform-f5os-tenant<br/>(BIG-IP / BIG-IP Next workload)"]:::sibling

 IFACE -- "member interface names" --> LAG
 VLAN -- "native_vlan / trunk_vlans IDs" --> LAG
 LAG -- "creates LAG interface on" --> PLATFORM
 VLAN -- "vlans list of VLAN IDs" --> TENANT
 PLATFORM -- "hosts" --> TENANT

 classDef this fill:#E4002B,stroke:#8a0019,color:#ffffff
 classDef target fill:#1B2A4A,stroke:#0d1830,color:#ffffff
 classDef sibling fill:#E8E8E8,stroke:#999999,color:#111111
```

> Validated via the Mermaid Chart MCP (`valid: true`) before embedding.

---

## 🧬 What this builds

Single keystone resource, no child collection — `f5os_lag` exposes a flat schema with no
nested/repeating blocks, so every input maps 1:1 onto the resource and every resource attribute
maps 1:1 onto an output.

```mermaid
flowchart TB
 subgraph INPUTS["var.lag object"]
 NAME["name"]
 LAGTYPE["lag_type"]
 MEMBERS["members"]
 MODE["mode"]
 INTERVAL["interval"]
 NATIVE["native_vlan"]
 TRUNK["trunk_vlans"]
 end

 RESOURCE["f5os_lag.this"]:::this

 subgraph OUTPUTS["module outputs"]
 OUTID["id"]
 OUTNAME["name"]
 OUTSTATUS["status"]
 end

 NAME -- "1:1 argument mapping" --> RESOURCE
 LAGTYPE -- "1:1 argument mapping" --> RESOURCE
 MEMBERS -- "1:1 argument mapping" --> RESOURCE
 MODE -- "1:1 argument mapping" --> RESOURCE
 INTERVAL -- "1:1 argument mapping" --> RESOURCE
 NATIVE -- "1:1 argument mapping" --> RESOURCE
 TRUNK -- "1:1 argument mapping" --> RESOURCE
 RESOURCE -- "id attribute" --> OUTID
 RESOURCE -- "name attribute" --> OUTNAME
 RESOURCE -- "status attribute" --> OUTSTATUS

 classDef this fill:#E4002B,stroke:#8a0019,color:#ffffff
```

> Validated via the Mermaid Chart MCP (`valid: true`) before embedding.

**Resource inventory:** 1 resource — `f5os_lag.this`.

---

## ✅ Provider / Versions

| Concern | Value |
|---|---|
| Terraform floor | `>= 1.12.0` |
| Provider pin | `F5Networks/f5os ~> 1.10` (resolves to v1.12.0 at time of authoring — re-verify before each new module wave) |
| Provider block | None — the caller configures `provider "f5os" {}` once; this module never declares one |
| Platform context | **Both** — VELOS chassis partition and rSeries appliance. `f5os_lag`'s live schema carries no partition-specific or appliance-specific argument, so this module does not branch behavior by platform. |

**Schema notes that bite:**

- `lag_type` is **force-new** — changing `"LACP"` to `"STATIC"` (or back) after creation recreates
 the LAG resource. Documented explicitly in the provider's Argument Reference.
- `mode` and `interval` are **LACP-only** — the provider states both apply "only when `lag_type`
 is `LACP`." This module enforces that at `terraform validate` time via a cross-field
 `validation{}` block; the provider's own behavior when they're set on a `STATIC` lag is
 otherwise unverified.
- `mode` and `interval` have **no documented default value** and no exhaustive published enum —
 the Argument Reference shows only example values (`"ACTIVE"`, `"SLOW"`). This module leaves
 both unvalidated beyond the LACP-only applicability check, rather than fabricating a closed
 value set the provider doesn't itself publish.
- `members` requires interfaces that **already exist** on the platform and **carry no VLAN
 configuration of their own** — a device-side check enforced only at apply time, never at
 `terraform validate` time.
- `trunk_vlans`/`native_vlan` have **no "allow all" default** — this module defaults
 `trunk_vlans` to an empty set and leaves `native_vlan` unset (`null`) unless the caller
 specifies both explicitly.
- `id` and `status` are **read-only** — set by the provider, never accepted as input.
- No `timeouts{}` block exists in the live `f5os_lag` schema; none is added here.

---

## 🔑 Required F5OS User Role / Chassis Partition Access

**Operator** role (a confirmed role example from `f5os_user`'s live schema, alongside `admin` and
`user`) with network-interface/LAG management privilege, scoped to the target chassis partition
(VELOS) or the appliance itself (rSeries). Administrator is not required for routine LAG lifecycle
operations. See `SCOPE.md` for the full role note, including the caveat that F5OS's `role`
argument is documented as a free-form string with examples, not an exhaustively published closed
enum.

---

## F5OS Prerequisites

- Applies identically to both platform contexts — VELOS chassis partition and rSeries appliance.
- Member interfaces listed in `lag.members` must already exist on the target platform (owned by
 `terraform-f5os-interface`) and must carry no VLAN configuration of their own.
- No specific minimum F5OS platform version is published in the `f5os_lag` resource doc itself —
 verify against the current `F5Networks/f5os` provider compatibility table before targeting a
 specific device firmware release.
- Referenced VLAN IDs (`native_vlan`, `trunk_vlans`) should already exist as `f5os_vlan` resources
 (owned by `terraform-f5os-vlan`) for a clean plan, though `f5os_lag` itself has no Terraform-level
 dependency on the VLAN resource — it references VLAN IDs numerically only.

Full detail: see [`SCOPE.md`](./SCOPE.md).

---

## 📁 Module Structure

```
terraform-f5os-lag/
├── providers.tf # required_version >= 1.12.0, F5Networks/f5os ~> 1.10 pin, no provider block
├── variables.tf # var.lag object schema, 1:1 mapped to f5os_lag's real arguments
├── main.tf # f5os_lag.this — single keystone resource, thin total renderer
├── outputs.tf # id, name, status
├── README.md # this file
└── SCOPE.md # lightweight standalone-module scope/contract
```

---

## ⚙️ Quick Start

```hcl
# Caller configures the provider — never this module.
provider "f5os" {
  host     = var.f5os_host
  username = var.f5os_username
  password = var.f5os_password
}

module "mgmt_lag" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name    = "mgmt-lag"
    members = ["1.0", "2.0"]
  }
}
```

This is the smallest real call — `lag_type` defaults to the provider's own `"LACP"`, `members`
must already exist as bare (VLAN-free) interfaces, and `trunk_vlans` defaults to an empty set
(no VLANs visible on this LAG until explicitly added).

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| Member interface names | `set(string)`, via `lag.members` | `terraform-f5os-interface` (`name`/`id` output) |
| Native VLAN ID | `number`, via `lag.native_vlan` | `terraform-f5os-vlan` (VLAN ID output) |
| Trunk VLAN IDs | `set(number)`, via `lag.trunk_vlans` | `terraform-f5os-vlan` (VLAN ID output, one per referenced VLAN) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Provider-internal unique identifier for the LAG interface | Root/composition modules |
| `name` | LAG interface name, as configured on the F5OS platform | Sibling wiring/composition modules |
| `status` | Operational state of the LAG interface, as reported by F5OS | Monitoring/root-module health checks |

---

## 📚 Example Library

<details><summary><strong>1 · Minimal LACP LAG (defaults)</strong></summary>

> 💡 `lag_type` defaults to `"LACP"` — the provider's own default — so it can be omitted entirely.

```hcl
module "lag_minimal" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name    = "lacp-lag-01"
    members = ["1.0", "2.0"]
  }
}
```
</details>

<details><summary><strong>2 · Static LAG (no LACP negotiation)</strong></summary>

> ⚠️ `lag_type` is force-new — decide LACP vs. STATIC before first apply. Switching later
> recreates the resource.

```hcl
module "lag_static" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name     = "static-lag-01"
    lag_type = "STATIC"
    members  = ["1.0", "2.0"]
  }
}
```
</details>

<details><summary><strong>3 · LACP LAG with explicit mode and interval</strong></summary>

> ℹ️ `mode` and `interval` are only meaningful when `lag_type = "LACP"` — this module's own
> validation rejects a plan that sets either while `lag_type = "STATIC"`.

```hcl
module "lag_lacp_tuned" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name     = "lacp-lag-tuned"
    lag_type = "LACP"
    members  = ["1.0", "2.0"]
    mode     = "ACTIVE"
    interval = "SLOW"
  }
}
```
</details>

<details><summary><strong>4 · LAG with native VLAN only (no trunks)</strong></summary>

```hcl
module "lag_native_only" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name        = "native-only-lag"
    members     = ["1.0", "2.0"]
    native_vlan = 100
  }
}
```
</details>

<details><summary><strong>5 · LAG with trunk VLANs only (no native VLAN)</strong></summary>

> 🔒 `trunk_vlans` has no "allow all" default — every tagged VLAN ID must be listed explicitly.

```hcl
module "lag_trunk_only" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name        = "trunk-only-lag"
    members     = ["1.0", "2.0"]
    trunk_vlans = [10, 20, 30]
  }
}
```
</details>

<details><summary><strong>6 · LAG with both native and trunk VLANs</strong></summary>

```hcl
module "lag_native_and_trunk" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name        = "full-vlan-lag"
    members     = ["1.0", "2.0"]
    native_vlan = 100
    trunk_vlans = [10, 20, 30]
  }
}
```
</details>

<details><summary><strong>7 · LAG on a VELOS chassis partition (blade/port member naming)</strong></summary>

> ℹ️ VELOS partitions use `blade/port` format for interface names, e.g. `"1/1.0"`, vs. the plain
> `"1.0"` format on an rSeries appliance.

```hcl
module "lag_velos" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name    = "velos-partition-lag"
    members = ["1/1.0", "1/2.0"]
  }
}
```
</details>

<details><summary><strong>8 · LAG on an rSeries appliance</strong></summary>

```hcl
module "lag_rseries" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name    = "rseries-lag"
    members = ["1.0", "2.0"]
  }
}
```
</details>

<details><summary><strong>9 · Two-member LACP LAG with FAST interval / ACTIVE mode</strong></summary>

```hcl
module "lag_lacp_fast" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name     = "lacp-fast-lag"
    lag_type = "LACP"
    members  = ["1.0", "2.0"]
    mode     = "ACTIVE"
    interval = "FAST"
  }
}
```
</details>

<details><summary><strong>10 · LAG staged with no members yet</strong></summary>

> 💡 `members` defaults to an empty set — a LAG can be created before its member interfaces are
> ready, then populated in a later apply.

```hcl
module "lag_staged_empty" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name = "future-lag"
  }
}
```
</details>

<details><summary><strong>11 · LAG referencing member interfaces by sibling-module output</strong></summary>

```hcl
module "iface_1" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-interface.git?ref=v1.0.0"
  #... interface arguments, no native_vlan/trunk_vlans since it will become a LAG member
}

module "iface_2" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-interface.git?ref=v1.0.0"
  #... interface arguments
}

module "lag_from_interfaces" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name    = "composed-lag"
    members = [module.iface_1.name, module.iface_2.name]
  }
}
```
</details>

<details><summary><strong>12 · LAG referencing VLAN IDs by sibling-module output</strong></summary>

```hcl
module "vlan_native" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-vlan.git?ref=v1.0.0"
  #... emits a VLAN ID output, e.g. module.vlan_native.id
}

module "lag_from_vlan_outputs" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name        = "vlan-wired-lag"
    members     = ["1.0", "2.0"]
    native_vlan = module.vlan_native.id
  }
}
```
</details>

<details><summary><strong>13 · Changing lag_type recreates the resource</strong></summary>

> ⚠️ This is a **provider force-new field** — planning a change from `"LACP"` to `"STATIC"` (or
> back) on an existing LAG will show a destroy/create plan, not an in-place update. Confirm with a
> human before applying against a production chassis or appliance.

```hcl
# Before
lag = {
 name = "shared-lag"
 lag_type = "LACP"
 members = ["1.0", "2.0"]
}

# After — this diff destroys and recreates the LAG interface
lag = {
 name = "shared-lag"
 lag_type = "STATIC"
 members = ["1.0", "2.0"]
}
```
</details>

<details><summary><strong>14 · Multiple LAGs via root-module for_each</strong></summary>

> ℹ️ This module has no internal `for_each` (a single LAG is its entire boundary) — multiple LAGs
> are a **root/composition-module concern**, looping over module blocks, not a module input.

```hcl
locals {
  lags = {
    mgmt_lag = { name = "mgmt-lag", members = ["1.0", "2.0"] }
    data_lag = { name = "data-lag", members = ["3.0", "4.0"], trunk_vlans = [10, 20] }
  }
}

module "lags" {
  source   = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"
  for_each = local.lags

  lag = each.value
}
```
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition</strong></summary>

> Interfaces staged first (VLAN-free, since they will become LAG members), then a LAG bundling
> them, then VLANs wired onto the LAG for native/trunk traffic.

```hcl
provider "f5os" {
  host     = var.f5os_host
  username = var.f5os_username
  password = var.f5os_password
}

module "iface_1" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-interface.git?ref=v1.0.0"
  # bare interface, no VLANs — required for LAG membership
}

module "iface_2" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-interface.git?ref=v1.0.0"
  # bare interface, no VLANs — required for LAG membership
}

module "vlan_native" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-vlan.git?ref=v1.0.0"
  # emits module.vlan_native.id
}

module "vlan_trunk_10" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-vlan.git?ref=v1.0.0"
  # emits module.vlan_trunk_10.id
}

module "data_lag" {
  source = "git::https://github.com/microsoftexpert/terraform-f5os-lag.git?ref=v1.0.0"

  lag = {
    name        = "data-lag"
    lag_type    = "LACP"
    mode        = "ACTIVE"
    interval    = "SLOW"
    members     = [module.iface_1.name, module.iface_2.name]
    native_vlan = module.vlan_native.id
    trunk_vlans = [module.vlan_trunk_10.id]
  }
}

output "data_lag_id" {
  value = module.data_lag.id
}

output "data_lag_status" {
  value = module.data_lag.status
}
```
</details>

---

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|---|---|---|
| `lag` | `object({...})` | Yes | — (see below for per-field defaults) | Full argument set for the `f5os_lag` resource |

<details><summary><strong>Full <code>var.lag</code> object schema</strong></summary>

| Field | Type | Required | Default | Notes |
|---|---|---|---|---|
| `name` | `string` | Yes | — | LAG interface name |
| `lag_type` | `string` | No | `"LACP"` (provider default) | `"LACP"` or `"STATIC"`; **force-new** on change |
| `members` | `set(string)` | No | `[]` | Physical interface names; must pre-exist with no VLANs attached |
| `mode` | `string` | No | `null` (no provider-documented default) | LACP-only; e.g. `"ACTIVE"` |
| `interval` | `string` | No | `null` (no provider-documented default) | LACP-only; e.g. `"SLOW"` |
| `native_vlan` | `number` | No | `null` | Untagged VLAN ID, 1–4094 |
| `trunk_vlans` | `set(number)` | No | `[]` | Tagged VLAN IDs, each 1–4094; no "allow all" default |

</details>

---

## 🧾 Outputs

| Output | Description | Sensitive |
|---|---|---|
| `id` | Provider-internal unique identifier for the LAG interface resource | No |
| `name` | Name of the LAG interface, as configured on the F5OS platform | No |
| `status` | Operational state of the LAG interface, as reported by F5OS (read-only) | No |

---

## 🧠 Architecture Notes

- **Flat schema, no `dynamic{}`/`try` needed.** `f5os_lag` has no nested or repeating blocks in
 its live schema — every argument is a top-level scalar or a set of primitives. `main.tf` is a
 direct 1:1 pass-through of `var.lag` into `f5os_lag.this`; `try` is unnecessary because there
 is no optional nested object whose absence could make a field reference fail.
- **`lag_type` is immutable.** Changing `"LACP"` <-> `"STATIC"` after creation forces resource
 recreation — plan carefully before the first apply against a production chassis or appliance.
- **`mode`/`interval` cross-field validation.** This module's `variable "lag"` block rejects a
 plan where `mode` or `interval` is non-null while `lag_type = "STATIC"`, since the provider
 documents both as LACP-only. This catches a real, common mistake class at `terraform validate`
 time, consistent with this module suite's design goal of catching malformed input before it reaches the
 chassis/appliance.
- **VLAN ID range validation.** `native_vlan` and each element of `trunk_vlans` are validated
 against the IEEE 802.1Q range (1–4094) at `terraform validate` time — a device-independent,
 universally standard constraint, not an F5OS-specific invention.
- **No `for_each`/child collection.** A single `f5os_lag` per module instance is the entire
 boundary; multiple LAGs are a root/composition-module concern (loop over `module` blocks with
 `for_each`), never handled inside this module.
- **Both platform contexts.** VELOS chassis partitions and rSeries appliances share the identical
 `f5os_lag` schema — the only practical difference is member-interface naming convention
 (`blade/port` on VELOS vs. plain port name on rSeries), which is a caller-side data concern, not
 a module-code branch.
- **Member existence/VLAN-free requirement is device-enforced.** The provider requires LAG
 members to pre-exist and carry no VLAN configuration — this cannot be validated by Terraform's
 type system and will only surface as a provider-side error at `terraform apply`/`plan` time
 against a real device.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (caller must type extra) |
|---|---|---|
| VLAN tagging | `trunk_vlans` defaults to an empty set — no "allow all VLANs" behavior | Caller explicitly lists every trunk VLAN ID |
| Native VLAN | `native_vlan` defaults to `null` (unset) — no implicit untagged VLAN assumed | Caller explicitly sets `native_vlan` |
| LAG type | Provider's own default (`"LACP"`) is preserved, not overridden — LACP performs link-health negotiation, a safer default than a silent static bundle | Caller explicitly sets `lag_type = "STATIC"` where the peer switch doesn't support LACP |
| Member interfaces | `members` defaults to an empty set — no implicit "attach every free interface" behavior | Caller explicitly lists every member interface name |
| LACP mode/interval | No module-level default supplied beyond the provider's own device-side default; left explicit and undocumented-enum rather than silently guessing a value | Caller sets `mode`/`interval` explicitly per their negotiation requirements |

---

## 🚀 Runbook

```powershell
cd C:\GitHubCode\newf5modules\f5os\terraform-f5os-lag
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin consumers at `?ref=v1.0.0`. This module is never applied directly from this repository — a
human-reviewed root/composition pipeline runs `terraform plan`/`apply` against a real chassis or
appliance.

---

## 🧪 Testing

Offline proof gate — what `validate`/`fmt` actually exercise:

- `terraform init -backend=false` — resolves the `F5Networks/f5os ~> 1.10` provider plugin and
 confirms the module's provider requirements are satisfiable.
- `terraform validate` — confirms `variable "lag"`'s type constraints, all four `validation{}`
 blocks (lag_type enum, native_vlan range, trunk_vlans range, LACP-only mode/interval), and
 `main.tf`'s resource wiring are internally consistent.
- `terraform fmt -check` — confirms canonical HCL formatting.

What only `terraform plan`/`apply` against a real chassis/appliance exercises (**not** covered
here, and not run in this authoring session):

- Whether the named `members` interfaces actually exist on the target platform.
- Whether those member interfaces actually carry no VLAN configuration of their own.
- Whether the referenced `native_vlan`/`trunk_vlans` IDs exist as real VLANs on the device.
- The actual accepted value sets for `mode`/`interval` beyond the documented examples.
- `lag_type` force-new recreation behavior in practice.

---

## 💬 Example Output

```
$ terraform output

id = "data-lag"
name = "data-lag"
status = "up"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Apply fails with a member-interface error | A name in `lag.members` doesn't exist on the target platform, or already carries VLAN configuration | Stage the interface first via `terraform-f5os-interface` with no `native_vlan`/`trunk_vlans`, confirm the exact name format (`"1.0"` vs. `"1/1.0"` on VELOS) |
| `terraform validate` fails on `lag.mode`/`lag.interval` | `mode` or `interval` is set while `lag_type = "STATIC"` | Remove both, or set `lag_type = "LACP"` if LACP negotiation is actually intended |
| `terraform validate` fails on VLAN range | `native_vlan` or an element of `trunk_vlans` is outside 1–4094 | Correct the VLAN ID — this module enforces the IEEE 802.1Q range client-side |
| Unexpected destroy/create plan on an existing LAG | `lag_type` was changed after initial creation | Expected — `lag_type` is force-new per the provider's own documentation; confirm with a human before applying to production |
| LACP doesn't negotiate as expected | `mode`/`interval` set to a value outside the provider's documented examples | Confirm accepted values against the current `F5Networks/f5os` provider docs or the target device — this module does not constrain these two fields to a closed enum |

---

## 🔗 Related Docs

- [`F5Networks/f5os` provider — `f5os_lag` resource](https://registry.terraform.io/providers/F5Networks/f5os/latest/docs/resources/lag)
- Sibling modules: `terraform-f5os-interface` (LAG members), `terraform-f5os-vlan` (native/trunk VLAN IDs), `terraform-f5os-tenant` (downstream workload consuming VLANs)
- [`SCOPE.md`](./SCOPE.md) — this module's cross-module contract
