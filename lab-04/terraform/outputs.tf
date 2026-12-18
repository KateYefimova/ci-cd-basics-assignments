output "url" {
  description = "Where the proxy answers: the public address when the pipeline provides one, else the local bind."
  value       = var.public_url != "" ? trimsuffix(var.public_url, "/") : "http://${var.bind_ip}:${var.port}"
}

output "web_copies" {
  description = "The web copies the proxy balances over."
  value       = local.web_names
}

output "upstream_block" {
  description = "The rendered proxy configuration."
  value       = local.proxy_conf
}
