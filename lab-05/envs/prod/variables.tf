variable "docker_host" {
  type = string
}

variable "public_url" {
  type    = string
  default = ""
}

variable "image" {
  type        = string
  description = "registry/name@sha256:..., resolved once by the pipeline."
}

variable "registry_user" {
  type = string
}

variable "registry_token" {
  type      = string
  sensitive = true
}

# One name per value, the same in both environments: the GitHub Environment
# decides what each name holds.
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
