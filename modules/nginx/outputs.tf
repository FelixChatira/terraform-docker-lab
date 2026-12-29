output "container_id" {
  description = "ID of the Nginx container"
  value       = docker_container.nginx.id
}

output "container_name" {
  description = "name of the Nginx container"
  value       = docker_container.nginx.name
}

output "container_ip" {
  description = "ip address of Nginx container"
  value       = docker_container.nginx.network_data[0].ip_address
}