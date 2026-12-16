terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.2"
    }
  }
}

locals {
  prefix       = "catshop-${var.env_name}"
  image_digest = split("@", var.image)[1]
  db_host      = "${local.prefix}-db"
  database_url = "postgresql://${var.db_user}:${var.db_password}@${local.db_host}:5432/${var.db_name}"

  
  config_material = {
    log_level     = var.log_level
    cat_greeting  = var.cat_greeting
    cats_per_page = var.cats_per_page
    app_secret    = var.app_secret == "" ? "unset" : substr(sha256(var.app_secret), 0, 12)
    database      = local.database_url == "" ? "unset" : substr(sha256(local.database_url), 0, 12)
  }
  config_fingerprint = substr(sha256(jsonencode(local.config_material)), 0, 16)
  app_names    = [for i in range(var.replicas) : "${local.prefix}-app-${i}"]
}

resource "docker_network" "env" {
  name = "${local.prefix}-net"
}

resource "docker_volume" "pgdata" {
  name = "${local.prefix}-pgdata"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_image" "app" {
  name         = var.image
  keep_locally = true
}

resource "docker_container" "db" {
  name    = local.db_host
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name    = docker_network.env.name
    aliases = [local.db_host]
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U ${var.db_user} -d ${var.db_name}"]
    interval = "5s"
    timeout  = "3s"
    retries  = 10
  }

  
  lifecycle {
    ignore_changes = [network_mode]
  }
}

resource "docker_container" "app" {
  count    = var.replicas
  name     = local.app_names[count.index]
  hostname = local.app_names[count.index]
  image    = docker_image.app.image_id
  restart  = "unless-stopped"

  env = [
    "APP_ENV=${var.env_name}",
    "LOG_LEVEL=${var.log_level}",
    "CAT_GREETING=${var.cat_greeting}",
    "CATS_PER_PAGE=${var.cats_per_page}",
    "APP_SECRET=${var.app_secret}",
    "DATABASE_URL=${local.database_url}",
    "IMAGE_DIGEST=${local.image_digest}",
    "INSTANCE_ID=${local.app_names[count.index]}",
  ]

  networks_advanced {
    name    = docker_network.env.name
    aliases = [local.app_names[count.index]]
  }

  depends_on = [docker_container.db]


  lifecycle {
    ignore_changes = [network_mode]
  }
}


resource "docker_container" "proxy" {
  name    = "${local.prefix}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = [for c in docker_container.app : c.name]
    })
  }

  networks_advanced {
    name    = docker_network.env.name
    aliases = ["${local.prefix}-proxy-internal"]
  }

  networks_advanced {
    name    = var.front_network
    aliases = ["${local.prefix}-proxy"]
  }

  lifecycle {
    ignore_changes = [network_mode]
  }
}
