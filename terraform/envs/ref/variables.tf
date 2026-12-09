variable "name_prefix" {
  type        = string
  description = "Resource name prefix"
  default     = "boutique-ecs-fargate"
}

variable "vpc_cidr" {
  type    = string
  default = "10.40.0.0/16"
}

variable "github_org" {
  type        = string
  description = "GitHub org or user (REQUIRED — set in terraform.tfvars)"
}

variable "github_repo" {
  type    = string
  default = "boutique-ecs-fargate"
}

variable "github_branch" {
  type    = string
  default = "main"
}

variable "github_owner_id" {
  type        = string
  description = "GitHub owner numeric ID (immutable OIDC). gh api user --jq .id or .owner.id"
  default     = ""
}

variable "github_repository_id" {
  type        = string
  description = "GitHub repository numeric ID (immutable OIDC). gh api repos/OWNER/REPO --jq .id"
  default     = ""
}

variable "hostname" {
  type        = string
  description = "Public storefront hostname (REQUIRED for ALB/ACM)"
}

variable "route53_zone_id" {
  type        = string
  description = "Route53 zone ID for ACM DNS validation + alias. Empty = manual DNS validation."
  default     = ""
}

variable "enable_https_listener" {
  type        = bool
  description = "Path B (Namecheap): set true only after ACM certificate status is Issued."
  default     = false
}

# Topic 07 — image URIs (public bootstrap). Override with ECR digests after topic 08.
variable "image_frontend" {
  type = string
  # Live ref frontend :6 — digest for tag v0.10.5-63ec886 (see services/images.yaml).
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/frontend@sha256:e48dc22188abec301b418b83f8ce0dc7cdde75145d1c247c922d500274240ff2"
}

variable "image_productcatalog" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/productcatalog:v0.10.5-src"
}

variable "image_cart" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/cart:v0.10.5-src"
}

variable "image_checkout" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/checkout:v0.10.5-src"
}

variable "image_redis_cart" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/redis-cart:v0.10.5-src"
}

variable "image_currency" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/currency:v0.10.5-src"
}

variable "image_recommendation" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/recommendation:v0.10.5-src"
}

variable "image_shipping" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/shipping:v0.10.5-src"
}

variable "image_ad" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/ad:v0.10.5-src"
}

variable "image_payment" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/payment:v0.10.5-src"
}

variable "image_email" {
  type    = string
  default = "868480224481.dkr.ecr.eu-central-1.amazonaws.com/boutique-ecs-fargate/email:v0.10.5-src"
}
