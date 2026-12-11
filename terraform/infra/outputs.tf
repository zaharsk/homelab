### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Compartment
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_compartment_id" {
  description = "Compartment OCID in DELTA account"
  value       = module.delta_compartment.id
}

output "zulu_compartment_id" {
  description = "Compartment OCID in ZULU account"
  value       = module.zulu_compartment.id
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### VCN
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_vcn_id" {
  description = "VCN OCID in DELTA account"
  value       = module.delta_vcn.id
}

output "zulu_vcn_id" {
  description = "VCN OCID in ZULU account"
  value       = module.zulu_vcn.id
}
