# No default: a default that only works on one machine breaks in CI. The
# workflow supplies it as TF_VAR_docker_host.
variable "docker_host" {
  type        = string
  description = "Where the Docker daemon listens. Set by the pipeline as TF_VAR_docker_host."
}

variable "port" {
  type        = number
  description = "The host port the proxy publishes on. Given by the pipeline."
  default     = 8080
}

variable "bind_ip" {
  type        = string
  description = "The host address the proxy binds to. Given by the pipeline."
  default     = "127.0.0.1"
}

variable "name" {
  type        = string
  description = "Prefix for every resource, so two copies of the stack can coexist."
  default     = "catshop"
}

variable "replicas" {
  type        = number
  description = "How many nginx copies sit behind the proxy."
  default     = 2
}

variable "public_url" {
  type        = string
  description = "Where the stack answers from outside. Set by the pipeline as TF_VAR_public_url; empty means the local bind address."
  default     = ""
}
