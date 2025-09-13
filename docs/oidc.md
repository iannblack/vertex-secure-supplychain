# GitHub → GCP OIDC (Workload Identity Federation)

```bash
PROJECT_ID=<your-project>
PROJECT_NUMBER=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')

gcloud iam workload-identity-pools create github-pool       --project=$PROJECT_ID --location=global --display-name="GitHub OIDC Pool"

gcloud iam workload-identity-pools providers create-oidc github-provider       --project=$PROJECT_ID --location=global --workload-identity-pool=github-pool       --display-name="GitHub Provider"       --issuer-uri="https://token.actions.githubusercontent.com"       --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository,attribute.ref=assertion.ref"       --attribute-condition="attribute.repository=='<OWNER>/<REPO>'"

SA_CI=sa-ci@$PROJECT_ID.iam.gserviceaccount.com
gcloud iam service-accounts add-iam-policy-binding $SA_CI       --role=roles/iam.workloadIdentityUser       --member="principalSet://iam.googleapis.com/projects/$PROJECT_NUMBER/locations/global/workloadIdentityPools/github-pool/attribute.repository/<OWNER>/<REPO>"
```

Add the following repository secrets:
- `GCP_PROJECT_ID`, `GCP_SA_CI_EMAIL`, `GCP_WIF_PROVIDER`
