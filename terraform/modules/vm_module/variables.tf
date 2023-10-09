# variables.tf — входные переменные модуля ВМ

variable "vm_name" {
  description = "Название виртуальной машины"
  type        = string
}

variable "resources" {
  description = "Ресурсы ВМ: CPU (cores), память (GB), размер диска (GB)"
  type = object({
    cores = number
    memory = number
    disk_size = number
  })
}

variable "network" {
  description = "Сетевые настройки: subnet_id, зона, NAT"
  type = object({
    subnet_id = string
    zone     = string
    nat      = optional(bool, true)
  })
}

variable "auth" {
  description = "Настройки авторизации: публичный SSH-ключ, имя пользователя"
  type = object({
    public_ssh_key = string
    username       = optional(string, "ubuntu")
  })
}

variable "image_family" {
  description = "Семейство образа ОС (например ubuntu-2204-lts)"
  type        = string
  default     = "ubuntu-2204-lts"
}
