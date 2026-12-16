terraform {
  required_version = ">= 1.6.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.2"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

module "stack" {
  source = "../../modules/stack"

  env_name = "integration"
  image    = var.image

  db_password  = var.db_password
  app_secret   = var.app_secret
  cat_greeting = var.cat_greeting

  log_level     = "debug"
  cats_per_page = 5
}
