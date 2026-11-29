<#
.SYNOPSIS
    Automated build script for compiling the SRF manuscript to PDF and DOCX.
#>

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ManuscriptDir = Join-Path $RepoRoot "manuscript"
$SourceMd = Join-Path $ManuscriptDir "SRF_V1_Manuscript.md"
$OutputPdf = Join-Path $ManuscriptDir "SRF_V1_Manuscript.pdf"
$OutputDocx = Join-Path $ManuscriptDir "SRF_V1_Manuscript.docx"

Write-Host "==> Checking Pandoc..." -ForegroundColor Cyan
if (-not (Get-Command pandoc -ErrorAction SilentlyContinue)) {
    throw "Pandoc is required but not found in PATH."
}

Push-Location $ManuscriptDir
try {
    Write-Host "==> Compiling DOCX..." -ForegroundColor Cyan
    pandoc "SRF_V1_Manuscript.md" -o "SRF_V1_Manuscript.docx" --resource-path=".:.."
    Write-Host "   Generated: $OutputDocx" -ForegroundColor Green

    Write-Host "==> Compiling PDF..." -ForegroundColor Cyan
    # Prefer xelatex: it handles the manuscript's non-ASCII text (Grützner, em dashes) natively.
    # pdflatex routes those through inputenc and can abort on a character it has no mapping for.
    $Engine = if (Get-Command xelatex -ErrorAction SilentlyContinue) { "xelatex" } elseif (Get-Command pdflatex -ErrorAction SilentlyContinue) { "pdflatex" } else { throw "Neither xelatex nor pdflatex found in PATH." }
    if ($Engine -eq "pdflatex") {
        Write-Warning "xelatex not found; falling back to pdflatex. Non-ASCII characters in the manuscript may fail to compile."
    }

    pandoc "SRF_V1_Manuscript.md" -o "SRF_V1_Manuscript.pdf" `
        --pdf-engine=$Engine `
        --resource-path=".:.." `
        -V geometry:margin=1in `
        -V fontsize=11pt
    Write-Host "   Generated: $OutputPdf (using $Engine)" -ForegroundColor Green
} finally {
    Pop-Location
}

# Mirror of `set-version.sh --check-artifacts`, implemented natively so Windows builds need no
# Git Bash. An unreadable artifact is a failure, not a skip: that is the state in which a stale
# PDF ships under new metadata.
function Get-ArtifactTextVersion {
    param([string]$Kind, [string]$Path)
    $text = $null
    switch ($Kind) {
        "pdf" {
            if (-not (Get-Command pdftotext -ErrorAction SilentlyContinue)) { return "MISSING_TOOL" }
            $tmp = [System.IO.Path]::GetTempFileName()
            try {
                & pdftotext $Path $tmp 2>$null | Out-Null
                if (Test-Path $tmp) { $text = Get-Content -Path $tmp -Raw -ErrorAction SilentlyContinue }
            } finally {
                Remove-Item $tmp -Force -ErrorAction SilentlyContinue
            }
        }
        "docx" {
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            try {
                $zip = [System.IO.Compression.ZipFile]::OpenRead($Path)
                try {
                    $entry = $zip.Entries | Where-Object { $_.FullName -eq "word/document.xml" } | Select-Object -First 1
                    if ($null -eq $entry) { return "UNREADABLE" }
                    $reader = New-Object System.IO.StreamReader($entry.Open())
                    try { $text = $reader.ReadToEnd() } finally { $reader.Dispose() }
                } finally {
                    $zip.Dispose()
                }
            } catch {
                return "UNREADABLE"
            }
            $text = [regex]::Replace($text, "<[^>]*>", "")
        }
        default { return "UNREADABLE" }
    }
    if ([string]::IsNullOrWhiteSpace($text)) { return "UNREADABLE" }
    $match = [regex]::Match($text, "Version\s+(\d+\.\d+\.\d+)")
    if ($match.Success) { return $match.Groups[1].Value }
    return "UNREADABLE"
}

Write-Host "==> Verifying the artifacts carry VERSION..." -ForegroundColor Cyan
$VersionFile = Join-Path $RepoRoot "VERSION"
if (Test-Path $VersionFile) {
    $ExpectedVersion = (Get-Content -Path $VersionFile -Raw).Trim()
    $failures = @()
    $artifacts = @(
        @{ Kind = "pdf";  Path = $OutputPdf },
        @{ Kind = "docx"; Path = $OutputDocx }
    )
    foreach ($a in $artifacts) {
        $name = Split-Path -Leaf $a.Path
        if (-not (Test-Path $a.Path)) {
            Write-Host "   MISSING $name" -ForegroundColor Red
            $failures += "$name is missing"
            continue
        }
        $found = Get-ArtifactTextVersion -Kind $a.Kind -Path $a.Path
        switch ($found) {
            "MISSING_TOOL" {
                Write-Host "   ERROR   $name cannot be verified: pdftotext is not installed (install poppler or MiKTeX)" -ForegroundColor Red
                $failures += "$name unverifiable (pdftotext missing)"
            }
            "UNREADABLE" {
                Write-Host "   ERROR   ${name}: no version string readable in the rendered text" -ForegroundColor Red
                $failures += "$name unreadable"
            }
            $ExpectedVersion {
                Write-Host "   OK      $name declares $found" -ForegroundColor Green
            }
            default {
                Write-Host "   STALE   $name declares $found, expected $ExpectedVersion (rebuild)" -ForegroundColor Red
                $failures += "$name declares $found"
            }
        }
    }
    if ($failures.Count -gt 0) {
        Write-Host "==> Build failed: an artifact does not declare the version in VERSION" -ForegroundColor Red
        Write-Host ("    " + ($failures -join "; ")) -ForegroundColor Red
        exit 1
    }
} else {
    Write-Warning "VERSION file not found; skipping artifact version verification."
}

Write-Host "==> Build complete!" -ForegroundColor Cyan
