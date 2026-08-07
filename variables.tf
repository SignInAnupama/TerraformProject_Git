variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix used to tag/name all resources"
  type        = string
  default     = "anupama-tf-starter"
}

variable "instance_type" {
  description = "EC2 instance type (t3.micro is Free Tier eligible)"
  type        = string
  default     = "t3.micro"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name. S3 bucket names must be unique across ALL of AWS, so you must change this default before applying."
  type        = string
  default     = "anupama-tf-starter-bucket-CHANGE-ME"
}

variable "my_ip_cidr" {
  description = "Your public IP in CIDR form (e.g. 203.0.113.5/32), used to restrict SSH access to just you. Find your IP at https://checkip.amazonaws.com and append /32."
  type        = string
}
