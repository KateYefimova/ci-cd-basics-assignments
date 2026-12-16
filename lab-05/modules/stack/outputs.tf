output "app_names" {
  description = "The application copies in this environment."
  value       = local.app_names
}

output "network" {
  description = "This environment's own network."
  value       = docker_network.env.name
}

output "image_digest" {
  description = "The digest this environment runs."
  value       = local.image_digest
}
