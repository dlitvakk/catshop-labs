output "url" {
  description = "Where the stack answers."
  value       = var.public_url != "" ? trimsuffix(var.public_url, "/") : "http://${var.bind_ip}:${var.port}"
}

output "backends" {
  description = "The names in the proxy's pool."
  value       = docker_container.web[*].name
}
