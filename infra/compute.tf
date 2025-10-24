# ==============================================================
# compute.tf — Azure Virtual Machine setup
# Registry sources: 
# - https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_virtual_machine
# ==============================================================

# 1️⃣ Virtual Network
resource "azurerm_virtual_network" "vnet" {
  name                = "react-${terraform.workspace}-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  tags = merge(var.tags, {
    environment = terraform.workspace
  })
}

# 2️⃣ Subnet
resource "azurerm_subnet" "subnet" {
  name                 = "react-${terraform.workspace}-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# 3️⃣ Network Security Group
resource "azurerm_network_security_group" "nsg" {
  name                = "react-${terraform.workspace}-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "AllowSSH"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range           = "*"
    destination_port_range      = "22"
    source_address_prefix       = "*"
    destination_address_prefix  = "*"
  }

  tags = merge(var.tags, {
    environment = terraform.workspace
  })
}

# 4️⃣ Network Interface
resource "azurerm_network_interface" "nic" {
  name                = "react-${terraform.workspace}-nic"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = merge(var.tags, {
    environment = terraform.workspace
  })
}

# 5️⃣ Linux Virtual Machine
resource "azurerm_linux_virtual_machine" "vm" {
  name                = "react-${terraform.workspace}-vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  size                = "Standard_B1s"
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.nic.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  tags = merge(var.tags, {
    environment = terraform.workspace
  })
}

# 6️⃣ Output the VM public IP (optional if added later)
output "vm_name" {
  value       = azurerm_linux_virtual_machine.vm.name
  description = "Name of the virtual machine"
}
