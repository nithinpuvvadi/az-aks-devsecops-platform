data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project}-${var.env}"
  location = var.location

  tags = {
    project     = var.project
    environment = var.env
    managed_by  = "terraform"
  }
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# 1. Virtual Network & AKS Subnet
resource "azurerm_virtual_network" "main" {
  name                = "vnet-${var.project}-${var.env}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = ["10.20.0.0/16"]
  tags                = azurerm_resource_group.main.tags
}

resource "azurerm_subnet" "aks" {
  name                 = "snet-aks-${var.env}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.20.1.0/24"]
}

# 2. Azure Container Registry (no admin password)
resource "azurerm_container_registry" "main" {
  name                = "acr${var.project}${var.env}${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = azurerm_resource_group.main.tags
}

# 3. Azure Key Vault (Entra RBAC + Deny-by-default Network ACLs)
resource "azurerm_key_vault" "main" {
  name                       = "kv-${var.project}-${var.env}-${random_string.suffix.result}"
  location                   = azurerm_resource_group.main.location
  resource_group_name        = azurerm_resource_group.main.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
  purge_protection_enabled   = false

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = ["106.192.224.246/32"]
  }

  tags = azurerm_resource_group.main.tags
}

# 4. AKS Cluster with OIDC, Workload Identity, RBAC, Network Policy & API IP Allowlist
resource "azurerm_kubernetes_cluster" "main" {
  name                = "aks-${var.project}-${var.env}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  dns_prefix          = "aks-${var.project}-${var.env}"

  oidc_issuer_enabled               = true
  workload_identity_enabled         = true
  role_based_access_control_enabled = true

  node_provisioning_profile {
    mode               = "Manual"
    default_node_pools = "Auto"
  }

  api_server_access_profile {
    authorized_ip_ranges = ["106.192.224.246/32"]
  }

  default_node_pool {
    name           = "systempool"
    node_count     = var.aks_node_count
    vm_size        = var.aks_node_vm_size
    vnet_subnet_id = azurerm_subnet.aks.id
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin = "azure"
    network_policy = "azure"
    service_cidr   = "10.21.0.0/16"
    dns_service_ip = "10.21.0.10"
  }

  tags = azurerm_resource_group.main.tags
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = azurerm_container_registry.main.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
}
