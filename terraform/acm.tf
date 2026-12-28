data "aws_route53_zone" "domain" {
  private_zone = false
  zone_id      = var.zone_id
}

resource "aws_acm_certificate" "cert" {
  domain_name       = local.domain_name
  validation_method = "DNS"

  tags = {
    Name    = "foam certificate for ${var.env}"
    stage   = var.env
    service = "foam"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "cloudflare_dns_record" "cert_validation" {
  for_each = {
    for o in aws_acm_certificate.cert.domain_validation_options : o.domain_name => o
  }

  zone_id = var.cloudflare_zone_id
  name    = trimsuffix(each.value.resource_record_name, ".")
  type    = "CNAME"
  content = trimsuffix(each.value.resource_record_value, ".")
  ttl     = 1
  proxied = false
  comment = "${var.project_name} certificate validation for ${var.env}"
}

resource "aws_acm_certificate_validation" "cert" {
  certificate_arn         = aws_acm_certificate.cert.arn
  validation_record_fqdns = [for r in cloudflare_dns_record.cert_validation : r.name]

  timeouts {
    create = "10m"
  }
}
