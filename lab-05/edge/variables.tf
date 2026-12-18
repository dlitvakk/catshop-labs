variable "docker_host" {
  type        = string
  description = "Where the Docker daemon listens. Set by the pipeline as TF_VAR_docker_host."
}

variable "port" {
  type        = number
  description = "The host port the front door publishes on. Given by the pipeline."
  default     = 8080
}

variable "bind_ip" {
  type        = string
  description = "The host address the front door binds to. Given by the pipeline."
  default     = "127.0.0.1"
}

variable "public_url" {
  type        = string
  description = "Where the space answers from outside. Set by the pipeline as TF_VAR_public_url."
  default     = ""
}

variable "name" {
  type        = string
  description = "Prefix for every resource."
  default     = "catshop"
}
