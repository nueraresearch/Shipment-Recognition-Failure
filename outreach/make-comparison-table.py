#!/usr/bin/env python3
"""Build the one-page construct comparison table for the reader notes.

The rows are read from outreach/section8.md, a copy of the sprint doc's §8 table.
Its first line records the doc revision and the block the copy came from, and
that stamp goes into the PDF metadata.

A doc-side §8 edit must not pass unnoticed. The script cannot open the sprint
doc itself, so the check takes the §8 text as input at check time:

    python outreach/make-comparison-table.py --check --doc - < section8-from-doc.md

`--doc` is the Markdown of the doc's §8 table block, read from the doc now, not
a stored copy. The check then fails when the doc table and outreach/section8.md
differ, cell by cell, and when the PDF on disk differs from that source. The
exit code is 1 in each case. `--offline` checks only the PDF and says that the
doc was not read.

The build is checked, not assumed:
  * every row must parse into six non-empty cells, and there must be seven rows;
  * after writing, the text of the PDF is read back and compared cell by cell
    with the source, and the page must be one page;
  * a fingerprint of the rows is written into the PDF metadata. It stays in the
    metadata: the page that a reader gets carries only the table and its note.

Run with a Python that has reportlab and pypdf, e.g.:
    /tmp/pdfvenv/bin/python outreach/make-comparison-table.py
    /tmp/pdfvenv/bin/python outreach/make-comparison-table.py --check --doc -
"""

import argparse
import hashlib
import re
import sys
from pathlib import Path

from pypdf import PdfReader
from reportlab.lib import colors
from reportlab.lib.pagesizes import landscape, letter
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import inch
from reportlab.platypus import Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle

HERE = Path(__file__).resolve().parent
OUT = HERE / "SRF-construct-comparison.pdf"
SOURCE = HERE / "section8.md"
COLUMNS = 6
EXPECTED_ROWS = 7
# The only change the build makes: the outside reader has not seen §9.
DROP_MARKER = "(§9)"

COLUMN_INCHES = [1.3, 0.92, 1.4, 1.28, 1.3, 3.45]
BODY_SIZE = 9.6


def read_text(path: str) -> str:
    """Read a file, or stdin when the path is '-'."""
    if path == "-":
        return sys.stdin.read()
    try:
        return Path(path).read_text(encoding="utf-8")
    except OSError as exc:
        raise SystemExit(
            f"cannot read {path}: {exc}\n"
            "The check needs the §8 table text; without it nothing is compared."
        )


def parse_table(text: str, label: str):
    """Return (header, rows) from the first Markdown table in text."""
    header, rows = None, []
    for raw in text.splitlines():
        line = raw.strip()
        if "|" not in line:
            continue
        line = line[line.index("|") :]  # drop a leading label, as in "49 table ...: |"
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if all(re.fullmatch(r":?-{3,}:?", c) for c in cells):
            continue
        if header is None:
            header = cells
        else:
            rows.append(cells)

    problems = []
    if header is None:
        problems.append("no table found")
    else:
        if len(header) != COLUMNS:
            problems.append(f"header has {len(header)} columns, expected {COLUMNS}")
        for i, row in enumerate(rows, 1):
            if len(row) != COLUMNS:
                problems.append(f"row {i} has {len(row)} columns, expected {COLUMNS}")
            for j, cell in enumerate(row, 1):
                if not cell:
                    problems.append(f"row {i} column {j} is empty")
        if len(rows) != EXPECTED_ROWS:
            problems.append(f"{len(rows)} rows, expected {EXPECTED_ROWS}")
    if problems:
        raise SystemExit(f"{label} is not the §8 table:\n  " + "\n  ".join(problems))

    return header, rows


def parse_source(path: Path):
    """Return (stamp, header, rows) from the §8 table file."""
    text = read_text(str(path))
    stamp = ""
    for line in text.splitlines():
        line = line.strip()
        if line.startswith("<!--") and line.endswith("-->"):
            stamp = stamp or line[4:-3].strip()
    if not stamp:
        raise SystemExit(
            f"{path} has no stamp line.\n"
            "Put the doc revision and block it was copied from on the first line, as:\n"
            "  <!-- sprint doc §8, revision 14, block 0ccfm4p, copied 2026-12-10 -->"
        )
    header, rows = parse_table(text, str(path))
    return stamp, header, rows


def plain(cell: str, drop_marker: bool = True) -> str:
    """The words a reader sees, with whitespace collapsed."""
    s = cell.replace("**", "").replace("*", "")
    if drop_marker:
        s = re.sub(r"\s*" + re.escape(DROP_MARKER), "", s)
    return " ".join(s.split())


def raw(cell: str) -> str:
    """The cell as written, with whitespace collapsed and markup kept."""
    return " ".join(cell.split())


def markup(cell: str) -> str:
    """Turn the table's Markdown into the markup reportlab reads."""
    s = cell.replace("&", "&amp;")
    s = re.sub(r"\s*" + re.escape(DROP_MARKER), "", s)
    s = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", s)
    s = re.sub(r"\*(.+?)\*", r"<i>\1</i>", s)
    return s


def fingerprint(stamp: str, header, rows) -> str:
    parts = [stamp, "|".join(plain(c, drop_marker=False) for c in header)]
    parts += ["|".join(plain(c, drop_marker=False) for c in row) for row in rows]
    return hashlib.sha256("\n".join(parts).encode("utf-8")).hexdigest()


def compare_doc(doc_text: str, label: str, source: Path, header, rows) -> None:
    """Raise SystemExit when the doc's §8 table is not the source table."""
    doc_header, doc_rows = parse_table(doc_text, label)
    problems = []
    if len(doc_rows) != len(rows):
        problems.append(
            f"the doc has {len(doc_rows)} rows, {source.name} has {len(rows)}"
        )
    pairs = [(0, header, doc_header)]
    pairs += [(i, a, b) for i, (a, b) in enumerate(zip(rows, doc_rows), 1)]
    for i, mine, theirs in pairs:
        for j, (a, b) in enumerate(zip(mine, theirs), 1):
            if raw(a) != raw(b):
                where = "the header" if i == 0 else f"row {i}"
                problems.append(
                    f"{where} column {j} differs:\n"
                    f"    doc:           {raw(b)}\n"
                    f"    {source.name}: {raw(a)}"
                )
    if problems:
        raise SystemExit(
            f"the doc §8 table has changed since {source.name} was copied:\n  "
            + "\n  ".join(problems)
            + f"\nCopy §8 again into {source.name}, rebuild, then check again."
        )


def compare(pdf_path: Path, source_path: Path, stamp: str, fingerprint_value: str, header, rows) -> None:
    """Raise SystemExit when the PDF on disk is not this source."""
    reader = PdfReader(str(pdf_path))
    problems = []
    if len(reader.pages) != 1:
        problems.append(f"the page is {len(reader.pages)} pages, not 1")

    keywords = str((reader.metadata or {}).get("/Keywords") or "")
    if fingerprint_value[:16] not in keywords:
        problems.append(
            "the PDF metadata carries no fingerprint of these rows, so the page"
            " was built from a different source"
        )
    if stamp not in keywords:
        problems.append(f"the PDF metadata does not name the source stamp: {stamp}")

    page = " ".join(" ".join((p.extract_text() or "").split()) for p in reader.pages)
    for i, row in enumerate([header] + rows):
        for j, cell in enumerate(row, 1):
            want = plain(cell)
            if want not in page:
                problems.append(f"row {i} column {j} is not in the PDF: {want[:60]}")

    if problems:
        raise SystemExit(
            f"{pdf_path} does not match {source_path.name}:\n  "
            + "\n  ".join(problems)
            + "\nRebuild it: python outreach/make-comparison-table.py"
        )


def build(path: Path, stamp: str, fingerprint_value: str, header, rows) -> None:
    doc = SimpleDocTemplate(
        str(path),
        pagesize=landscape(letter),
        leftMargin=0.4 * inch,
        rightMargin=0.4 * inch,
        topMargin=0.4 * inch,
        bottomMargin=0.4 * inch,
        title="SRF construct comparison",
        author="Jeremy Beebe",
        subject="What shipment recognition failure predicts that neighbouring accounts do not",
        keywords=f"section8-sha256:{fingerprint_value}; {stamp}",
    )

    title = ParagraphStyle(
        "t", fontName="Helvetica-Bold", fontSize=15, leading=17.5, spaceAfter=3
    )
    sub = ParagraphStyle(
        "s", fontName="Helvetica", fontSize=9.5, leading=11.5, textColor=colors.HexColor("#444444")
    )
    head = ParagraphStyle(
        "h", fontName="Helvetica-Bold", fontSize=9.6, leading=11.4, textColor=colors.white
    )
    body = ParagraphStyle("b", fontName="Helvetica", fontSize=BODY_SIZE, leading=BODY_SIZE + 2.1)
    foot = ParagraphStyle(
        "f", fontName="Helvetica", fontSize=8.4, leading=10.2, textColor=colors.HexColor("#444444")
    )

    data = [[Paragraph(markup(h), head) for h in header]]
    for row in rows:
        data.append([Paragraph(markup(cell), body) for cell in row])

    table = Table(data, colWidths=[w * inch for w in COLUMN_INCHES], repeatRows=1)
    table.setStyle(
        TableStyle(
            [
                ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1f2d3d")),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#9aa5b1")),
                ("LINEBELOW", (0, 0), (-1, 0), 0.6, colors.HexColor("#1f2d3d")),
                ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#f2f4f7")]),
                ("LEFTPADDING", (0, 0), (-1, -1), 3),
                ("RIGHTPADDING", (0, 0), (-1, -1), 3),
                ("TOPPADDING", (0, 0), (-1, -1), 3),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 3),
            ]
        )
    )

    story = [
        Paragraph("What shipment recognition failure predicts that neighbouring accounts do not", title),
        Paragraph(
            "Shipment recognition failure (SRF), draft 1.1.0 \u00b7 comparison table, "
            "14 December 2026 \u00b7 Jeremy Beebe",
            sub,
        ),
        Spacer(1, 8),
        table,
        Spacer(1, 8),
        Paragraph(
            "Each row is an account that explains part of the same delay. The last column states "
            "the prediction SRF makes that the account does not. Full references are in the "
            "attached paper.",
            foot,
        ),
    ]

    doc.build(story)


def main() -> None:
    ap = argparse.ArgumentParser(description="Build or check the one-page §8 table.")
    ap.add_argument(
        "--check",
        action="store_true",
        help="compare the PDF on disk with the source; write nothing",
    )
    ap.add_argument(
        "--doc",
        help="Markdown of the doc's §8 table block, read now; '-' for stdin",
    )
    ap.add_argument(
        "--offline",
        action="store_true",
        help="check the PDF alone; the doc is not read, so a doc edit can pass",
    )
    ap.add_argument(
        "--source",
        default=str(SOURCE),
        help=f"§8 table file (default: {SOURCE.name})",
    )
    args = ap.parse_args()

    if args.doc and args.offline:
        raise SystemExit("pass --doc or --offline, not both")
    if not args.doc and not args.offline:
        raise SystemExit(
            "--doc is missing, so the doc §8 table would not be read.\n"
            "Pass the §8 table text from the doc: --doc PATH (- for stdin), or\n"
            "--offline to check the PDF alone (a doc-side edit can then pass)."
        )

    source = Path(args.source)
    stamp, header, rows = parse_source(source)
    fp = fingerprint(stamp, header, rows)

    doc_text = None
    if args.doc:
        doc_text = read_text(args.doc)
        label = "the doc §8 block" if args.doc == "-" else f"the doc block in {args.doc}"
        compare_doc(doc_text, label, source, header, rows)

    if args.check:
        if not OUT.exists():
            raise SystemExit(f"{OUT.name} is missing; run without --check to build it")
        compare(OUT, source, stamp, fp, header, rows)
        if doc_text is None:
            print(
                f"ok: {OUT.name} matches {source.name} (rows {fp[:12]}); the doc was NOT read"
            )
        else:
            print(
                f"ok: doc §8, {source.name} and {OUT.name} agree (rows {fp[:12]})"
            )
        return

    build(OUT, stamp, fp, header, rows)
    compare(OUT, source, stamp, fp, header, rows)
    if doc_text is None:
        print(f"wrote {OUT} (rows {fp[:12]}); the doc was NOT read")
    else:
        print(f"wrote {OUT}; doc §8, source and page agree (rows {fp[:12]})")


if __name__ == "__main__":
    main()
