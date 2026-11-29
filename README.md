# Shipment Recognition Failure (SRF)

**A Theory of Over-Optimization and Calibration Delay in Human-AI Systems**  
*Version 1.0 — Conceptual Working Paper*  
**Author:** Jeremy Beebe (Nuera Research & Development Lab)

## Overview

Human-AI collaboration enables rapid ideation, drafting, revision, and analysis. However, these same capabilities may introduce a previously underexamined failure mode: **Shipment Recognition Failure (SRF)**—the inability of a human, an AI system, or a human-AI team to reliably recognize when a deliverable has crossed a sufficient-quality threshold for external evaluation.

### Release Posture: Why v1.0.0 is Shipped Now

In practice and in research, Version 1.0.0 of this paper is deliberately shipped in its foundational conceptual state. While further empirical benchmarking, broader literature curation, and formal experiments remain to be done, prolonging internal optimization without real-world feedback would be a direct demonstration of the very failure mode the paper diagnoses. Shipping now treats release as a **measurement and calibration mechanism**, inviting external critique, refutation, and refinement.

This repository contains the Version 1.0 conceptual manuscript, vector feedback-loop figures, Zenodo submission metadata, and the primary development conversation archive.

## Repository Structure

- [`manuscript/SRF_V1_Manuscript.md`](manuscript/SRF_V1_Manuscript.md) — Complete V1 conceptual working paper (with academic-caution revisions, *Scope and Status of Claims*, and references)
- [`manuscript/SRF_V1_Manuscript.pdf`](manuscript/SRF_V1_Manuscript.pdf) — PDF-ready manuscript compiled from the Markdown source
- [`figures/`](figures/) — Vector SVG diagrams and rendered PNGs
- [`scripts/`](scripts/) — Automated local build scripts (`build.ps1` for PowerShell, `build.sh` for Bash)
- [`.github/workflows/build-manuscript.yml`](.github/workflows/build-manuscript.yml) — GitHub Actions CI pipeline that automatically compiles PDF and DOCX on push
- [`BUILD.md`](BUILD.md) — Documentation on how the automated build machinery operates
- [`zenodo/`](zenodo/) — Zenodo preprint metadata (`zenodo_metadata.json`) and finalized abstract (`zenodo_abstract.txt`)
- [`archive/SRF_Development_Conversation_2026-11-28.md`](archive/SRF_Development_Conversation_2026-11-28.md) — Primary qualitative record of the theory's development and real-time self-referential observation

## License

This work is licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
