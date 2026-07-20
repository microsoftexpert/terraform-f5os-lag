output "id" {
 description = "Provider-internal unique identifier for the f5os_lag interface resource."
 value = f5os_lag.this.id
}

output "name" {
 description = "Name of the LAG interface, as configured on the F5OS platform (VELOS chassis partition or rSeries appliance)."
 value = f5os_lag.this.name
}

output "status" {
 description = "Operational state of the LAG interface, as reported by F5OS (read-only, device-reported)."
 value = f5os_lag.this.status
}
