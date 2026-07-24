output "audit_log_bucket" {
  description = "Storage bucket retaining exported audit logs."
  value       = google_storage_bucket.logs.name
}

output "log_sink_writer_identity" {
  description = "Service identity the log sink writes as."
  value       = google_logging_project_sink.audit.writer_identity
}

output "enforced_constraints" {
  description = "Organization policy constraints enforced at the project."
  value       = keys(google_org_policy_policy.boolean)
}

output "satisfied_controls" {
  description = "Joopler control keys this module moves toward passing (expands GCP coverage)."
  value = [
    "gcp-audit-logging",
    "gcp-log-retention",
    "gcp-storage-uniform-access",
    "gcp-cis-baseline",
  ]
}
