# check blocks run after every plan and apply and emit a warning (without blocking) when an
# invariant is violated.

# A CNAME must not coexist with any other record of the same name (RFC 1034); Azure rejects
# some collisions late and resolvers behave unpredictably on the rest, so surface it at plan.
check "cname_names_do_not_collide" {
  assert {
    condition = alltrue([
      for name in keys(var.cname_records) :
      !contains(keys(var.a_records), name) &&
      !contains(keys(var.aaaa_records), name) &&
      !contains(keys(var.mx_records), name) &&
      !contains(keys(var.srv_records), name) &&
      !contains(keys(var.txt_records), name)
    ])
    error_message = "A CNAME shares its name with another record type in this call; CNAMEs must be the only record at their name."
  }
}

# PTR records only make sense in a reverse zone; everything else only makes sense outside one.
# The zone kind is not knowable at plan time from the id alone when it is computed, so this is
# a warning on the literal zone name rather than a hard failure.
check "ptr_records_live_in_a_reverse_zone" {
  assert {
    condition = (
      length(var.ptr_records) == 0 ||
      can(regex("(in-addr|ip6)\\.arpa$", local.zone_name))
    )
    error_message = "PTR records are declared but the zone does not look like a reverse (in-addr.arpa / ip6.arpa) zone."
  }
}
