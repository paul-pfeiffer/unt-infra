# Dev Environment - Main Configuration
# Provisions complete EKS infrastructure for development

terraform {
  backend "s3" {
    bucket         = "unt-terraform-state"
    key            = "environments/dev/terraform.tfstate"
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

# Get current AWS account ID
data "aws_caller_identity" "current" {}

# Local values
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
  single_nat_gateway = true  # Cost savings for dev
  enable_flow_logs   = false # Disable for dev to reduce costs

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

  # Dev-specific settings
  endpoint_public_access = true
  public_access_cidrs    = var.public_access_cidrs

  # Smaller node group for dev
  node_instance_types = ["t3.medium"]
  capacity_type       = "SPOT"  # Use Spot for cost savings in dev
  node_desired_size   = 2
  node_min_size       = 1
  node_max_size       = 4

  tags = local.common_tags
}

# IAM Module (IRSA roles)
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

  # Default dev values - override in terraform.tfvars for real secrets
  jwt_secret           = var.jwt_secret
  database_host        = var.database_host
  database_username    = var.database_username
  database_password    = var.database_password

  tags = local.common_tags

  depends_on = [module.iam]
}

# Kubernetes provider configuration
provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name]
  }
}

# Helm provider configuration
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
