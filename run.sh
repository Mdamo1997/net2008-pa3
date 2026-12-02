#!/bin/bash
#Bash script that automates the entire pipeline

#Exit if command fails, undefined variable used, or pipeline fails
set -euo pipefail

#Destroys Terraform infrastructure when requested. Allows ./run.sh destroy
if [[ "${1:-}" == "destroy" ]]; then
    terraform -chdir=infra init
    terraform -chdir=infra destroy -auto-approve
    exit 0
fi

#Creates evidence directory
mkdir -p evidence

#Builds Docker image from Dockerfile in app/
docker build -t net2008-pa3:1.0 app/

#Initializes Terraform for infra/
terraform -chdir=infra init

#Creates Docker infrastructure defined in main.tf
terraform -chdir=infra apply -auto-approve | tee evidence/terraform_apply.txt

#Retrieves student ID from Terraform output
student_id=$(terraform -chdir=infra output -raw student_id_last4)

#Runs Ansible playbook to configure container pa3-report
ansible-playbook -i ansible/inventory.ini ansible/site.yml -e "student_id_last4=$student_id"

#Runs playbook a second time to demo idempotency
ansible-playbook -i ansible/inventory.ini ansible/site.yml -e "student_id_last4=$student_id" | tee evidence/ansible_run2.txt

#Retrieves website URL
report_url=$(terraform -chdir=infra output -raw report_url)

#Runs check_report.py
python3 tools/check_report.py "$report_url" | tee evidence/check_report.txt

#Saves JSON summary from server to evidence
curl -fsS "$report_url/summary.json" -o evidence/summary.json

#Confirmation
echo "Run.sh ran successfully"
