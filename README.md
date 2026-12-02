# net2008-pa3

Automates processing of web server access logs using Docker, Terraform and Ansible.
Creates JSON and XML summaries accessible via an nginx web server.

## Software Requirements
- Ubuntu (WSL2), Docker Desktop with WSL integration enabled
- Terraform, Ansible, Python 3, curl

## How to Run
1. Place log file to be processed in data/access.log
2. Run `chmod +x run.sh` if needed then execute pipeline with `./run.sh`
3. Open http://localhost:8800 to view generated reports
4. Run `./run.sh destroy` to destroy infrastructure created by Terraform
 
