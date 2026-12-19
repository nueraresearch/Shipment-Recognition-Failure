#!/usr/bin/env python3
"""Fail when a citation or author metadata surface does not use Beebe, J.B.T.
with affiliation Independent Researcher.

Checks the source metadata, built manuscript artifacts and comparison table.
Uses only the Python standard library so it can run in the release environment.
"""

import json
import re
import sys
import xml.etree.ElementTree as ET
import zipfile
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AUTHOR = "Beebe, J.B.T."
AFFILIATION = "Independent Researcher"
PROBLEMS = []


def report(surface, message):
    PROBLEMS.append(f"{surface}: {message}")


def read_text(relative):
    path = ROOT / relative
    if not path.is_file():
        report(relative, "missing file")
        return None
    return path.read_text(encoding="utf-8-sig")


def check_exact_list(surface, got, want):
    if got != want:
        report(surface, f"expected {want!r}, found {got!r}")


def parse_zenodo(relative):
    text = read_text(relative)
    if text is None:
        return
    try:
        data = json.loads(text)
    except json.JSONDecodeError as exc:
        report(relative, f"invalid JSON: {exc}")
        return
    creators = data.get("creators")
    if not isinstance(creators, list):
        report(relative, "missing creators list")
        return
    names = [item.get("name") if isinstance(item, dict) else None for item in creators]
    check_exact_list(f"{relative} creators", names, [AUTHOR])
    affiliations = [
        item.get("affiliation") if isinstance(item, dict) else None
        for item in creators
    ]
    check_exact_list(f"{relative} creators affiliation", affiliations, [AFFILIATION])


def parse_citation_cff():
    text = read_text("CITATION.cff")
    if text is None:
        return
    lines = text.splitlines()
    entries = []
    current = None
    in_authors = False
    for line in lines:
        if re.match(r"^authors:\s*(#.*)?$", line):
            in_authors = True
            continue
        if not in_authors:
            continue
        if line and not line[0].isspace() and not line.startswith("#"):
            break
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        if stripped.startswith("- "):
            if current is not None:
                entries.append(current)
            current = {}
            stripped = stripped[2:].strip()
        if current is not None and ":" in stripped:
            key, value = stripped.split(":", 1)
            current[key.strip()] = value.strip().strip("\"'")
    if current is not None:
        entries.append(current)

    pairs = [
        (entry.get("family-names"), entry.get("given-names"))
        for entry in entries
    ]
    check_exact_list(
        "CITATION.cff authors (family-names, given-names)",
        pairs,
        [("Beebe", "J.B.T.")],
    )
    affiliations = [entry.get("affiliation") for entry in entries]
    check_exact_list(
        "CITATION.cff authors affiliation",
        affiliations,
        [AFFILIATION],
    )


def parse_front_matter(text, relative):
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        report(relative, "missing YAML front matter")
        return None
    for index in range(1, len(lines)):
        if lines[index].strip() == "---":
            return "\n".join(lines[1:index])
    report(relative, "unclosed YAML front matter")
    return None


def parse_yaml_list(text, key):
    items = []
    in_key = False
    for line in text.splitlines():
        if re.match(rf"^{re.escape(key)}:\s*(#.*)?$", line):
            in_key = True
            continue
        if not in_key:
            continue
        if line and not line[0].isspace() and not line.startswith("#"):
            break
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        if stripped.startswith("- "):
            value = stripped[2:].strip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
                value = value[1:-1]
            items.append(value)
    return items


def parse_manuscript():
    relative = "manuscript/SRF_V1_Manuscript.md"
    text = read_text(relative)
    if text is None:
        return
    front = parse_front_matter(text, relative)
    if front is not None:
        check_exact_list(
            f"{relative} front-matter author",
            parse_yaml_list(front, "author"),
            [AUTHOR],
        )
        check_exact_list(
            f"{relative} front-matter institute",
            parse_yaml_list(front, "institute"),
            [AFFILIATION],
        )

    bylines = []
    affiliations = []
    for line in text.splitlines():
        match = re.match(
            r"^\*\*Author:\*\*\s*(.*?)(?:\s+\[ORCID:.*)?\s*$",
            line,
        )
        if match:
            bylines.append(match.group(1).strip())
        match = re.match(r"^\*\*Affiliation:\*\*\s*(.*?)\s*$", line)
        if match:
            affiliations.append(match.group(1).strip())
    check_exact_list(f"{relative} byline", bylines, [AUTHOR])
    check_exact_list(
        f"{relative} byline affiliation", affiliations, [AFFILIATION]
    )


def parse_readme():
    text = read_text("README.md")
    if text is None:
        return
    authors = re.findall(r"^\s*author\s*=\s*\{([^{}]*)\}\s*,?\s*$", text, re.M)
    if not authors:
        report("README.md BibTeX author", "missing author field")
        return
    if any(value != AUTHOR for value in authors):
        report("README.md BibTeX author", f"expected {AUTHOR!r}, found {authors!r}")
    journals = re.findall(r"^\s*journal\s*=\s*\{([^{}]*)\}\s*,?\s*$", text, re.M)
    if not journals:
        report("README.md BibTeX journal", "missing journal field")
        return
    check_exact_list("README.md BibTeX journal", journals, [AFFILIATION])


def check_docx():
    relative = "manuscript/SRF_V1_Manuscript.docx"
    path = ROOT / relative
    if not path.is_file():
        report(relative, "missing file")
        return
    try:
        with zipfile.ZipFile(path) as archive:
            xml = archive.read("docProps/core.xml")
    except (zipfile.BadZipFile, KeyError) as exc:
        report(relative, f"cannot read docProps/core.xml: {exc}")
        return
    try:
        root = ET.fromstring(xml)
    except ET.ParseError as exc:
        report(relative, f"invalid core.xml: {exc}")
        return
    creators = [
        (element.text or "")
        for element in root.findall("{http://purl.org/dc/elements/1.1/}creator")
    ]
    check_exact_list(f"{relative} dc:creator", creators, [AUTHOR])


def decode_pdf_text(token):
    if token.startswith(b"<"):
        value = re.sub(rb"\s+", b"", token[1:-1])
        try:
            raw = bytes.fromhex(value.decode("ascii"))
        except ValueError:
            return token.decode("latin-1", errors="replace")
        if raw.startswith(b"\xfe\xff"):
            return raw[2:].decode("utf-16-be", errors="replace")
        if raw.startswith(b"\xff\xfe"):
            return raw[2:].decode("utf-16-le", errors="replace")
        try:
            return raw.decode("utf-8")
        except UnicodeDecodeError:
            return raw.decode("latin-1", errors="replace")

    body = token[1:-1]
    result = bytearray()
    index = 0
    simple = {
        ord("n"): 10,
        ord("r"): 13,
        ord("t"): 9,
        ord("b"): 8,
        ord("f"): 12,
        ord("("): 40,
        ord(")"): 41,
        ord("\\"): 92,
    }
    while index < len(body):
        byte = body[index]
        if byte == 92 and index + 1 < len(body):
            nxt = body[index + 1]
            if nxt in simple:
                result.append(simple[nxt])
                index += 2
                continue
            if nxt in (10, 13):
                index += 2
                if nxt == 13 and index < len(body) and body[index] == 10:
                    index += 1
                continue
            if 48 <= nxt <= 55:
                end = index + 1
                octal = bytearray()
                while (
                    end < len(body)
                    and len(octal) < 3
                    and 48 <= body[end] <= 55
                ):
                    octal.append(body[end])
                    end += 1
                result.append(int(octal, 8) & 0xFF)
                index = end
                continue
            result.append(nxt)
            index += 2
            continue
        result.append(byte)
        index += 1
    raw = bytes(result)
    if raw.startswith(b"\xfe\xff"):
        return raw[2:].decode("utf-16-be", errors="replace")
    if raw.startswith(b"\xff\xfe"):
        return raw[2:].decode("utf-16-le", errors="replace")
    try:
        return raw.decode("utf-8")
    except UnicodeDecodeError:
        return raw.decode("latin-1", errors="replace")


def pdf_metadata_authors(path):
    data = path.read_bytes()
    chunks = [data]
    for match in re.finditer(rb"stream\r?\n(.*?)\r?\nendstream", data, re.S):
        try:
            chunks.append(zlib.decompress(match.group(1)))
        except zlib.error:
            pass

    authors = []
    author_pattern = re.compile(
        rb"/Author\s*(\((?:\\.|[^\\)])*\)|<[0-9A-Fa-f\s]+>)"
    )
    xmp_pattern = re.compile(
        rb"<dc:creator[^>]*>.*?</dc:creator>", re.I | re.S
    )
    li_pattern = re.compile(rb"<rdf:li[^>]*>(.*?)</rdf:li>", re.I | re.S)
    for chunk in chunks:
        for match in author_pattern.finditer(chunk):
            authors.append(decode_pdf_text(match.group(1)))
        for block in xmp_pattern.finditer(chunk):
            for item in li_pattern.finditer(block.group(0)):
                authors.append(item.group(1).decode("utf-8", errors="replace").strip())
    return list(dict.fromkeys(authors))


def check_pdf(relative):
    path = ROOT / relative
    if not path.is_file():
        report(relative, "missing file")
        return
    try:
        authors = pdf_metadata_authors(path)
    except OSError as exc:
        report(relative, f"cannot read PDF: {exc}")
        return
    if not authors:
        report(relative, "PDF author metadata is missing")
        return
    check_exact_list(f"{relative} PDF author metadata", authors, [AUTHOR])


def check_comparison_source():
    relative = "outreach/make-comparison-table.py"
    text = read_text(relative)
    if text is None:
        return
    matches = re.findall(r'^AUTHOR\s*=\s*(["\'])(.*?)\1\s*$', text, re.M)
    values = [match[1] for match in matches]
    check_exact_list(f"{relative} AUTHOR", values, [AUTHOR])
    if not re.search(r"\bauthor\s*=\s*AUTHOR\b", text):
        report(relative, "PDF metadata author does not use AUTHOR")
    if "{AUTHOR}" not in text:
        report(relative, "visible comparison-table byline does not use AUTHOR")


def main():
    parse_zenodo(".zenodo.json")
    parse_zenodo("zenodo/zenodo_metadata.json")
    parse_citation_cff()
    parse_manuscript()
    parse_readme()
    check_docx()
    check_pdf("manuscript/SRF_V1_Manuscript.pdf")
    check_comparison_source()
    check_pdf("outreach/SRF-construct-comparison.pdf")

    if PROBLEMS:
        for problem in PROBLEMS:
            print(f"AUTHOR DRIFT  {problem}", file=sys.stderr)
        print(
            f"check-author: {len(PROBLEMS)} surface(s) do not use {AUTHOR}",
            file=sys.stderr,
        )
        return 1
    print(
        f"check-author: every citation and author metadata surface uses {AUTHOR} "
        f"with affiliation {AFFILIATION}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
