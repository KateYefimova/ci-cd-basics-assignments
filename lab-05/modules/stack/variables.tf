variable "env_name" {
  description = "Name of the environment (integration, prod). Only used in resource names."
  type        = string
}

variable "image" {
  description = "The application image BY DIGEST: ghcr.io/<owner>/<name>@sha256:... Never a tag."
  type        = string

  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.image))
    error_message = "image must be a digest reference (name@sha256:<64 hex>), not a tag."
  }
}

variable "front_network" {
  description = "The shared network owned by the edge root. The environment's proxy joins it."
  type        = string
  default     = "catshop-front"
}

variable "replicas" {
  description = "Copies of the application in this environment."
  type        = number
  default     = 2
}

variable "db_name" {
  type    = string
  default = "catshop"
}

variable "db_user" {
  type    = string
  default = "catshop"
}

variable "db_password" {
  description = "From the environment SECRET DB_PASSWORD."
  type        = string
  sensitive   = true
}

variable "app_secret" {
  description = "From the environment SECRET APP_SECRET."
  type        = string
  sensitive   = true
}

variable "cat_greeting" {
  description = "From the environment VARIABLE CAT_GREETING."
  type        = string
}

variable "log_level" {
  type = string
}

variable "cats_per_page" {
  type = number
}
