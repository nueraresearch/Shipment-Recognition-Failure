#!/usr/bin/env python3
"""Self-test for outreach/make-comparison-table.py.

The check has four ways to end: the seven-row guard on section8.md, a doc
that has gained the declared row, a changed shared cell, and a clean pass.
Each is run here against temporary copies, and the exit code and the message
are asserted. That way a change to the guard or to the doc comparison shows
up as a failed test, not as a green check.

The pass case compares the real section8.md with the PDF on disk, so rebuild
the page if section8.md has changed since the last build.

Needs the same environment as the script (reportlab, pypdf):

    /tmp/pdfvenv/bin/python outreach/test-comparison-table.py
"""

import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCRIPT = HERE / "make-comparison-table.py"
SOURCE = HERE / "section8.md"

# The row the stamp declares that the sprint doc has not got yet.
DECLARED = "Productive procrastination"
GUARD_MESSAGE = "expected 7"
HINT_MESSAGE = "the doc now has the row(s) the stamp calls doc-missing"
CELL_MESSAGE = "column 3 differs"
FAILURES = []


def run_check(doc: Path, source: Path = SOURCE):
    """Run the check and return (exit code, stdout and stderr together)."""
    done = subprocess.run(
        [sys.executable, str(SCRIPT), "--check", "--doc", str(doc),
         "--source", str(source)],
        capture_output=True,
        text=True,
    )
    return done.returncode, (done.stdout + done.stderr).strip()


def table_lines(text: str):
    """The header, separator and body rows of the first table in text."""
    return [line for line in text.splitlines() if line.startswith("|")]


def without_declared_row(lines):
    """Drop the row the stamp calls doc-missing, keeping the rest in order."""
    return [line for line in lines if DECLARED not in line]


def write(path: Path, lines) -> Path:
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return path


def expect(name: str, want_code: int, want_text: str, code: int, output: str) -> None:
    ok = code == want_code and want_text in output
    print(("ok   " if ok else "FAIL ") + name)
    if not ok:
        FAILURES.append(name)
        print(f"     exit {code}, wanted {want_code}; wanted text: {want_text!r}")
        print("     " + output.replace("\n", "\n     "))


def main() -> int:
    text = SOURCE.read_text(encoding="utf-8")
    lines = table_lines(text)
    if len(lines) < 3:
        raise SystemExit(f"{SOURCE} has no table")

    header, separator, body = lines[0], lines[1], lines[2:]
    shared = without_declared_row(body)

    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)

        # 1. A clean copy of the doc's six rows passes, and says what is absent.
        clean_doc = write(tmp / "doc-six-rows.md", [header, separator, *shared])
        code, output = run_check(clean_doc)
        expect("clean six-row doc passes", 0, "not in the doc yet", code, output)

        # 2. section8.md with a row missing fails the seven-row guard.
        stamp = text.splitlines()[0]
        short_source = write(tmp / "section8-six-rows.md",
                             [stamp, header, separator, *shared])
        code, output = run_check(clean_doc, source=short_source)
        expect("six-row section8.md fails the guard", 1, GUARD_MESSAGE, code, output)

        # 3. A doc that has gained the declared row fails with the hint.
        gained_doc = write(tmp / "doc-seven-rows.md", [header, separator, *body])
        code, output = run_check(gained_doc)
        expect("doc that gained the row gets the hint", 1, HINT_MESSAGE, code, output)

        # 4. One changed cell in a shared row fails.
        cells = shared[0].split("|")
        cells[3] = cells[3] + " extra text "
        drifted_doc = write(tmp / "doc-one-cell-changed.md",
                             [header, separator, "|".join(cells), *shared[1:]])
        code, output = run_check(drifted_doc)
        expect("changed shared cell fails", 1, CELL_MESSAGE, code, output)

    if FAILURES:
        print(f"\n{len(FAILURES)} of 4 checks failed")
        return 1
    print("\nall 4 checks passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
