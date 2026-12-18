# Managing Secrets with KMS, Vault, and Automated Key Rotation (Quản lý Secret với KMS, HashiCorp Vault và xoay vòng khóa tự động)

> **Category / Danh mục:** Cloud, DevOps & Platform | **Repository:** `vbc-official/dvo-secrets-vault-kms-rotation` | **License:** MIT

- **EN:** Secures application credentials, API keys, and TLS/encryption keys using KMS, HashiCorp Vault, or cloud Secrets Managers with dynamic secrets and automated rotation.
- **VI:** **Quản lý Secret với KMS, HashiCorp Vault và xoay vòng khóa tự động** - Bảo vệ thông tin xác thực, API key và khóa mã hóa bằng KMS, HashiCorp Vault hoặc Secrets Manager với cơ chế secret động và xoay vòng tự động.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Managing Secrets with KMS, Vault, and Automated Key Rotation** (**Quản lý Secret với KMS, HashiCorp Vault và xoay vòng khóa tự động**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Secrets are stored in plaintext .env files, CI variables, or unencrypted Kubernetes Secrets.
- Database passwords, API keys, or JWT signing keys are static and have never been rotated.
- Enforcing audit logging, least-privilege secret access, and zero-downtime key rotation.

**Sample Prompts (EN / VI):**
- *"Use `dvo-secrets-vault-kms-rotation` to execute Managing Secrets with KMS, Vault, and Automated Key Rotation for my current project."*
- *"Áp dụng skill `dvo-secrets-vault-kms-rotation` (Quản lý Secret với KMS, HashiCorp Vault và xoay vòng khóa tự động) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Managing Secrets with KMS, Vault, and Automated Key Rotation."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Eliminate long-lived static credentials wherever possible by using IAM/OIDC workload identity or Vault dynamic secrets.
- Encrypt secrets at rest with KMS envelope encryption and never log, print, or commit plaintext secrets to Git.
- Design every secret consumer for dual-key or staged rotation so rotating credentials never causes downtime.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Secret Inventory** | DB credentials, third-party API keys, JWT/HMAC signing keys, and TLS private keys. |
| **Secret Store** | AWS Secrets Manager/KMS, GCP Secret Manager, HashiCorp Vault, or SOPS/age. |
| **Runtime Platform** | Kubernetes (External Secrets Operator / CSI Driver), ECS, Cloud Run, or systemd. |
| **Rotation Cadence** | Compliance/security rotation window (e.g., 30-90 days) and emergency revocation SLA. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Secret Inventory": "<DB credentials, third-party API keys, JWT/HMAC s>",
  "Secret Store": "<AWS Secrets Manager/KMS, GCP Secret Manager, Has>",
  "Runtime Platform": "<Kubernetes (External Secrets Operator / CSI Driv>",
  "Rotation Cadence": "<Compliance/security rotation window (e.g., 30-90>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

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

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Zero-downtime rotation requires an overlap window: Issue new key -> Verify both old+new -> Switch signer/writer -> Revoke old key.
- Never store SOPS-encrypted or SealedSecrets without rotating any previously exposed plaintext.
- Set short TTLs on dynamic Vault leases (e.g., 1h-24h) with automatic renewal.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Rotating a database password in Secrets Manager without restarting or reloading apps that read env vars only at process startup.
- [!] Using a single shared secret path across all microservices, violating least privilege.
- [!] Forgetting that Terraform data/resource blocks for secrets can persist plaintext values inside terraform.tfstate.

### Verification Checklist
- [ ] Clean git history / gitleaks scan with any leaked keys revoked
- [ ] Centralized KMS-backed secret store with per-service least-privilege policies
- [ ] Runtime secret injection configured (ESO/CSI/native)
- [ ] Tested zero-downtime secret rotation procedure and audit logging enabled

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/dvo-secrets-vault-kms-rotation.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\dvo-secrets-vault-kms-rotation` (Windows) or `~/.gemini/config/plugins/dvo-secrets-vault-kms-rotation` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/dvo-secrets-vault-kms-rotation/` into `.agents/skills/dvo-secrets-vault-kms-rotation` or `.claude/skills/dvo-secrets-vault-kms-rotation`.

### Repository Layout / Cấu trúc tệp
```text
dvo-secrets-vault-kms-rotation/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/dvo-secrets-vault-kms-rotation/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
