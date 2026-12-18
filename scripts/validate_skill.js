#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "144",
  "slug": "dvo-secrets-vault-kms-rotation",
  "title": "Managing Secrets with KMS, Vault, and Automated Key Rotation",
  "description": "Secures application credentials, API keys, and TLS/encryption keys using KMS, HashiCorp Vault, or cloud Secrets Managers with dynamic secrets and automated rotation.",
  "category": "Cloud, DevOps & Platform",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Secret Inventory",
      "detail": "DB credentials, third-party API keys, JWT/HMAC signing keys, and TLS private keys."
    },
    {
      "field": "Secret Store",
      "detail": "AWS Secrets Manager/KMS, GCP Secret Manager, HashiCorp Vault, or SOPS/age."
    },
    {
      "field": "Runtime Platform",
      "detail": "Kubernetes (External Secrets Operator / CSI Driver), ECS, Cloud Run, or systemd."
    },
    {
      "field": "Rotation Cadence",
      "detail": "Compliance/security rotation window (e.g., 30-90 days) and emergency revocation SLA."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Audit and Classify All Existing Secrets",
      "actions": [
        "Scan repositories with gitleaks or trufflehog to detect and immediately revoke any leaked historical secrets.",
        "Replace cloud access keys with OIDC/IAM Roles where supported."
      ]
    },
    {
      "stepTitle": "Centralize Storage with KMS Envelope Encryption",
      "actions": [
        "Provision secrets in Vault, AWS Secrets Manager, or GCP Secret Manager backed by KMS customer-managed keys.",
        "Grant each service IAM/Vault policy access strictly to its own path prefix."
      ]
    },
    {
      "stepTitle": "Wire Runtime Injection Without Disk Plaintext",
      "actions": [
        "Use External Secrets Operator (ESO), Secrets Store CSI Driver, or native Cloud Run/ECS secret injection.",
        "Avoid baking secrets into container images or Terraform state where avoidable."
      ]
    },
    {
      "stepTitle": "Implement Zero-Downtime Automated Rotation",
      "actions": [
        "Enable native rotation (e.g., alternating-user DB rotation or Vault dynamic DB leases).",
        "For JWT/HMAC keys, support JWKS / multi-key verification (accept current + previous key ID) during rotation windows."
      ]
    },
    {
      "stepTitle": "Enable Audit Logging and Verify Rotation Drill",
      "actions": [
        "Enable CloudTrail/Vault audit logs on secret read/write events and alert on anomalous access.",
        "Execute a live rotation test in staging and confirm running pods pick up new credentials without 5xx errors."
      ]
    }
  ],
  "rules": [
    "Zero-downtime rotation requires an overlap window: Issue new key -> Verify both old+new -> Switch signer/writer -> Revoke old key.",
    "Never store SOPS-encrypted or SealedSecrets without rotating any previously exposed plaintext.",
    "Set short TTLs on dynamic Vault leases (e.g., 1h-24h) with automatic renewal."
  ],
  "pitfalls": [
    "Rotating a database password in Secrets Manager without restarting or reloading apps that read env vars only at process startup.",
    "Using a single shared secret path across all microservices, violating least privilege.",
    "Forgetting that Terraform data/resource blocks for secrets can persist plaintext values inside terraform.tfstate."
  ],
  "checklist": [
    "Clean git history / gitleaks scan with any leaked keys revoked",
    "Centralized KMS-backed secret store with per-service least-privilege policies",
    "Runtime secret injection configured (ESO/CSI/native)",
    "Tested zero-downtime secret rotation procedure and audit logging enabled"
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
