#!/usr/bin/env bash
# Single source of truth for the release version.
#
#   ./scripts/set-version.sh --check          do the sources declare VERSION?
#   ./scripts/set-version.sh --check-build    do the artifacts match VERSION and the sources?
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
DEPOSITED_FILE="$ROOT/DEPOSITED"
AUTHORED_ZENODO=".zenodo.json"
DERIVED_ZENODO="zenodo/zenodo_metadata.json"
# Publication surface: files that must keep stating the current version. CITATION.cff is not
# one of them: its DOI must resolve to a deposit, so it states DEPOSITED, not VERSION.
TARGETS=("README.md" "$AUTHORED_ZENODO" "manuscript/SRF_V1_Manuscript.md")
# History, never rewritten and never reported: past versions mentioned here are facts.
# History files and build records legitimately hold superseded versions: CHANGELOG describes them,
# archive preserves them, and BUILD-INFO records the version the last build saw, which is the
# previous one until the rebuild happens.
SWEEP_EXCLUDES=(":(exclude)CHANGELOG.md" ":(exclude)archive" ":(exclude)VERSION" ":(exclude)BUILD-INFO")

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

# CITATION.cff must cite the deposited record, not VERSION: a DOI that resolves to a
# different text than the one it names misleads every third party who cites it.
deposited_check() {
  local d found
  if [[ ! -f "$DEPOSITED_FILE" ]]; then
    printf '  DRIFT  DEPOSITED: missing file (one line: the version Zenodo holds)\n'
    return 1
  fi
  d="$(tr -d '[:space:]' < "$DEPOSITED_FILE")"
  if [[ ! "$d" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    printf '  DRIFT  DEPOSITED does not hold x.y.z: [%s]\n' "$d"
    return 1
  fi
  found="$(declared_version "$ROOT/CITATION.cff")"
  [[ "$found" == "$d" ]] || {
    printf '  DRIFT  CITATION.cff declares [%s], expected the deposited version %s\n' "${found:-none}" "$d"
    return 1
  }
  return 0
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
  deposited_check || status=1
  return $status
}

# Report anything still holding a superseded version string.
sweep() {
  local old="$1" hits
  [[ -z "$old" ]] && return 0
  if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
    hits="$(git -C "$ROOT" grep -nF -- "$old" -- . "${SWEEP_EXCLUDES[@]}" 2>/dev/null || true)"
  else
    hits="$(grep -rnF --exclude=CHANGELOG.md --exclude=BUILD-INFO --exclude-dir=archive --exclude-dir=.git -- "$old" "$ROOT" 2>/dev/null || true)"
  fi
  if [[ -n "$hits" ]]; then
    printf '  LEFTOVER still contains %s (review, do not blindly rewrite):\n' "$old"
    printf '%s\n' "$hits" | sed 's/^/    /'
    return 1
  fi
  return 0
}

# Provenance stamp written by the build (scripts/build.sh, scripts/build.ps1). The build records
# what produced the artifacts and from which sources; this compares that record with VERSION and
# with the current source, reference-document and figure hashes. It replaces reading the version
# back out of the PDF and DOCX, which needed an extractor per platform and could not see a source change at all.
STAMP="manuscript/BUILD-INFO"

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  else shasum -a 256 "$1" | awk '{print $1}'; fi
}

sha256_of_stdin() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum | awk '{print $1}'
  else shasum -a 256 | awk '{print $1}'; fi
}

# Must match the digest computed in scripts/build.sh and scripts/build.ps1.
figures_digest() {
  local f
  for f in "$ROOT"/figures/*.png "$ROOT"/figures/*.svg; do
    [[ -f "$f" ]] && printf '%s\n' "$(sha256_of "$f")"
  done | sha256_of_stdin
}

stamp_value() { sed -n "s/^$1=//p" "$ROOT/$STAMP" 2>/dev/null | head -1; }

stamp_check() {
  local v="$1" status=0 got want
  if [[ ! -f "$ROOT/$STAMP" ]]; then
    printf '  MISSING %s: no record of what built the artifacts; run ./scripts/build.sh\n' "$STAMP"
    return 1
  fi
  got="$(stamp_value version)"
  if [[ "$got" != "$v" ]]; then
    printf '  STALE  %s records version [%s], expected %s\n' "$STAMP" "${got:-none}" "$v"
    status=1
  fi
  want="$(sha256_of "$ROOT/manuscript/SRF_V1_Manuscript.md")"
  got="$(stamp_value source_sha256)"
  if [[ "$got" != "$want" ]]; then
    printf '  STALE  the manuscript changed since the last build; rebuild\n'
    status=1
  fi
  want="$(sha256_of "$ROOT/manuscript/reference.docx")"
  got="$(stamp_value reference_sha256)"
  if [[ "$got" != "$want" ]]; then
    printf '  STALE  the reference document changed since the last build; rebuild\n'
    status=1
  fi
  want="$(figures_digest)"
  got="$(stamp_value figures_sha256)"
  if [[ "$got" != "$want" ]]; then
    printf '  STALE  figures changed since the last build; rebuild\n'
    status=1
  fi
  return $status
}

[[ -f "$VERSION_FILE" ]] || die "VERSION file not found"
current="$(tr -d '[:space:]' < "$VERSION_FILE")"
[[ "$current" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "VERSION does not hold x.y.z: '$current'"

mode="bump"
case "${1:-}" in
  --check|check)    mode="check" ;;
  --check-build|checkbuild) mode="checkbuild" ;;
  --dry-run|dryrun) mode="dryrun"; shift ;;
  -h|--help)        sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
esac

if [[ "$mode" == "checkbuild" ]]; then
  if stamp_check "$current"; then
    printf 'set-version: artifacts were built from these sources at %s\n' "$current"
    exit 0
  fi
  printf 'set-version: rebuild with ./scripts/build.sh, or restore the sources the artifacts came from\n'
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
  .zenodo.json                     publication_date  (zenodo copy is generated)
  manuscript/SRF_V1_Manuscript.md  front matter date
  README.md                        the dated Notice

CITATION.cff still cites DEPOSITED, not VERSION. At the deposit, set its version,
date-released and doi, and update DEPOSITED, in the same commit.

Then rebuild: ./scripts/build.sh   (or .\\scripts\\build.ps1)
EOF
fi
