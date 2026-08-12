output "service_name" {
  value = aws_ecs_service.main.name
}

output "service_id" {
  value = aws_ecs_service.main.id
}
