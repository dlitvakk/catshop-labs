output "url" {
  description = "Where this environment answers."
  value       = "${trimsuffix(var.public_url, "/")}/integration"
}

output "backends" {
  value = module.stack.backends
}
