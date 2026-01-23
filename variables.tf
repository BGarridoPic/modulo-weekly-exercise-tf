variable "region" {
  description = "Región de AWS donde desplegar"
  type        = string
  default     = "eu-west-3"
}

variable "instances_config" {
  description = "Mapa de configuración de instancias"
  type = map(object({
    ami           = string
    instance_type = string
    subnet_index  = number
  }))
}