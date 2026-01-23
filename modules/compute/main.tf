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

  # --- Script Híbrido Amazon Linux + Ubuntu ---
  user_data = <<-EOF
              #!/bin/bash
              
              # 1. Si es Amazon Linux (usa yum)
              if command -v yum &> /dev/null; then
                yum update -y
                yum install -y httpd
                systemctl start httpd
                systemctl enable httpd
                echo "Hola desde ${each.key} (Amazon Linux)" > /var/www/html/index.html
              
              # 2. Si es Ubuntu (usa apt-get)
              elif command -v apt-get &> /dev/null; then
                apt-get update -y
                apt-get install -y apache2
                systemctl start apache2
                systemctl enable apache2
                echo "Hola desde ${each.key} (Ubuntu)" > /var/www/html/index.html
              fi
              EOF
  
  tags = { Name = "vm-${each.key}" }
}

resource "aws_lb_target_group_attachment" "attach" {
  for_each         = aws_instance.web
  target_group_arn = var.target_group_arn
  target_id        = each.value.id
  port             = 80
}