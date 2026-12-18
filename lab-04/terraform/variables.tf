variable "docker_host" {
  description = "Where the docker provider talks. The workflow sets TF_VAR_docker_host."
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "port" {
  description = "Host port the proxy is published on."
  type        = number
  default     = 8080
}

variable "public_url" {
  description = "Public address of the proxy. The pipeline's cert step exports TF_VAR_public_url; empty means local."
  type        = string
  default     = ""
}

variable "bind_ip" {
  description = "Host address the proxy binds to."
  type        = string
  default     = "127.0.0.1"
}

variable "web_replicas" {
  description = "How many copies of the web server run behind the proxy."
  type        = number
  default     = 2

  validation {
    condition     = var.web_replicas >= 2
    error_message = "At least two web copies are needed: one copy gives the proxy nothing to balance over or fail away from."
  }
}

variable "db_name" {
  description = "Database created on first start."
  type        = string
  default     = "catshop"
}

variable "db_user" {
  description = "Database role created on first start."
  type        = string
  default     = "catshop"
}
