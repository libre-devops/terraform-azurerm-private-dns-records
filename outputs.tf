output "a_record_fqdns" {
  description = "Map of A record name to its FQDN."
  value       = { for k, v in azurerm_private_dns_a_record.this : k => v.fqdn }
}

output "a_record_ids" {
  description = "Map of A record name to its id."
  value       = { for k, v in azurerm_private_dns_a_record.this : k => v.id }
}

output "aaaa_record_fqdns" {
  description = "Map of AAAA record name to its FQDN."
  value       = { for k, v in azurerm_private_dns_aaaa_record.this : k => v.fqdn }
}

output "aaaa_record_ids" {
  description = "Map of AAAA record name to its id."
  value       = { for k, v in azurerm_private_dns_aaaa_record.this : k => v.id }
}

output "cname_record_fqdns" {
  description = "Map of CNAME record name to its FQDN."
  value       = { for k, v in azurerm_private_dns_cname_record.this : k => v.fqdn }
}

output "cname_record_ids" {
  description = "Map of CNAME record name to its id."
  value       = { for k, v in azurerm_private_dns_cname_record.this : k => v.id }
}

output "mx_record_ids" {
  description = "Map of MX record name to its id."
  value       = { for k, v in azurerm_private_dns_mx_record.this : k => v.id }
}

output "ptr_record_fqdns" {
  description = "Map of PTR record name to its FQDN."
  value       = { for k, v in azurerm_private_dns_ptr_record.this : k => v.fqdn }
}

output "ptr_record_ids" {
  description = "Map of PTR record name to its id."
  value       = { for k, v in azurerm_private_dns_ptr_record.this : k => v.id }
}

output "srv_record_ids" {
  description = "Map of SRV record name to its id."
  value       = { for k, v in azurerm_private_dns_srv_record.this : k => v.id }
}

output "txt_record_ids" {
  description = "Map of TXT record name to its id."
  value       = { for k, v in azurerm_private_dns_txt_record.this : k => v.id }
}

output "zone_name" {
  description = "The zone name parsed from private_dns_zone_id, for callers building FQDNs."
  value       = local.zone_name
}
