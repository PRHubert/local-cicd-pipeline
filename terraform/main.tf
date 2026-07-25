terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  # Uses the local Docker daemon by default via the Docker socket.
  # On Linux this is typically unix:///var/run/docker.sock
  # host = "unix:///var/run/docker.sock"
}

# Reference to the image that Jenkins builds via `docker build`.
# Terraform does NOT build the image itself here -- Jenkins builds it,
# and this data-driven resource just makes sure Terraform is aware of it
# and (re)creates the container whenever the image id changes.
resource "docker_image" "app_image" {
  name         = var.image_name
  keep_locally = true
}

resource "docker_container" "app_container" {
  name  = var.container_name
  image = docker_image.app_image.image_id

  ports {
    internal = 5000
    external = var.host_port
  }

  # Ensures old container is destroyed and a fresh one created
  # whenever the underlying image changes (i.e., every Jenkins build).
  restart = "unless-stopped"
}

output "app_url" {
  value = "http://localhost:${var.host_port}"
}
