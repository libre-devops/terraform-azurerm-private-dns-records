# One zone per module call, passed by id (the pass-ids principle). azurerm 5 places each record by
# the zone's id, in place of its name and resource group. The id is rebuilt from its parsed parts,
# so a caller's id with other segment casing (resourcegroups, privatednszones) reaches the provider
# in the form it reads back from Azure, as the parsed name and resource group did in 4.x.
locals {
  parsed    = provider::azurerm::parse_resource_id(var.private_dns_zone_id)
  zone_name = local.parsed["resource_name"]
  zone_id   = "/subscriptions/${local.parsed["subscription_id"]}/resourceGroups/${local.parsed["resource_group_name"]}/providers/Microsoft.Network/privateDnsZones/${local.zone_name}"
}

resource "azurerm_private_dns_a_record" "this" {
  for_each = var.a_records

  private_dns_zone_id = local.zone_id
  tags                = var.tags

  name = each.key

  ttl     = each.value.ttl
  records = each.value.records
}

resource "azurerm_private_dns_aaaa_record" "this" {
  for_each = var.aaaa_records

  private_dns_zone_id = local.zone_id
  tags                = var.tags

  name = each.key

  ttl     = each.value.ttl
  records = each.value.records
}

resource "azurerm_private_dns_cname_record" "this" {
  for_each = var.cname_records

  private_dns_zone_id = local.zone_id
  tags                = var.tags

  name = each.key

  ttl    = each.value.ttl
  record = each.value.record
}

resource "azurerm_private_dns_mx_record" "this" {
  for_each = var.mx_records

  private_dns_zone_id = local.zone_id
  tags                = var.tags

  name = each.key

  ttl = each.value.ttl

  dynamic "record" {
    for_each = each.value.records

    content {
      preference = record.value.preference
      exchange   = record.value.exchange
    }
  }
}

resource "azurerm_private_dns_ptr_record" "this" {
  for_each = var.ptr_records

  private_dns_zone_id = local.zone_id
  tags                = var.tags

  name = each.key

  ttl     = each.value.ttl
  records = each.value.records
}

resource "azurerm_private_dns_srv_record" "this" {
  for_each = var.srv_records

  private_dns_zone_id = local.zone_id
  tags                = var.tags

  name = each.key

  ttl = each.value.ttl

  dynamic "record" {
    for_each = each.value.records

    content {
      priority = record.value.priority
      weight   = record.value.weight
      port     = record.value.port
      target   = record.value.target
    }
  }
}

resource "azurerm_private_dns_txt_record" "this" {
  for_each = var.txt_records

  private_dns_zone_id = local.zone_id
  tags                = var.tags

  name = each.key

  ttl = each.value.ttl

  dynamic "record" {
    for_each = each.value.values

    content {
      value = record.value
    }
  }
}
