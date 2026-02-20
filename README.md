# Production-Ready 3-Tier Architecture on GCP (Terraform + Ansible)

This repository provides a practical, production-oriented reference for deploying and operating a 3-tier application stack on **Google Cloud Platform** using:

- **Terraform** for infrastructure provisioning.
- **Ansible** for operating system and application configuration.
- **GitHub Actions** for CI checks.

---

## 1) Architecture Overview

### Logical tiers

1. **Frontend tier (public subnet)**
   - Compute Engine VM running **Nginx**.
   - Exposed to internet (HTTP/HTTPS).
   - Reverse proxies requests to backend.

2. **Backend tier (private subnet)**
   - Compute Engine VM running **Python Flask + Gunicorn**.
   - No public IP.
   - Connects privately to Cloud SQL.

3. **Data tier (private service access)**
   - **Cloud SQL for MySQL 8.0** with private IP only.
   - Encrypted connections required (`ssl_mode = ENCRYPTED_ONLY`).

Additional storage:
- **GCS static bucket** with versioning and public access prevention enforced.

### Networking model

- Custom VPC with manual subnet mode.
- Public subnet for frontend.
- Private subnet for backend.
- Cloud NAT for private subnet egress.
- Firewall policy highlights:
  - Inbound 80/443 to frontend only.
  - SSH restricted by explicit CIDR allowlists.
  - Backend-to-DB traffic limited to TCP/3306.

---

## 2) Folder Structure

```text
.
├── .github/
│   └── workflows/
│       └── infra-ci.yml
├── ansible/
│   ├── ansible.cfg
│   ├── site.yml
│   ├── inventories/
│   │   ├── dev/hosts.ini
│   │   ├── staging/hosts.ini
│   │   └── prod/hosts.ini
│   ├── group_vars/all.yml
│   ├── roles/
│   │   ├── common/tasks/main.yml
│   │   ├── frontend/
│   │   │   ├── tasks/main.yml
│   │   │   └── handlers/main.yml
│   │   └── backend/
│   │       ├── tasks/main.yml
│   │       └── handlers/main.yml
│   ├── templates/
│   │   ├── nginx-frontend.conf.j2
│   │   ├── backend.env.j2
│   │   └── flaskapp.service.j2
│   └── roles/backend/files/backend-app/
│       ├── app.py
│       └── requirements.txt
└── terraform/
    ├── providers.tf
    ├── variables.tf
    ├── main.tf
    ├── outputs.tf
    ├── environments/
    │   ├── dev/{backend.hcl,terraform.tfvars}
    │   ├── staging/{backend.hcl,terraform.tfvars}
    │   └── prod/{backend.hcl,terraform.tfvars}
    └── modules/
        ├── network/
        ├── compute/
        ├── cloudsql/
        ├── gcs/
        └── iam/
```

---

## 3) Terraform Design

### Remote backend with GCS state

Terraform backend is declared as `gcs` and environment-specific values are passed through `backend.hcl`:

```bash
cd terraform
terraform init -backend-config=environments/dev/backend.hcl
terraform plan -var-file=environments/dev/terraform.tfvars
terraform apply -var-file=environments/dev/terraform.tfvars
```

State separation is achieved by per-environment `prefix` values:
- `dev/terraform-state`
- `staging/terraform-state`
- `prod/terraform-state`

### Modules

- `network`: VPC, subnets, router/NAT, firewall.
- `compute`: frontend/backend VM instances.
- `cloudsql`: private service connection + MySQL instance + DB/user/password.
- `gcs`: static bucket with security defaults.
- `iam`: least-privilege roles for instance service account.

### Environment isolation

Each environment has dedicated:
- CIDR ranges.
- state prefix.
- service account.
- sizing overrides (for example larger Cloud SQL in prod).

---

## 4) IAM and Least Privilege

Instance service account gets only required roles:

- `roles/logging.logWriter`
- `roles/monitoring.metricWriter`
- `roles/cloudsql.client`
- `roles/storage.objectAdmin` (bucket-scoped)

Best practice guidance:
- Prefer custom roles over broad predefined roles when requirements stabilize.
- Use separate service accounts per environment.
- Keep CI deploy identity separate from runtime identity.

---

## 5) Ansible Design

### What Ansible configures

- **frontend role**:
  - installs Nginx
  - deploys reverse-proxy config to backend tier
- **backend role**:
  - installs Python runtime
  - deploys Flask app
  - creates env file with DB config
  - runs Flask app via systemd + Gunicorn

### Run examples

```bash
cd ansible
ansible-playbook -i inventories/dev/hosts.ini site.yml
ansible-playbook -i inventories/staging/hosts.ini site.yml
ansible-playbook -i inventories/prod/hosts.ini site.yml
```

Store secrets (DB password, API keys) using:
- Ansible Vault, or
- Secret Manager lookup plugins.

Do not commit plaintext secrets in `group_vars`.

---

## 6) Security Best Practices

1. **Network segmentation**: backend and DB are private-only.
2. **Egress control**: Cloud NAT instead of public IP on backend.
3. **Identity-first access**: OS Login + IAM roles.
4. **Data protection**:
   - private Cloud SQL networking,
   - encrypted DB connections,
   - GCS public access prevention.
5. **State protection**:
   - remote backend in GCS,
   - lock down state bucket IAM,
   - enable bucket versioning and retention policies.
6. **Operational hardening**:
   - enable Cloud Logging/Monitoring,
   - patch cadence via Ansible,
   - add health checks and autoscaling MIGs for scale-out evolution.

---

## 7) CI/CD with GitHub Actions

Workflow file: `.github/workflows/infra-ci.yml`

Pipeline stages:

- **Terraform job**
  - `terraform fmt -check -recursive`
  - `terraform init -backend=false`
  - `terraform validate`

- **Ansible job**
  - install `ansible` + `ansible-lint`
  - lint playbook with `ansible-lint ansible/site.yml`

Recommended deployment model:

1. PR checks run lint/validate only.
2. Merge to `main` triggers deployment workflow (separate file recommended) with manual approvals for staging/prod environments.
3. Use GitHub OIDC federation to GCP (avoid long-lived JSON keys).

---

## 8) Production Readiness Enhancements (Next Steps)

To evolve this baseline into enterprise-grade production:

- Replace single VMs with Managed Instance Groups + Load Balancer.
- Add Cloud Armor WAF policy on frontend ingress.
- Move secrets to Secret Manager and use runtime retrieval.
- Add backup policies and PITR validation for Cloud SQL.
- Add policy as code checks (e.g., tfsec, checkov, OPA).
- Add drift detection workflow (`terraform plan` on schedule).

---

## 9) Quick Start Checklist

1. Create GCS state bucket (`tf-state-<project>`), enable versioning.
2. Create per-environment service accounts.
3. Fill environment `terraform.tfvars` values.
4. `terraform init/plan/apply` for target environment.
5. Update Ansible inventory with Terraform outputs.
6. Run `ansible-playbook` for each environment.

This repository is intentionally structured so you can practice end-to-end IaC + config management using real production patterns rather than ad-hoc scripts.
