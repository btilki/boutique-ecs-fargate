# GitHub Actions OIDC → IAM roles (push / deploy / destroy).
# Setup Topic 04 · ADR-0002 — no long-lived CI keys

variable "name" {
  type        = string
  description = "Name prefix"
}

variable "github_org" {
  type        = string
  description = "GitHub org or user that owns the repo"
}

variable "github_repo" {
  type        = string
  description = "Repository name"
  default     = "boutique-ecs-fargate"
}

variable "github_branch" {
  type        = string
  description = "Branch allowed to assume roles (pin for deploy/destroy)"
  default     = "main"
}

variable "github_owner_id" {
  type        = string
  description = "GitHub owner (user/org) numeric ID for immutable OIDC sub. Required for repos created after 2026-07-15 or with use_immutable_subject."
  default     = ""
}

variable "github_repository_id" {
  type        = string
  description = "GitHub repository numeric ID for immutable OIDC sub."
  default     = ""
}

variable "ecr_repository_arns" {
  type        = list(string)
  description = "ECR ARNs the push role may write to"
}

variable "tags" {
  type    = map(string)
  default = {}
}

locals {
  oidc_provider_url = "token.actions.githubusercontent.com"
  # Name-only (legacy) vs immutable (owner@id/repo@id) — GitHub emits one format per repo.
  use_immutable_sub = var.github_owner_id != "" && var.github_repository_id != ""
  repo_subject = local.use_immutable_sub ? (
    "repo:${var.github_org}@${var.github_owner_id}/${var.github_repo}@${var.github_repository_id}"
  ) : "repo:${var.github_org}/${var.github_repo}"
  sub_branch   = "${local.repo_subject}:ref:refs/heads/${var.github_branch}"
  sub_repo_any = "${local.repo_subject}:*"
}

data "tls_certificate" "github" {
  url = "https://${local.oidc_provider_url}"
}

resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://${local.oidc_provider_url}"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.github.certificates[0].sha1_fingerprint]
  tags            = merge(var.tags, { Name = "${var.name}-github-oidc" })
}

data "aws_iam_policy_document" "assume_push" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_url}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider_url}:sub"
      values   = [local.sub_branch, local.sub_repo_any]
    }
  }
}

data "aws_iam_policy_document" "assume_deploy" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_url}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_url}:sub"
      values   = [local.sub_branch]
    }
  }
}

resource "aws_iam_role" "push" {
  name               = "${var.name}-gha-ecr-push"
  assume_role_policy = data.aws_iam_policy_document.assume_push.json
  tags               = merge(var.tags, { Name = "${var.name}-gha-ecr-push" })
}

resource "aws_iam_role" "deploy" {
  name               = "${var.name}-gha-ecs-deploy"
  assume_role_policy = data.aws_iam_policy_document.assume_deploy.json
  tags               = merge(var.tags, { Name = "${var.name}-gha-ecs-deploy" })
}

resource "aws_iam_role" "destroy" {
  name               = "${var.name}-gha-destroy"
  assume_role_policy = data.aws_iam_policy_document.assume_deploy.json
  tags               = merge(var.tags, { Name = "${var.name}-gha-destroy" })
}

data "aws_iam_policy_document" "ecr_push" {
  statement {
    sid    = "EcrAuth"
    effect = "Allow"
    actions = [
      "ecr:GetAuthorizationToken",
    ]
    resources = ["*"]
  }
  statement {
    sid    = "EcrPush"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:CompleteLayerUpload",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:DescribeRepositories",
      "ecr:DescribeImages",
      "ecr:ListImages",
    ]
    resources = var.ecr_repository_arns
  }
}

resource "aws_iam_role_policy" "push" {
  name   = "ecr-push"
  role   = aws_iam_role.push.id
  policy = data.aws_iam_policy_document.ecr_push.json
}

# Deploy permissions are intentionally narrow stubs — expanded in topics 07–10
# when task definitions and services exist. TODO(topic-09): tighten to service ARNs.
data "aws_iam_policy_document" "ecs_deploy" {
  statement {
    sid    = "EcsDeployStub"
    effect = "Allow"
    actions = [
      "ecs:DescribeClusters",
      "ecs:DescribeServices",
      "ecs:DescribeTaskDefinition",
      "ecs:RegisterTaskDefinition",
      "ecs:UpdateService",
      "ecs:ListTasks",
      "ecs:DescribeTasks",
      "iam:PassRole",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "deploy" {
  name   = "ecs-deploy-stub"
  role   = aws_iam_role.deploy.id
  policy = data.aws_iam_policy_document.ecs_deploy.json
}

# Destroy role — used only by manual workflow_dispatch (topic 14) or equivalent local admin.
# Full-stack terraform destroy needs wide service coverage; not production-tight least privilege.
# Mitigations: branch-pinned trust, confirm=destroy-ref gate, no schedule.
data "aws_iam_policy_document" "destroy" {
  statement {
    sid    = "DestroyStackServices"
    effect = "Allow"
    actions = [
      "ecs:*",
      "ec2:*",
      "elasticloadbalancing:*",
      "ecr:*",
      "logs:*",
      "cloudwatch:*",
      "application-autoscaling:*",
      "servicediscovery:*",
      "secretsmanager:*",
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:DeleteParameter",
      "ssm:DescribeParameters",
      "iam:GetRole",
      "iam:GetRolePolicy",
      "iam:ListRolePolicies",
      "iam:ListAttachedRolePolicies",
      "iam:DeleteRole",
      "iam:DeleteRolePolicy",
      "iam:DetachRolePolicy",
      "iam:ListInstanceProfilesForRole",
      "iam:PassRole",
      "route53:ChangeResourceRecordSets",
      "route53:GetChange",
      "route53:ListResourceRecordSets",
      "route53:ListHostedZones",
      "acm:DescribeCertificate",
      "acm:ListCertificates",
      "acm:DeleteCertificate",
      "acm:ListTagsForCertificate",
      "s3:ListBucket",
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:DeleteItem",
      "dynamodb:DescribeTable",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "destroy" {
  name   = "destroy-stack"
  role   = aws_iam_role.destroy.id
  policy = data.aws_iam_policy_document.destroy.json
}

output "oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.github.arn
}

output "push_role_arn" {
  value = aws_iam_role.push.arn
}

output "deploy_role_arn" {
  value = aws_iam_role.deploy.arn
}

output "destroy_role_arn" {
  value = aws_iam_role.destroy.arn
}
