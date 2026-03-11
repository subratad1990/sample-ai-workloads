terraform {
  required_version = ">= 1.7"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
    azapi = {
      source  = "azure/azapi"
      version = "~> 1.13"
    }
  }

  backend "azurerm" {
    # Populated by pipeline: -backend-config="key=dev/terraform.tfstate"
    # Set these in your pipeline secrets or backend.conf:
    #   resource_group_name  = "rg-tfstate"
    #   storage_account_name = "sttfstate<suffix>"
    #   container_name       = "tfstate"
  }
}

provider "azurerm" {
  features {
    cognitive_account {
      purge_soft_delete_on_destroy = true
    }
  }
}

provider "azapi" {}

# ---------------------------------------------------------------------------
# Call your AI infrastructure module here.
# Example:
# ---------------------------------------------------------------------------
# module "ai_foundry" {
#   source = "../../modules/ai-foundry"
#
#   environment          = var.environment
#   location             = var.location
#   resource_group_name  = var.resource_group_name
#   workspace_name       = var.ai_foundry_workspace_name
# }
