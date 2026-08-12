# ============================================================
# Sentrio Practice — Main Composition
# Orchestrates 5 ECS Clusters, ALB Routing, Target Groups & Services
# ============================================================

# 1. Networking Foundation (VPC, Subnets, Gateway, Security Groups)
module "networking" {
  source      = "../../modules/networking"
  app_name    = var.app_name
  environment = var.environment
}

# 2. ECR Registry (Container Image Repository)
module "ecr" {
  source      = "../../modules/ecr"
  app_name    = var.app_name
  environment = var.environment
}

# 3. IAM Roles & Policies (Execution Role + Task Role)
module "iam" {
  source   = "../../modules/iam"
  app_name = var.app_name
}

# 4. ALB — Application Load Balancer with 5 Target Groups & 5 Path Listener Rules
module "alb" {
  source            = "../../modules/alb"
  app_name          = var.app_name
  environment       = var.environment
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  alb_sg_id         = module.networking.alb_sg_id
}

# Local helper for image URI
locals {
  container_image = var.app_image != "" ? var.app_image : "${module.ecr.repository_url}:latest"
}

# ============================================================
# 5 SEPARATE ECS CLUSTERS
# ============================================================

module "ecs_cluster_1" {
  source       = "../../modules/ecs-cluster"
  cluster_name = "${var.app_name}-cluster-1"
  environment  = var.environment
}

module "ecs_cluster_2" {
  source       = "../../modules/ecs-cluster"
  cluster_name = "${var.app_name}-cluster-2"
  environment  = var.environment
}

module "ecs_cluster_3" {
  source       = "../../modules/ecs-cluster"
  cluster_name = "${var.app_name}-cluster-3"
  environment  = var.environment
}

module "ecs_cluster_4" {
  source       = "../../modules/ecs-cluster"
  cluster_name = "${var.app_name}-cluster-4"
  environment  = var.environment
}

module "ecs_cluster_5" {
  source       = "../../modules/ecs-cluster"
  cluster_name = "${var.app_name}-cluster-5"
  environment  = var.environment
}

# ============================================================
# 5 ECS SERVICES (Fargate tasks in separate clusters)
# ============================================================

# App 1 Service -> Cluster 1 -> Target Group 1
module "ecs_service_app1" {
  source             = "../../modules/ecs-service"
  app_name           = var.app_name
  service_name       = "app1"
  aws_region         = var.aws_region
  cluster_id         = module.ecs_cluster_1.cluster_id
  container_image    = local.container_image
  container_port     = 8002
  execution_role_arn = module.iam.execution_role_arn
  task_role_arn      = module.iam.task_role_arn
  subnet_ids         = module.networking.public_subnet_ids
  security_group_ids = [module.networking.ecs_sg_id]
  target_group_arn   = module.alb.target_group_arns[0]

  environment_variables = {
    APP_ID       = "1"
    APP_NAME     = "App 1"
    CLUSTER_NAME = module.ecs_cluster_1.cluster_name
    NODE_ENV     = "production"
  }
}

# App 2 Service -> Cluster 2 -> Target Group 2
module "ecs_service_app2" {
  source             = "../../modules/ecs-service"
  app_name           = var.app_name
  service_name       = "app2"
  aws_region         = var.aws_region
  cluster_id         = module.ecs_cluster_2.cluster_id
  container_image    = local.container_image
  container_port     = 8002
  execution_role_arn = module.iam.execution_role_arn
  task_role_arn      = module.iam.task_role_arn
  subnet_ids         = module.networking.public_subnet_ids
  security_group_ids = [module.networking.ecs_sg_id]
  target_group_arn   = module.alb.target_group_arns[1]

  environment_variables = {
    APP_ID       = "2"
    APP_NAME     = "App 2"
    CLUSTER_NAME = module.ecs_cluster_2.cluster_name
    NODE_ENV     = "production"
  }
}

# App 3 Service -> Cluster 3 -> Target Group 3
module "ecs_service_app3" {
  source             = "../../modules/ecs-service"
  app_name           = var.app_name
  service_name       = "app3"
  aws_region         = var.aws_region
  cluster_id         = module.ecs_cluster_3.cluster_id
  container_image    = local.container_image
  container_port     = 8002
  execution_role_arn = module.iam.execution_role_arn
  task_role_arn      = module.iam.task_role_arn
  subnet_ids         = module.networking.public_subnet_ids
  security_group_ids = [module.networking.ecs_sg_id]
  target_group_arn   = module.alb.target_group_arns[2]

  environment_variables = {
    APP_ID       = "3"
    APP_NAME     = "App 3"
    CLUSTER_NAME = module.ecs_cluster_3.cluster_name
    NODE_ENV     = "production"
  }
}

# App 4 Service -> Cluster 4 -> Target Group 4
module "ecs_service_app4" {
  source             = "../../modules/ecs-service"
  app_name           = var.app_name
  service_name       = "app4"
  aws_region         = var.aws_region
  cluster_id         = module.ecs_cluster_4.cluster_id
  container_image    = local.container_image
  container_port     = 8002
  execution_role_arn = module.iam.execution_role_arn
  task_role_arn      = module.iam.task_role_arn
  subnet_ids         = module.networking.public_subnet_ids
  security_group_ids = [module.networking.ecs_sg_id]
  target_group_arn   = module.alb.target_group_arns[3]

  environment_variables = {
    APP_ID       = "4"
    APP_NAME     = "App 4"
    CLUSTER_NAME = module.ecs_cluster_4.cluster_name
    NODE_ENV     = "production"
  }
}

# App 5 Service -> Cluster 5 -> Target Group 5
module "ecs_service_app5" {
  source             = "../../modules/ecs-service"
  app_name           = var.app_name
  service_name       = "app5"
  aws_region         = var.aws_region
  cluster_id         = module.ecs_cluster_5.cluster_id
  container_image    = local.container_image
  container_port     = 8002
  execution_role_arn = module.iam.execution_role_arn
  task_role_arn      = module.iam.task_role_arn
  subnet_ids         = module.networking.public_subnet_ids
  security_group_ids = [module.networking.ecs_sg_id]
  target_group_arn   = module.alb.target_group_arns[4]

  environment_variables = {
    APP_ID       = "5"
    APP_NAME     = "App 5"
    CLUSTER_NAME = module.ecs_cluster_5.cluster_name
    NODE_ENV     = "production"
  }
}
