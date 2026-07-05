
output "vm_public_ip" {
  description = "Public IP address of the virtual machine."
  value       = {
    for key, vm in var.linux_vm_pattern : key => (
        vm.public_ip_enabled ? azurerm_public_ip.this[key].ip_address : null
        ) 
    }
}

output "public_ips" {
  value = {
    for key, pip in azurerm_public_ip.this : key => pip.ip_address
  }
}

output "private_ips" {
  value = {
    for key, nic in azurerm_network_interface.this :
    key => nic.private_ip_address
  }
}

output "principal_ids" {
  value = {
    for key, vm in azurerm_linux_virtual_machine.this :
    key => vm.identity[0].principal_id
  }
}