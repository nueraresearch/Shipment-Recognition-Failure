#!/usr/bin/env bash
# Single source of truth for the release version.
#
#   ./scripts/set-version.sh --check          do the sources declare VERSION?
#   ./scripts/set-version.sh --check-artifacts  do the built PDF and DOCX declare VERSION?
#   ./scripts/set-version.sh --dry-run x.y.z  show what a bump would touch
#   ./scripts/set-version.sh x.y.z            rewrite VERSION and every published string
#
# VERSION is authoritative. `zenodo/zenodo_metadata.json` is a generated copy of
# `.zenodo.json`; edit the latter and let this script copy it.
#
# Drift is caught by sweeping for the *previous* version after a bump, rather than by
# matching hard-coded patterns. There is no list of patterns to maintain and nothing to
# add when a new version location appears: if it still holds the old value, the sweep
# prints it.
#
# Release dates are NOT handled here: they are dates, not versions, and live in
# CITATION.cff (date-released), both Zenodo payloads (publication_date), the manuscript
# front matter (date) and the README notice.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION_FILE="$ROOT/VERSION"
AUTHORED_ZENODO=".zenodo.json"
DERIVED_ZENODO="zenodo/zenodo_metadata.json"
# Publication surface: files that must keep stating the current version.
TARGETS=("README.md" "CITATION.cff" "$AUTHORED_ZENODO" "manuscript/SRF_V1_Manuscript.md")
# History, never rewritten and never reported: past versions mentioned here are facts.
SWEEP_EXCLUDES=(":(exclude)CHANGELOG.md" ":(exclude)archive" ":(exclude)VERSION")

die() { printf 'set-version: %s\n' "$*" >&2; exit 1; }

# The version a file *declares*, read from its own field rather than from any mention of
# it: a file can legitimately cite an older version in prose, and a presence check would
# accept that as agreement. One extractor per publication surface, no literal patterns.
declared_version() {
  local path="$1" base="${1##*/}"
  case "$base" in
    README.md)             sed -n 's|.*version-\([0-9][0-9.]*\)-.*|\1|p' "$path" | head -1 ;;
    CITATION.cff)          sed -n 's/^version: *\([0-9][0-9.]*\).*/\1/p' "$path" | head -1 ;;
    *.json)                sed -n 's/.*"version": *"\([0-9][0-9.]*\)".*/\1/p' "$path" | head -1 ;;
    SRF_V1_Manuscript.md)  sed -n 's/^version: *"\([0-9][0-9.]*\).*/\1/p' "$path" | head -1 ;;
  esac
}

# Every publication surface must declare the version; the Zenodo copy must match its source.
presence_check() {
  local v="$1" status=0 f found
  for f in "${TARGETS[@]}" "$DERIVED_ZENODO"; do
    [[ -f "$ROOT/$f" ]] || { printf '  DRIFT  %s: missing file\n' "$f"; status=1; continue; }
    found="$(declared_version "$ROOT/$f")"
    [[ "$found" == "$v" ]] || {
      printf '  DRIFT  %s declares [%s], expected %s\n' "$f" "${found:-none}" "$v"
      status=1
    }
  done
  cmp -s "$ROOT/$AUTHORED_ZENODO" "$ROOT/$DERIVED_ZENODO" ||
    { printf '  DRIFT  %s is not a copy of %s\n' "$DERIVED_ZENODO" "$AUTHORED_ZENODO"; status=1; }
  return $status
}

# Report anything still holding a superseded version string.
sweep() {
  local old="$1" hits
  [[ -z "$old" ]] && return 0
  if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
    hits="$(git -C "$ROOT" grep -nF -- "$old" -- . "${SWEEP_EXCLUDES[@]}" 2>/dev/null || true)"
  else
    hits="$(grep -rnF --exclude=CHANGELOG.md --exclude-dir=archive --exclude-dir=.git -- "$old" "$ROOT" 2>/dev/null || true)"
  fi
  if [[ -n "$hits" ]]; then
    printf '  LEFTOVER still contains %s (review, do not blindly rewrite):\n' "$old"
    printf '%s\n' "$hits" | sed 's/^/    /'
    return 1
  fi
  return 0
}

# The version a built artifact embeds, read from its rendered text rather than its metadata:
# the PDF prints the front-matter version, and the DOCX carries the same string in the body.
declared_artifact_version() {
  local path="$1"
  case "$path" in
    *.pdf)
      command -v pdftotext >/dev/null 2>&1 || return 2
      pdftotext "$path" - 2>/dev/null | grep -oE 'Version [0-9]+\.[0-9]+\.[0-9]+' | head -1 | awk '{print $2}' ;;
    *.docx)
      command -v unzip >/dev/null 2>&1 || return 2
      unzip -p "$path" word/document.xml 2>/dev/null | sed 's/<[^>]*>*//g' |
        grep -oE 'Version [0-9]+\.[0-9]+\.[0-9]+' | head -1 | awk '{print $2}' ;;
  esac
}

artifacts_check() {
  local v="$1" status=0 f found
  for f in manuscript/SRF_V1_Manuscript.pdf manuscript/SRF_V1_Manuscript.docx; do
    if [[ ! -f "$ROOT/$f" ]]; then
      printf '  MISSING %s (rebuild before committing or depositing)\n' "$f"
      status=1
      continue
    fi
    rc=0
    found="$(declared_artifact_version "$ROOT/$f")" || rc=$?
    if [[ $rc -eq 2 ]]; then
      # A missing extractor is a failure, not a skip: an unverified artifact is exactly
      # the state that lets a stale PDF ship under new metadata.
      if [[ "$f" == *.pdf ]]; then
        printf '  ERROR  %s cannot be verified: pdftotext is not installed (install poppler-utils)\n' "$f"
      else
        printf '  ERROR  %s cannot be verified: unzip is not installed\n' "$f"
      fi
      status=1
      continue
    fi
    if [[ -z "$found" ]]; then
      printf '  DRIFT  %s: no version string found in the rendered text\n' "$f"
      status=1
    elif [[ "$found" != "$v" ]]; then
      printf '  STALE  %s declares [%s], expected %s (rebuild it)\n' "$f" "$found" "$v"
      status=1
    fi
  done
  return $status
}

[[ -f "$VERSION_FILE" ]] || die "VERSION file not found"
current="$(tr -d '[:space:]' < "$VERSION_FILE")"
[[ "$current" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "VERSION does not hold x.y.z: '$current'"

mode="bump"
case "${1:-}" in
  --check|check)    mode="check" ;;
  --check-artifacts|check-artifacts) mode="checkartifacts" ;;
  --dry-run|dryrun) mode="dryrun"; shift ;;
  -h|--help)        sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
esac

if [[ "$mode" == "checkartifacts" ]]; then
  if artifacts_check "$current"; then
    printf 'set-version: built artifacts declare %s\n' "$current"
    exit 0
  fi
  printf 'set-version: rebuild with ./scripts/build.sh so the artifacts match VERSION\n'
  exit 1
fi

if [[ "$mode" == "check" ]]; then
  status=0
  presence_check "$current" || status=1
  # Compare against the committed VERSION, if there is one, to catch a half-done bump.
  if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
    previous="$(git -C "$ROOT" show HEAD:VERSION 2>/dev/null | tr -d '[:space:]' || true)"
    if [[ -n "$previous" && "$previous" != "$current" ]]; then
      printf 'set-version: VERSION moved since HEAD (%s -> %s)\n' "$previous" "$current"
      sweep "$previous" || status=1
    fi
  fi
  if [[ $status -eq 0 ]]; then
    printf 'set-version: every surface declares %s\n' "$current"
    exit 0
  fi
  printf 'set-version: inconsistencies above; fix them before building\n'
  exit 1
fi

new="${1:-}"
[[ "$new" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "usage: set-version.sh [--check|--dry-run] <x.y.z>"
[[ "$new" == "$current" ]] && { printf 'set-version: already %s\n' "$new"; exit 0; }

printf 'set-version: %s -> %s\n' "$current" "$new"
total=0
for f in "${TARGETS[@]}"; do
  [[ -f "$ROOT/$f" ]] || die "missing $f"
  hits="$(grep -oF "$current" "$ROOT/$f" | wc -l | tr -d ' ')"
  total=$(( total + hits ))
  if [[ "$mode" == "dryrun" ]]; then
    printf '  would update %-36s %s occurrence(s)\n' "$f" "$hits"
  else
    OLD="$current" NEW="$new" perl -pi -e 's/\b\Q$ENV{OLD}\E\b/$ENV{NEW}/g' "$ROOT/$f"
    printf '  updated      %-36s %s occurrence(s)\n' "$f" "$hits"
  fi
done

if [[ "$mode" == "dryrun" ]]; then
  printf '  would write VERSION and copy %s to %s\n' "$AUTHORED_ZENODO" "$DERIVED_ZENODO"
  printf 'set-version: dry run, %s occurrence(s), nothing written\n' "$total"
  exit 0
fi

printf '%s\n' "$new" > "$VERSION_FILE"
cp "$ROOT/$AUTHORED_ZENODO" "$ROOT/$DERIVED_ZENODO"
printf 'set-version: %s occurrence(s) rewritten; VERSION and %s updated\n\n' "$total" "$DERIVED_ZENODO"

# Line-level diff summary: the cheapest reviewable evidence that the rewrite landed.
if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  git -C "$ROOT" --no-pager diff --numstat -- "${TARGETS[@]}" | awk '{printf "  %s  (+%s -%s)\n", $3, $1, $2}'
  printf '\n'
fi

status=0
sweep "$current" || status=1
presence_check "$new" || status=1
if [[ $status -eq 0 ]]; then
  printf 'set-version: sweep clean, no superseded version left outside history files\n'
fi

if [[ "${SET_VERSION_QUIET:-0}" != "1" ]]; then
cat <<EOF

Release dates still need a hand edit (the script does not guess dates):
  CITATION.cff                     date-released
  .zenodo.json                     publication_date  (zenodo copy is generated)
  manuscript/SRF_V1_Manuscript.md  front matter date
  README.md                        the dated Notice

Then rebuild: ./scripts/build.sh   (or .\\scripts\\build.ps1)
EOF
fi
