---
name: dvo-secrets-vault-kms-rotation
description: >-
  Use when: Secrets are stored in plaintext .env files, CI variables, or unencrypted Kubernetes Secrets. Secures application credentials, API keys, and TLS/encryption keys using KMS, HashiCorp Vault, or cloud Secrets Managers with dynamic secrets and automated rotation. Produces: Clean git history / gitleaks scan with any leaked keys revoked. | Kích hoạt khi cần: Quản lý Secret với KMS, HashiCorp Vault và xoay vòng khóa tự động - Bảo vệ thông tin xác thực, API key và khóa mã hóa bằng KMS, HashiCorp Vault hoặc Secrets Manager với cơ chế secret động và xoay vòng tự động..
---

# Managing Secrets with KMS, Vault, and Automated Key Rotation (Quản lý Secret với KMS, HashiCorp Vault và xoay vòng khóa tự động)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Cloud, DevOps & Platform | **Repository:** `vbc-official/dvo-secrets-vault-kms-rotation`
> **VI Summary:** Bảo vệ thông tin xác thực, API key và khóa mã hóa bằng KMS, HashiCorp Vault hoặc Secrets Manager với cơ chế secret động và xoay vòng tự động.

## 1. When to Use / Khi nào kích hoạt
- Secrets are stored in plaintext .env files, CI variables, or unencrypted Kubernetes Secrets.
- Database passwords, API keys, or JWT signing keys are static and have never been rotated.
- Enforcing audit logging, least-privilege secret access, and zero-downtime key rotation.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Eliminate long-lived static credentials wherever possible by using IAM/OIDC workload identity or Vault dynamic secrets.
- Encrypt secrets at rest with KMS envelope encryption and never log, print, or commit plaintext secrets to Git.
- Design every secret consumer for dual-key or staged rotation so rotating credentials never causes downtime.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Secret Inventory** | DB credentials, third-party API keys, JWT/HMAC signing keys, and TLS private keys. |
| **Secret Store** | AWS Secrets Manager/KMS, GCP Secret Manager, HashiCorp Vault, or SOPS/age. |
| **Runtime Platform** | Kubernetes (External Secrets Operator / CSI Driver), ECS, Cloud Run, or systemd. |
| **Rotation Cadence** | Compliance/security rotation window (e.g., 30-90 days) and emergency revocation SLA. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Audit and Classify All Existing Secrets
  - Scan repositories with gitleaks or trufflehog to detect and immediately revoke any leaked historical secrets.
  - Replace cloud access keys with OIDC/IAM Roles where supported.

### Step 2: Centralize Storage with KMS Envelope Encryption
  - Provision secrets in Vault, AWS Secrets Manager, or GCP Secret Manager backed by KMS customer-managed keys.
  - Grant each service IAM/Vault policy access strictly to its own path prefix.

### Step 3: Wire Runtime Injection Without Disk Plaintext
  - Use External Secrets Operator (ESO), Secrets Store CSI Driver, or native Cloud Run/ECS secret injection.
  - Avoid baking secrets into container images or Terraform state where avoidable.

### Step 4: Implement Zero-Downtime Automated Rotation
  - Enable native rotation (e.g., alternating-user DB rotation or Vault dynamic DB leases).
  - For JWT/HMAC keys, support JWKS / multi-key verification (accept current + previous key ID) during rotation windows.

### Step 5: Enable Audit Logging and Verify Rotation Drill
  - Enable CloudTrail/Vault audit logs on secret read/write events and alert on anomalous access.
  - Execute a live rotation test in staging and confirm running pods pick up new credentials without 5xx errors.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Zero-downtime rotation requires an overlap window: Issue new key -> Verify both old+new -> Switch signer/writer -> Revoke old key.
- Never store SOPS-encrypted or SealedSecrets without rotating any previously exposed plaintext.
- Set short TTLs on dynamic Vault leases (e.g., 1h-24h) with automatic renewal.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Rotating a database password in Secrets Manager without restarting or reloading apps that read env vars only at process startup.
- [!] Using a single shared secret path across all microservices, violating least privilege.
- [!] Forgetting that Terraform data/resource blocks for secrets can persist plaintext values inside terraform.tfstate.

### Verification Checklist
- [ ] Clean git history / gitleaks scan with any leaked keys revoked
- [ ] Centralized KMS-backed secret store with per-service least-privilege policies
- [ ] Runtime secret injection configured (ESO/CSI/native)
- [ ] Tested zero-downtime secret rotation procedure and audit logging enabled
