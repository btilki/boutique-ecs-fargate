# Module: ecs_service

Purpose: one Fargate service + task definition, CloudWatch logs, optional ALB attachment, Service Connect client alias, and CPU target-tracking autoscaling (ECSServiceAverageCPUUtilization at 70%, min 1 / max 2).

Optional progressive delivery: set `deployment_strategy = "BLUE_GREEN"` with `alternate_target_group_arn`, `production_listener_rule_arn`, and `ecs_infrastructure_role_arn` (see `iam_ecs_infra_lb`). Bake time defaults to 2 minutes.

Used by topic 07 for Boutique services; frontend enables `BLUE_GREEN` (topic 10).
