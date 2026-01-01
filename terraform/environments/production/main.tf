# Production Environment - Main Configuration
# Provisions EKS infrastructure for production environment

terraform {
  backend "s3" {
    bucket         = "unt-terraform-state"
    key            = "environments/production/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "unt-terraform-locks"
  }

  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = "unt-platform"
      ManagedBy   = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}

locals {
  cluster_name   = "unt-${var.environment}"
  aws_account_id = data.aws_caller_identity.current.account_id

  common_tags = {
    Environment = var.environment
    Project     = "unt-platform"
    ManagedBy   = "terraform"
  }
}

# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  cluster_name       = local.cluster_name
  vpc_cidr           = var.vpc_cidr
  single_nat_gateway = false  # HA for production
  enable_flow_logs   = true

  tags = local.common_tags
}

# EKS Module
module "eks" {
  source = "../../modules/eks"

  cluster_name       = local.cluster_name
  cluster_version    = var.cluster_version
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  environment        = var.environment

  # Production: restrict public access
  endpoint_public_access = var.endpoint_public_access
  public_access_cidrs    = var.public_access_cidrs

  # Production node configuration
  node_instance_types = ["t3.xlarge", "t3.large"]
  capacity_type       = "ON_DEMAND"
  node_desired_size   = 5
  node_min_size       = 3
  node_max_size       = 15

  tags = local.common_tags
}

# IAM Module
module "iam" {
  source = "../../modules/iam"

  cluster_name      = local.cluster_name
  environment       = var.environment
  namespace         = var.namespace
  aws_region        = var.aws_region
  aws_account_id    = local.aws_account_id
  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = module.eks.oidc_provider_url

  tags = local.common_tags

  depends_on = [module.eks]
}

# Secrets Module
module "secrets" {
  source = "../../modules/secrets"

  cluster_name              = local.cluster_name
  environment               = var.environment
  aws_account_id            = local.aws_account_id
  external_secrets_role_arn = module.iam.external_secrets_role_arn

  jwt_secret        = var.jwt_secret
  database_host     = var.database_host
  database_username = var.database_username
  database_password = var.database_password

  tags = local.common_tags

  depends_on = [module.iam]
}

# Kubernetes provider
provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name]
  }
}

# Helm provider
provider "helm" {
  kubernetes {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name]
    }
  }
}
