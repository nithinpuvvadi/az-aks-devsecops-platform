variable "location" {
  description = "Azure region for Day 2 resources"
  type        = string
  default     = "centralindia"
}

variable "env" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "project" {
  description = "Project prefix"
  type        = string
  default     = "devsecops"
}

variable "aks_node_count" {
  description = "Initial node count for AKS default node pool"
  type        = number
  default     = 1
}

variable "aks_node_vm_size" {
  description = "VM size for AKS default node pool"
  type        = string
  default     = "Standard_D2s_v5"
}
