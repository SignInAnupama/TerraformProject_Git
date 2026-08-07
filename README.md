# AWS Infrastructure with Terraform — EC2, S3, IAM

A small Infrastructure-as-Code project that provisions an EC2 instance, an S3
bucket, and a least-privilege IAM role on AWS — all defined as code instead
of clicked together in the AWS Console.

## What this creates

- **1x EC2 instance** (t3.micro, Free Tier eligible) running Amazon Linux 2023
- **1x S3 bucket**, private by default (all public access blocked)
- **1x Security Group** allowing SSH only from your own IP address
- **1x IAM Role + Policy**, attached to the EC2 instance, granting
  *read-only* access to just the one S3 bucket above (not admin access —
  this is intentional, to demonstrate least-privilege IAM design)

## Prerequisites

- An AWS account (Free Tier is fine)
- [Terraform CLI](https://developer.hashicorp.com/terraform/install) installed
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) installed
- A dedicated IAM user (not your root account) with programmatic access,
  configured locally via:
  ```
  aws configure
  ```
  (enter the Access Key ID / Secret Access Key you generated in the AWS
  Console under IAM → Users → your user → Security credentials)

## How to run it

1. Set up the project folder on your computer:
   - Create a new folder, e.g. `terraform-aws-starter`, anywhere on your machine.
   - Move the files you downloaded (`main.tf`, `variables.tf`, `provider.tf`,
     `outputs.tf`, `README.md`, `.gitignore`) into that folder.
   - Open a terminal and `cd` into that folder, e.g.:
     ```
     cd path/to/terraform-aws-starter
     ```

   **Optional — publish it to GitHub now, before you run anything.**
   Doing this first means your commit history shows you building it, which
   looks better than uploading a finished project all at once.
   ```
   git init
   git add .
   git commit -m "Initial commit: Terraform AWS starter (EC2, S3, IAM)"
   ```
   Then create a new empty repository on GitHub (no README/license, since
   you already have one), copy the two commands GitHub shows you under
   "…or push an existing repository from the command line", and run them.
   From then on, `git add . && git commit -m "..." && git push` after any
   change keeps GitHub in sync with your local folder.

2. Find your public IP address at https://checkip.amazonaws.com and note it
   down — you'll need it in the next step.

3. Create a `terraform.tfvars` file (this file is git-ignored so your values
   stay local) with:
   ```hcl
   bucket_name = "your-unique-bucket-name-here"   # must be globally unique
   my_ip_cidr  = "YOUR.IP.ADDRESS.HERE/32"
   ```

4. Initialize Terraform (downloads the AWS provider plugin):
   ```
   terraform init
   ```

5. Preview what will be created — **always do this before applying**:
   ```
   terraform plan
   ```

6. Apply it:
   ```
   terraform apply
   ```
   Type `yes` when prompted. After a minute or two, Terraform will print
   the EC2 public IP and S3 bucket name.

7. Verify in the AWS Console that the EC2 instance, S3 bucket, and IAM role
   were created.

8. **When you're done, tear it down** so you don't get billed:
   ```
   terraform destroy
   ```
   Type `yes` when prompted.

## What I learned building this

- Writing infrastructure as version-controlled, reviewable code instead of
  manual console clicks
- The `plan` → `apply` → `destroy` Terraform workflow
- Designing a least-privilege IAM policy (read-only, scoped to one bucket)
  instead of defaulting to admin access
- Restricting network access (SSH) to a specific IP instead of the whole
  internet

## Notes on cost and security

- All resources here fit within the AWS Free Tier for a new/lightly used
  account, but always run `terraform destroy` when you're finished
  experimenting.
- AWS credentials are never hardcoded in this repo — they're read from your
  local environment via `aws configure`. Never commit `terraform.tfvars` or
  any file containing access keys to Git.
