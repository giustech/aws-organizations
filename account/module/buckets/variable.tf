variable name {
  type = string
}

variable "noncurrent_days" {
  type = number
  default = 0
}

variable "newer_noncurrent_versions" {
  type = number
  default = 0
}

variable "expiration_days" {
  type    = number
  default = 0
}
