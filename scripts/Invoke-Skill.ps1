<#
.SYNOPSIS
PowerShell runner for standalone skill repository dvo-secrets-vault-kms-rotation.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/dvo-secrets-vault-kms-rotation'
)

$ErrorActionPreference = 'Stop'
$SkillId = '144'
$SkillSlug = 'dvo-secrets-vault-kms-rotation'
$RepoUrl = 'https://github.com/vbc-official/dvo-secrets-vault-kms-rotation.git'

$RequiredInputs = @(
    @{ Field = 'Secret Inventory'; Detail = 'DB credentials, third-party API keys, JWT/HMAC signing keys, and TLS private keys.' },
    @{ Field = 'Secret Store'; Detail = 'AWS Secrets Manager/KMS, GCP Secret Manager, HashiCorp Vault, or SOPS/age.' },
    @{ Field = 'Runtime Platform'; Detail = 'Kubernetes (External Secrets Operator / CSI Driver), ECS, Cloud Run, or systemd.' },
    @{ Field = 'Rotation Cadence'; Detail = 'Compliance/security rotation window (e.g., 30-90 days) and emergency revocation SLA.' }
)
$Checklist = @(
    'Clean git history / gitleaks scan with any leaked keys revoked',
    'Centralized KMS-backed secret store with per-service least-privilege policies',
    'Runtime secret injection configured (ESO/CSI/native)',
    'Tested zero-downtime secret rotation procedure and audit logging enabled'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Managing Secrets with KMS, Vault, and Automated Key Rotation'
            Category = 'Cloud, DevOps & Platform'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
