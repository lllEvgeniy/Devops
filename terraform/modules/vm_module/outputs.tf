# outputs.tf — выходы модуля ВМ

output "id" {
  description = "ID созданной ВМ"
  value       = yandex_compute_instance.vm.id
}

output "public_ip" {
  description = "Публичный IP ВМ (для SSH)"
  value       = yandex_compute_instance.vm.network_interface[0].nat_ip_address
}

output "internal_ip" {
  description = "Внутренний IP ВМ в подсети"
  value       = yandex_compute_instance.vm.network_interface[0].ip_address
}
