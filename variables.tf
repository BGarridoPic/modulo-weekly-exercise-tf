variable "aws_region" {
  description = "Región de AWS"
  type        = string
  default     = "eu-west-3"
}

variable "instances_config" {
  description = "Mapa de configuración para las instancias EC2"
  type = map(object({
    ami           = string
    instance_type = string
    subnet_index  = number
  }))
}