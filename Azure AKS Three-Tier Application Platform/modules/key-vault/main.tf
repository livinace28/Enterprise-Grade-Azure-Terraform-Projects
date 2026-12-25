
resource "azurerm_key_vault" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = var.tenant_id
  sku_name            = "standard"

  rbac_authorization_enabled = true

  soft_delete_retention_days = 7
  purge_protection_enabled   = true

  # The AKS workload accesses the vault through its public endpoint.
  # Authentication and authorization are enforced through Entra ID and RBAC.
  public_network_access_enabled = true

  tags = var.tags
}

resource "azurerm_key_vault_key" "data_protection" {
  name         = "product-web-data-protection"
  key_vault_id = azurerm_key_vault.this.id

  key_type = "RSA"
  key_size = 2048

  key_opts = [
    "wrapKey",
    "unwrapKey"
  ]
}
