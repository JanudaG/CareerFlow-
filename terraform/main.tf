# 1. Resource Group
resource "azurerm_resource_group" "careerflow" {
  name     = var.resource_group_name
  location = var.location
}

# 2. Virtual Network
resource "azurerm_virtual_network" "careerflow" {
  name                = "careerflow-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.careerflow.location
  resource_group_name = azurerm_resource_group.careerflow.name
}

# 3. Subnet
resource "azurerm_subnet" "careerflow" {
  name                 = "careerflow-subnet"
  resource_group_name  = azurerm_resource_group.careerflow.name
  virtual_network_name = azurerm_virtual_network.careerflow.name
  address_prefixes     = ["10.0.1.0/24"]
}

# 4. Public IP Address
resource "azurerm_public_ip" "careerflow" {
  name                = "careerflow-public-ip"
  resource_group_name = azurerm_resource_group.careerflow.name
  location            = azurerm_resource_group.careerflow.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

# 5. Network Security Group (Firewall)
resource "azurerm_network_security_group" "careerflow" {
  name                = "careerflow-nsg"
  location            = azurerm_resource_group.careerflow.location
  resource_group_name = azurerm_resource_group.careerflow.name

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_source_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-HTTPS"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 6. Network Interface
resource "azurerm_network_interface" "careerflow" {
  name                = "careerflow-nic"
  location            = azurerm_resource_group.careerflow.location
  resource_group_name = azurerm_resource_group.careerflow.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.careerflow.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.careerflow.id
  }
}

# 7. Connect Firewall to Network Interface
resource "azurerm_network_interface_security_group_association" "careerflow" {
  network_interface_id      = azurerm_network_interface.careerflow.id
  network_security_group_id = azurerm_network_security_group.careerflow.id
}

# 8. Ubuntu Virtual Machine
resource "azurerm_linux_virtual_machine" "careerflow" {
  name                = var.vm_name
  resource_group_name = azurerm_resource_group.careerflow.name
  location            = azurerm_resource_group.careerflow.location
  size                = var.vm_size
  admin_username      = var.admin_username

  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.careerflow.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand("~/.ssh/careerflow_azure.pub"))
  }

  os_disk {
    name                 = "careerflow-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  depends_on = [
    azurerm_network_interface_security_group_association.careerflow
  ]

  tags = {
    Project     = "CareerFlow"
    Environment = "Student"
    ManagedBy   = "Terraform"
  }
}
