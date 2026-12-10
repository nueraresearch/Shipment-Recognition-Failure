#!/usr/bin/env python3
"""Build the one-page construct comparison table for the reader notes.

The rows are the §8 table of the sprint doc, verbatim, except that the internal
section marker "(§9)" is left out: the outside reader has not seen the sprint doc.

Run with a Python that has reportlab, e.g.:
    /tmp/pdfvenv/bin/python outreach/make-comparison-table.py
"""

from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.pagesizes import landscape, letter
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import inch
from reportlab.platypus import Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle

OUT = Path(__file__).resolve().parent / "SRF-construct-comparison.pdf"

HEADERS = [
    "Construct",
    "Unit",
    "Mechanism",
    "Outcome it explains",
    "Overlap with SRF",
    "SRF prediction it does not make",
]

ROWS = [
    [
        "<b>Decision avoidance</b> (Anderson, 2003)",
        "A decision episode",
        "Threat and uncertainty produce postponement, inaction, or delegation",
        "The decision is not made; the status quo holds",
        "Both present as a late or missing evaluation",
        "Delay persists <i>after</i> an independent readiness judgment and rises with "
        "revision-option supply under ambiguous criteria (supply \u00d7 ambiguity), while "
        "avoidance falls when the decision is moved out of the actor's hands",
    ],
    [
        "<b>Information avoidance</b> (Sweeny et al., 2010)",
        "An opportunity to acquire available information",
        "Threat regulation: information is not acquired because it would distress or obligate",
        "The information stays unacquired",
        "Both leave external information uncollected",
        "Delay tracks discounted evaluator credibility with anticipated informativeness held "
        "constant; avoidance instead tracks anticipated threat regardless of informativeness",
    ],
    [
        "<b>Feedback seeking</b> (Ashford et al., 2016)",
        "An act of inquiry",
        "Cost\u2013value calculation including ego and social cost",
        "Whether, when, and how often feedback is sought",
        "SRF's stopping variable <i>is</i> the value of that information",
        "Seeking is suppressed by criterion ambiguity and diffuse decision rights with seeking "
        "cost and ego threat held fixed, and delay rises with revision-option supply at "
        "constant seeking cost",
    ],
    [
        "<b>Satisficing</b> (Simon, 1955; Caplin et al., 2011)",
        "A choice or search episode",
        "Stop at the first option above an aspiration level that adapts to the environment",
        "Search length; which option is taken",
        "Both are threshold-stopping problems, and both slow when options improve",
        "Two products of equal quality ship at different times as the <i>named evaluator</i> "
        "changes, and delay persists when the product already clears the actor's own aspiration",
    ],
    [
        "<b>Procrastination</b> (Steel, 2007)",
        "A task",
        "Temporal motivation shaped by task aversiveness, delay, self-efficacy, impulsiveness",
        "Delay in starting or completing the task",
        "Both produce delay on the same work",
        "Delay is approach-oriented: it rises with perceived revision benefit and effort "
        "already invested, and is not mediated by task aversiveness or low self-efficacy",
    ],
    [
        "<b>Escalation of commitment</b> (Staw, 1976; Arkes &amp; Blumer, 1985)",
        "A course of action",
        "Self-justification and sunk cost, typically after prior investment or adverse feedback",
        "Continued investment in a course already chosen",
        "The revision history is itself sunk investment, so both predict that more investment "
        "brings more continuation",
        "At equal sunk cost and equal personal responsibility, delay is set by the <i>share of "
        "appraisal that is loop-internal</i>: it rises when internal appraisal gets cheaper and "
        "falls when the named external evaluation gets cheaper or more credible. Where one "
        "change does both \u2014 more invested, cheaper to submit \u2014 the accounts predict "
        "opposite signs",
    ],
]

COLUMN_INCHES = [1.3, 0.92, 1.4, 1.28, 1.3, 3.45]
BODY_SIZE = 9.6


def main() -> None:
    doc = SimpleDocTemplate(
        str(OUT),
        pagesize=landscape(letter),
        leftMargin=0.4 * inch,
        rightMargin=0.4 * inch,
        topMargin=0.4 * inch,
        bottomMargin=0.4 * inch,
        title="SRF construct comparison",
        author="Jeremy Beebe",
        subject="What shipment recognition failure predicts that neighbouring accounts do not",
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

    data = [[Paragraph(h, head) for h in HEADERS]]
    for row in ROWS:
        data.append([Paragraph(cell, body) for cell in row])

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
            "10 December 2026 \u00b7 Jeremy Beebe",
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
    print(f"wrote {OUT}")


if __name__ == "__main__":
    main()
