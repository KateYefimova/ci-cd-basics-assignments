variable "docker_host" {
  description = "Where the docker provider talks. The cert step exports TF_VAR_docker_host."
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "port" {
  description = "The ONE host port this space was given."
  type        = number
  default     = 8080
}

variable "bind_ip" {
  description = "Host address the front door binds to. Always loopback; Caddy is what faces the internet."
  type        = string
  default     = "127.0.0.1"
}

variable "environments" {
  description = "Environment name -> the proxy container the front door routes /<name>/ to."
  type        = map(string)
  default = {
    integration = "catshop-integration-proxy"
    prod        = "catshop-prod-proxy"
  }
}
