resource "aws_wafv2_web_acl" "terra_waf" {
  name        = "terra-web-acl"
  description = "AWS WAF protection for the Terra Application Load Balancer"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "AWSCommonRuleSet"
    priority = 1

    # Preserve the AWS-managed rule group's original per-rule actions.
    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "terra-common-rule-set"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSSQLiRuleSet"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "terra-sqli-rule-set"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSKnownBadInputsRuleSet"
    priority = 3

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "terra-known-bad-inputs"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "terra-web-acl"
    sampled_requests_enabled   = true
  }

  tags = {
    Name = "terra-web-acl"
  }
}

resource "aws_wafv2_web_acl_association" "terra_alb" {
  resource_arn = aws_lb.terra_alb.arn
  web_acl_arn  = aws_wafv2_web_acl.terra_waf.arn
}

output "waf_web_acl_arn" {
  description = "ARN of the regional AWS WAF Web ACL"
  value       = aws_wafv2_web_acl.terra_waf.arn
}
