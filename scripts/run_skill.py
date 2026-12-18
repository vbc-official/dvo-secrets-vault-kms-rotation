#!/usr/bin/env python3
"""Python runner and input validator for dvo-secrets-vault-kms-rotation."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
