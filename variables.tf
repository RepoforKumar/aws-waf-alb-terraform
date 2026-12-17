variable "aws_region" {
  description = "AWS region in which to create the lab resources"
  type        = string
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "CIDR block for the lab VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "subnets_cidr" {
  description = "CIDR blocks for the public subnets"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "azs" {
  description = "Availability Zones for the public subnets; keep the list length equal to subnets_cidr"
  type        = list(string)
  default     = ["us-west-2a", "us-west-2b"]
}

variable "webservers_ami" {
  description = "Region-specific Linux AMI ID for the EC2 web servers; update if this AMI is unavailable"
  type        = string
  default     = "ami-04fc784fbd0400824"
}

variable "instance_type" {
  description = "EC2 instance type for the web servers"
  type        = string
  default     = "t3.small"
}
