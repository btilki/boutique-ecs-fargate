# Environment `ref` — foundation (topics 04–05+).
# Secrets / Boutique services arrive in later topics.

# Pin zone identity (CKV_AWS_394). Provider region is eu-central-1 (versions.tf).
data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "zone-name"
    values = ["eu-central-1a", "eu-central-1b"]
  }
}

locals {
  azs = data.aws_availability_zones.available.names
  tags = {
    Project     = "boutique-ecs-fargate"
    Environment = "ref"
  }
}

module "vpc" {
  source = "../../modules/vpc"
  name   = var.name_prefix
  cidr   = var.vpc_cidr
  azs    = local.azs
  tags   = local.tags
}

module "ecr" {
  source      = "../../modules/ecr"
  name_prefix = var.name_prefix
  tags        = local.tags
}

module "ecs_cluster" {
  source = "../../modules/ecs_cluster"
  name   = "${var.name_prefix}-ref"
  tags   = local.tags
}

module "iam_github_oidc" {
  source               = "../../modules/iam_github_oidc"
  name                 = var.name_prefix
  github_org           = var.github_org
  github_repo          = var.github_repo
  github_branch        = var.github_branch
  github_owner_id      = var.github_owner_id
  github_repository_id = var.github_repository_id
  ecr_repository_arns  = module.ecr.repository_arns
  tags                 = local.tags
}

module "alb" {
  source                = "../../modules/alb"
  name                  = var.name_prefix
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  hostname              = var.hostname
  route53_zone_id       = var.route53_zone_id
  enable_https_listener = var.enable_https_listener
  tags                  = local.tags
}

module "iam_ecs_infra_lb" {
  source = "../../modules/iam_ecs_infra_lb"
  name   = var.name_prefix
  tags   = local.tags
}

module "secrets" {
  source = "../../modules/secrets"
  name   = var.name_prefix
  tags   = local.tags
}
