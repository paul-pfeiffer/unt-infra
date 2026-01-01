# Terraform Backend Configuration
# Stores state remotely in S3 with DynamoDB locking
# Each environment uses a different state file key

terraform {
  backend "s3" {
    bucket         = "unt-terraform-state"
    key            = "infrastructure/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "unt-terraform-locks"

    # Uncomment for cross-account access
    # role_arn = "arn:aws:iam::ACCOUNT_ID:role/TerraformStateAccess"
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
