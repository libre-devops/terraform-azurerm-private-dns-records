# One zone per module call: the zone name and its resource group both parse from the zone id,
# so callers pass one id and never repeat name/rg pairs (the pass-ids principle).
locals {
  parsed    = provider::azurerm::parse_resource_id(var.private_dns_zone_id)
  rg_name   = local.parsed["resource_group_name"]
  zone_name = local.parsed["resource_name"]
}

resource "azurerm_private_dns_a_record" "this" {
  for_each = var.a_records

  resource_group_name = local.rg_name
  zone_name           = local.zone_name
  tags                = var.tags

  name = each.key

  ttl     = each.value.ttl
  records = each.value.records
}

resource "azurerm_private_dns_aaaa_record" "this" {
  for_each = var.aaaa_records

  resource_group_name = local.rg_name
  zone_name           = local.zone_name
  tags                = var.tags

  name = each.key

  ttl     = each.value.ttl
  records = each.value.records
}

resource "azurerm_private_dns_cname_record" "this" {
  for_each = var.cname_records

  resource_group_name = local.rg_name
  zone_name           = local.zone_name
  tags                = var.tags

  name = each.key

  ttl    = each.value.ttl
  record = each.value.record
}

resource "azurerm_private_dns_mx_record" "this" {
  for_each = var.mx_records

  resource_group_name = local.rg_name
  zone_name           = local.zone_name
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

  resource_group_name = local.rg_name
  zone_name           = local.zone_name
  tags                = var.tags

  name = each.key

  ttl     = each.value.ttl
  records = each.value.records
}

resource "azurerm_private_dns_srv_record" "this" {
  for_each = var.srv_records

  resource_group_name = local.rg_name
  zone_name           = local.zone_name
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

  resource_group_name = local.rg_name
  zone_name           = local.zone_name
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
