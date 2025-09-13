# vertex-secure-supplychain

Secure software supply chain for **ML on Google Cloud**:
- Build trainer image → **sign with Cosign (keyless OIDC)** → **attest** (SLSA‑style) → **verify gate**
- If verification passes, launch **Vertex AI Custom Job** to train.
- Uses **GitHub Actions OIDC → GCP** (no long‑lived keys).

## Why this matters
Prevents running **untrusted images** in ML pipelines. Demonstrates governance and compliance signals (SSDF/SLSA) with reproducible CI.

## Architecture
```mermaid
flowchart LR
  subgraph GitHub[GitHub Actions]
    A1[Checkout]
    A2[Build Docker]
    A3[Cosign Sign (OIDC)]
    A4[Cosign Attest]
    A5[Verify Gate]
  end
  subgraph GCP[Google Cloud]
    R[(Artifact Registry)]
    V[Vertex AI Custom Job]
  end
  A2 --> R
  A3 --> R
  A4 --> R
  A5 -->|cosign verify & verify-attestation| R
  A5 -->|if OK| V
```

## Quickstart

### 0) Enable APIs
```
gcloud services enable aiplatform.googleapis.com artifactregistry.googleapis.com storage.googleapis.com       bigquery.googleapis.com secretmanager.googleapis.com
```

### 1) One-time setup (SAs, buckets, repo)
```
bash scripts/one_time_setup.sh
# Upload sample data so the job can run:
gsutil cp sample/curated.csv gs://$PROJECT_ID-ml-curated/curated.csv
```

### 2) GitHub repo secrets (Settings ▸ Secrets and variables ▸ Actions)
- `GCP_PROJECT_ID` → your project id
- `GCP_SA_CI_EMAIL` → `sa-ci@<project>.iam.gserviceaccount.com`
- `GCP_WIF_PROVIDER` → `projects/<PROJECT_NUMBER>/locations/global/workloadIdentityPools/github-pool/providers/github-provider`

> For OIDC pool/provider/binding, see `docs/oidc.md`.

### 3) Run workflow
- Push to `main` or trigger manually in **Actions** ▸ `supplychain-train`.

The workflow:
1. Auths to GCP with OIDC (no JSON keys)
2. Builds and pushes image to Artifact Registry
3. **cosign sign** (keyless) and **cosign attest** a predicate
4. **cosign verify** and **verify-attestation** (gate)
5. Launches **Vertex AI Custom Job** only if gate passes

### 4) Verify manually (optional)
```
bash policy/verify.sh       us-central1-docker.pkg.dev/$PROJECT_ID/mlops-secure/trainer:TAG_OR_SHA
```

## Folder structure
```
.
├─ src/                  # minimal trainer example
├─ policy/               # gate: verify signatures/attestations
├─ scripts/              # infra bootstrap
├─ .github/workflows/    # CI (build, sign, attest, verify, train)
├─ configs/              # job args
└─ Dockerfile
```

## Notes
- Uses **keyless** cosign (Sigstore). No private keys needed; relies on GitHub OIDC identity.
- This demo writes an **in-toto/SLSA-like** attestation with basic build metadata for verification.
- For stricter SLSA L3+, switch to the official SLSA **reusable workflow**.
