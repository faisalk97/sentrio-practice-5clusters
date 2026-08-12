output "alb_dns_name" {
  value       = module.alb.alb_dns_name
  description = "The public DNS URL of the AWS Application Load Balancer"
}

output "ecr_repository_url" {
  value       = module.ecr.repository_url
  description = "The ECR repository URL to push Docker images"
}

output "clusters" {
  value = {
    cluster_1 = module.ecs_cluster_1.cluster_name
    cluster_2 = module.ecs_cluster_2.cluster_name
    cluster_3 = module.ecs_cluster_3.cluster_name
    cluster_4 = module.ecs_cluster_4.cluster_name
    cluster_5 = module.ecs_cluster_5.cluster_name
  }
}

output "test_urls" {
  value = {
    app1 = "http://${module.alb.alb_dns_name}/app1/api/v1/hello"
    app2 = "http://${module.alb.alb_dns_name}/app2/api/v1/hello"
    app3 = "http://${module.alb.alb_dns_name}/app3/api/v1/hello"
    app4 = "http://${module.alb.alb_dns_name}/app4/api/v1/hello"
    app5 = "http://${module.alb.alb_dns_name}/app5/api/v1/hello"
  }
  description = "Direct HTTP test endpoints for each deployed application cluster"
}
