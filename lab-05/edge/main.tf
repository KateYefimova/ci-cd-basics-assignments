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


resource "docker_network" "front" {
  name = "catshop-front"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "edge" {
  name    = "catshop-edge"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      routes = var.environments
    })
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
    protocol = "tcp"
  }

  networks_advanced {
    name    = docker_network.front.name
    aliases = ["edge"]
  }

  lifecycle {
    ignore_changes = [network_mode]
  }
}
