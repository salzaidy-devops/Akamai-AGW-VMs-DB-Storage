output "vm_public_ips" {
  value = module.compute.public_ips
}

output "vm_private_ips" {
  value = module.compute.private_ips
}

output "vm_principal_ids" {
  value = module.compute.principal_ids
}