#!/usr/bin/env bash
# One-command release: bump, date, check, rebuild, verify, and print the deposit steps.
#
#   ./scripts/release.sh x.y.z                release today's date
#   ./scripts/release.sh x.y.z YYYY-MM-DD     release an explicit date
#   ./scripts/release.sh x.y.z --force        proceed from a dirty working tree
#
# It does not commit, tag, push, or deposit. Those are printed at the end with the exact
# version substituted, because they are publishing actions.
#
# Prerequisites: pandoc, xelatex (or pdflatex), and pdftotext (poppler-utils) for the
# artifact check. A CHANGELOG entry for the target version must already exist.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$SCRIPT_DIR")"
cd "$ROOT"

die() { printf '\nrelease: %s\n' "$*" >&2; exit 1; }
step() { printf '\n==> %s\n' "$*"; }

usage() {
  sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  exit 0
}

VERSION_ARG=""; DATE_ARG=""; FORCE=0
for arg in "$@"; do
  case "$arg" in
    -h|--help) usage ;;
    --force)   FORCE=1 ;;
    [0-9]*.[0-9]*.[0-9]*) VERSION_ARG="$arg" ;;
    [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) DATE_ARG="$arg" ;;
    *) die "unrecognized argument: $arg (try --help)" ;;
  esac
done

[[ -n "$VERSION_ARG" ]] || die "usage: release.sh <x.y.z> [YYYY-MM-DD] [--force]"
[[ "$VERSION_ARG" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "version must be x.y.z, got '$VERSION_ARG'"

VERSION="$VERSION_ARG"
ISO_DATE="${DATE_ARG:-$(date +%F)}"
LONG_DATE="$(date -d "$ISO_DATE" +"%B %d, %Y" 2>/dev/null || date -j -f "%Y-%m-%d" "$ISO_DATE" +"%B %d, %Y")"
LONG_DATE="$(printf '%s' "$LONG_DATE" | sed 's/ 0/ /')"
NOTICE_DATE="$(date -d "$ISO_DATE" +"%d %B %Y" 2>/dev/null || date -j -f "%Y-%m-%d" "$ISO_DATE" +"%d %B %Y")"
NOTICE_DATE="$(printf '%s' "$NOTICE_DATE" | sed 's/^0//')"

# ---------------------------------------------------------------- preflight
step "Preflight"
git rev-parse --git-dir >/dev/null 2>&1 || die "not a git repository (also catches a copy whose .git points at another checkout)"
if [[ -n "$(git status --porcelain)" && $FORCE -eq 0 ]]; then
  git status --short | sed 's/^/    /'
  die "working tree is dirty; commit or stash first, or pass --force"
fi
echo "    version: $VERSION"
echo "    date:    $ISO_DATE ($LONG_DATE; notice: $NOTICE_DATE)"

command -v pandoc >/dev/null 2>&1 || die "pandoc not found (>= 2.19)"
if ! command -v xelatex >/dev/null 2>&1 && ! command -v pdflatex >/dev/null 2>&1; then
  die "neither xelatex nor pdflatex found; install a TeX distribution (xelatex preferred)"
fi
command -v pdftotext >/dev/null 2>&1 ||
  die "pdftotext not found; the artifact check needs it (install poppler-utils)"

grep -q "^## \[$VERSION\]" CHANGELOG.md ||
  die "CHANGELOG.md has no '## [$VERSION]' entry; write it before releasing"

# ---------------------------------------------------------------- 1. bump
step "1. Bumping published version strings to $VERSION"
SET_VERSION_QUIET=1 ./scripts/set-version.sh "$VERSION"

# ---------------------------------------------------------------- 2. dates
step "2. Setting release dates to $ISO_DATE"
perl -pi -e "s/^date-released: .*/date-released: $ISO_DATE/" CITATION.cff
perl -pi -e "s/\"publication_date\": \".*\"/\"publication_date\": \"$ISO_DATE\"/" .zenodo.json
perl -pi -e "s/^date: \".*\"/date: \"$LONG_DATE\"/" manuscript/SRF_V1_Manuscript.md
perl -pi -e "s/\*\*Notice — [^*]*:\*\*/**Notice — $NOTICE_DATE:**/" README.md
cp .zenodo.json zenodo/zenodo_metadata.json
echo "    CITATION.cff, .zenodo.json (+ zenodo copy), manuscript front matter, README notice"

# ---------------------------------------------------------------- 3. checks
step "3. Checking sources declare $VERSION"
./scripts/set-version.sh --check

# ---------------------------------------------------------------- 4. rebuild
step "4. Rebuilding PDF and DOCX (build.sh verifies the artifacts too)"
./scripts/build.sh

# ---------------------------------------------------------------- 5. verify
step "5. Verifying the built artifacts"
./scripts/set-version.sh --check-artifacts

# ---------------------------------------------------------------- 6. next
step "6. Review, then commit and publish"
cat <<EOF
Changed files:
$(git status --short | sed 's/^/    /')

Nothing has been committed, tagged, pushed, or deposited. The remaining steps:

  1. Read the built PDF: figures, Appendix A's two tables, the front matter version.
  2. Commit the sources and binaries together, so the pair never disagrees in history:

       git add manuscript/SRF_V1_Manuscript.md manuscript/SRF_V1_Manuscript.pdf \\
               manuscript/SRF_V1_Manuscript.docx README.md CITATION.cff CHANGELOG.md \\
               .zenodo.json zenodo/zenodo_metadata.json VERSION
       git commit -m "release: $VERSION"

  3. Tag and push:

       git tag -a v$VERSION -m "SRF $VERSION"
       git push origin main && git push origin v$VERSION

  4. Deposit: on the existing Zenodo record, "New version" (never a new record).
     Concept DOI stays 10.5281/zenodo.24641137. Reserve the version DOI before
     uploading if you want it written into CITATION.cff first — the PDF prints no
     DOI, so that edit needs no rebuild.
EOF
