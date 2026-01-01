# Dev Environment Configuration
# Note: Sensitive values should be provided via environment variables or Terraform Cloud

aws_region      = "us-east-1"
environment     = "dev"
vpc_cidr        = "10.0.0.0/16"
cluster_version = "1.28"
namespace       = "dev"

# Allow access from anywhere for dev (restrict in staging/production)
public_access_cidrs = ["0.0.0.0/0"]

# Database settings (use RDS endpoint in real deployment)
database_host = "unt-dev-db.cluster-xxxxx.us-east-1.rds.amazonaws.com"

# NOTE: Do not commit real secrets!
# Set these via environment variables:
#   export TF_VAR_jwt_secret="your-secret"
#   export TF_VAR_database_password="your-password"
