# zapp-ai-template

Zappsec AI/ML repository template. Provides Terraform + Helm + Azure AI Foundry scaffolding
with the full Zappsec DevSecOps pipeline pre-wired, including AI supply chain security.

## What you get out of the box

- All security scanning from `zapp-infra-template` plus:
  - **ModelScan** — scans model files for malicious code
  - **Presidio PII scan** — scans training data for SSNs, emails, credit cards, etc.
  - **HuggingFace source verification** — allowlist + SHA256 checksum enforcement
  - **AI-enriched SBOM** — model files included in CycloneDX bill of materials
- Azure AI Foundry workspace + online endpoint + batch endpoint deployment
- AKS Helm deployment for model serving

## Getting started

### 1. Use this template

Click **Use this template** → **Create a new repository** on GitHub.

### 2. Set required secrets

Settings → Secrets and variables → Actions

| Secret | Description |
|--------|-------------|
| `AZURE_CLIENT_ID` | Service principal / managed identity client ID |
| `AZURE_TENANT_ID` | Azure tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Azure subscription ID |

### 3. Set required variables

Settings → Secrets and variables → Actions → Variables

| Variable | Example | Description |
|----------|---------|-------------|
| `AZURE_LOCATION` | `eastus` | Azure region |
| `AI_FOUNDRY_WORKSPACE_DEV` | `aml-ws-dev` | AI Foundry workspace name (dev) |
| `AI_FOUNDRY_WORKSPACE_STAGING` | `aml-ws-staging` | AI Foundry workspace name (staging) |
| `AI_FOUNDRY_WORKSPACE_PROD` | `aml-ws-prod` | AI Foundry workspace name (prod) |
| `AZURE_RESOURCE_GROUP_DEV` | `rg-ai-dev` | Resource group (dev) |
| `AZURE_RESOURCE_GROUP_STAGING` | `rg-ai-staging` | Resource group (staging) |
| `AZURE_RESOURCE_GROUP_PROD` | `rg-ai-prod` | Resource group (prod) |
| `KUBE_NAMESPACE` | `ai-serving` | Kubernetes namespace for model serving |

### 4. Configure environment protection rules

Settings → Environments:

- **dev** — no protection rules (auto-deploys)
- **staging** — require 1 reviewer
- **prod** — require 2 reviewers + deployment branch: `main` only

### 5. Customize the model allowlist

Edit [`ai/policies/model-allowlist.yml`](ai/policies/model-allowlist.yml):

1. Add your approved HuggingFace orgs/models to `approved_models`
2. Before going to prod: add SHA256 checksums under `model_checksums`
3. When ready to enforce: set `block_on_unapproved_source: true` and `block_on_missing_checksum: true`

### 6. Add your AI infrastructure

- Add Terraform modules under `terraform/modules/`
- Update environment `main.tf` files to call your modules
- Add model registration YAML files under `ai/models/` (see [`ai/models/README.md`](ai/models/README.md))
- Update `ai/endpoints/*/online-endpoint.yml` with your deployment specs

### 7. Training data

Place training data under `data/`. The directory is gitignored for large files — use Azure ML
datastores for actual data. The Presidio PII scanner will check any CSV/JSON/TXT files present
in the repo at scan time.

## Security rules

| Rule | Behaviour |
|------|-----------|
| `.pkl`, `.pt`, `.pth` files committed | Pipeline **blocked** |
| Model from non-approved org | Warning (set `block_on_unapproved_source: true` to block) |
| Malicious model file detected (ModelScan) | Pipeline **blocked** |
| PII found in training data | Pipeline blocked by default (`PII_SCAN_BLOCK=false` to warn only) |
| CRITICAL/HIGH CVE in dependencies | Pipeline **blocked** |

## Pipeline structure

```
pipeline.yml
  └─ ci-security.yml   (subratad1990/devsecops-framework)  ← AI supply chain included
  └─ ci-quality.yml    (subratad1990/devsecops-framework)  ← AI-enriched SBOM
  └─ cd-deployment.yml (subratad1990/devsecops-framework)  ← AI Foundry deploy
```
