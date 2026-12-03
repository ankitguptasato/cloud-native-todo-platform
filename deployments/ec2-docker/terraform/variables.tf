

variable "aws_region" {
  description = "AWS region where infrastructure will be deployed"
  type        = string
  default     = "ap-northeast-1"
}

variable "project_name" {
  description = "Name used to identify project resources"
  type        = string
  default     = "todo-platform"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "backend_repository_name" {
  description = "ECR repository name for the backend"
  type        = string
  default     = "ankit-todo-backend"
}

variable "frontend_repository_name" {
  description = "ECR repository name for the frontend"
  type        = string
  default     = "ankit-todo-frontend"
}

variable "environment" {
  description = "Deployment environment, such as dev, staging, or prod"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR range for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zone" {
  description = "Availability Zone for the primary public subnet"
  type        = string
  default     = "ap-northeast-1a"
}

variable "public_subnet_cidr" {
  description = "CIDR range for the primary public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "second_availability_zone" {
  description = "Availability Zone for the secondary public subnet"
  type        = string
  default     = "ap-northeast-1c"
}

variable "second_public_subnet_cidr" {
  description = "CIDR range for the secondary public subnet"
  type        = string
  default     = "10.0.3.0/24"
}
