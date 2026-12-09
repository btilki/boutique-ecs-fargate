# ECS infrastructure role for native blue/green / linear / canary ALB weight shifts.
# Attaches AmazonECSInfrastructureRolePolicyForLoadBalancers (topic 10).

variable "name" {
  type        = string
  description = "Role name prefix (creates {name}-ecs-infra-lb)"
}

variable "tags" {
  type    = map(string)
  default = {}
}

data "aws_iam_policy_document" "assume" {
  statement {
    sid     = "AllowECSAssume"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.name}-ecs-infra-lb"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = merge(var.tags, { Name = "${var.name}-ecs-infra-lb" })
}

resource "aws_iam_role_policy_attachment" "load_balancers" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonECSInfrastructureRolePolicyForLoadBalancers"
}

output "role_arn" {
  value = aws_iam_role.this.arn
}

output "role_name" {
  value = aws_iam_role.this.name
}
