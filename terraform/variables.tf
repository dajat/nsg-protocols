variable "resource_group_name" {
  description = "Name of the resource group for the NSG lab."
  type        = string
  default     = "rg-nsg-protocols-lab"
}

variable "location" {
  description = "Azure region for the lab resources."
  type        = string
  default     = "eastus"
}

variable "virtual_network_name" {
  description = "Name of the lab virtual network."
  type        = string
  default     = "vnet-nsg-protocols"
}

variable "subnet_name" {
  description = "Name of the lab subnet."
  type        = string
  default     = "snet-nsg-lab"
}

variable "network_security_group_name" {
  description = "Name of the subnet Network Security Group."
  type        = string
  default     = "nsg-protocol-lab"
}

variable "virtual_network_address_space" {
  description = "Address spaces assigned to the virtual network."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "subnet_address_prefixes" {
  description = "Address prefixes assigned to the lab subnet."
  type        = list(string)
  default     = ["10.20.1.0/24"]
}

variable "ssh_source_prefix" {
  description = "Allowed SSH source prefix. Use VirtualNetwork for an internal lab or a narrow CIDR."
  type        = string
  default     = "VirtualNetwork"
}

variable "enable_ssh" {
  description = "Whether to create the SSH inbound rule."
  type        = bool
  default     = true
}

variable "enable_rdp" {
  description = "Whether to create the RDP inbound rule. Disabled by default."
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_rdp || (var.rdp_source_prefix != null && length(trimspace(var.rdp_source_prefix)) > 0)
    error_message = "Set rdp_source_prefix to a narrow approved CIDR before enabling RDP."
  }
}

variable "rdp_source_prefix" {
  description = "Approved source CIDR for RDP. Required only when enable_rdp is true."
  type        = string
  default     = null
  nullable    = true
}

variable "deny_icmp_for_lab" {
  description = "Temporarily deny intra-VNet ICMP to reproduce the controlled failure. Set false to restore it."
  type        = bool
  default     = false
}
