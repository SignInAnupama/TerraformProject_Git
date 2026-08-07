# -----------------------------------------------------------------------
# S3 BUCKET
# A simple private bucket. Demonstrates provisioning storage as code
# instead of clicking through the console.
# -----------------------------------------------------------------------
resource "aws_s3_bucket" "app_bucket" {
  bucket = var.bucket_name

  tags = {
    Project = var.project_name
  }
}

resource "aws_s3_bucket_public_access_block" "app_bucket_block" {
  bucket = aws_s3_bucket.app_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# -----------------------------------------------------------------------
# SECURITY GROUP
# Allows SSH only from your own IP (not the whole internet) and
# allows outbound traffic so the instance can reach the internet.
# -----------------------------------------------------------------------
resource "aws_security_group" "app_sg" {
  name        = "${var.project_name}-sg"
  description = "Allow SSH from my IP only"

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project = var.project_name
  }
}

# -----------------------------------------------------------------------
# EC2 INSTANCE
# Uses the latest Amazon Linux 2023 AMI automatically via a data source,
# so you don't have to hardcode an AMI ID that goes stale.
# -----------------------------------------------------------------------
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name

  tags = {
    Name    = "${var.project_name}-instance"
    Project = var.project_name
  }
}

# -----------------------------------------------------------------------
# IAM — least-privilege example
# Instead of an admin user, this creates a role the EC2 instance can
# assume to get READ-ONLY access to just this one S3 bucket.
# This demonstrates IAM policy-writing without granting broad access.
# -----------------------------------------------------------------------
resource "aws_iam_role" "ec2_s3_read_role" {
  name = "${var.project_name}-ec2-s3-read-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy" "s3_read_only" {
  name = "${var.project_name}-s3-read-only"
  role = aws_iam_role.ec2_s3_read_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject",
        "s3:ListBucket"
      ]
      Resource = [
        aws_s3_bucket.app_bucket.arn,
        "${aws_s3_bucket.app_bucket.arn}/*"
      ]
    }]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2_s3_read_role.name
}
