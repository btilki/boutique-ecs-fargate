# ALB + ACM + HTTP→HTTPS redirect. Target group ready for frontend (topic 07).
# Setup Topic 05

variable "name" {
  type        = string
  description = "Name prefix"
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "hostname" {
  type        = string
  description = "Public hostname for the storefront, e.g. boutique-ecs.biroltilki.art"
}

variable "route53_zone_id" {
  type        = string
  description = "Route53 public hosted zone ID for ACM DNS validation + alias record. Empty = skip DNS records (manual validation)."
  default     = ""
}

variable "enable_https_listener" {
  type        = bool
  description = "Create HTTPS listener. Path A (Route53): usually true via validation. Path B (Namecheap): set true only after ACM status is Issued."
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}

resource "aws_security_group" "alb" {
  name        = "${var.name}-alb"
  description = "ALB ingress 80/443"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All egress for ALB targets and health"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name}-alb-sg" })
}

resource "aws_lb" "this" {
  name                       = substr(replace("${var.name}-alb", "_", "-"), 0, 32)
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb.id]
  subnets                    = var.public_subnet_ids
  drop_invalid_header_fields = true
  tags                       = merge(var.tags, { Name = "${var.name}-alb" })
}

resource "aws_lb_target_group" "frontend" {
  name        = substr(replace("${var.name}-fe", "_", "-"), 0, 32)
  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200-399"
  }

  tags = merge(var.tags, { Name = "${var.name}-frontend-tg" })
}

# Second TG for ECS native blue/green / traffic shift proofs (topic 10).
resource "aws_lb_target_group" "frontend_green" {
  name        = substr(replace("${var.name}-fe-g", "_", "-"), 0, 32)
  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200-399"
  }

  tags = merge(var.tags, { Name = "${var.name}-frontend-green-tg" })
}

resource "aws_acm_certificate" "this" {
  domain_name       = var.hostname
  validation_method = "DNS"
  tags              = merge(var.tags, { Name = "${var.name}-cert" })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "cert_validation" {
  for_each = var.route53_zone_id == "" ? {} : {
    for dvo in aws_acm_certificate.this.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = var.route53_zone_id
}

# Path A (Route53): wait for DNS validation in-account.
# Path B (Namecheap): do NOT block apply — create ACM CNAMEs manually, then set
# enable_https_listener=true once ACM is Issued (see setup topic 05).
resource "aws_acm_certificate_validation" "this" {
  count = var.route53_zone_id == "" ? 0 : 1

  certificate_arn         = aws_acm_certificate.this.arn
  validation_record_fqdns = [for r in aws_route53_record.cert_validation : r.fqdn]

  timeouts {
    create = "45m"
  }
}

locals {
  # HTTPS when Route53 validated the cert, or operator opted in after external DNS validation.
  https_enabled = var.route53_zone_id != "" || var.enable_https_listener
  https_certificate_arn = (
    var.route53_zone_id != "" ? aws_acm_certificate_validation.this[0].certificate_arn : aws_acm_certificate.this.arn
  )
}

# Until HTTPS exists: forward HTTP to the frontend TG so ECS can register targets.
# After HTTPS exists: redirect HTTP → HTTPS.
# Separate resources avoid the provider warning when type flips and target_group_arn lingers.
resource "aws_lb_listener" "http_forward" {
  count = local.https_enabled ? 0 : 1

  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }
}

resource "aws_lb_listener" "http_redirect" {
  count = local.https_enabled ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

moved {
  from = aws_lb_listener.http
  to   = aws_lb_listener.http_redirect[0]
}

data "aws_region" "current" {}

# HTTPS default rule carries dual-TG weighted forward (matches live ref after BG):
# green fe-g = 100, blue fe = 0. ECS BLUE_GREEN shifts these weights later.
resource "aws_lb_listener" "https" {
  count = local.https_enabled ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = local.https_certificate_arn

  default_action {
    type = "forward"

    forward {
      target_group {
        arn    = aws_lb_target_group.frontend.arn
        weight = 0
      }

      target_group {
        arn    = aws_lb_target_group.frontend_green.arn
        weight = 100
      }
    }
  }
}

# Provider has no first-class default-rule ARN on aws_lb_listener yet; ECS
# advancedConfiguration.production_listener_rule needs that ARN (live uses the default rule).
data "external" "https_default_rule" {
  count = local.https_enabled ? 1 : 0

  program = [
    "bash", "-ec",
    <<-EOT
      LISTENER_ARN='${aws_lb_listener.https[0].arn}'
      REGION='${data.aws_region.current.region}'
      RULE_ARN=$(aws elbv2 describe-rules \
        --listener-arn "$LISTENER_ARN" \
        --region "$REGION" \
        --query 'Rules[?IsDefault==`true`].RuleArn' \
        --output text)
      if [ -z "$RULE_ARN" ] || [ "$RULE_ARN" = "None" ]; then
        echo "failed to resolve default HTTPS listener rule ARN for $LISTENER_ARN" >&2
        exit 1
      fi
      printf '{"arn":"%s"}\n' "$RULE_ARN"
    EOT
  ]
}

resource "aws_route53_record" "alias" {
  count   = var.route53_zone_id == "" ? 0 : 1
  zone_id = var.route53_zone_id
  name    = var.hostname
  type    = "A"

  alias {
    name                   = aws_lb.this.dns_name
    zone_id                = aws_lb.this.zone_id
    evaluate_target_health = true
  }
}

output "alb_arn" {
  value = aws_lb.this.arn
}

output "alb_arn_suffix" {
  value = aws_lb.this.arn_suffix
}

output "alb_dns_name" {
  value = aws_lb.this.dns_name
}

output "alb_security_group_id" {
  value = aws_security_group.alb.id
}

output "frontend_target_group_arn" {
  value = aws_lb_target_group.frontend.arn
}

output "frontend_target_group_arn_suffix" {
  value = aws_lb_target_group.frontend.arn_suffix
}

output "frontend_green_target_group_arn" {
  value = aws_lb_target_group.frontend_green.arn
}

output "frontend_green_target_group_arn_suffix" {
  value = aws_lb_target_group.frontend_green.arn_suffix
}

output "frontend_https_listener_rule_arn" {
  description = "Default HTTPS listener rule ARN for ECS BLUE_GREEN advancedConfiguration (live production rule)"
  value       = local.https_enabled ? data.external.https_default_rule[0].result.arn : null
}

output "https_listener_arn" {
  value = local.https_enabled ? aws_lb_listener.https[0].arn : null
}

output "acm_certificate_arn" {
  value = aws_acm_certificate.this.arn
}

output "hostname" {
  value = var.hostname
}
