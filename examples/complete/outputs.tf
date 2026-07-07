output "forward_fqdns" {
  description = "A and CNAME FQDNs in the forward zone."
  value = {
    a     = module.forward_records.a_record_fqdns
    cname = module.forward_records.cname_record_fqdns
  }
}

output "ptr_record_fqdns" {
  description = "PTR FQDNs in the reverse zone."
  value       = module.reverse_records.ptr_record_fqdns
}
