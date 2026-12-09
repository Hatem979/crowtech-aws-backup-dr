# CrowTech Solutions – AWS Backup & Disaster Recovery

**Infrastructure as Code | Terraform | AWS**

## Project Overview

Data loss and service interruptions can have a direct impact on business operations. For companies that rely on cloud infrastructure, having resources deployed is only part of the job. There must also be a reliable way to protect business data, monitor backup operations, and restore services when something goes wrong.

This project addresses that requirement by building a centralized backup and disaster recovery solution on AWS.

The infrastructure is provisioned and managed using Terraform, with a modular design that makes the configuration easier to maintain, reuse, and extend.

The solution protects both an EC2-based workload and company data stored in Amazon S3. It also includes backup monitoring and email notifications to provide visibility into backup job results.

## The Problem

Consider a company running an application server on EC2 and storing business documents in S3.

A hardware failure, accidental deletion, configuration mistake, or other unexpected incident could make important data unavailable.

Without a defined backup and recovery process, the company may face:

- Permanent loss of important business data.
- Extended service downtime.
- Difficulty identifying failed backup operations.
- Uncertainty about whether backed-up data can actually be restored.
- Manual and inconsistent recovery procedures.

The objective was to build a solution that reduces these risks through scheduled backups, centralized management, monitoring, and tested recovery procedures.

## Solution Architecture

The project uses AWS Backup as the central backup service, with separate backup plans for EC2 resources and S3 data.

The infrastructure is organized into reusable Terraform modules.

## Architecture Diagram

![CrowTech AWS Backup & Disaster Recovery Architecture](docs/architecture/crowtech-backup-dr.drawio.png)

### Architecture Workflow

```mermaid
flowchart TB
    User["Administrator"]

    subgraph AWS["AWS Cloud"]
        subgraph Network["Network Layer"]
            VPC["Amazon VPC"]
            PublicSubnet["Public Subnet"]
            IGW["Internet Gateway"]
            SG["Security Group"]
        end

        subgraph Workload["Compute & Storage"]
            EC2["EC2 Backup Server"]
            EBS["5 GB EBS Data Volume"]
            S3["Private S3 Bucket"]
        end

        KMS["AWS KMS Encryption Key"]

        subgraph Protection["Backup & Recovery"]
            Backup["AWS Backup"]
            Vault["Encrypted Backup Vault"]
            EC2Plan["EC2 Backup Plan"]
            S3Plan["S3 Backup Plan"]
        end

        subgraph Monitoring["Monitoring & Notifications"]
            EB["Amazon EventBridge"]
            SNS["Amazon SNS"]
            CW["Amazon CloudWatch Alarm"]
            Dashboard["CloudWatch Dashboard"]
        end
    end

    User -->|SSH| IGW
    IGW --> VPC
    VPC --> PublicSubnet
    PublicSubnet --> EC2
    SG --> EC2
    EC2 --> EBS

    EC2 --> EC2Plan
    EBS --> EC2Plan
    S3 --> S3Plan

    EC2Plan --> Backup
    S3Plan --> Backup
    Backup --> Vault
    KMS --> Vault

    Backup --> EB
    EB --> SNS
    CW --> SNS
    Backup --> Dashboard
```

### Architecture Components

| Component | Purpose |
|---|---|
| Amazon VPC | Provides an isolated network environment. |
| Public Subnet | Hosts the EC2 backup server. |
| Security Group | Restricts SSH access to the administrator's IP address. |
| Amazon EC2 | Hosts the Linux workload used for backup and recovery testing. |
| Amazon EBS | Provides an additional 5 GB data volume for company files. |
| Amazon S3 | Stores company data in a private bucket with versioning enabled. |
| AWS KMS | Provides the encryption key used by the backup vault. |
| AWS Backup | Manages scheduled backup plans and recovery points. |
| Amazon EventBridge | Detects backup job completion and failure events. |
| Amazon SNS | Sends email notifications about backup job results. |
| Amazon CloudWatch | Provides backup monitoring, an alarm, and a dashboard. |

## Backup Strategy

Two separate backup plans are configured to protect the different resource types.

### EC2 Backup Plan

| Schedule | Retention |
|---|---|
| Daily | 7 days |
| Weekly (Sunday) | 28 days |

EC2 instances are selected using the tag:

`Backup = Enabled`

This allows backup eligibility to be controlled through resource tagging.

### S3 Backup Plan

| Schedule | Retention |
|---|---|
| Daily | 7 days |

The company S3 bucket is explicitly assigned to the backup selection.

## Recovery Objectives (RPO & RTO)

The solution defines recovery objectives to support business continuity and minimize data loss and service downtime.

### Recovery Objectives

| Resource | RPO | Measured RTO |
|---|---:|---:|
| Amazon EC2 / EBS | 24 Hours | 20 Minutes |
| Amazon S3 | 24 Hours | 35 Minutes |

### Recovery Strategy

- **EC2 / EBS:** Daily backups with 7-day retention and weekly backups with 28-day retention.
- **Amazon S3:** Daily backups with 7-day retention.
- **Recovery Validation:** Successfully restored an EC2 instance in approximately 20 minutes and recovered S3 data in approximately 35 minutes.
- **Monitoring:** EventBridge and SNS provide notifications for completed and failed backup jobs.

### Recovery Testing Results

Practical restore tests were performed to validate the recovery procedures:

- **EC2 Recovery:** Successfully restored the EC2 workload in approximately 20 minutes.
- **S3 Recovery:** Successfully recovered the protected S3 data in approximately 35 minutes.

> **Note:** RPO values represent design objectives based on the configured daily backup schedules, assuming successful backup completion. RTO values represent observed results from this project's restore tests and may vary depending on workload size, data volume, and AWS service conditions.

## Backup Execution Evidence

The backup configuration was deployed and tested using AWS Backup. Both EC2 and S3 backup jobs completed successfully, and recovery points were generated for the protected resources.

### EC2 & S3 Backup

The EC2 backup job completed successfully, confirming that the configured backup plan can protect the compute workload and its attached storage.
The S3 backup job completed successfully, protecting the company data stored in the S3 bucket.

![EC2-S3 Backup Job Completed](docs/screenshots/backup-jobs/ec2-s3-backup-completed.png)

### EC2 & S3 Restore

The EC2 & S3 restore jobs completed successfully

![EC2-S3 Restore Job Completed](docs/screenshots/restore-testing/ec2-s3-restore-completed.png)

Restored EC2 instance

![EC2-S3 Restore Job Completed](docs/screenshots/restore-testing/Restored-ec2.png)

Restored S3 objects in a new bucket

![EC2-S3 Restore Job Completed](docs/screenshots/restore-testing/Restored-s3-objects.png)

### Recovery Points

Recovery points were generated and verified in the AWS Backup vault.

![Backup Recovery Points](docs/screenshots/recovery-points/backup-recovery-points.png)

### SNS Notifcations

Confirmation of completed backup on my email

![Confirmation-Notifications](docs/screenshots/notifications/ec2-sns-backup-completed-email.png)
![Confirmation-Notifications](docs/screenshots/notifications/s3-sns-backup-completed-email.png)


### Backup Encryption

The backup vault uses a customer-managed AWS KMS key with automatic key rotation enabled.

The S3 bucket has versioning enabled, server-side encryption (SSE-S3), and public access blocked.

## Monitoring and Notifications

Backup operations are monitored through AWS services:

- EventBridge captures successful and failed backup job state changes.
- SNS sends email notifications when backup jobs complete or fail.
- CloudWatch monitors failed backup jobs through a metric alarm.
- A CloudWatch dashboard provides visibility into backup job and recovery point metrics.

This setup makes it easier to identify backup issues instead of relying only on manual checks.

## Terraform Implementation

The infrastructure is organized into independent modules rather than placing all AWS resources in a single configuration file.

### Project Structure

```text
.
├── modules/
│   ├── network/
│   ├── compute/
│   ├── storage/
│   ├── kms/
│   ├── backup/
│   ├── notifications/
│   └── monitoring/
├── docs/
│   ├── architecture/
│   ├── screenshots/   
├── versions.tf
├── providers.tf
├── variables.tf
├── main.tf
├── outputs.tf
├── .gitignore
└── README.md
```

Each module is responsible for a specific part of the infrastructure:

- **Network:** VPC, subnet, routing, and network connectivity.
- **Compute:** EC2 instance, security group, SSH key pair, and EBS volume.
- **Storage:** S3 bucket, versioning, encryption, and lifecycle configuration.
- **KMS:** Customer-managed encryption key and alias.
- **Backup:** Backup vault, IAM permissions, backup plans, and selections.
- **Notifications:** SNS topic, email subscription, and EventBridge rules.
- **Monitoring:** CloudWatch alarm and dashboard.

## Backup and Recovery Testing

The solution was deployed and tested, not just defined in Terraform.

The following tests were completed:

| Test | Result |
|---|---|
| EC2 backup job | Completed |
| S3 backup job | Completed |
| Recovery point creation | Completed |
| Backup completion email notification | Received |
| EC2 restore test | Successful |
| S3 restore test | Successful |

Test evidence and screenshots are maintained in the `docs/` directory.

## Deployment

### Prerequisites

- Terraform CLI
- AWS CLI
- An AWS account with the required permissions
- An SSH key pair
- Git

### Deployment Steps

Clone the repository:

```bash
git clone https://github.com/Hatem979/crowtech-aws-backup-dr.git
cd crowtech-aws-backup-dr
```

Initialize Terraform:

```bash
terraform init
```

Validate the configuration:

```bash
terraform validate
```

Review the proposed infrastructure changes:

```bash
terraform plan
```

Deploy the infrastructure:

```bash
terraform apply
```

Configure the required input variables locally before deployment. Do not commit `terraform.tfvars`, credentials, private keys, or Terraform state files.

## Security Considerations

Security was considered throughout the implementation:

- SSH access is restricted to the administrator's IP address.
- S3 public access is blocked.
- S3 versioning is enabled.
- EBS volumes are encrypted.
- The backup vault uses AWS KMS encryption.
- Backup operations use a dedicated IAM service role.
- Sensitive local files are excluded through `.gitignore`.

## Cost Considerations

This project uses AWS resources that may incur charges, including EC2, EBS, S3, AWS Backup, KMS, CloudWatch, and public IPv4 addresses.

Costs depend on resource usage, backup retention, storage consumption, and AWS regional pricing. Review the estimated cost before deployment and remove resources when they are no longer needed.

## What I Learned

Through this project, I gained practical experience with:

- Designing AWS backup and disaster recovery architectures.
- Provisioning AWS infrastructure using Terraform.
- Structuring Terraform configurations into reusable modules.
- Managing IAM permissions for AWS Backup.
- Configuring backup schedules and retention policies.
- Integrating EventBridge, SNS, and CloudWatch.
- Performing EC2 and S3 recovery tests.
- Documenting infrastructure and managing project versions with Git and GitHub.

---

**Project:** CrowTech Solutions – AWS Backup & Disaster Recovery  
**Infrastructure as Code:** Terraform  
**Cloud Provider:** Amazon Web Services (AWS)
