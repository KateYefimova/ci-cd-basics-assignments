output "app_names" {
  value = module.stack.app_names
}

output "network" {
  value = module.stack.network
}

output "image_digest" {
  value = module.stack.image_digest
}

output "config_fingerprint" {
  description = "What /ready will report as `config` once this is applied."
  value       = nonsensitive(module.stack.config_fingerprint)
}
