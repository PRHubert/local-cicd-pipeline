variable "image_name" {
  description = "Name:tag of the Docker image built by Jenkins"
  type        = string
  default     = "my-pipeline-app:latest"
}

variable "container_name" {
  description = "Name of the deployed container"
  type        = string
  default     = "my-pipeline-app"
}

variable "host_port" {
  description = "Port on the host machine to expose the app on"
  type        = number
  default     = 8081
}
