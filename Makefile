.PHONY: fmt validate init plan clean
TF_DIR = terraform
fmt:
	terraform -chdir=$(TF_DIR) fmt -recursive
validate:
	terraform -chdir=$(TF_DIR) init -backend=false && terraform -chdir=$(TF_DIR) validate
plan:
	terraform -chdir=$(TF_DIR) plan
clean:
	rm -rf $(TF_DIR)/.terraform $(TF_DIR)/.terraform.lock.hcl
