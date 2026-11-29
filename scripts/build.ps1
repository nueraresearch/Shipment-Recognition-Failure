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

Write-Host "==> Compiling DOCX..." -ForegroundColor Cyan
pandoc $SourceMd -o $OutputDocx
Write-Host "   Generated: $OutputDocx" -ForegroundColor Green

Write-Host "==> Compiling PDF..." -ForegroundColor Cyan
$Engine = if (Get-Command xelatex -ErrorAction SilentlyContinue) { "xelatex" } elseif (Get-Command pdflatex -ErrorAction SilentlyContinue) { "pdflatex" } else { throw "Neither xelatex nor pdflatex found in PATH." }

Push-Location $ManuscriptDir
try {
    pandoc "SRF_V1_Manuscript.md" -o "SRF_V1_Manuscript.pdf" `
        --pdf-engine=$Engine `
        --resource-path=".:.." `
        -V geometry:margin=1in `
        -V fontsize=11pt
    Write-Host "   Generated: $OutputPdf (using $Engine)" -ForegroundColor Green
} finally {
    Pop-Location
}

Write-Host "==> Build complete!" -ForegroundColor Cyan
