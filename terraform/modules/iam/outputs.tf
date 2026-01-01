# IAM Module Outputs

output "external_secrets_role_arn" {
  description = "ARN of the External Secrets Operator IAM role"
  value       = aws_iam_role.external_secrets.arn
}

output "external_secrets_role_name" {
  description = "Name of the External Secrets Operator IAM role"
  value       = aws_iam_role.external_secrets.name
}

output "api_gateway_role_arn" {
  description = "ARN of the API Gateway service IAM role"
  value       = aws_iam_role.api_gateway.arn
}

output "worker_service_role_arn" {
  description = "ARN of the Worker Service IAM role"
  value       = aws_iam_role.worker_service.arn
}

output "notification_service_role_arn" {
  description = "ARN of the Notification Service IAM role"
  value       = aws_iam_role.notification_service.arn
}

# Map of service name to role ARN for easy lookup
output "service_role_arns" {
  description = "Map of service names to their IAM role ARNs"
  value = {
    "api-gateway"          = aws_iam_role.api_gateway.arn
    "worker-service"       = aws_iam_role.worker_service.arn
    "notification-service" = aws_iam_role.notification_service.arn
  }
}
