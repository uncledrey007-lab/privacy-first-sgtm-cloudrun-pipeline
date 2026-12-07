# Deployment Runbook: Live GCP Provisioning Guide

This Standard Operating Procedure (SOP) walks through deploying the 6-Stage Privacy-First Server-Side Attribution Pipeline onto a live Google Cloud Platform (GCP) project using Terraform.

---

## 1. Prerequisites

Ensure the following CLI tools are installed and authenticated on your workstation:
* **Google Cloud SDK (`gcloud`):** [Install Guide](https://google.com)
* **Terraform (`>= 1.5.0`):** [Install Guide](https://hashicorp.com)
* **Google Tag Manager Server Container:** Create a Server-Side GTM container in [https://google.com](https://google.com) and copy your Base64 **Container Config** string.

---

## 2. Authenticate & Set Your Target GCP Project

1. Log in to Google Cloud and set Application Default Credentials (ADC) so Terraform can provision resources:
   ```bash
   gcloud auth login
   gcloud auth application-default login
   ```

2. Set your target GCP Project ID and default EU region (`europe-north1` in Hamina, Finland for strict GDPR data residency):
   ```bash
   export PROJECT_ID="your-gcp-project-id"
   export REGION="europe-north1"

   gcloud config set project \$PROJECT_ID
   ```

---

## 3. Enable Required GCP APIs

Enable Cloud Run, Cloud DLP, Pub/Sub, BigQuery, and IAM APIs before running Terraform:

```bash
gcloud services enable \
  https://googleapis.com \
  https://googleapis.com \
  https://googleapis.com \
  https://googleapis.com \
  https://googleapis.com \
  https://googleapis.com
```

---

## 4. Configure Terraform Variables

1. Navigate into the `/terraform` directory:
   ```bash
   cd terraform
   ```

2. Create a local `terraform.tfvars` file (automatically ignored by Git so secrets never leak):
   ```bash
   cat << 'VARS' > terraform.tfvars
   project_id         = "your-gcp-project-id"
   region             = "europe-north1"
   sgtm_config_string = "PASTE_YOUR_BASE64_SGTM_CONTAINER_CONFIG_HERE"
   VARS
   ```

---

## 5. Initialize, Plan & Apply Infrastructure

1. **Initialize Terraform** (downloads the Google Cloud provider plugin):
   ```bash
   terraform init
   ```

2. **Preview the Execution Plan** (verify all 6 resources before creation):
   ```bash
   terraform plan
   ```

3. **Provision the Infrastructure**:
   ```bash
   terraform apply
   ```
   Type `yes` when prompted. Terraform will deploy:
   * Primary Pub/Sub topic (`sgtm-telemetry-ingest`) + Dead-Letter Queue (`sgtm-telemetry-dlq`)
   * Cloud DLP PII redaction template (`sgtm-gdpr-pii-scrubber`)
   * Scale-to-zero Cloud Run sGTM gateway (`sgtm-tagging-gateway`)
   * EU-resident BigQuery dataset (`first_party_attribution`)

4. **Retrieve Your Cloud Run Endpoint**:
   ```bash
   terraform output sgtm_service_url
   ```

---

## 6. Post-Deployment Edge Hardening (Production Checklist)

1. **Attach Custom First-Party Subdomain:** Map `https://yourdomain.com` to a **Global External Application Load Balancer** backed by your `sgtm-tagging-gateway` Cloud Run service.
2. **Attach Cloud Armor WAF Policy:** Enable OWASP Top 10 rules and rate-limiting on the Load Balancer backend.
3. **Update DNS:** Point your subdomain's `A` record to the Global External ALB static IPv4 address.

---

## 7. Teardown (Clean Up Resources)

To destroy all provisioned infrastructure and avoid ongoing charges during testing:
```bash
terraform destroy
```
