variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "app_name" {
  type    = string
  default = "sentrio-practice"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "app_image" {
  type        = string
  description = "Docker image URI in ECR"
  default     = ""
}
