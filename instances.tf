resource "aws_instance" "webservers" {
  count                  = length(var.subnets_cidr)
  ami                    = var.webservers_ami
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.webservers.id]
  subnet_id              = aws_subnet.public[count.index].id
  user_data              = file("${path.module}/install_httpd.sh")

  tags = {
    Name = "Server-${count.index + 1}"
  }
}
