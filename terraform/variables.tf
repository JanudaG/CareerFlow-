variable "resource_group_name" {
  description = "Resource group for CareerFlow"
  type        = string
  default     = "careerflow-rg"
}

variable "location" {
  type    = string
  default = "malaysiawest"
}

variable "vm_name" {
  description = "CareerFlow virtual machine name"
  type        = string
  default     = "careerflow-vm"
}

variable "vm_size" {
  description = "Azure virtual machine size"
  type        = string
  default     = "Standard_B2als_v2"
}

variable "admin_username" {
  description = "Ubuntu administrator username"
  type        = string
  default     = "azureuser"
}
variable "ssh_source_cidr" {
  description = "Trusted public IP range allowed to access SSH"
  type        = string
}
