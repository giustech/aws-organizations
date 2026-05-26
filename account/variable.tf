variable region {
  type = string
  default = "us-east-1"
}

variable unit {
  type = string
}

variable name {
  type = string
}

variable "email" {
  type = string
}

variable "domains" {
  type = string
}

variable "vpc_id" {
  type = string
  default = ""
}

variable "ssh-key-pair" {
  type = string
}