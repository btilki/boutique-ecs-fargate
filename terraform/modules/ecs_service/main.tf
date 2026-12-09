# Reusable ECS Fargate service + task definition (+ optional ALB + Service Connect).
# Setup Topic 07 · ADR-0003

variable "name" {
  type = string
}

variable "cluster_arn" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

variable "execution_role_arn" {
  type = string
}

variable "task_role_arn" {
  type = string
}

variable "cpu" {
  type    = string
  default = "256"
}

variable "memory" {
  type    = string
  default = "512"
}

variable "container_name" {
  type = string
}

variable "container_image" {
  type = string
}

variable "container_port" {
  type = number
}

variable "port_name" {
  type        = string
  description = "Service Connect port name"
}

variable "app_protocol" {
  type        = string
  description = "Service Connect appProtocol: http, http2, or grpc. Empty omits the field (TCP)."
  default     = "http"
}

variable "environment" {
  type    = map(string)
  default = {}
}

variable "secrets" {
  type = list(object({
    name      = string
    valueFrom = string
  }))
  default = []
}

variable "assign_public_ip" {
  type    = bool
  default = false
}

variable "desired_count" {
  type    = number
  default = 1
}

variable "service_connect_namespace_arn" {
  type    = string
  default = null
}

variable "enable_service_connect" {
  type    = bool
  default = true
}

variable "sc_dns_name" {
  type    = string
  default = null
}

variable "target_group_arn" {
  type    = string
  default = null
}

variable "deployment_strategy" {
  type        = string
  description = "ROLLING (default) or BLUE_GREEN (frontend progressive delivery)."
  default     = "ROLLING"
}

variable "bake_time_in_minutes" {
  type        = number
  description = "Bake time for BLUE_GREEN (required by ECS when strategy is BLUE_GREEN)."
  default     = 2
}

variable "alternate_target_group_arn" {
  type        = string
  description = "Green / alternate TG ARN for BLUE_GREEN advancedConfiguration."
  default     = null
}

variable "production_listener_rule_arn" {
  type        = string
  description = "ALB listener rule ARN whose forward action includes blue+green TGs."
  default     = null
}

variable "ecs_infrastructure_role_arn" {
  type        = string
  description = "IAM role ARN ECS assumes to shift ALB weights (AmazonECSInfrastructureRolePolicyForLoadBalancers)."
  default     = null
}

variable "enable_execute_command" {
  type    = bool
  default = false
}

variable "log_group_name" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "enable_circuit_breaker" {
  type    = bool
  default = true
}

variable "circuit_breaker_rollback" {
  type    = bool
  default = true
}

resource "aws_cloudwatch_log_group" "this" {
  name              = var.log_group_name
  retention_in_days = 365
  tags              = var.tags
}

locals {
  env_list = [for k, v in var.environment : { name = k, value = v }]
}

resource "aws_ecs_task_definition" "this" {
  family                   = var.name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = var.task_role_arn

  container_definitions = jsonencode([
    {
      name      = var.container_name
      image     = var.container_image
      essential = true
      portMappings = [
        merge(
          {
            containerPort = var.container_port
            hostPort      = var.container_port
            protocol      = "tcp"
            name          = var.port_name
          },
          var.app_protocol != "" ? { appProtocol = var.app_protocol } : {}
        )
      ]
      environment = local.env_list
      secrets     = var.secrets
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.this.name
          awslogs-region        = data.aws_region.current.region
          awslogs-stream-prefix = var.container_name
        }
      }
    }
  ])

  tags = var.tags
}

data "aws_region" "current" {}

# Service Connect locks applicationProtocol after create — changing it requires replace.
resource "terraform_data" "sc_app_protocol" {
  input = var.app_protocol
}

resource "aws_ecs_service" "this" {
  name            = var.name
  cluster         = var.cluster_arn
  task_definition = aws_ecs_task_definition.this.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  enable_execute_command = var.enable_execute_command

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = var.security_group_ids
    assign_public_ip = var.assign_public_ip
  }

  dynamic "load_balancer" {
    for_each = var.target_group_arn == null ? [] : [var.target_group_arn]
    content {
      target_group_arn = load_balancer.value
      container_name   = var.container_name
      container_port   = var.container_port

      dynamic "advanced_configuration" {
        for_each = (
          var.deployment_strategy == "BLUE_GREEN" &&
          var.alternate_target_group_arn != null &&
          var.production_listener_rule_arn != null &&
          var.ecs_infrastructure_role_arn != null
        ) ? [1] : []
        content {
          alternate_target_group_arn = var.alternate_target_group_arn
          production_listener_rule   = var.production_listener_rule_arn
          role_arn                   = var.ecs_infrastructure_role_arn
        }
      }
    }
  }

  deployment_maximum_percent         = 200
  deployment_minimum_healthy_percent = 100

  deployment_configuration {
    strategy             = var.deployment_strategy
    bake_time_in_minutes = var.deployment_strategy == "BLUE_GREEN" ? var.bake_time_in_minutes : null
  }

  dynamic "deployment_circuit_breaker" {
    for_each = var.enable_circuit_breaker ? [1] : []
    content {
      enable   = true
      rollback = var.circuit_breaker_rollback
    }
  }

  dynamic "service_connect_configuration" {
    for_each = var.enable_service_connect && var.service_connect_namespace_arn != null ? [1] : []
    content {
      enabled   = true
      namespace = var.service_connect_namespace_arn
      service {
        port_name = var.port_name
        client_alias {
          port     = var.container_port
          dns_name = coalesce(var.sc_dns_name, var.port_name)
        }
      }
    }
  }

  lifecycle {
    ignore_changes       = [desired_count]
    replace_triggered_by = [terraform_data.sc_app_protocol]
  }

  tags = var.tags
}

# CPU autoscaling stub
resource "aws_appautoscaling_target" "ecs" {
  max_capacity       = 2
  min_capacity       = 1
  resource_id        = "service/${var.cluster_name}/${aws_ecs_service.this.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "cpu" {
  name               = "${var.name}-cpu"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 70
  }
}

output "service_name" {
  value = aws_ecs_service.this.name
}

output "task_definition_arn" {
  value = aws_ecs_task_definition.this.arn
}
