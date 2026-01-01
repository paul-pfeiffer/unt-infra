# IAM Module Variables

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, production)"
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace for services"
  type        = string
  default     = "default"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the OIDC provider for IRSA"
  type        = string
}

variable "oidc_provider_url" {
  description = "URL of the OIDC provider (without https://)"
  type        = string
}

variable "secrets_kms_key_arn" {
  description = "ARN of KMS key used for Secrets Manager encryption"
  type        = string
  default     = ""
}

variable "ses_from_address" {
  description = "Verified SES email address for sending"
  type        = string
  default     = "noreply@example.com"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
