# Runs with a mocked provider: no Azure account, no credentials and no cost.
mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "11111111-1111-1111-1111-111111111111"
    }
  }

  mock_resource "azurerm_resource_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg"
    }
  }

  mock_resource "azurerm_storage_account" {
    defaults = {
      id                   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/lake"
      primary_dfs_endpoint = "https://lake.dfs.core.windows.net/"
    }
  }

  mock_resource "azurerm_key_vault" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.KeyVault/vaults/kv"
    }
  }

  mock_resource "azurerm_data_factory" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.DataFactory/factories/adf"
      identity = {
        principal_id = "22222222-2222-2222-2222-222222222222"
      }
    }
  }
}

variables {
  project      = "energy"
  environment  = "dev"
  suffix       = "a1b2"
  budget_start = "2027-01-01"
  alert_emails = ["you@example.com"]
}

run "lake_is_closed_by_default" {
  assert {
    condition     = azurerm_storage_account.lake.shared_access_key_enabled == false
    error_message = "Shared keys must stay disabled."
  }

  assert {
    condition     = azurerm_storage_account.lake.network_rules[0].default_action == "Deny"
    error_message = "The lake must deny traffic by default."
  }

  assert {
    condition     = azurerm_storage_account.lake.allow_nested_items_to_be_public == false
    error_message = "Containers must never be public."
  }

  assert {
    condition     = toset(keys(azurerm_storage_container.layer)) == toset(["bronze", "silver", "gold"])
    error_message = "The lake needs the bronze, silver and gold layers."
  }
}

run "factory_gets_only_the_roles_it_needs" {
  assert {
    condition     = azurerm_role_assignment.factory_lake.role_definition_name == "Storage Blob Data Contributor"
    error_message = "The factory needs data access to the lake, not control of the account."
  }

  assert {
    condition     = azurerm_role_assignment.factory_secrets.role_definition_name == "Key Vault Secrets User"
    error_message = "The factory must only read secrets."
  }
}

run "dev_is_cheap_and_disposable" {
  assert {
    condition     = azurerm_storage_account.lake.account_replication_type == "LRS"
    error_message = "Dev should use the cheapest replication."
  }

  assert {
    condition     = azurerm_key_vault.this.purge_protection_enabled == false
    error_message = "Dev must be possible to destroy and recreate."
  }
}

run "prod_is_protected" {
  variables {
    environment = "prod"
  }

  assert {
    condition     = azurerm_storage_account.lake.account_replication_type == "ZRS"
    error_message = "Prod must survive the loss of a zone."
  }

  assert {
    condition     = azurerm_key_vault.this.purge_protection_enabled
    error_message = "Prod secrets must not be purgeable."
  }
}

run "rejects_bad_input" {
  command = plan

  variables {
    project      = "Energy_Platform"
    environment  = "staging"
    suffix       = "x"
    budget_start = "2027-01-15"
    alert_emails = []
  }

  expect_failures = [
    var.project,
    var.environment,
    var.suffix,
    var.budget_start,
    var.alert_emails,
  ]
}
