# Joopler GCP compliance baseline

Deploy the CIS-aligned GCP security baseline Joopler verifies. Turns on
data-access audit logging, retains audit logs to a locked bucket, and enforces
the CIS organization policy constraints at the project. Human identity controls
(2-Step Verification) live in Google Workspace and are not managed here.

## Usage

```hcl
provider "google" {
  project = "acme-prod"
  region  = "us-central1"
}

module "joopler_baseline" {
  source  = "joopler/baseline/google"
  version = "~> 0.1"

  project_id = "acme-prod"
  labels     = { team = "platform", managed_by = "terraform" }
}
```

## What it deploys

| Area | Resource | Joopler control |
| --- | --- | --- |
| Audit logging | Data-access audit config (ADMIN_READ/DATA_READ/DATA_WRITE, all services) | `gcp-audit-logging` |
| Log retention | Locked storage bucket + project log sink | `gcp-log-retention` |
| Baseline posture | Org policy constraints: uniform bucket access, no SA key creation, OS Login, no default network, no public Cloud SQL | `gcp-cis-baseline`, `gcp-storage-uniform-access` |

## Inputs

| Name | Description | Default |
| --- | --- | --- |
| `project_id` | Project to apply the baseline to | (required) |
| `name_prefix` | Prefix for created resource names | `joopler-grc` |
| `location` | Audit-log bucket location | `US` |
| `log_retention_days` | Audit-log bucket retention | `365` |
| `enforce_org_policies` | Enforce the CIS boolean constraints | `true` |
| `labels` | Labels on created resources | `{}` |

## Notes

- The apply identity needs rights to set organization policies on the project
  (`roles/orgpolicy.policyAdmin`) and to manage audit configs and logging.
- Enforcing `iam.disableServiceAccountKeyCreation` and `compute.requireOsLogin`
  can affect existing workflows; review before applying to a live project.
- After apply, Joopler's GCP connector verifies the mapped controls. GCP control
  depth is expanding to match AWS - see the roadmap.
