output "container_ids" {
  value = {
    for key, instance in module.nginx :
    key => instance.container_id
  }
}

output "container_names" {
  value = {
    for key, instance in module.nginx :
    key => instance.container_name
  }
}

output "container_ips" {
  value = {
    for key, instance in module.nginx :
    key => instance.container_ip
  }
}