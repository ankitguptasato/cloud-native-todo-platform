
# Public Subnet - AZ 1

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.platform.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name                                            = "${var.project_name}-${var.environment}-public-subnet"
    Project                                         = var.project_name
    Environment                                     = var.environment
    ManagedBy                                       = "Terraform"
    Tier                                            = "public"
    "kubernetes.io/role/elb"                        = "1"
    "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared"
  }
}


# Private Subnet - AZ 1

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.platform.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = var.availability_zone

  tags = {
    Name                                            = "${var.project_name}-${var.environment}-private-subnet"
    Project                                         = var.project_name
    Environment                                     = var.environment
    ManagedBy                                       = "Terraform"
    Tier                                            = "private"
    "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared"
  }
}


# Public Subnet - AZ 2

resource "aws_subnet" "public_secondary" {
  vpc_id                  = aws_vpc.platform.id
  cidr_block              = var.second_public_subnet_cidr
  availability_zone       = var.second_availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name                                            = "${var.project_name}-${var.environment}-public-subnet-secondary"
    Project                                         = var.project_name
    Environment                                     = var.environment
    ManagedBy                                       = "Terraform"
    Tier                                            = "public"
    "kubernetes.io/role/elb"                        = "1"
    "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared"
  }
}


# Private Subnet - AZ 2

resource "aws_subnet" "private_secondary" {
  vpc_id                  = aws_vpc.platform.id
  cidr_block              = var.second_private_subnet_cidr
  availability_zone       = var.second_availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name                                            = "${var.project_name}-${var.environment}-private-subnet-secondary"
    Project                                         = var.project_name
    Environment                                     = var.environment
    ManagedBy                                       = "Terraform"
    Tier                                            = "private"
    "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared"
  }
}
