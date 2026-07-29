# AWS EC2 + RDS Web Application (3-Tier)

[![Terraform](https://img.shields.io/badge/Terraform-1.5%2B-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-EC2%20%7C%20RDS-FF9900?logo=amazon-aws&logoColor=white)](https://aws.amazon.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Classic **3-tier** AWS architecture: public ALB → Auto Scaling Group of EC2 instances → private RDS PostgreSQL, plus S3 for static assets. Includes a bootstrap `user-data` script for a simple web tier.

---

## Architecture

```mermaid
flowchart TB
  Users[Users] --> ALB[Application Load Balancer]

  subgraph VPC["VPC"]
    subgraph Public["Public Subnets"]
      ALB
      BastionOptional[Optional admin access]
    end

    subgraph App["Private App Subnets"]
      ASG[Auto Scaling Group]
      EC2[EC2 Web Instances]
    end

    subgraph Data["Private Data Subnets"]
      RDS[(RDS PostgreSQL)]
    end

    NAT[NAT Gateway]
  end

  S3[S3 Assets Bucket]

  ALB --> EC2
  ASG --> EC2
  EC2 --> RDS
  EC2 --> S3
  App --> NAT
```

---

## Tech Stack

| Tier | Technology |
|------|------------|
| Edge | Application Load Balancer |
| App | EC2 + Auto Scaling Group + user-data |
| Data | Amazon RDS PostgreSQL (Multi-AZ optional) |
| Assets | Amazon S3 |
| IaC | Terraform |

---

## Folder Structure

```text
aws-ec2-rds-webapp/
├── README.md
├── .gitignore
├── scripts/
│   └── user-data.sh
└── terraform/
    ├── main.tf
    ├── variables.tf
    └── outputs.tf
```

---

## How to Deploy

```bash
cd terraform
terraform init
terraform apply \
  -var="db_username=appadmin" \
  -var="db_password=ChangeMe-StrongPass1!"
```

After apply:

```bash
terraform output alb_dns_name
terraform output rds_endpoint
terraform output assets_bucket_name
```

---

## Security Highlights

- EC2 instances have **no public IPs**; outbound via NAT.
- Security groups allow ALB → app (80) and app → RDS (5432) only.
- RDS is not publicly accessible.
- S3 bucket blocks public access; instances need an IAM instance profile for object access.

---

## Disclaimer

Portfolio / demo blueprint. Rotate credentials via Secrets Manager/SSM Parameter Store in real deployments and enable HTTPS with ACM.
