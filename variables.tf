variable "a_records" {
  description = "Map of A records keyed by record name (a DNS label, @ for the apex): IPv4 addresses with a ttl."
  type = map(object({
    ttl     = optional(number, 300)
    records = list(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for r in values(var.a_records) : length(r.records) > 0])
    error_message = "Every A record needs at least one address."
  }
}

variable "aaaa_records" {
  description = "Map of AAAA records keyed by record name: IPv6 addresses with a ttl."
  type = map(object({
    ttl     = optional(number, 300)
    records = list(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for r in values(var.aaaa_records) : length(r.records) > 0])
    error_message = "Every AAAA record needs at least one address."
  }
}

variable "cname_records" {
  description = "Map of CNAME records keyed by record name: a single canonical target each (DNS allows exactly one)."
  type = map(object({
    ttl    = optional(number, 300)
    record = string
  }))
  default = {}
}

variable "mx_records" {
  description = "Map of MX records keyed by record name (@ is the usual apex): preference and exchange pairs."
  type = map(object({
    ttl = optional(number, 300)

    records = list(object({
      preference = number
      exchange   = string
    }))
  }))
  default = {}

  validation {
    condition     = alltrue([for r in values(var.mx_records) : length(r.records) > 0])
    error_message = "Every MX record needs at least one preference and exchange pair."
  }
}

variable "private_dns_zone_id" {
  description = "Id of the private DNS zone the records land in (one zone per module call, per the pass-ids principle); each record is placed by it, and the zone name is parsed from it. For PTR records pass a reverse (in-addr.arpa / ip6.arpa) zone id."
  type        = string
}

variable "ptr_records" {
  description = "Map of PTR records keyed by record name (the host octets within a reverse zone, for example 4.0): target FQDNs. Compose with a reverse in-addr.arpa zone."
  type = map(object({
    ttl     = optional(number, 300)
    records = list(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for r in values(var.ptr_records) : length(r.records) > 0])
    error_message = "Every PTR record needs at least one target FQDN."
  }
}

variable "srv_records" {
  description = "Map of SRV records keyed by record name (_service._proto form): priority, weight, port, and target entries."
  type = map(object({
    ttl = optional(number, 300)

    records = list(object({
      priority = number
      weight   = number
      port     = number
      target   = string
    }))
  }))
  default = {}

  validation {
    condition     = alltrue([for r in values(var.srv_records) : length(r.records) > 0])
    error_message = "Every SRV record needs at least one entry."
  }

  validation {
    condition = alltrue(flatten([
      for r in values(var.srv_records) : [
        for e in r.records : e.port >= 1 && e.port <= 65535
      ]
    ]))
    error_message = "SRV ports must be between 1 and 65535."
  }
}

variable "tags" {
  description = "Tags applied to all records."
  type        = map(string)
  default     = {}
}

variable "txt_records" {
  description = "Map of TXT records keyed by record name: one or more string values (long values can be split across entries)."
  type = map(object({
    ttl    = optional(number, 300)
    values = list(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for r in values(var.txt_records) : length(r.values) > 0])
    error_message = "Every TXT record needs at least one value."
  }
}
