<!--
  Keep the title and badges OUTSIDE the centered <div>: the Terraform Registry's markdown renderer
  does not parse markdown inside an HTML block, so a # heading or [![badge]] in the div renders as
  literal text on the registry. Only the logo (HTML) goes in the div.
-->
<div align="center">
  <a href="https://libredevops.org">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://libredevops.org/assets/libre-devops-white.png">
      <img alt="Libre DevOps" src="https://libredevops.org/assets/libre-devops-black.png" width="300">
    </picture>
  </a>
</div>

# Terraform Azure Private DNS Records

The seven Azure Private DNS record types as typed maps against any existing zone: one zone id
in, records out.

[![CI](https://github.com/libre-devops/terraform-azurerm-private-dns-records/actions/workflows/ci.yml/badge.svg)](https://github.com/libre-devops/terraform-azurerm-private-dns-records/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/libre-devops/terraform-azurerm-private-dns-records?sort=semver&label=release)](https://github.com/libre-devops/terraform-azurerm-private-dns-records/releases/latest)
[![Terraform Registry](https://img.shields.io/badge/registry-libre--devops-7B42BC?logo=terraform&logoColor=white)](https://registry.terraform.io/namespaces/libre-devops)
[![License](https://img.shields.io/github/license/libre-devops/terraform-azurerm-private-dns-records)](./LICENSE)

---

## Overview

Zones are infrastructure; records are content that accretes over the zone's life, usually from
other stacks than the one that built the zone. This module is the attach pattern for that
content, the same relationship subnet has to network and nsg-rules has to nsg:

- **One zone per call, by id**: `private_dns_zone_id` follows the pass-ids principle and places
  every record, so callers never repeat name and group pairs. Compose with the private-dns-zone
  module (greenfield) or any existing zone.
- **All seven record types, typed**: A, AAAA, CNAME (single target, as DNS demands), MX
  (preference and exchange pairs, `@` apex), PTR, SRV (priority, weight, port, target), and
  TXT (multi-value). Record names are DNS labels, not convention names.
- **DNS semantics held at plan time**: a `check` surfaces CNAMEs colliding with other record
  types at the same name (RFC 1034), and PTR records declared outside something shaped like an
  `in-addr.arpa` / `ip6.arpa` zone get flagged before they deploy somewhere useless. Empty
  record sets and out-of-range SRV ports are rejected outright.
- **FQDN outputs per type** for composing into application configuration, plus the parsed
  `zone_name`.

The examples are runnable: `minimal` is two A records in a fresh zone; `complete` exercises
every forward type against one zone plus PTR records in a CIDR-derived reverse zone, the
pairing the reverse-private-dns-zone overlay builds on.

## Upgrading from 4.x

This release needs azurerm `>= 5.0.0, < 6.0.0`. No input changes: a 4.x call works as it is.

azurerm 5 removed `resource_group_name` and `zone_name` from every private DNS record resource in
favour of `private_dns_zone_id`. The module already took the zone by id and parsed both from it, so
it now passes each record the zone's id, rebuilt from its parsed parts so that an id with other
segment casing still works. azurerm reads `private_dns_zone_id` back from each existing record's own
id when it refreshes, so a plan after the upgrade should not replace the records.

One difference: 4.x placed records in the provider's subscription, whatever subscription the zone id
named, and azurerm 5 uses the subscription in the id. A zone in another subscription now works as
its id says.

azurerm 5 also registers no resource providers by default. Private DNS zones and their records need
`Microsoft.Network`, so the calling stack's provider block should list it, for example
`resource_providers_to_register = ["Microsoft.Network"]`, as the examples do.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.0, < 2.0.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 5.0.0, < 6.0.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | >= 5.0.0, < 6.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_private_dns_a_record.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_a_record) | resource |
| [azurerm_private_dns_aaaa_record.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_aaaa_record) | resource |
| [azurerm_private_dns_cname_record.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_cname_record) | resource |
| [azurerm_private_dns_mx_record.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_mx_record) | resource |
| [azurerm_private_dns_ptr_record.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_ptr_record) | resource |
| [azurerm_private_dns_srv_record.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_srv_record) | resource |
| [azurerm_private_dns_txt_record.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_txt_record) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_a_records"></a> [a\_records](#input\_a\_records) | Map of A records keyed by record name (a DNS label, @ for the apex): IPv4 addresses with a ttl. | <pre>map(object({<br/>    ttl     = optional(number, 300)<br/>    records = list(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_aaaa_records"></a> [aaaa\_records](#input\_aaaa\_records) | Map of AAAA records keyed by record name: IPv6 addresses with a ttl. | <pre>map(object({<br/>    ttl     = optional(number, 300)<br/>    records = list(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_cname_records"></a> [cname\_records](#input\_cname\_records) | Map of CNAME records keyed by record name: a single canonical target each (DNS allows exactly one). | <pre>map(object({<br/>    ttl    = optional(number, 300)<br/>    record = string<br/>  }))</pre> | `{}` | no |
| <a name="input_mx_records"></a> [mx\_records](#input\_mx\_records) | Map of MX records keyed by record name (@ is the usual apex): preference and exchange pairs. | <pre>map(object({<br/>    ttl = optional(number, 300)<br/><br/>    records = list(object({<br/>      preference = number<br/>      exchange   = string<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_private_dns_zone_id"></a> [private\_dns\_zone\_id](#input\_private\_dns\_zone\_id) | Id of the private DNS zone the records land in (one zone per module call, per the pass-ids principle); each record is placed by it, and the zone name is parsed from it. For PTR records pass a reverse (in-addr.arpa / ip6.arpa) zone id. | `string` | n/a | yes |
| <a name="input_ptr_records"></a> [ptr\_records](#input\_ptr\_records) | Map of PTR records keyed by record name (the host octets within a reverse zone, for example 4.0): target FQDNs. Compose with a reverse in-addr.arpa zone. | <pre>map(object({<br/>    ttl     = optional(number, 300)<br/>    records = list(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_srv_records"></a> [srv\_records](#input\_srv\_records) | Map of SRV records keyed by record name (\_service.\_proto form): priority, weight, port, and target entries. | <pre>map(object({<br/>    ttl = optional(number, 300)<br/><br/>    records = list(object({<br/>      priority = number<br/>      weight   = number<br/>      port     = number<br/>      target   = string<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to all records. | `map(string)` | `{}` | no |
| <a name="input_txt_records"></a> [txt\_records](#input\_txt\_records) | Map of TXT records keyed by record name: one or more string values (long values can be split across entries). | <pre>map(object({<br/>    ttl    = optional(number, 300)<br/>    values = list(string)<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_a_record_fqdns"></a> [a\_record\_fqdns](#output\_a\_record\_fqdns) | Map of A record name to its FQDN. |
| <a name="output_a_record_ids"></a> [a\_record\_ids](#output\_a\_record\_ids) | Map of A record name to its id. |
| <a name="output_aaaa_record_fqdns"></a> [aaaa\_record\_fqdns](#output\_aaaa\_record\_fqdns) | Map of AAAA record name to its FQDN. |
| <a name="output_aaaa_record_ids"></a> [aaaa\_record\_ids](#output\_aaaa\_record\_ids) | Map of AAAA record name to its id. |
| <a name="output_cname_record_fqdns"></a> [cname\_record\_fqdns](#output\_cname\_record\_fqdns) | Map of CNAME record name to its FQDN. |
| <a name="output_cname_record_ids"></a> [cname\_record\_ids](#output\_cname\_record\_ids) | Map of CNAME record name to its id. |
| <a name="output_mx_record_ids"></a> [mx\_record\_ids](#output\_mx\_record\_ids) | Map of MX record name to its id. |
| <a name="output_ptr_record_fqdns"></a> [ptr\_record\_fqdns](#output\_ptr\_record\_fqdns) | Map of PTR record name to its FQDN. |
| <a name="output_ptr_record_ids"></a> [ptr\_record\_ids](#output\_ptr\_record\_ids) | Map of PTR record name to its id. |
| <a name="output_srv_record_ids"></a> [srv\_record\_ids](#output\_srv\_record\_ids) | Map of SRV record name to its id. |
| <a name="output_txt_record_ids"></a> [txt\_record\_ids](#output\_txt\_record\_ids) | Map of TXT record name to its id. |
| <a name="output_zone_name"></a> [zone\_name](#output\_zone\_name) | The zone name parsed from private\_dns\_zone\_id, for callers building FQDNs. |
<!-- END_TF_DOCS -->
