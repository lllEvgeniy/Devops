# variables.tf — переменные корневого модуля

variable "yc_token" {
  description = "IAM-токен для доступа к Yandex Cloud"
  type        = string
}

variable "yc_cloud_id" {
  description = "ID облака"
  type        = string
}

variable "yc_folder_id" {
  description = "ID каталога"
  type        = string
}

variable "yc_zone" {
  description = "Зона доступности"
  type        = string
  default     = "ru-central1-a"
}

variable "subnet_id" {
  description = "ID подсети (должна существовать в указанной зоне)"
  type        = string
}

variable "public_ssh_key" {
  description = "Публичный SSH-ключ для доступа к ВМ"
  type        = string
}

variable "ssh_username" {
  description = "Имя пользователя для SSH на ВМ"
  type        = string
  default     = "ubuntu"
}

# ВМ 1
variable "vm_1_name" {
  description = "Имя первой ВМ"
  type        = string
  default     = "demo-vm-1"
}

variable "vm_1_cores" {
  description = "Количество ядер CPU для ВМ 1"
  type        = number
  default     = 2
}

variable "vm_1_memory" {
  description = "Объём памяти (GB) для ВМ 1"
  type        = number
  default     = 2
}

variable "vm_1_disk_size" {
  description = "Размер диска (GB) для ВМ 1"
  type        = number
  default     = 20
}

# ВМ 2
variable "vm_2_name" {
  description = "Имя второй ВМ"
  type        = string
  default     = "demo-vm-2"
}

variable "vm_2_cores" {
  description = "Количество ядер CPU для ВМ 2"
  type        = number
  default     = 2
}

variable "vm_2_memory" {
  description = "Объём памяти (GB) для ВМ 2"
  type        = number
  default     = 2
}

variable "vm_2_disk_size" {
  description = "Размер диска (GB) для ВМ 2"
  type        = number
  default     = 20
}
