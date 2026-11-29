#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
MANUSCRIPT_DIR="$REPO_ROOT/manuscript"
SOURCE_MD="$MANUSCRIPT_DIR/SRF_V1_Manuscript.md"
OUTPUT_PDF="$MANUSCRIPT_DIR/SRF_V1_Manuscript.pdf"
OUTPUT_DOCX="$MANUSCRIPT_DIR/SRF_V1_Manuscript.docx"

echo "==> Checking version strings..."
if [[ -x "$SCRIPT_DIR/set-version.sh" ]]; then
    "$SCRIPT_DIR/set-version.sh" --check || echo "    warning: published version strings disagree with VERSION (scripts/set-version.sh)"
fi

echo "==> Compiling DOCX..."
pandoc "$SOURCE_MD" -o "$OUTPUT_DOCX" --resource-path=".:.."
echo "    Generated: $OUTPUT_DOCX"

echo "==> Compiling PDF..."
ENGINE="xelatex"
if ! command -v xelatex &> /dev/null; then
    ENGINE="pdflatex"
fi

cd "$MANUSCRIPT_DIR"
pandoc "SRF_V1_Manuscript.md" -o "SRF_V1_Manuscript.pdf" \
    --pdf-engine="$ENGINE" \
    --resource-path=".:.." \
    -V geometry:margin=1in \
    -V fontsize=11pt

echo "    Generated: $OUTPUT_PDF (using $ENGINE)"

echo "==> Verifying the artifacts carry VERSION..."
if [[ -x "$SCRIPT_DIR/set-version.sh" ]]; then
    "$SCRIPT_DIR/set-version.sh" --check-artifacts || {
        echo "    build failed: a built artifact does not declare the version in VERSION" >&2
        exit 1
    }
fi

echo "==> Build complete!"
