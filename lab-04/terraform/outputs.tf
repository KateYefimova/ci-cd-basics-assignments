output "url" {
  description = "Where the proxy answers."
  value       = "http://${var.bind_ip}:${var.port}"
}

output "web_copies" {
  description = "The web copies the proxy balances over."
  value       = local.web_names
}

output "upstream_block" {
  description = "The rendered proxy configuration."
  value       = local.proxy_conf
}
