variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "EU region for GDPR data residency"
  type        = string
  default     = "europe-north1" # Finland (Hamina) data center
}

variable "sgtm_container_image" {
  description = "Server-Side GTM container image URL"
  type        = string
  default     = "gcr.io/cloud-tagging-10302018/gtm-cloud-image:stable"
}

variable "sgtm_config_string" {
  description = "Base64-encoded sGTM container config string"
  type        = string
  sensitive   = true
}
