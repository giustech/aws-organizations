variable "cluster_name" {
  type    = string
  default = "ecs-gpu-cluster"
}

variable "vpc_id" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "g4dn.xlarge"
}

variable "key_name" {
  type = string
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "enable_container_insights" {
  type    = bool
  default = false
}

variable "create_ec2_references" {
  type    = bool
  default = true
}
