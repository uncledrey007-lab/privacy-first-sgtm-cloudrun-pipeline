terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

resource "google_pubsub_topic" "telemetry_dlq" {
  name = "sgtm-telemetry-dlq"
}

resource "google_pubsub_topic" "telemetry_ingest" {
  name = "sgtm-telemetry-ingest"
}

resource "google_pubsub_subscription" "telemetry_sub" {
  name  = "sgtm-telemetry-worker-sub"
  topic = google_pubsub_topic.telemetry_ingest.name

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.telemetry_dlq.id
    max_delivery_attempts = 5
  }
}

resource "google_data_loss_prevention_deidentify_template" "pii_redaction" {
  parent       = "projects/${var.project_id}/locations/${var.region}"
  display_name = "sgtm-gdpr-pii-scrubber"
  description  = "Redacts emails, phone numbers, and IP addresses prior to storage"

  deidentify_config {
    info_type_transformations {
      transformations {
        info_types { name = "EMAIL_ADDRESS" }
        info_types { name = "PHONE_NUMBER" }
        info_types { name = "IP_ADDRESS" }
        primitive_transformation {
          character_mask_config {
            masking_character = "*"
            number_to_mask    = 0
          }
        }
      }
    }
  }
}

resource "google_cloud_run_v2_service" "sgtm_tagging_server" {
  name     = "sgtm-tagging-gateway"
  location = var.region

  template {
    scaling {
      min_instance_count = 0
      max_instance_count = 20
    }
    containers {
      image = var.sgtm_container_image
      env {
        name  = "CONTAINER_CONFIG"
        value = var.sgtm_config_string
      }
      env {
        name  = "RUN_AS_PREVIEW_SERVER"
        value = "false"
      }
    }
  }
}

resource "google_bigquery_dataset" "attribution_edw" {
  dataset_id  = "first_party_attribution"
  description = "GDPR-compliant first-party telemetry and offline CRM attribution"
  location    = "EU"
}
