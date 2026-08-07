terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# NOTE: Terraform reads AWS credentials from your environment
# (set up via `aws configure` using your IAM user's access key).
# Never hardcode access keys/secret keys in this file.
provider "aws" {
  region = var.aws_region
}
