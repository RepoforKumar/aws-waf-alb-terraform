# AWS WAF + Application Load Balancer with Terraform

A hands-on AWS infrastructure project using Terraform to provision a VPC-based web application behind an Application Load Balancer (ALB), then protect the ALB with AWS WAF.

The project demonstrates infrastructure as code, load balancing across Availability Zones, AWS Managed Rules, WAF logging, and validation of representative web-request detections.

> **Repository status:** The repository setup and documentation are in progress. The Terraform source files and deployment instructions will be finalized against the current local project configuration before this repository is considered deployable.

## Architecture

```mermaid
flowchart TD
    U[Internet clients] --> ALB[Application Load Balancer]
    WAF[AWS WAF Web ACL] -. associated with .-> ALB
    ALB --> TG[ALB Target Group]
    TG --> EC2A[EC2 web server - AZ A]
    TG --> EC2B[EC2 web server - AZ B]
    WAF --> CW[CloudWatch WAF logs and metrics]
```

The ALB is associated with the regional WAF Web ACL. The ALB forwards permitted requests to a target group containing web servers in separate Availability Zones.

## AWS services and concepts

- **Amazon VPC:** Isolated network with public subnets across Availability Zones.
- **Amazon EC2:** Linux web instances running Apache HTTP Server.
- **Application Load Balancer:** Distributes HTTP traffic to healthy targets.
- **AWS WAF:** Filters web requests using AWS Managed Rule Groups.
- **Amazon CloudWatch:** Receives WAF logs and exposes WAF metrics.
- **Terraform:** Defines and manages the infrastructure.

## WAF configuration

The Web ACL uses a default action of **ALLOW** and includes these AWS Managed Rule Groups:

| Managed Rule Group | Purpose |
|---|---|
| `AWSManagedRulesCommonRuleSet` | Common web exploits and request patterns |
| `AWSManagedRulesSQLiRuleSet` | SQL injection detection |
| `AWSManagedRulesKnownBadInputsRuleSet` | Known malicious request patterns |

The Terraform configuration uses `override_action { none {} }` to preserve the managed rule group's original actions. This does **not** mean every matching request is blocked: managed subrules configured by AWS with a BLOCK action block matching requests, while subrules configured with COUNT continue counting matches without blocking.

CloudWatch visibility configuration enables WAF metrics and sampled requests. WAF logging is configured through a CloudWatch log group whose name uses the required `aws-waf-logs-` prefix.

## Validation notes

Representative request patterns were sent to the ALB and their WAF log events were inspected in CloudWatch.

- SQL injection detection was verified with a BLOCK action and an HTTP 403 response.
- Representative Common Rule Set detections (including XSS, LFI, SSRF, missing User-Agent, and request-size patterns) were observed while that managed group was in COUNT mode.
- Representative Known Bad Inputs detections (including localhost Host header and Log4j-pattern strings) were observed while that managed group was in COUNT mode.
- Some sample requests did not match a managed subrule. This is expected: a sample test does not exercise every rule or guarantee a match.
- The Log4j-pattern strings used for detection validation were inert test strings; no exploit or external JNDI callback was performed.

**Important:** COUNT-mode observations demonstrate detection, not blocking. Do not interpret those historical test results as proof that every rule was blocking. The final Terraform configuration and deployed Web ACL should be checked together when reviewing enforcement behavior.

## Deployment

The Terraform source files and exact deployment steps will be added after they are reconciled with the current working configuration. Do not run `terraform apply` from this documentation-only repository yet.

The eventual workflow will follow the standard Terraform lifecycle:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Review the plan carefully before approving any infrastructure changes.

## Security and cost considerations

- Never commit AWS access keys, private keys, real `.tfvars` files, Terraform state, or plan files.
- Use an IAM identity with only the permissions required for the deployment.
- AWS resources such as EC2 instances, load balancers, public IPv4 addresses, WAF, and CloudWatch log ingestion can incur charges.
- Review and remove lab resources when they are no longer needed. Use `terraform destroy` only after checking the proposed destruction plan.
- A separate public Classic Load Balancer existed in the learning environment. It is **not protected by a Web ACL associated only with the ALB**. If it remains reachable and serves the same application, it can provide a path that bypasses the ALB's WAF protection. Restrict or remove that legacy path in a production design.

## Repository contents

Terraform source files, example variable configuration, and final deployment documentation will be committed after the current project files have been reviewed and sanitized.

## Disclaimer

This is a learning and portfolio project, not a production-ready reference architecture. Review network exposure, IAM permissions, WAF rule behavior, logging retention, availability, and cost before adapting it for production.
