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

- **One zone per call, by id**: `private_dns_zone_id` follows the pass-ids principle, and the
  zone name and resource group both parse from it, so callers never repeat name and group
  pairs. Compose with the private-dns-zone module (greenfield) or any existing zone.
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
