<#
.SYNOPSIS
    Compile the SRF manuscript to PDF and DOCX and record what produced them.

.DESCRIPTION
    No version checking happens here: a compile should fail for compile reasons only. The
    BUILD-INFO stamp written on success is checked by `set-version.sh --check-build`, which
    scripts/release.sh runs before committing and depositing (run it in Git Bash on Windows).
#>

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ManuscriptDir = Join-Path $RepoRoot "manuscript"
$SourceMd = Join-Path $ManuscriptDir "SRF_V1_Manuscript.md"
$ReferenceDocx = Join-Path $ManuscriptDir "reference.docx"
$OutputPdf = Join-Path $ManuscriptDir "SRF_V1_Manuscript.pdf"
$OutputDocx = Join-Path $ManuscriptDir "SRF_V1_Manuscript.docx"
$BuildInfo = Join-Path $ManuscriptDir "BUILD-INFO"
$FiguresDir = Join-Path $RepoRoot "figures"

function Get-Sha256([string]$Path) {
    (Get-FileHash -Algorithm SHA256 -Path $Path).Hash.ToLower()
}

function Get-Sha256OfString([string]$Text) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
        ([System.BitConverter]::ToString($sha.ComputeHash($bytes))).Replace("-", "").ToLower()
    } finally {
        $sha.Dispose()
    }
}

Write-Host "==> Checking Pandoc..." -ForegroundColor Cyan
if (-not (Get-Command pandoc -ErrorAction SilentlyContinue)) {
    throw "Pandoc is required but not found in PATH."
}

Push-Location $ManuscriptDir
try {
    Write-Host "==> Compiling DOCX..." -ForegroundColor Cyan
    # reference.docx fixes Letter page geometry at 1in margins; without it pandoc assumes 1.33in
    # margins and clamps every image to 5.83in, disagreeing with the PDF's 6.5in figures.
    pandoc "SRF_V1_Manuscript.md" -o "SRF_V1_Manuscript.docx" `
        --resource-path=".:.." `
        --reference-doc=reference.docx
    Write-Host "   Generated: $OutputDocx" -ForegroundColor Green

    Write-Host "==> Compiling PDF..." -ForegroundColor Cyan
    # Prefer xelatex: it handles the manuscript's non-ASCII text (Grützner, em dashes) natively.
    # pdflatex routes those through inputenc and can abort on a character it has no mapping for.
    $Engine = if (Get-Command xelatex -ErrorAction SilentlyContinue) { "xelatex" } elseif (Get-Command pdflatex -ErrorAction SilentlyContinue) { "pdflatex" } elseif (Get-Command tectonic -ErrorAction SilentlyContinue) { "tectonic" } else { throw "No TeX engine found in PATH: need xelatex, pdflatex or tectonic." }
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

# Provenance stamp. Same line order and format as scripts/build.sh, and the same figure digest:
# the PNGs in name order, then the SVGs, each hash newline-terminated, digested again.
$figureHashes = @()
foreach ($pattern in @("*.png", "*.svg")) {
    Get-ChildItem -Path $FiguresDir -Filter $pattern -File |
        Sort-Object Name |
        ForEach-Object { $figureHashes += Get-Sha256 $_.FullName }
}
$figureStream = ($figureHashes -join "`n") + "`n"

$VersionPath = Join-Path $RepoRoot "VERSION"
$Version = if (Test-Path $VersionPath) { (Get-Content -Path $VersionPath -Raw).Trim() } else { "unknown" }
$PandocVersion = (& pandoc --version | Select-Object -First 1)

$lines = @(
    "version=$Version",
    "source_sha256=$(Get-Sha256 $SourceMd)",
    "reference_sha256=$(Get-Sha256 $ReferenceDocx)",
    "figures_sha256=$(Get-Sha256OfString $figureStream)",
    "pandoc=$PandocVersion",
    "engine=$Engine",
    "built=$([DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ'))"
)

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllLines($BuildInfo, $lines, $utf8NoBom)

Write-Host "==> Wrote $BuildInfo" -ForegroundColor Cyan
Write-Host "==> Build complete!" -ForegroundColor Cyan
