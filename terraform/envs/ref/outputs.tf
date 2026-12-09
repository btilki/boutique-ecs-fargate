output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "ecs_cluster_name" {
  value = module.ecs_cluster.cluster_name
}

output "ecs_cluster_arn" {
  value = module.ecs_cluster.cluster_arn
}

output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

output "gha_push_role_arn" {
  value = module.iam_github_oidc.push_role_arn
}

output "gha_deploy_role_arn" {
  value = module.iam_github_oidc.deploy_role_arn
}

output "gha_destroy_role_arn" {
  value = module.iam_github_oidc.destroy_role_arn
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "alb_security_group_id" {
  value = module.alb.alb_security_group_id
}

output "frontend_target_group_arn" {
  value = module.alb.frontend_target_group_arn
}

output "frontend_green_target_group_arn" {
  value = module.alb.frontend_green_target_group_arn
}

output "frontend_https_listener_rule_arn" {
  value = module.alb.frontend_https_listener_rule_arn
}

output "ecs_infra_lb_role_arn" {
  value = module.iam_ecs_infra_lb.role_arn
}

output "acm_certificate_arn" {
  value = module.alb.acm_certificate_arn
}

output "hostname" {
  value = module.alb.hostname
}

output "redis_secret_arn" {
  value = module.secrets.redis_secret_arn
}

output "ecs_execution_role_arn" {
  value = module.secrets.execution_role_arn
}

output "ecs_task_role_arn" {
  value = module.secrets.task_role_arn
}

output "service_connect_namespace_arn" {
  value = aws_service_discovery_http_namespace.boutique.arn
}

output "frontend_service_name" {
  value = module.svc_frontend.service_name
}

output "cloudwatch_alarm_names" {
  value = module.observability.alarm_names
}

output "cloudwatch_dashboard_name" {
  value = module.observability.dashboard_name
}
