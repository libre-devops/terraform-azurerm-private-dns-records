<!--
  Header for the complete example README. Edit this file, then run `just docs`
  (or ./Sort-LdoTerraform.ps1 -IncludeExamples) to regenerate the section between the markers.
  The example's main.tf is embedded into the README automatically (see .terraform-docs.yml).
-->
<div align="center">
  <a href="https://libredevops.org">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://libredevops.org/assets/libre-devops-white.png">
      <img alt="Libre DevOps" src="https://libredevops.org/assets/libre-devops-black.png" width="200">
    </picture>
  </a>
</div>

# Complete example

Exercises every record type: A, AAAA, CNAME, MX at the apex, SRV, and TXT against a forward
zone, plus PTR records through a second module call against a CIDR-derived in-addr.arpa
reverse zone (one zone per call). The environment comes from the Terraform workspace
(`terraform.workspace`), not a variable. Run it with `just e2e complete`, which applies the stack
then always destroys it.

[![Terraform Registry](https://img.shields.io/badge/registry-libre--devops-7B42BC?logo=terraform&logoColor=white)](https://registry.terraform.io/namespaces/libre-devops)

<!-- BEGIN_TF_DOCS -->
## Example configuration

```hcl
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
  version = "~> 5.0"

  resource_groups = [{ name = local.rg_name, location = local.location, tags = module.tags.tags }]
}

# One forward zone plus a reverse zone derived from a CIDR (the private-dns-zone module turns
# octet-boundary CIDRs into their in-addr.arpa zones).
module "private_dns" {
  source  = "libre-devops/private-dns-zone/azurerm"
  version = "~> 5.0"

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
```

## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.0, < 2.0.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 5.0.0, < 6.0.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_forward_records"></a> [forward\_records](#module\_forward\_records) | ../../ | n/a |
| <a name="module_private_dns"></a> [private\_dns](#module\_private\_dns) | libre-devops/private-dns-zone/azurerm | ~> 5.0 |
| <a name="module_reverse_records"></a> [reverse\_records](#module\_reverse\_records) | ../../ | n/a |
| <a name="module_rg"></a> [rg](#module\_rg) | libre-devops/rg/azurerm | ~> 5.0 |
| <a name="module_tags"></a> [tags](#module\_tags) | libre-devops/tags/azurerm | ~> 4.0 |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_deployed_branch"></a> [deployed\_branch](#input\_deployed\_branch) | Git branch the deployment came from. Auto-filled in CI from TF\_VAR\_deployed\_branch. | `string` | `""` | no |
| <a name="input_deployed_repo"></a> [deployed\_repo](#input\_deployed\_repo) | Repository URL the deployment came from. Auto-filled in CI from TF\_VAR\_deployed\_repo. | `string` | `""` | no |
| <a name="input_loc"></a> [loc](#input\_loc) | Outfix: short Azure region code used in resource names (for example uks). | `string` | `"uks"` | no |
| <a name="input_regions"></a> [regions](#input\_regions) | Map of short region codes to Azure region slugs. | `map(string)` | <pre>{<br/>  "eus": "eastus",<br/>  "euw": "westeurope",<br/>  "uks": "uksouth",<br/>  "ukw": "ukwest"<br/>}</pre> | no |
| <a name="input_short"></a> [short](#input\_short) | Infix: short product code used in resource names. | `string` | `"ldo"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_forward_fqdns"></a> [forward\_fqdns](#output\_forward\_fqdns) | A and CNAME FQDNs in the forward zone. |
| <a name="output_ptr_record_fqdns"></a> [ptr\_record\_fqdns](#output\_ptr\_record\_fqdns) | PTR FQDNs in the reverse zone. |
<!-- END_TF_DOCS -->
