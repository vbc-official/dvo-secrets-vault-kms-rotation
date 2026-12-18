#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="144"
SKILL_SLUG="dvo-secrets-vault-kms-rotation"
REPO_URL="https://github.com/vbc-official/dvo-secrets-vault-kms-rotation.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Secret Inventory" "DB credentials, third-party API keys, JWT/HMAC signing keys, and TLS private keys."
  printf '  - %s: %s\n' "Secret Store" "AWS Secrets Manager/KMS, GCP Secret Manager, HashiCorp Vault, or SOPS/age."
  printf '  - %s: %s\n' "Runtime Platform" "Kubernetes (External Secrets Operator / CSI Driver), ECS, Cloud Run, or systemd."
  printf '  - %s: %s\n' "Rotation Cadence" "Compliance/security rotation window (e.g., 30-90 days) and emergency revocation SLA."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Clean git history / gitleaks scan with any leaked keys revoked"
  printf '%s\n' "2. [ ] Centralized KMS-backed secret store with per-service least-privilege policies"
  printf '%s\n' "3. [ ] Runtime secret injection configured (ESO/CSI/native)"
  printf '%s\n' "4. [ ] Tested zero-downtime secret rotation procedure and audit logging enabled"
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Audit and Classify All Existing Secrets"
  printf '   - %s\n' "Scan repositories with gitleaks or trufflehog to detect and immediately revoke any leaked historical secrets."
  printf '   - %s\n' "Replace cloud access keys with OIDC/IAM Roles where supported."
  printf '%s\n' "2. Centralize Storage with KMS Envelope Encryption"
  printf '   - %s\n' "Provision secrets in Vault, AWS Secrets Manager, or GCP Secret Manager backed by KMS customer-managed keys."
  printf '   - %s\n' "Grant each service IAM/Vault policy access strictly to its own path prefix."
  printf '%s\n' "3. Wire Runtime Injection Without Disk Plaintext"
  printf '   - %s\n' "Use External Secrets Operator (ESO), Secrets Store CSI Driver, or native Cloud Run/ECS secret injection."
  printf '   - %s\n' "Avoid baking secrets into container images or Terraform state where avoidable."
  printf '%s\n' "4. Implement Zero-Downtime Automated Rotation"
  printf '   - %s\n' "Enable native rotation (e.g., alternating-user DB rotation or Vault dynamic DB leases)."
  printf '   - %s\n' "For JWT/HMAC keys, support JWKS / multi-key verification (accept current + previous key ID) during rotation windows."
  printf '%s\n' "5. Enable Audit Logging and Verify Rotation Drill"
  printf '   - %s\n' "Enable CloudTrail/Vault audit logs on secret read/write events and alert on anomalous access."
  printf '   - %s\n' "Execute a live rotation test in staging and confirm running pods pick up new credentials without 5xx errors."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Zero-downtime rotation requires an overlap window: Issue new key -> Verify both old+new -> Switch signer/writer -> Revoke old key."
  printf '  * %s\n' "Never store SOPS-encrypted or SealedSecrets without rotating any previously exposed plaintext."
  printf '  * %s\n' "Set short TTLs on dynamic Vault leases (e.g., 1h-24h) with automatic renewal."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
