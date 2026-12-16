variable "docker_host" {
  description = "Where the docker provider talks. The cert step exports TF_VAR_docker_host."
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "image" {
  description = "The image BY DIGEST, resolved once by the workflow. Never a tag."
  type        = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "app_secret" {
  type      = string
  sensitive = true
}

variable "cat_greeting" {
  type = string
}
