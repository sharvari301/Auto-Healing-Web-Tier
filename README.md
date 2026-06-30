# Azure Auto-Healing Web Tier

A production-ready, auto-healing NGINX web tier on **Azure**, provisioned entirely with **Terraform**. Losing any single VM triggers automatic replacement — no manual action required.

---

## Why Azure?

| Reason | Detail |
|--------|--------|
| **VMSS native auto-repair** | `automatic_instance_repair` replaces unhealthy VMs without any custom scripts |
| **Mature Terraform provider** | `azurerm ~> 4.0` has full VMSS, LB, and rolling-upgrade support out of the box |
| **Free-tier / low-cost options** | `Standard_B1s` VMs are among the cheapest compute in Azure |
| **australiaeast region** | Closest region to Australian users; relevant for AUD cost estimate |

---

## Architecture

```
Internet
    │  HTTP :80
    ▼
Standard Public IP (Static)
    │
Standard Load Balancer
  ├── Health Probe: HTTP GET / every 15 s
  └── Rule: port 80 → backend pool
    │  Round-robin across healthy VMs
    ▼
VNet 10.0.0.0/16  ──  NSG (Allow :80, :22)
  └── Subnet 10.0.1.0/24
        └── VM Scale Set (min 2 instances, Ubuntu 22.04)
              ├── VM-1  NGINX :80   ← cloud-init on first boot
              └── VM-2  NGINX :80
              [VM-N  auto-scaled on demand]

Auto-Heal flow:
  LB probe fails → VM removed from pool → grace period 30 min
  → VMSS replaces VM automatically → new VM boots with cloud-init → healthy
```

> A visual architecture diagram is embedded in the repository (`architecture-diagram` widget).

---

## Project Structure

```
azure-auto-healing-web/
├── versions.tf                     # Terraform + provider versions
├── main.tf                         # Root module: resource group + 3 child modules
├── variables.tf                    # All input variables with descriptions
├── outputs.tf                      # LB public IP, web URL, VMSS name
├── terraform.tfvars.example        # Copy → terraform.tfvars and fill in values
├── .gitignore
├── Dockerfile                      # (bonus) NGINX container image
├── index.html                      # (bonus) Custom welcome page
├── modules/
│   ├── networking/                 # VNet, Subnet, NSG, Public IP
│   ├── loadbalancer/               # Standard LB, health probe, LB rules
│   └── vmss/                       # Linux VMSS, auto-heal, rolling upgrades
├── scripts/
│   ├── cloud-init-nginx.yaml       # Native NGINX install via cloud-init
│   └── cloud-init-docker.yaml      # Docker pull & run via cloud-init (bonus)
└── .github/
    └── workflows/
        └── terraform-validate.yml  # CI: fmt + validate + plan on PR
```

---

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Terraform | >= 1.9.0 | https://developer.hashicorp.com/terraform/install |
| Azure CLI | >= 2.60 | https://learn.microsoft.com/en-us/cli/azure/install-azure-cli |
| Docker | Any | https://docs.docker.com/get-docker/ (bonus only) |

### Azure login

```bash
az login
az account set --subscription "YOUR_SUBSCRIPTION_ID"
```

---

## Quick Start

### 1 — Clone & configure

```bash
git clone https://github.com/YOUR_GITHUB_USERNAME/azure-auto-healing-web.git
cd azure-auto-healing-web

cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — fill in subscription_id and admin_password
```

### 2 — Initialise

```bash
terraform init
```

### 3 — Plan (review what will be created — no changes made)

```bash
terraform plan
```

### 4 — Apply (provisions all resources — optional)

```bash
terraform apply
```

Second run makes **zero changes** — the configuration is fully idempotent.

### 5 — Access the web tier

```bash
terraform output web_url
# Open the printed URL in your browser
```

### 6 — Destroy (clean up)

```bash
terraform destroy
```

---

## Bonus: Docker image

Build and push the custom NGINX image to GitHub Container Registry (free):

```bash
# 1. Build
docker build -t ghcr.io/YOUR_GITHUB_USERNAME/nginx-welcome:latest .

# 2. Login (create a GitHub Personal Access Token with write:packages scope)
echo $GITHUB_TOKEN | docker login ghcr.io -u YOUR_GITHUB_USERNAME --password-stdin

# 3. Push
docker push ghcr.io/YOUR_GITHUB_USERNAME/nginx-welcome:latest
```

Then enable Docker mode in Terraform:

```hcl
# terraform.tfvars
use_docker   = true
docker_image = "ghcr.io/YOUR_GITHUB_USERNAME/nginx-welcome:latest"
```

Re-run `terraform apply` — VMs will pull and run the container on boot.

---

## Self-Healing Demo

To prove auto-healing works after deployment:

```bash
# 1. List VM instances in the scale set
az vmss list-instances \
  --resource-group autoheal-dev-rg \
  --name autoheal-dev-vmss \
  --output table

# 2. Delete one instance (simulates a VM failure)
az vmss delete-instances \
  --resource-group autoheal-dev-rg \
  --name autoheal-dev-vmss \
  --instance-ids 0

# 3. Watch Azure replace it automatically (takes ~5–10 minutes)
az vmss list-instances \
  --resource-group autoheal-dev-rg \
  --name autoheal-dev-vmss \
  --output table --query "[].{ID:instanceId, State:provisioningState}"
```

The web tier stays up throughout because the load balancer routes traffic to VM-2 while VM-1 is being replaced.

---

## GitHub Actions CI Pipeline

The pipeline at `.github/workflows/terraform-validate.yml` runs on every push and PR:

| Step | Trigger | What it does |
|------|---------|--------------|
| `terraform fmt -check` | push + PR | Fails if code is not formatted |
| `terraform validate` | push + PR | Validates HCL syntax and references |
| `terraform plan` | PR only | Generates a plan (requires Azure secrets in repo settings) |

**Required GitHub Secrets** (Settings → Secrets → Actions):

| Secret | Value |
|--------|-------|
| `AZURE_CLIENT_ID` | Service principal App ID |
| `AZURE_CLIENT_SECRET` | Service principal password |
| `AZURE_SUBSCRIPTION_ID` | Your Azure subscription ID |
| `AZURE_TENANT_ID` | Your Azure AD tenant ID |
| `ADMIN_PASSWORD` | VM admin password |

---

## Assumptions

1. A single Azure subscription is used; no cross-subscription networking is needed.
2. The reviewer runs `terraform plan` only — actual `apply` is optional per the brief.
3. SSH access left open to `*` in the NSG for demo convenience; in production, restrict to a bastion host or VPN CIDR.
4. `Standard_B1s` VMs (1 vCPU / 1 GB RAM) are sufficient for a static NGINX page.
5. No persistent storage or database is required.
6. Azure Availability Zones are not configured (single-region, VMSS handles fault domains automatically).
7. Terraform state is stored locally; for a team/production setup, configure an Azure Storage Account backend.

---

## Estimated Monthly Cost (australiaeast)

> Prices in AUD based on Azure public pricing as of June 2026. Actual costs vary.

| Resource | SKU | Qty | AUD/month |
|----------|-----|-----|-----------|
| Standard_B1s VM | 1 vCPU · 1 GB | 2 | ~$14.40 |
| Standard Load Balancer | 1 rule | 1 | ~$27.60 |
| Standard Public IP | Static | 1 | ~$4.40 |
| OS Disk (Standard LRS) | 30 GB | 2 | ~$4.80 |
| **Total** | | | **~$51.20/month** |

**Note:** The cost exceeds the AUD $20 target because the Azure Standard Load Balancer (~AUD $27.60/month) is required — the Basic LB was retired in September 2025. For a short demo or review-only (terraform plan), you can deploy for a few hours and destroy immediately; actual cost for a 4-hour session would be under AUD $1.00.

**Cost optimisation options:**
- Use Spot instances for the VMSS (up to 90 % discount, suitable for non-production)
- Stop VMs when not in use (`az vmss deallocate`)
- Destroy the stack immediately after review (`terraform destroy`)

---

## Tagging Convention

All resources share these tags (set in `locals.common_tags` in `main.tf`):

| Tag | Example value |
|-----|--------------|
| `Project` | `autoheal` |
| `Environment` | `dev` |
| `ManagedBy` | `Terraform` |
| `Owner` | `Platform-Team` |

---

## Naming Convention

Pattern: `{project_name}-{environment}-{resource_type_suffix}`

Examples: `autoheal-dev-rg`, `autoheal-dev-vnet`, `autoheal-dev-lb`, `autoheal-dev-vmss`
