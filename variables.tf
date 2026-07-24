variable "project_id" {
  description = "GCP project to apply the baseline to."
  type        = string
}

variable "name_prefix" {
  description = "Prefix for created resource names."
  type        = string
  default     = "joopler-grc"
}

variable "location" {
  description = "Location for the audit-log storage bucket."
  type        = string
  default     = "US"
}

variable "log_retention_days" {
  description = "Retention (days) for the audit-log bucket."
  type        = number
  default     = 365
}

variable "enforce_org_policies" {
  description = "Enforce the CIS-aligned boolean organization policy constraints at the project."
  type        = bool
  default     = true
}

variable "labels" {
  description = "Labels applied to created resources."
  type        = map(string)
  default     = {}
}
