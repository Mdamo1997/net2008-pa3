#Defines Docker network, shared volume and containers made by Terraform

#Allows Terraform to interact with Docker
terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

provider "docker" {}

#Creates Docker network
resource "docker_network" "pa3_network" {
  name = "pa3-net"
}

#Creates Volume in Docker (Shared folder)
resource "docker_volume" "pa3_out" {
  name = "pa3-out"
}

#Creates Docker container pa3-app
resource "docker_container" "pa3_app" {
  name     = "pa3-app"
  image    = "net2008-pa3:1.0"
  command  = ["/data/access.log", "/out"]
  must_run = false

  #Mounts shared volume /out and /data where access.log is located
  volumes {
    host_path      = abspath("${path.module}/../data")
    container_path = "/data"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  networks_advanced {
    name = docker_network.pa3_network.name
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}

#Creates Docker container pa3-report
resource "docker_container" "pa3_report" {
  name    = "pa3-report"
  image   = "debian:bookworm-slim"
  command = ["sleep", "infinity"]

  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  networks_advanced {
    name = docker_network.pa3_network.name
  }

  #Maps host port (8800) to container port 
  ports {
    internal = 80
    external = var.report_port
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  #pa3-app is created before pa3-report
  depends_on = [docker_container.pa3_app]
}
