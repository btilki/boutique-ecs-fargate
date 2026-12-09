# Topic 11 — CloudWatch alarms + dashboard

module "observability" {
  source = "../../modules/observability"

  name                             = var.name_prefix
  alb_arn_suffix                   = module.alb.alb_arn_suffix
  frontend_target_group_arn_suffix = module.alb.frontend_target_group_arn_suffix
  ecs_cluster_name                 = module.ecs_cluster.cluster_name
  frontend_service_name            = module.svc_frontend.service_name
  tags                             = local.tags
}
