# 1. Creamos la red
module "networking" {
  source = "./modules/networking"
  vpc_cidr = "10.0.0.0/16"
}

# 2. Creamos el balanceador (necesita la red)
module "loadbalancer" {
  source     = "./modules/loadbalancer"
  vpc_id     = module.networking.vpc_id
  subnet_ids = module.networking.public_subnet_ids
}

# 3. Creamos las instancias (necesita la red, config de instancias y datos del ALB)
module "compute" {
  source = "./modules/compute"

  vpc_id                = module.networking.vpc_id
  subnet_ids            = module.networking.public_subnet_ids
  instances_config      = var.instances_config
  
  # Conectamos Compute con Loadbalancer
  alb_security_group_id = module.loadbalancer.alb_security_group_id
  target_group_arn      = module.loadbalancer.target_group_arn
}