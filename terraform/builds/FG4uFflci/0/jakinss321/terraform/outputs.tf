# outputs.tf — выходы корневого модуля (2 ВМ)

output "vm_1_public_ip" {
  description = "Публичный IP первой ВМ"
  value       = module.vm_1.public_ip
}

output "vm_1_internal_ip" {
  description = "Внутренний IP первой ВМ"
  value       = module.vm_1.internal_ip
}

output "vm_2_public_ip" {
  description = "Публичный IP второй ВМ"
  value       = module.vm_2.public_ip
}

output "vm_2_internal_ip" {
  description = "Внутренний IP второй ВМ"
  value       = module.vm_2.internal_ip
}
