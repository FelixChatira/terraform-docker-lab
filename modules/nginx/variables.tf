variable "image_name" {
  description = "name of the image"
  type        = string
}

variable "container_name" {
  description = "name of the container"
  type        = string
}

variable "external_port" {
  description = "host port"
  type        = number
}

variable "restart_policy" {
  description = "Container restart policy"
  type        = string
}