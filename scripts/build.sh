#!/usr/bin/env bash
# Compile the manuscript and record what produced the artifacts.
#
# No version checking happens here: a compile should fail for compile reasons only. The
# provenance stamp written below is checked by `set-version.sh --check-build`, which
# scripts/release.sh runs before committing and depositing.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
MANUSCRIPT_DIR="$REPO_ROOT/manuscript"
SOURCE_MD="$MANUSCRIPT_DIR/SRF_V1_Manuscript.md"
OUTPUT_PDF="$MANUSCRIPT_DIR/SRF_V1_Manuscript.pdf"
OUTPUT_DOCX="$MANUSCRIPT_DIR/SRF_V1_Manuscript.docx"
BUILD_INFO="$MANUSCRIPT_DIR/BUILD-INFO"

sha256_of() {
    if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
    else shasum -a 256 "$1" | awk '{print $1}'
    fi
}

sha256_of_stdin() {
    if command -v sha256sum >/dev/null 2>&1; then sha256sum | awk '{print $1}'
    else shasum -a 256 | awk '{print $1}'
    fi
}

echo "==> Compiling DOCX..."
pandoc "$SOURCE_MD" -o "$OUTPUT_DOCX" --resource-path=".:.."
echo "    Generated: $OUTPUT_DOCX"

echo "==> Compiling PDF..."
ENGINE="xelatex"
if ! command -v xelatex >/dev/null 2>&1; then
    ENGINE="pdflatex"
    echo "    xelatex not found; falling back to pdflatex"
fi

cd "$MANUSCRIPT_DIR"
pandoc "SRF_V1_Manuscript.md" -o "SRF_V1_Manuscript.pdf" \
    --pdf-engine="$ENGINE" \
    --resource-path=".:.." \
    -V geometry:margin=1in \
    -V fontsize=11pt
echo "    Generated: $OUTPUT_PDF (using $ENGINE)"

cd "$REPO_ROOT"

# Provenance stamp. Kept in the same order and format as scripts/build.ps1 so both platforms
# produce comparable records; the hashes are what `--check-build` compares.
{
    printf 'version=%s\n' "$(tr -d '[:space:]' < VERSION)"
    printf 'source_sha256=%s\n' "$(sha256_of "$SOURCE_MD")"
    printf 'figures_sha256=%s\n' "$(
        for f in figures/*.png figures/*.svg; do
            [[ -f "$f" ]] && printf '%s\n' "$(sha256_of "$f")"
        done | sha256_of_stdin
    )"
    printf 'pandoc=%s\n' "$(pandoc --version | head -1)"
    printf 'engine=%s\n' "$ENGINE"
    printf 'built=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
} > "$BUILD_INFO"

echo "==> Wrote $BUILD_INFO"
echo "==> Build complete!"
