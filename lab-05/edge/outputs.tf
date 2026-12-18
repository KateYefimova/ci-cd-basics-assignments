output "front_network" {
  description = "The shared network every environment's proxy joins."
  value       = docker_network.front.name
}

output "routes" {
  description = "Which path goes to which environment."
  value       = var.environments
}
