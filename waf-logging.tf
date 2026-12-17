resource "aws_cloudwatch_log_group" "waf_logs" {
  name              = "aws-waf-logs-terra-web-acl"
  retention_in_days = 7

  tags = {
    Name = "terra-waf-logs"
  }
}

resource "aws_wafv2_web_acl_logging_configuration" "terra_waf_logging" {
  resource_arn = aws_wafv2_web_acl.terra_waf.arn

  log_destination_configs = [
    aws_cloudwatch_log_group.waf_logs.arn
  ]
}
