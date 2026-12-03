variable "aws_profile" {
  description = "AWS CLI profile used by Terraform"
  type        = string
  default     = "terraform-lab2"
}

variable "aws_region" {
  description = "AWS region for the EKS platform"
  type        = string
  default     = "ap-northeast-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "todo-platform"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR range for the platform VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zone" {
  description = "Availability Zone for the first subnet pair"
  type        = string
  default     = "ap-northeast-1a"
}

variable "public_subnet_cidr" {
  description = "CIDR range for the first public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR range for the first private subnet"
  type        = string
  default     = "10.0.2.0/24"
}

variable "second_availability_zone" {
  description = "Availability Zone for the second subnet pair"
  type        = string
  default     = "ap-northeast-1c"
}

variable "second_public_subnet_cidr" {
  description = "CIDR range for the second public subnet"
  type        = string
  default     = "10.0.3.0/24"
}

variable "second_private_subnet_cidr" {
  description = "CIDR range for the second private subnet"
  type        = string
  default     = "10.0.4.0/24"
}

variable "eks_cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "platform-eks"
}

variable "cluster_admin_cidr" {
  description = "Public IP CIDR allowed to access the EKS API"
  type        = string
}

variable "eks_node_instance_types" {
  description = "EC2 instance types for EKS worker nodes"
  type        = list(string)
  default     = ["t3.small"]
}

variable "eks_node_capacity_type" {
  description = "EKS worker node capacity type"
  type        = string
  default     = "ON_DEMAND"
}

variable "eks_node_disk_size" {
  description = "Worker node root disk size in GiB"
  type        = number
  default     = 20
}

variable "eks_node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 3
}

variable "eks_node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 1
}

variable "eks_node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 3
}

variable "backend_ecr_repository_name" {
  description = "ECR repository name for the backend"
  type        = string
  default     = "ankit-todo-backend"
}

variable "frontend_ecr_repository_name" {
  description = "ECR repository name for the frontend"
  type        = string
  default     = "ankit-todo-frontend"
}
