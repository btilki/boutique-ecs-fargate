# ECR repositories for Boutique core images (+ redis-cart).
# Setup Topic 04 · scan-on-push enabled

variable "name_prefix" {
  type        = string
  description = "Repository name prefix, e.g. boutique-ecs"
}

variable "repositories" {
  type        = list(string)
  description = "Short service names"
  default = [
    "frontend",
    "productcatalog",
    "cart",
    "checkout",
    "redis-cart",
    # Required so frontend/checkout can boot (Online Boutique mustMapEnv / mustConnGRPC).
    "currency",
    "recommendation",
    "shipping",
    "ad",
    "payment",
    "email",
  ]
}

variable "tags" {
  type    = map(string)
  default = {}
}

resource "aws_ecr_repository" "this" {
  for_each             = toset(var.repositories)
  name                 = "${var.name_prefix}/${each.key}"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}/${each.key}" })
}

output "repository_urls" {
  value = { for k, r in aws_ecr_repository.this : k => r.repository_url }
}

output "repository_arns" {
  value = [for r in aws_ecr_repository.this : r.arn]
}
