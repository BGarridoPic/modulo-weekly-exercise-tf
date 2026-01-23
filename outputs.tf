output "alb_dns_url" {
  description = "URL pública del Balanceador de Carga"
  # Accedemos al output del módulo loadbalancer
  value       = "http://${module.loadbalancer.alb_dns_name}"
}