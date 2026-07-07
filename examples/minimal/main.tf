locals {
  location  = lookup(var.regions, var.loc, "uksouth")
  rg_name   = "rg-${var.short}-${var.loc}-${terraform.workspace}-001"
  zone_name = "internal.example.com"
}

module "tags" {
  source  = "libre-devops/tags/azurerm"
  version = "~> 4.0"

  cost_centre     = "1888/67"
  owner           = "platform@example.com"
  deployed_branch = var.deployed_branch
  deployed_repo   = var.deployed_repo
}

module "rg" {
  source  = "libre-devops/rg/azurerm"
  version = "~> 4.0"

  resource_groups = [{ name = local.rg_name, location = local.location, tags = module.tags.tags }]
}

module "private_dns" {
  source  = "libre-devops/private-dns-zone/azurerm"
  version = "~> 4.0"

  resource_group_id = module.rg.ids[local.rg_name]
  tags              = module.tags.tags

  private_dns_zones = {
    (local.zone_name) = {}
  }
}

# Minimal call: one zone id in, a couple of A records out. Record names are DNS labels, not
# convention names.
module "private_dns_records" {
  source = "../../"

  private_dns_zone_id = module.private_dns.private_dns_zone_ids[local.zone_name]
  tags                = module.tags.tags

  a_records = {
    "app" = {
      records = ["10.0.0.4"]
    }

    "db" = {
      ttl     = 60
      records = ["10.0.0.5", "10.0.0.6"]
    }
  }
}
