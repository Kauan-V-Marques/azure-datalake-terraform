variable "project" {
  description = "Short project name, used in every resource name."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{2,9}$", var.project))
    error_message = "Use 3 to 10 lowercase letters or digits, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Use dev or prod."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "brazilsouth"
}

variable "suffix" {
  description = "Makes the globally unique names (storage, key vault, data factory) yours."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,6}$", var.suffix))
    error_message = "Use 3 to 6 lowercase letters or digits."
  }
}

variable "allowed_ips" {
  description = "Public IPv4 addresses allowed to reach the lake and the key vault."
  type        = set(string)
  default     = []
}

variable "monthly_budget" {
  description = "Monthly budget, in the currency of the subscription."
  type        = number
  default     = 50

  validation {
    condition     = var.monthly_budget > 0
    error_message = "The budget must be greater than zero."
  }
}

variable "budget_start" {
  description = "First day of the month the budget starts in, e.g. 2027-01-01."
  type        = string

  validation {
    condition     = can(regex("^\\d{4}-(0[1-9]|1[0-2])-01$", var.budget_start))
    error_message = "Use the first day of a month, as YYYY-MM-01."
  }
}

variable "alert_emails" {
  description = "Who is told when spending approaches the budget."
  type        = list(string)

  validation {
    condition     = length(var.alert_emails) > 0
    error_message = "Give at least one e-mail address."
  }
}
