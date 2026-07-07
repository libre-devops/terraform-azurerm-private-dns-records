locals {
  location     = lookup(var.regions, var.loc, "uksouth")
  rg_name      = "rg-${var.short}-${var.loc}-${terraform.workspace}-002"
  zone_name    = "corp.example.internal"
  reverse_cidr = "10.70.0.0/24"
  reverse_zone = "0.70.10.in-addr.arpa"
}

module "tags" {
  source  = "libre-devops/tags/azurerm"
  version = "~> 4.0"

  cost_centre     = "1888/67"
  owner           = "platform@example.com"
  deployed_branch = var.deployed_branch
  deployed_repo   = var.deployed_repo
  additional_tags = { Application = "terraform-azurerm-private-dns-records" }
}

module "rg" {
  source  = "libre-devops/rg/azurerm"
  version = "~> 4.0"

  resource_groups = [{ name = local.rg_name, location = local.location, tags = module.tags.tags }]
}

# One forward zone plus a reverse zone derived from a CIDR (the private-dns-zone module turns
# octet-boundary CIDRs into their in-addr.arpa zones).
module "private_dns" {
  source  = "libre-devops/private-dns-zone/azurerm"
  version = "~> 4.0"

  resource_group_id = module.rg.ids[local.rg_name]
  tags              = module.tags.tags

  private_dns_zones = {
    (local.zone_name) = {}
  }

  reverse_dns_zone_cidrs = [local.reverse_cidr]
}

# Complete call, forward zone: every forward record type. Record names are DNS labels
# (@ for the apex), not convention names.
module "forward_records" {
  source = "../../"

  private_dns_zone_id = module.private_dns.private_dns_zone_ids[local.zone_name]
  tags                = module.tags.tags

  a_records = {
    "app" = {
      records = ["10.70.0.4"]
    }
  }

  aaaa_records = {
    "app-v6" = {
      records = ["fd00:70::4"]
    }
  }

  cname_records = {
    "www" = {
      record = "app.${local.zone_name}"
    }
  }

  mx_records = {
    "@" = {
      records = [
        { preference = 10, exchange = "mail1.${local.zone_name}" },
        { preference = 20, exchange = "mail2.${local.zone_name}" },
      ]
    }
  }

  srv_records = {
    "_ldap._tcp" = {
      records = [
        { priority = 0, weight = 100, port = 389, target = "dc1.${local.zone_name}" },
      ]
    }
  }

  txt_records = {
    "@" = {
      values = ["v=spf1 -all"]
    }
  }
}

# The PTR half lives in the reverse zone: one module call per zone, so reverse lookups get
# their own call against the derived in-addr.arpa zone.
module "reverse_records" {
  source = "../../"

  private_dns_zone_id = module.private_dns.private_dns_zone_ids[local.reverse_zone]
  tags                = module.tags.tags

  ptr_records = {
    "4" = {
      records = ["app.${local.zone_name}"]
    }
  }
}
