# AWS WAF + Application Load Balancer with Terraform

A hands-on AWS infrastructure project using Terraform to provision a VPC-based web application across Availability Zones, expose it through an Application Load Balancer (ALB), and protect the ALB with AWS WAF.

The project demonstrates infrastructure as code, load balancing, security-group relationships, AWS Managed Rule Groups, WAF logging, and review of representative web-request detections.

## Architecture

```mermaid
flowchart TD
    U[Internet clients] --> WAF[AWS WAF Web ACL]
    WAF --> ALB[Application Load Balancer]
    ALB --> TG[ALB Target Group]
    TG --> EC2A[EC2 Apache web server - AZ A]
    TG --> EC2B[EC2 Apache web server - AZ B]
    WAF --> CW[CloudWatch WAF logs and metrics]
    U2[Internet clients] --> CLB[Legacy Classic Load Balancer]
    CLB --> EC2A
    CLB --> EC2B
```

The WAF Web ACL is associated with the ALB. The separate Classic Load Balancer (CLB) is retained as a legacy comparison in this lab; it is **not** associated with the Web ACL. Requests sent directly to the CLB therefore bypass the ALB's WAF protection. Do not expose that alternate path in a production design.

## Repository contents

| File | Purpose |
|---|---|
| `versions.tf`, `provider.tf` | Terraform and AWS provider requirements |
| `variables.tf` | Region, network, AMI, and instance inputs |
| `vpc.tf` | VPC, public subnets, Internet Gateway, and routing |
| `security-groups.tf` | ALB, CLB, and EC2 security groups |
| `instances.tf`, `install_httpd.sh` | EC2 Apache web servers and bootstrap script |
| `alb.tf` | Application Load Balancer, target group, listener, and output |
| `elb.tf` | Legacy Classic Load Balancer and output |
| `waf.tf` | Regional WAF Web ACL, managed rule groups, and ALB association |
| `waf-logging.tf` | CloudWatch log group and WAF logging configuration |

## AWS services and concepts

- **Amazon VPC:** Public subnets in separate Availability Zones.
- **Amazon EC2:** Linux instances running Apache HTTP Server.
- **Application Load Balancer:** Distributes HTTP requests to healthy targets.
- **AWS WAF:** Inspects requests using AWS Managed Rule Groups.
- **Amazon CloudWatch:** Stores WAF logs and publishes WAF metrics.
- **Terraform:** Defines and manages the infrastructure.

## WAF configuration

The regional Web ACL has a default action of **ALLOW** and includes these AWS Managed Rule Groups:

| Managed Rule Group | Purpose |
|---|---|
| `AWSManagedRulesCommonRuleSet` | Common web exploit and request-pattern protections |
| `AWSManagedRulesSQLiRuleSet` | SQL injection protections |
| `AWSManagedRulesKnownBadInputsRuleSet` | Known malicious input patterns |

Each managed group uses `override_action { none {} }`. This preserves the managed rule group's original per-subrule actions; it does **not** force every match to BLOCK. A managed subrule whose original action is BLOCK blocks a matching request, while a subrule whose original action is COUNT records a match without blocking it.

The Web ACL enables CloudWatch metrics and sampled requests. WAF request logging is sent to a CloudWatch log group with the required `aws-waf-logs-` prefix and a seven-day retention period.

## Validation notes

During the lab, representative requests were sent to the ALB and the resulting WAF log events were inspected in CloudWatch.

- A SQL injection query-argument test was observed with a WAF **BLOCK** action and an HTTP **403** response.
- Representative Common Rule Set detections, including XSS, LFI, SSRF, missing User-Agent, and request-size patterns, were observed while that managed group was configured in **COUNT** mode during those tests.
- Representative Known Bad Inputs detections, including localhost Host header and Log4j-pattern strings, were observed while that managed group was configured in **COUNT** mode during those tests.
- Some sample requests did not match a managed subrule. A sample request is not proof that every rule was exercised.
- The Log4j-pattern strings were inert detection-test strings; no exploit or external JNDI callback was performed.

**Interpretation:** COUNT-mode observations demonstrate detection, not blocking. They are historical test observations and should not be presented as proof that those requests were blocked. The committed configuration uses `none {}`, so AWS's original managed-subrule actions apply. Review the deployed Web ACL and its logs to confirm live behavior.

## Prerequisites

- An AWS account and credentials configured locally through an AWS-supported authentication method.
- Terraform CLI version 1.5.0 or later.
- Permissions to create VPC, EC2, load balancer, security-group, WAFv2, and CloudWatch resources.
- An AMI ID that is valid in the selected AWS region.

The default AMI value in `variables.tf` is region-specific and may become unavailable. Confirm it is still valid in your account and region before deployment; override it with a current Linux AMI if needed.

## Deploy

Run these commands from the repository directory:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Review the complete plan, including resource creation and estimated costs, before applying:

```bash
terraform apply
```

Terraform prints the ALB and CLB DNS outputs after deployment. Use the **ALB DNS name** when validating WAF behavior. The CLB DNS name is provided only for the legacy comparison and does not receive the ALB's WAF protection.

To remove the lab, first inspect the destruction plan and then run:

```bash
terraform plan -destroy
terraform destroy
```

## Security and cost considerations

- The example listeners use HTTP on port 80; this lab does not configure HTTPS or a TLS certificate. Use HTTPS and an appropriate certificate for real deployments.
- The ALB security group accepts HTTP from the internet. The EC2 security group accepts HTTP only from the ALB and CLB security groups, rather than directly from arbitrary internet addresses.
- The CLB is separately internet-facing and is not WAF-protected. Remove it or restrict its ingress and routing if you want all application traffic to pass through the ALB and WAF.
- Never commit AWS access keys, private keys, real `.tfvars` files, Terraform state, or plan files.
- Use an IAM identity with only the permissions required for the deployment.
- EC2 instances, load balancers, public IPv4 addresses, WAF, and CloudWatch log ingestion can incur charges. Review costs and destroy lab resources when they are no longer needed.

## Scope

This is a learning and portfolio project, not a production-ready reference architecture. A production implementation should additionally address HTTPS, private application subnets, NAT or controlled egress, least-privilege IAM, deletion protection, multi-environment state management, and an explicit decision about whether the legacy CLB is needed.
