
# Backend ECR Repository

resource "aws_ecr_repository" "backend" {
  name                 = var.backend_ecr_repository_name
  image_tag_mutability = "MUTABLE"
  force_delete         = false

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name        = var.backend_ecr_repository_name
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}


# Frontend ECR Repository

resource "aws_ecr_repository" "frontend" {
  name                 = var.frontend_ecr_repository_name
  image_tag_mutability = "MUTABLE"
  force_delete         = false

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name        = var.frontend_ecr_repository_name
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}
