# Plan-time tests for the module. The azurerm provider is mocked, so no credentials, no
# features block, and no cloud calls are needed:
#   terraform init -backend=false && terraform test

mock_provider "azurerm" {}

variables {
  private_dns_zone_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ldo-uks-tst-dns-01/providers/Microsoft.Network/privateDnsZones/corp.example.internal"
  tags                = { Environment = "tst" }

  a_records = {
    "app" = { records = ["10.0.0.4"] }
  }

  aaaa_records = {
    "app-v6" = { records = ["fd00::4"] }
  }

  cname_records = {
    "www" = { record = "app.corp.example.internal" }
  }

  mx_records = {
    "@" = {
      records = [{ preference = 10, exchange = "mail.corp.example.internal" }]
    }
  }

  srv_records = {
    "_ldap._tcp" = {
      records = [{ priority = 0, weight = 100, port = 389, target = "dc1.corp.example.internal" }]
    }
  }

  txt_records = {
    "@" = { values = ["v=spf1 -all"] }
  }
}

run "renders_all_forward_types" {
  command = plan

  assert {
    condition     = length(azurerm_private_dns_a_record.this) == 1 && length(azurerm_private_dns_aaaa_record.this) == 1 && length(azurerm_private_dns_cname_record.this) == 1 && length(azurerm_private_dns_mx_record.this) == 1 && length(azurerm_private_dns_srv_record.this) == 1 && length(azurerm_private_dns_txt_record.this) == 1
    error_message = "All six forward record types should plan."
  }

  assert {
    condition     = output.zone_name == "corp.example.internal"
    error_message = "The zone name should parse from the zone id."
  }

  assert {
    condition     = azurerm_private_dns_a_record.this["app"].ttl == 300
    error_message = "ttl should default to 300."
  }
}

run "renders_ptr_in_a_reverse_zone" {
  command = plan

  variables {
    private_dns_zone_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ldo-uks-tst-dns-01/providers/Microsoft.Network/privateDnsZones/70.10.in-addr.arpa"

    a_records     = {}
    aaaa_records  = {}
    cname_records = {}
    mx_records    = {}
    srv_records   = {}
    txt_records   = {}

    ptr_records = {
      "4.0" = { records = ["app.corp.example.internal"] }
    }
  }

  assert {
    condition     = azurerm_private_dns_ptr_record.this["4.0"].private_dns_zone_id == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ldo-uks-tst-dns-01/providers/Microsoft.Network/privateDnsZones/70.10.in-addr.arpa"
    error_message = "The PTR record should land in the reverse zone."
  }
}

run "warns_on_a_cname_name_collision" {
  command = plan

  variables {
    cname_records = {
      "app" = { record = "other.corp.example.internal" }
    }
  }

  expect_failures = [check.cname_names_do_not_collide]
}

run "warns_on_ptr_outside_a_reverse_zone" {
  command = plan

  variables {
    ptr_records = {
      "4.0" = { records = ["app.corp.example.internal"] }
    }
  }

  expect_failures = [check.ptr_records_live_in_a_reverse_zone]
}

run "rejects_an_empty_record_list" {
  command = plan

  variables {
    a_records = {
      "empty" = { records = [] }
    }
  }

  expect_failures = [var.a_records]
}

run "rejects_an_out_of_range_srv_port" {
  command = plan

  variables {
    srv_records = {
      "_bad._tcp" = {
        records = [{ priority = 0, weight = 0, port = 99999, target = "x.corp.example.internal" }]
      }
    }
  }

  expect_failures = [var.srv_records]
}

# azurerm 5 places a record by its zone's id, where 4.x took the zone name and resource group. Every
# record type must take the zone id the caller passed.
run "records_take_the_zone_id" {
  command = plan

  variables {
    ptr_records = {
      "4.0" = { records = ["app.corp.example.internal"] }
    }
  }

  expect_failures = [check.ptr_records_live_in_a_reverse_zone]

  assert {
    condition = alltrue([
      for id in [
        azurerm_private_dns_a_record.this["app"].private_dns_zone_id,
        azurerm_private_dns_aaaa_record.this["app-v6"].private_dns_zone_id,
        azurerm_private_dns_cname_record.this["www"].private_dns_zone_id,
        azurerm_private_dns_mx_record.this["@"].private_dns_zone_id,
        azurerm_private_dns_ptr_record.this["4.0"].private_dns_zone_id,
        azurerm_private_dns_srv_record.this["_ldap._tcp"].private_dns_zone_id,
        azurerm_private_dns_txt_record.this["@"].private_dns_zone_id,
      ] : id == var.private_dns_zone_id
    ])
    error_message = "Every record type should take private_dns_zone_id."
  }
}

# 4.x parsed the zone name and resource group out of the id, so an id with other segment casing
# worked; it must still reach the provider in the form Azure returns.
run "normalises_the_zone_id_casing" {
  command = plan

  variables {
    private_dns_zone_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourcegroups/rg-ldo-uks-tst-dns-01/providers/microsoft.network/privatednszones/corp.example.internal"
  }

  assert {
    condition     = azurerm_private_dns_a_record.this["app"].private_dns_zone_id == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ldo-uks-tst-dns-01/providers/Microsoft.Network/privateDnsZones/corp.example.internal"
    error_message = "The zone id should be rebuilt in Azure's casing before it reaches the provider."
  }
}
