output "alb_dns_name" {
  description = "DNS público del Balanceador de Carga"
  value       = aws_lb.app_lb.dns_name
}