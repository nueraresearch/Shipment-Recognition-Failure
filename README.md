# Shipment Recognition Failure (SRF)

**A Theory of Over-Optimization and Calibration Delay in Human-AI Systems**  
*Version 1.0 — Conceptual Working Paper*  
**Author:** Jeremy Beebe (Nuera Research & Development Lab)

## Overview

This paper proposes **Shipment Recognition Failure (SRF)** as a process-level account of continued internal iteration after a work product may be ready for a specified external evaluation. It connects that stopping decision to feedback value, evaluator trust calibration, AI-generated revision options, and team decision rights. The model is conceptual and its propositions require empirical testing.

### Version 1.0 Scope & Shipping Posture

Version 1.0 is a conceptual model intended for external critique and future empirical testing. It does not claim empirical validation or comprehensive coverage of adjacent literatures. The paper defines a proposed process, positions it alongside related work, and states propositions and boundary conditions for later evaluation.

In practice and in research, Version 1.0.0 of this paper is deliberately shipped in its foundational conceptual state. While further empirical benchmarking, broader literature curation, and formal experiments remain to be done, prolonging internal optimization without real-world feedback would be a direct demonstration of the very failure mode the paper diagnoses. Shipping now treats release as a **measurement and calibration mechanism**, inviting external critique, refutation, and refinement.

## Repository Structure

- [`manuscript/SRF_V1_Manuscript.md`](manuscript/SRF_V1_Manuscript.md) — Complete V1 conceptual working paper (with academic-caution revisions, *Scope and Status of Claims*, and references)
- [`manuscript/SRF_V1_Manuscript.pdf`](manuscript/SRF_V1_Manuscript.pdf) — PDF-ready manuscript compiled from the Markdown source
- [`manuscript/SRF_V1_Manuscript.docx`](manuscript/SRF_V1_Manuscript.docx) — Word format of the manuscript
- [`figures/`](figures/) — Vector SVG diagrams and rendered PNGs:
  - `fig1_shipment_loop.svg` (The Shipment Loop)
  - `fig2_evaluator_trust_loop.svg` (The Evaluator Trust Loop)
  - `fig3_coupled_srf_dynamics.svg` (Coupled SRF System Dynamics)
  - `fig4_nested_compounding_loops.svg` (Nested Compounding Loops & Multi-Agent Peer Propagation)
- [`scripts/`](scripts/) — Automated local build scripts (`build.ps1` for PowerShell, `build.sh` for Bash)
- [`.github/workflows/build-manuscript.yml`](.github/workflows/build-manuscript.yml) — GitHub Actions CI pipeline that automatically compiles PDF and DOCX on push
- [`BUILD.md`](BUILD.md) — Documentation on how the automated build machinery operates
- [`zenodo/`](zenodo/) — Zenodo preprint metadata (`zenodo_metadata.json`) and finalized abstract (`zenodo_abstract.txt`)
- [`.zenodo.json`](.zenodo.json) — root-level metadata consumed by Zenodo when it archives a GitHub release
- [`CITATION.cff`](CITATION.cff) — citation metadata displayed by GitHub
- [`archive/SRF_Development_Conversation_2026-11-28.md`](archive/SRF_Development_Conversation_2026-11-28.md) — Reflexive development archive; not empirical research data

## Automated Build Machinery

The PDF and DOCX documents in `manuscript/` are maintained automatically:
- **Cloud (CI/CD):** Pushing changes to `manuscript/` or `figures/` triggers a GitHub Action (`.github/workflows/build-manuscript.yml`) that runs Pandoc + XeLaTeX and commits the generated PDF and DOCX.
- **Local:** Run `.\scripts\build.ps1` (Windows) or `./scripts/build.sh` (Linux/macOS) to regenerate them locally.

## License

This work is licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
