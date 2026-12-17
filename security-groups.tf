resource "aws_security_group" "webservers" {
  name        = "terra-webservers-sg"
  description = "Allow HTTP only from the lab load balancers"
  vpc_id      = aws_vpc.terra_vpc.id

  ingress {
    description     = "Allow HTTP from the Application Load Balancer"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    description     = "Allow HTTP from the legacy Classic Load Balancer"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.clb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terra-webservers-sg"
  }
}

resource "aws_security_group" "clb_sg" {
  name        = "terra-clb-sg"
  description = "Allow HTTP traffic to the legacy Classic Load Balancer"
  vpc_id      = aws_vpc.terra_vpc.id

  ingress {
    description = "Allow HTTP from the internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terra-clb-sg"
  }
}
