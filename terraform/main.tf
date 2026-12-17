terraform {
  required_version = ">= 1.9"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "jwt_secret" {
  type      = string
  sensitive = true
}

variable "release_label" {
  type    = string
  default = "v1"
}

resource "docker_network" "app" {
  name   = "ssed-tf-net"
  driver = "bridge"
}

resource "docker_volume" "postgres" {
  name = "ssed-tf-postgres-data"
}

resource "docker_image" "app" {
  for_each = {
    postgres = "postgres:16-alpine"
    redis    = "redis:7-alpine"
    backend  = "localhost:5000/ssed-backend:1.0.0"
    frontend = "localhost:5000/ssed-frontend:1.0.0"
  }
  name         = each.value
  keep_locally = true
}

resource "docker_container" "postgres" {
  name  = "ssed-tf-postgres"
  image = docker_image.app["postgres"].image_id
  env = [
    "POSTGRES_DB=taskflow",
    "POSTGRES_USER=taskflow_user",
    "POSTGRES_PASSWORD=${var.db_password}"
  ]
  networks_advanced {
    name    = docker_network.app.name
    aliases = ["postgres"]
  }
  volumes {
    volume_name    = docker_volume.postgres.name
    container_path = "/var/lib/postgresql/data"
  }
  volumes {
    host_path      = abspath("${path.module}/../backend/db/init.sql")
    container_path = "/docker-entrypoint-initdb.d/init.sql"
    read_only      = true
  }
  healthcheck {
    test         = ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", "taskflow_user", "-d", "taskflow"]
    interval     = "3s"
    timeout      = "3s"
    retries      = 30
    start_period = "5s"
  }
  wait         = true
  wait_timeout = 120
}

resource "docker_container" "redis" {
  name  = "ssed-tf-redis"
  image = docker_image.app["redis"].image_id
  networks_advanced {
    name    = docker_network.app.name
    aliases = ["redis"]
  }
  healthcheck {
    test     = ["CMD", "redis-cli", "ping"]
    interval = "3s"
    timeout  = "3s"
    retries  = 20
  }
  wait         = true
  wait_timeout = 90
}

resource "docker_container" "backend" {
  name  = "ssed-tf-backend"
  image = docker_image.app["backend"].image_id
  env = [
    "PORT=3000",
    "DATABASE_URL=postgresql://taskflow_user:${var.db_password}@postgres:5432/taskflow",
    "REDIS_URL=redis://redis:6379",
    "JWT_SECRET=${var.jwt_secret}"
  ]
  networks_advanced {
    name    = docker_network.app.name
    aliases = ["backend"]
  }
  healthcheck {
    test     = ["CMD", "node", "-e", "fetch('http://127.0.0.1:3000/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"]
    interval = "5s"
    timeout  = "4s"
    retries  = 24
  }
  wait         = true
  wait_timeout = 120
  depends_on   = [docker_container.postgres, docker_container.redis]
}

resource "docker_container" "frontend" {
  name  = "ssed-tf-frontend"
  image = docker_image.app["frontend"].image_id
  networks_advanced {
    name    = docker_network.app.name
    aliases = ["frontend"]
  }
  ports {
    internal = 80
    external = 8082
    ip       = "127.0.0.1"
  }
  labels {
    label = "ssed.release"
    value = var.release_label
  }
  depends_on = [docker_container.backend]
}

output "app_url" {
  value = "http://127.0.0.1:8082"
}
