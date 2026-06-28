# Siddhan Intelligence Project

This repository contains a static website and Terraform infrastructure for deploying it to an EC2 instance running Nginx on AWS.

## Repository structure

- `App/` - Static website files (HTML, CSS) served by Nginx
- `tf-infra/` - Terraform configuration for AWS infrastructure provisioning
- `.github/workflows/` - GitHub Actions CI/CD workflows for automated deployment

## Infrastructure overview

The Terraform configuration provisions the following AWS resources:

- **EC2 Instance**: Amazon Linux 2023 instance (t2.nano) with Nginx web server installed and started automatically
- **Security Group**: Allows inbound traffic on SSH (port 22) and HTTP (port 80); all outbound traffic allowed
- **IAM Role & Policy**: EC2 instance profile with basic permissions to describe EC2 instances
- **SSH Key Pair**: Auto-generated ED25519 key pair for EC2 access
- **Networking**: Instance deployed with public IP address in the default VPC

### Terraform Files in `tf-infra/`

- `main.tf` - Provider configuration, EC2 instance, and SSH key pair generation
- `variables.tf` - Variable definitions with defaults for AWS region, AMI, instance type, and naming
- `terraform.tfvars` - Environment-specific variable values (ap-south-1 region, t2.nano instance)
- `Security_groups.tf` - Security group with SSH (22) and HTTP (80) ingress rules
- `iam.tf` - IAM role, policy, and instance profile for EC2 access
- `outputs.tf` - Outputs for instance ID, public IP, URL, key name, and private SSH key

## CI/CD Workflows

### Terraform CI (`terraform.yml`)
Runs on every push to the `master` branch:
- **Terraform Init**: Initializes Terraform working directory
- **Format Check**: Validates code formatting with `terraform fmt -check`
- **Validate**: Runs `terraform validate` to check configuration syntax
- Requires: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION` (GitHub secrets)

### Terraform CD (`deploy.yml`)
Automatically runs after successful CI completion:
- **Terraform Apply**: Provisions infrastructure with auto-approval
- **Extract Outputs**: Retrieves EC2 public IP and private SSH key
- **Wait for Nginx**: Polls the EC2 instance until Nginx is running (20 retries, 15-second intervals)
- **Deploy Website**: Syncs website files from `App/` to `/usr/share/nginx/html` on EC2
- **Restart Nginx**: Restarts the web server to serve the latest website

### GitHub Secrets Required
Set these in your repository settings → Secrets and variables → Actions:
- `AWS_ACCESS_KEY_ID` - AWS IAM access key
- `AWS_SECRET_ACCESS_KEY` - AWS IAM secret access key
- `AWS_REGION` - Target AWS region (e.g., `ap-south-1`)

## Technology Stack

- **Frontend**: HTML5, CSS3 with gradient backgrounds and animations
- **Web Server**: Nginx
- **Cloud Infrastructure**: AWS EC2, Security Groups, IAM
- **Infrastructure as Code**: Terraform (v1.9.0+)
- **Providers**: AWS (v6.45.0+), TLS (v4.0+)
- **CI/CD**: GitHub Actions with automated workflows

## Features

- **Static Website**: Responsive design with navigation, hero section, services showcase, and contact form
- **Automated Infrastructure**: Infrastructure provisioned and managed entirely through Terraform
- **SSH Access**: Auto-generated ED25519 key pair for secure EC2 access
- **Lifecycle Management**: Terraform lifecycle rules for safe resource creation and destruction
- **Preconditions & Postconditions**: Terraform validation to ensure instance type and public IP assignment

## Prerequisites

- Terraform >= 1.9.0
- AWS CLI configured or AWS credentials available
- Access to AWS account with EC2, VPC, and IAM permissions

## Local Deployment

1. **Install Terraform** from [terraform.io](https://www.terraform.io/downloads)

2. **Configure AWS credentials** (choose one method):
   
   **Option A: Environment variables**
   ```bash
   export AWS_ACCESS_KEY_ID="your-access-key-id"
   export AWS_SECRET_ACCESS_KEY="your-secret-access-key"
   export AWS_REGION="ap-south-1"
   ```

   **Option B: AWS CLI configuration**
   ```bash
   aws configure
   ```

3. **Navigate to Terraform directory**:
   ```bash
   cd tf-infra
   ```

4. **Initialize and deploy**:
   ```bash
   terraform init
   terraform plan  # Review changes
   terraform apply # Provision infrastructure
   ```

5. **Access your website**: Use the `public_ip` output value from Terraform:
   ```
   http://<public-ip>
   ```

## Terraform Outputs

After successful deployment, Terraform provides:

- `instance_id` - ID of the created EC2 instance
- `public_ip` - Public IP address of the instance
- `instance_url` - URL to access the website (http://<public-ip>)
- `key_name` - Name of the generated SSH key pair
- `private_key` - Private SSH key (marked as sensitive)

## Git ignore rules

The repository uses [.gitignore](.gitignore) to avoid committing Terraform state files, local runtime files, and editor/OS-generated files.

## Project Architecture

```
Siddhan Intelligence Project
├── App/                          (Static Website)
│   ├── index.html               (Multi-section responsive webpage)
│   └── style.css                (Gradient design with animations)
│
├── .github/
│   └── workflows/                (GitHub Actions CI/CD)
│       ├── terraform.yml        (CI: Validate & format check)
│       └── deploy.yml           (CD: Apply & deploy website)
│
├── tf-infra/                     (Terraform Configuration)
│   ├── main.tf                  (EC2 & SSH key setup)
│   ├── variables.tf             (Variable definitions)
│   ├── terraform.tfvars         (Environment values)
│   ├── Security_groups.tf       (SSH/HTTP ingress rules)
│   ├── iam.tf                   (IAM role & policy)
│   └── outputs.tf               (Export values for reference)
│
└── README.md                     (This file)

Deployment Flow:
    Terraform Initialize
           ↓
    Create SSH Key Pair (ED25519)
           ↓
    Provision Security Group
           ↓
    Create IAM Role & Policy
           ↓
    Launch EC2 Instance (Amazon Linux 2023, t2.nano)
           ↓
    Install & Start Nginx
           ↓
    Serve Static Website
```

## Useful Commands

```bash
# Format Terraform files
terraform fmt

# Validate Terraform configuration
terraform validate

# Destroy all infrastructure
cd tf-infra && terraform destroy

# View current state
terraform show

# Get SSH access to the instance (after terraform apply)
ssh -i <path-to-private-key> ubuntu@<public-ip>
```



## Notes

- The deployment uses the default VPC and does not create a custom VPC.
- Update `tf-infra/terraform.tfvars` to change the region, instance type, AMI, or instance name.
- The SSH key is auto-generated and stored in Terraform state. Save the `private_key` output securely if needed for manual SSH access.
- Consider restricting SSH access (port 22) to your IP address instead of 0.0.0.0/0 for better security in production.
- The website files in `App/` need to be deployed separately or integrated into the EC2 user data script for automatic deployment.
- Terraform state files are sensitive and should be stored securely (e.g., using remote backend like S3 with encryption).
