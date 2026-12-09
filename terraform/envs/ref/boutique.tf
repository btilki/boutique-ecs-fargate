# Boutique services + Service Connect (topic 07).
# Online Boutique frontend/checkout require currency/shipping/payment/email/ad/recommendation
# at process start (mustMapEnv + mustConnGRPC) — those services are included here.

resource "aws_service_discovery_http_namespace" "boutique" {
  name        = "${var.name_prefix}-ref"
  description = "Service Connect namespace for boutique-ecs-fargate ref"
  tags        = local.tags
}

resource "aws_security_group" "boutique_tasks" {
  name        = "${var.name_prefix}-tasks"
  description = "Boutique Fargate tasks - east-west + ALB to frontend"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "ALB to frontend"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [module.alb.alb_security_group_id]
  }

  ingress {
    description = "Tasks to tasks (Service Connect)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  egress {
    description = "Tasks egress via NAT for ECR pulls and AWS APIs"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags, { Name = "${var.name_prefix}-tasks" })
}

locals {
  images = {
    frontend       = var.image_frontend
    productcatalog = var.image_productcatalog
    cart           = var.image_cart
    checkout       = var.image_checkout
    redis_cart     = var.image_redis_cart
    currency       = var.image_currency
    recommendation = var.image_recommendation
    shipping       = var.image_shipping
    ad             = var.image_ad
    payment        = var.image_payment
    email          = var.image_email
  }
}

module "svc_redis_cart" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-redis-cart"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "redis-cart"
  container_image               = local.images.redis_cart
  container_port                = 6379
  port_name                     = "redis-cart"
  sc_dns_name                   = "redis-cart"
  app_protocol                  = "" # Redis is not HTTP/gRPC
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/redis-cart"
  cpu                           = "256"
  memory                        = "512"
  tags                          = local.tags
}

module "svc_productcatalog" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-productcatalog"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "productcatalog"
  container_image               = local.images.productcatalog
  container_port                = 3550
  port_name                     = "productcatalog"
  sc_dns_name                   = "productcatalog"
  app_protocol                  = "grpc"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/productcatalog"
  environment = {
    DISABLE_PROFILER = "1"
  }
  tags = local.tags
}

module "svc_currency" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-currency"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "currency"
  container_image               = local.images.currency
  container_port                = 7000
  port_name                     = "currency"
  sc_dns_name                   = "currency"
  app_protocol                  = "grpc"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/currency"
  environment = {
    DISABLE_PROFILER = "1"
    PORT             = "7000"
  }
  tags = local.tags
}

module "svc_shipping" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-shipping"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "shipping"
  container_image               = local.images.shipping
  container_port                = 50051
  port_name                     = "shipping"
  sc_dns_name                   = "shipping"
  app_protocol                  = "grpc"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/shipping"
  environment = {
    DISABLE_PROFILER = "1"
    PORT             = "50051"
  }
  tags = local.tags
}

module "svc_payment" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-payment"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "payment"
  container_image               = local.images.payment
  container_port                = 50051
  port_name                     = "payment"
  sc_dns_name                   = "payment"
  app_protocol                  = "grpc"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/payment"
  environment = {
    DISABLE_PROFILER = "1"
    PORT             = "50051"
  }
  tags = local.tags
}

module "svc_email" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-email"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "email"
  container_image               = local.images.email
  container_port                = 8080
  port_name                     = "email"
  sc_dns_name                   = "email"
  app_protocol                  = "grpc"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/email"
  environment = {
    DISABLE_PROFILER = "1"
    PORT             = "8080"
  }
  tags = local.tags
}

module "svc_recommendation" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-recommendation"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "recommendation"
  container_image               = local.images.recommendation
  container_port                = 8080
  port_name                     = "recommendation"
  sc_dns_name                   = "recommendation"
  app_protocol                  = "grpc"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/recommendation"
  environment = {
    DISABLE_PROFILER             = "1"
    PORT                         = "8080"
    PRODUCT_CATALOG_SERVICE_ADDR = "productcatalog:3550"
  }
  tags       = local.tags
  depends_on = [module.svc_productcatalog]
}

module "svc_ad" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-ad"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "ad"
  container_image               = local.images.ad
  container_port                = 9555
  port_name                     = "ad"
  sc_dns_name                   = "ad"
  app_protocol                  = "grpc"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/ad"
  cpu                           = "512"
  memory                        = "1024"
  environment = {
    PORT = "9555"
  }
  tags = local.tags
}

module "svc_cart" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-cart"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "cart"
  container_image               = local.images.cart
  container_port                = 7070
  port_name                     = "cart"
  sc_dns_name                   = "cart"
  app_protocol                  = "grpc"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/cart"
  environment = {
    REDIS_ADDR = "redis-cart:6379"
  }
  tags = local.tags

  depends_on = [module.svc_redis_cart]
}

module "svc_checkout" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-checkout"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "checkout"
  container_image               = local.images.checkout
  container_port                = 5050
  port_name                     = "checkout"
  sc_dns_name                   = "checkout"
  app_protocol                  = "grpc"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  log_group_name                = "/ecs/${var.name_prefix}/checkout"
  environment = {
    DISABLE_PROFILER             = "1"
    PRODUCT_CATALOG_SERVICE_ADDR = "productcatalog:3550"
    CART_SERVICE_ADDR            = "cart:7070"
    CURRENCY_SERVICE_ADDR        = "currency:7000"
    SHIPPING_SERVICE_ADDR        = "shipping:50051"
    PAYMENT_SERVICE_ADDR         = "payment:50051"
    EMAIL_SERVICE_ADDR           = "email:8080"
  }
  tags = local.tags

  depends_on = [
    module.svc_productcatalog,
    module.svc_cart,
    module.svc_currency,
    module.svc_shipping,
    module.svc_payment,
    module.svc_email,
  ]
}

module "svc_frontend" {
  source = "../../modules/ecs_service"

  name                          = "${var.name_prefix}-frontend"
  cluster_arn                   = module.ecs_cluster.cluster_arn
  cluster_name                  = module.ecs_cluster.cluster_name
  subnet_ids                    = module.vpc.private_subnet_ids
  security_group_ids            = [aws_security_group.boutique_tasks.id]
  execution_role_arn            = module.secrets.execution_role_arn
  task_role_arn                 = module.secrets.task_role_arn
  container_name                = "frontend"
  container_image               = local.images.frontend
  container_port                = 8080
  port_name                     = "frontend"
  sc_dns_name                   = "frontend"
  app_protocol                  = "http"
  service_connect_namespace_arn = aws_service_discovery_http_namespace.boutique.arn
  target_group_arn              = module.alb.frontend_target_group_arn
  # Native BLUE_GREEN (live ref: bake 2, dual TG advancedConfiguration, infra LB role).
  deployment_strategy          = "BLUE_GREEN"
  bake_time_in_minutes         = 2
  alternate_target_group_arn   = module.alb.frontend_green_target_group_arn
  production_listener_rule_arn = module.alb.frontend_https_listener_rule_arn
  ecs_infrastructure_role_arn  = module.iam_ecs_infra_lb.role_arn
  log_group_name               = "/ecs/${var.name_prefix}/frontend"
  cpu                          = "512"
  memory                       = "1024"
  environment = {
    ENABLE_PROFILER                 = "0"
    ENV_PLATFORM                    = "aws"
    PRODUCT_CATALOG_SERVICE_ADDR    = "productcatalog:3550"
    CURRENCY_SERVICE_ADDR           = "currency:7000"
    CART_SERVICE_ADDR               = "cart:7070"
    RECOMMENDATION_SERVICE_ADDR     = "recommendation:8080"
    CHECKOUT_SERVICE_ADDR           = "checkout:5050"
    SHIPPING_SERVICE_ADDR           = "shipping:50051"
    AD_SERVICE_ADDR                 = "ad:9555"
    SHOPPING_ASSISTANT_SERVICE_ADDR = "shoppingassistant:8080"
  }
  tags = local.tags

  depends_on = [
    module.svc_productcatalog,
    module.svc_cart,
    module.svc_checkout,
    module.svc_currency,
    module.svc_recommendation,
    module.svc_shipping,
    module.svc_ad,
    module.alb,
    module.iam_ecs_infra_lb,
  ]
}
