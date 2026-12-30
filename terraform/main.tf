resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    Project   = "nsg-protocols"
    ManagedBy = "Terraform"
    Purpose   = "Isolated network security lab"
  }
}

resource "azurerm_virtual_network" "lab" {
  name                = var.virtual_network_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = var.virtual_network_address_space

  tags = {
    Project = "nsg-protocols"
  }
}

resource "azurerm_network_security_group" "lab" {
  name                = var.network_security_group_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  tags = {
    Project = "nsg-protocols"
  }
}

resource "azurerm_subnet" "lab" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = var.subnet_address_prefixes
}

resource "azurerm_subnet_network_security_group_association" "lab" {
  subnet_id                 = azurerm_subnet.lab.id
  network_security_group_id = azurerm_network_security_group.lab.id
}

resource "azurerm_network_security_rule" "deny_icmp_lab" {
  count = var.deny_icmp_for_lab ? 1 : 0

  name                        = "Deny-ICMP-Lab-Test"
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "Icmp"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.lab.name
  description                 = "Temporary controlled deny rule for the ICMP lab. Set deny_icmp_for_lab=false to restore."
}

resource "azurerm_network_security_rule" "allow_icmp_vnet" {
  name                        = "Allow-ICMP-IntraVNet"
  priority                    = 210
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Icmp"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.lab.name
  description                 = "Allow ICMP between resources in the virtual network when the lab deny toggle is off."
}

resource "azurerm_network_security_rule" "allow_ssh" {
  count = var.enable_ssh ? 1 : 0

  name                        = "Allow-SSH-From-Approved-Source"
  priority                    = 300
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.ssh_source_prefix
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.lab.name
  description                 = "SSH access from the configured source prefix only."
}

resource "azurerm_network_security_rule" "allow_rdp" {
  count = var.enable_rdp ? 1 : 0

  name                        = "Allow-RDP-From-Approved-Source"
  priority                    = 310
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "3389"
  source_address_prefix       = var.rdp_source_prefix
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.lab.name
  description                 = "RDP access is opt-in and restricted to the configured source CIDR."
}
