terraform {
  required_version = ">= 1.6.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.9"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  host = var.docker_host
}


resource "random_password" "db" {
  length  = 24
  special = false
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_network" "net" {
  name = "catshop-net"
}

resource "docker_volume" "pgdata" {
  name = "catshop-pgdata"
}

resource "docker_container" "db" {
  name    = "catshop-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name    = docker_network.net.name
    aliases = ["db"]
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U ${var.db_user} -d ${var.db_name}"]
    interval = "5s"
    timeout  = "3s"
    retries  = 10
  }
}

resource "docker_container" "web" {
  count    = var.web_replicas
  name     = "catshop-web-${count.index}"
  hostname = "web-${count.index}"
  image    = docker_image.nginx.image_id
  restart  = "unless-stopped"

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = file("${path.module}/web.conf")
  }

  networks_advanced {
    name    = docker_network.net.name
    aliases = [local.web_names[count.index]]
  }
}

locals {
  web_names = [for i in range(var.web_replicas) : "web-${i}"]

  proxy_conf = templatefile("${path.module}/nginx.conf.tftpl", {
    backends = local.web_names
  })
}

resource "docker_container" "proxy" {
  name    = "catshop-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = local.proxy_conf
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
    protocol = "tcp"
  }

  networks_advanced {
    name    = docker_network.net.name
    aliases = ["proxy"]
  }

  depends_on = [docker_container.web]
}
