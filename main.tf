# Joopler GCP compliance baseline. Turns on data-access audit logging, retains
# audit logs, and enforces the CIS-aligned organization policy constraints. Each
# block moves the mapped Joopler controls toward passing. Human identity controls
# (2SV/MFA enrollment) are managed in Google Workspace, not here.

# --- Required APIs ------------------------------------------------------------

resource "google_project_service" "orgpolicy" {
  project            = var.project_id
  service            = "orgpolicy.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "logging" {
  project            = var.project_id
  service            = "logging.googleapis.com"
  disable_on_destroy = false
}

# --- Data-access audit logging (gcp-audit-logging) ----------------------------

resource "google_project_iam_audit_config" "all_services" {
  project = var.project_id
  service = "allServices"

  audit_log_config { log_type = "ADMIN_READ" }
  audit_log_config { log_type = "DATA_READ" }
  audit_log_config { log_type = "DATA_WRITE" }
}

# --- Audit-log retention sink (gcp-log-retention) -----------------------------

resource "google_storage_bucket" "logs" {
  name                        = "${var.name_prefix}-audit-logs-${var.project_id}"
  project                     = var.project_id
  location                    = var.location
  uniform_bucket_level_access = true
  force_destroy               = false
  labels                      = var.labels

  retention_policy {
    retention_period = var.log_retention_days * 24 * 60 * 60
  }
}

resource "google_logging_project_sink" "audit" {
  name                   = "${var.name_prefix}-audit-sink"
  project                = var.project_id
  destination            = "storage.googleapis.com/${google_storage_bucket.logs.name}"
  unique_writer_identity = true
  depends_on             = [google_project_service.logging]
}

resource "google_storage_bucket_iam_member" "sink_writer" {
  bucket = google_storage_bucket.logs.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.audit.writer_identity
}

# --- CIS org policy constraints (gcp-cis-baseline) ----------------------------
# Enforce the boolean constraints that back several CIS GCP controls.

locals {
  boolean_constraints = var.enforce_org_policies ? [
    "storage.uniformBucketLevelAccess",     # gcp-storage-uniform-access
    "iam.disableServiceAccountKeyCreation",  # long-lived SA keys off
    "compute.requireOsLogin",                # OS Login for SSH
    "compute.skipDefaultNetworkCreation",    # no default network
    "sql.restrictPublicIp",                  # Cloud SQL private only
  ] : []
}

resource "google_org_policy_policy" "boolean" {
  for_each = toset(local.boolean_constraints)
  name     = "projects/${var.project_id}/policies/${each.value}"
  parent   = "projects/${var.project_id}"

  spec {
    rules {
      enforce = "TRUE"
    }
  }

  depends_on = [google_project_service.orgpolicy]
}
