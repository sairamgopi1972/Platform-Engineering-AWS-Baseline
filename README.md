# ⚙️ Project: Platform Engineering AWS Baseline

## 🎯 Goal
This project demonstrates the implementation of a modern Platform Engineering approach to cloud governance and provisioning on AWS. The core objective is to establish a secure, repeatable, and scalable AWS Landing Zone that allows developer teams to obtain a compliant, ready-to-use cloud environment quickly and automatically.

## 🚀 Key Features
- Multi-Account Provisioning: Utilizes AWS Organizations and a self-service mechanism (Service Catalog / Custom API) to programmatically create and configure new AWS accounts.
- Infrastructure as Code (IaC): All infrastructure (VPCs, Networking, IAM Roles, Security Configurations) is defined, deployed, and managed using HashiCorp Terraform.
- GitOps Workflow: Implements a CI/CD pipeline (e.g., GitHub Actions/AWS CodePipeline) to enforce continuous deployment. All infrastructure changes are declarative and traceable via Git history.
- Secure Baseline: Deploys a "Golden Baseline" into every new account, including:
  - Pre-configured VPCs (public/private subnets) and networking components.
  - Centralized logging configuration (e.g., S3 access logs and CloudTrail).
  - Standardized IAM roles for cross-account access and federation.
- Policy-as-Code Governance: Enforces preventative controls using AWS Service Control Policies (SCPs), ensuring compliance from the moment an account is created (e.g., restricting regions, forbidding root access keys).

## 🛠️ Technology Stack
| Category | Technology / Service | Use Case |
| --- | --- | --- |
| IaC | Terraform | Defining the infrastructure modules and multi-account configurations. |
| Orchestration | AWS Organizations | Account management and OU structure definition. |
| Security | AWS Service Control Policies (SCPs) | Enforcing security policies at the organizational level. |
| CI/CD | GitHub Actions / AWS CodeBuild | Automating the plan, apply, and deployment of Terraform configurations. |
| Self-Service | AWS Service Catalog (or custom Lambda/API Gateway) | Presenting the account provisioning capability as an internal product. |

This description is perfect for demonstrating your expertise on LinkedIn, as it uses the key terminology that platform and cloud hiring managers look for.

## 📂 Repository Layout
- `main.tf`: Entry point wiring the modules together.
- `variables.tf`, `outputs.tf`, `terraform.tfvars.example`: Inputs/outputs and an example configuration.
- `modules/organization`: Provisions AWS Organizations, OUs, and accounts.
- `modules/scp_guardrails`: Common preventative SCPs (region restrictions, root controls, S3 public ACL guardrail).
- `modules/account_baseline`: Golden baseline for a member account (VPC, logging bucket, CloudTrail, cross-account deployment role).

## 🚦 Quickstart
1. Copy `terraform.tfvars.example` to `terraform.tfvars` and update values (management account ID, region, emails).
2. Initialize Terraform: `terraform init`
3. Review the plan: `terraform plan`
4. Apply: `terraform apply`

### Applying the baseline into a member account
Use the `account_baseline` module from a configuration that assumes into the target account:

```hcl
provider "aws" {
  alias  = "member"
  region = "us-east-1"
  assume_role {
    role_arn = "arn:aws:iam::123456789012:role/OrganizationAccountAccessRole"
  }
}

module "account_baseline" {
  source = "./modules/account_baseline"
  providers = { aws = aws.member }

  vpc_cidr             = "10.10.0.0/16"
  azs                  = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs  = ["10.10.0.0/24", "10.10.1.0/24"]
  private_subnet_cidrs = ["10.10.10.0/24", "10.10.11.0/24"]
  log_bucket_name      = "platform-sandbox-logs"
  trail_name           = "sandbox-org-trail"
  management_account_id = "111122223333"
  is_organization_trail = false  # set true only when run from the management account
}
```

> Note: NAT gateways and CloudTrail incur costs. Review CIDRs, bucket names (must be globally unique), and resource choices before applying. Use dedicated provider aliases when targeting individual member accounts.
