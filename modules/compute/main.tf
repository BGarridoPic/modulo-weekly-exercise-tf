# Security Group de las EC2
resource "aws_security_group" "ec2_sg" {
  name   = "weekly-ec2-sg"
  vpc_id = var.vpc_id
  
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id] # ¡Referencia cruzada!
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  for_each = var.instances_config

  ami                    = each.value.ami
  instance_type          = each.value.instance_type
  subnet_id              = var.subnet_ids[each.value.subnet_index]
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  # Nota: Yum solo funciona en Amazon Linux/CentOS. 
  # Si usas Ubuntu, este script fallará.
  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "Hola desde ${each.key} en Paris" > /var/www/html/index.html
              EOF
  
  tags = { Name = "vm-${each.key}" }
}

resource "aws_lb_target_group_attachment" "attach" {
  for_each         = aws_instance.web
  target_group_arn = var.target_group_arn
  target_id        = each.value.id
  port             = 80
}