output "resource_group_name" {
  description = "Name of the resource group containing the lab."
  value       = azurerm_resource_group.lab.name
}

output "virtual_network_id" {
  description = "Resource ID of the lab virtual network."
  value       = azurerm_virtual_network.lab.id
}

output "subnet_id" {
  description = "Resource ID of the lab subnet."
  value       = azurerm_subnet.lab.id
}

output "network_security_group_id" {
  description = "Resource ID of the lab NSG."
  value       = azurerm_network_security_group.lab.id
}
