variable "vpc_id" {}
variable "subnet_ids" { type = list(string) }
variable "instances_config" {}
variable "alb_security_group_id" {}
variable "target_group_arn" {}