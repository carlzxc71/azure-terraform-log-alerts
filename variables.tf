variable "azure_subscription_id" {
  type        = string
  description = "The subscription ID for the current context"
}

variable "environment" {
  type = string
  description = "The environment used for the deployment"
}

variable "location" {
  type = string
  description = "The location used for the deployment"
}

variable "location_short" {
  type = string
  description = "The short form of the location used for the deployment"
}