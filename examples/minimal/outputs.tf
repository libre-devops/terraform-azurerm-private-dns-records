output "a_record_fqdns" {
  description = "Map of A record name to FQDN."
  value       = module.private_dns_records.a_record_fqdns
}
