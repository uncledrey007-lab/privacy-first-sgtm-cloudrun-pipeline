output "sgtm_service_url" {
  description = "Cloud Run URL to map behind your Global External ALB & Cloud Armor WAF"
  value       = google_cloud_run_v2_service.sgtm_tagging_server.uri
}

output "pubsub_topic_id" {
  description = "Pub/Sub topic ID for decoupled telemetry streaming"
  value       = google_pubsub_topic.telemetry_ingest.id
}
