# Legacy Classic Load Balancer retained for comparison in this lab.
# This load balancer is NOT associated with the AWS WAF Web ACL.
# Requests sent directly to its DNS name bypass the ALB's WAF protection.
resource "aws_elb" "terra_elb" {
  name            = "terra-elb"
  subnets         = aws_subnet.public[*].id
  security_groups = [aws_security_group.clb_sg.id]

  listener {
    instance_port     = 80
    instance_protocol = "http"
    lb_port           = 80
    lb_protocol       = "http"
  }

  health_check {
    healthy_threshold   = 10
    unhealthy_threshold = 2
    timeout             = 3
    target              = "HTTP:80/index.html"
    interval            = 30
  }

  instances                   = aws_instance.webservers[*].id
  cross_zone_load_balancing   = true
  idle_timeout                = 100
  connection_draining         = true
  connection_draining_timeout = 300

  tags = {
    Name = "terraform-elb"
  }
}

output "elb_dns_name" {
  description = "DNS name of the legacy Classic Load Balancer (not WAF-protected)"
  value       = aws_elb.terra_elb.dns_name
}
