# =============================================================================
# terraform/azure/main.tf — Servidor n8n en Azure
# =============================================================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
  # backend "azurerm" {
  #   resource_group_name  = "rg-terraform-state"
  #   storage_account_name = "tfstaten8n"
  #   container_name       = "tfstate"
  #   key                  = "n8n.tfstate"
  # }
}

provider "azurerm" {
  features {}
  # ARM_CLIENT_ID, ARM_CLIENT_SECRET, ARM_TENANT_ID, ARM_SUBSCRIPTION_ID
}

# ── Resource Group ─────────────────────────────────────────────────────────────

resource "azurerm_resource_group" "n8n" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# ── Red ──────────────────────────────────────────────────────────────────────

resource "azurerm_virtual_network" "n8n" {
  name                = "vnet-n8n"
  address_space       = ["10.1.0.0/16"]
  location            = azurerm_resource_group.n8n.location
  resource_group_name = azurerm_resource_group.n8n.name
  tags                = var.tags
}

resource "azurerm_subnet" "n8n" {
  name                 = "subnet-n8n"
  resource_group_name  = azurerm_resource_group.n8n.name
  virtual_network_name = azurerm_virtual_network.n8n.name
  address_prefixes     = ["10.1.1.0/24"]
}

resource "azurerm_network_security_group" "n8n" {
  name                = "nsg-n8n"
  location            = azurerm_resource_group.n8n.location
  resource_group_name = azurerm_resource_group.n8n.name
  tags                = var.tags

  security_rule {
    name                       = "allow-ssh"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefixes    = var.allowed_ssh_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "allow-wireguard"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "41641"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # n8n solo accesible via Tailscale o proxy inverso externo
  security_rule {
    name                       = "deny-n8n-public"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5678"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "n8n" {
  subnet_id                 = azurerm_subnet.n8n.id
  network_security_group_id = azurerm_network_security_group.n8n.id
}

resource "azurerm_public_ip" "n8n" {
  name                = "pip-n8n"
  resource_group_name = azurerm_resource_group.n8n.name
  location            = azurerm_resource_group.n8n.location
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_network_interface" "n8n" {
  name                = "nic-n8n"
  location            = azurerm_resource_group.n8n.location
  resource_group_name = azurerm_resource_group.n8n.name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.n8n.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.n8n.id
  }
}

# ── Virtual Machine ───────────────────────────────────────────────────────────

resource "azurerm_linux_virtual_machine" "n8n" {
  name                = "vm-n8n"
  resource_group_name = azurerm_resource_group.n8n.name
  location            = azurerm_resource_group.n8n.location
  size                = var.vm_size
  admin_username      = var.admin_username
  tags                = var.tags

  network_interface_ids = [azurerm_network_interface.n8n.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(templatefile("${path.module}/../cloud-init.sh", {
    headscale_url      = var.headscale_url
    headscale_auth_key = var.headscale_auth_key
    node_name          = "n8n-server-azure"
  }))
}
