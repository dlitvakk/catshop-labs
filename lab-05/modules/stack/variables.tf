variable "env_name" {
  type        = string
  description = "integration or prod. Used in names only, never in the application's configuration."
}

variable "name" {
  type    = string
  default = "catshop"
}

variable "image" {
  type        = string
  description = "The application image BY DIGEST (registry/name@sha256:...), never a tag."
  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.image))
    error_message = "image must be a digest reference (name@sha256:<64 hex>)."
  }
}

variable "edge_network" {
  type        = string
  description = "Name of the front door's network. This stack's proxy joins it."
}

variable "replicas" {
  type    = number
  default = 2
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "app_secret" {
  type      = string
  sensitive = true
}

variable "cat_greeting" {
  type = string
}

variable "log_level" {
  type    = string
  default = "info"
}

variable "cats_per_page" {
  type    = number
  default = 3
}
