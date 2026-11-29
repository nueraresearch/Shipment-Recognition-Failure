<div align="center">

# ðŸ“¦ Shipment Recognition Failure (SRF)

### A Theory of Over-Optimization and Calibration Delay in Human-AI Systems

**A process-level theoretical framework modeling why human and human-AI teams continue internal iteration past the point where external evaluation becomes more informative.**

[![Version: 1.0.0](https://img.shields.io/badge/version-1.0.0-blue.svg?style=flat-square)](https://semver.org/spec/v2.0.0.html)
[![License: CC BY 4.0](https://img.shields.io/badge/license-CC--BY--4.0-green.svg?style=flat-square)](https://creativecommons.org/licenses/by/4.0/)
[![Status: Conceptual Working Paper](https://img.shields.io/badge/status-conceptual_working_paper-orange.svg?style=flat-square)](#scope-and-status-of-claims)
[![CI Build Manuscript](https://github.com/nueraresearch/Shipment-Recognition-Failure/actions/workflows/build-manuscript.yml/badge.svg)](https://github.com/nueraresearch/Shipment-Recognition-Failure/actions)
[![Zenodo](https://img.shields.io/badge/doi-pending_zenodo_archive-lightgrey.svg?style=flat-square)](https://zenodo.org/)

[**Read Manuscript (PDF)**](manuscript/SRF_V1_Manuscript.pdf) &nbsp;|&nbsp; 
[**Read Manuscript (Markdown)**](manuscript/SRF_V1_Manuscript.md) &nbsp;|&nbsp; 
[**Zenodo Record**](.zenodo.json) &nbsp;|&nbsp; 
[**Citation**](CITATION.cff) &nbsp;|&nbsp; 
[**Automated Builds**](BUILD.md)

---

</div>

> **Notice â€” 28 November 2026:** This repository contains a Version `1.0.0` conceptual working paper and proposed formal model. It defines mechanisms, causal loop diagrams, and falsifiable propositions for empirical testing. **No empirical trials or human-subject experiments are reported in this release.** It does not claim proven psychological or cognitive status.

---

## ðŸ§­ Theoretical Foundations & Core Question

Modern generative AI systems reduce the transaction cost of continuous revision to near zero. While this accelerates initial drafting, it introduces a systemic failure mode: **work products that cross the threshold of viability for external critique are repeatedly withheld for internal refinement.**

```
[ Internal Drafting ] â”€â”€â–¶ [ Threshold of Sufficiency ] â”€â”€â–¶ [ Reality / External Feedback ]
                                      â”‚
                         [ Shipment Recognition Failure ]
                                      â”‚
                                      â–¼
                      ( Endless Internal Optimization Loop )
```

**The Central Question:**  
*Under what conditions does the expected information value of external feedback exceed the expected value of additional internal refinement, and why do collaborating agents fail to detect or defend that transition?*

---

## âš™ï¸ Proposed Mechanisms

The framework models SRF as an emergent property of four coupled dynamics:

1. **Readiness Ambiguity:** Absoluteness vs. stage-specific sufficiency criteria. Without a clear threshold, the presence of *any* possible improvement is conflated with an obligation to delay shipment.
2. **Evaluator Trust Failure (The Second-Order Dilemma):** AI assistants frequently provide positive, generative assessments with low discriminative sensitivity. As human collaborators observe this pattern, trust in internal approval collapses, creating recursive demands for further proof.
3. **Calibration Scarcity:** Internal deliberation cannot manufacture external market, peer, or experimental ground truth. Delaying release starves the system of calibration data, locking it into self-referential drift.
4. **Asymmetric Decision Rights & Peer Contagion:** In human and human-AI teams, the conversational cost to propose delay (*"What if we add X?"*) is trivial, while asserting completion requires defending against external critique. Any agent can raise the threshold, creating distributed hesitation.

---

## ðŸ”„ System Dynamics & Causal Loops

The framework formalizes three nested feedback loops that reinforce over-optimization:

### 1. The Shipment Loop
*Delay prevents external observation, starving the system of calibration and paralyzing shipment readiness decisions.*

<div align="center">
  <img src="figures/fig1_shipment_loop.png" alt="Figure 1: The Shipment Loop" width="520"/>
</div>

### 2. The Evaluator Trust Loop
*Uncalibrated praise diminishes evaluator credibility, driving demand for additional internal evidence.*

<div align="center">
  <img src="figures/fig2_evaluator_trust_loop.png" alt="Figure 2: The Evaluator Trust Loop" width="560"/>
</div>

### 3. Coupled System Dynamics & Team Threshold Decisions
*Interaction of confidence uncertainty, evaluator distrust, and collective threshold inflation in multi-agent workflows.*

<div align="center">
  <img src="figures/fig3_coupled_srf_dynamics.png" alt="Figure 3: Coupled SRF Dynamics" width="600"/>
  <br/><br/>
  <img src="figures/fig4_team_threshold_dynamics.png" alt="Figure 4: Team Threshold Dynamics" width="620"/>
</div>

---

## ðŸ“¦ What is Established vs. Unestablished

| Dimension | Established in Version `1.0.0` | Not Established / Requires Empirical Study |
| :--- | :--- | :--- |
| **Ontology & Definition** | Formal definition of SRF as a threshold-stopping problem distinct from procrastination, perfectionism, and impostor phenomenon. | Empirical proof that SRF constitutes an independent cognitive or psychological construct. |
| **Mechanistic Structure** | Causal loop models separating readiness criteria, evaluator credibility, and collaborative decision rights. | Quantitative threshold equations parameterized across specific domains. |
| **Systemic Failure Mode** | Qualitative identification of Evaluator Trust Failure in LLM-assisted workflows. | Controlled experimental trials measuring human-AI revision duration versus human-only baselines. |
| **Falsifiable Propositions** | Five pre-specified hypotheses (H1â€“H5) mapping revision cycles, explicit gating, and external review checkpoints. | Longitudinal verification across commercial startups or academic peer review pipelines. |

---

## ðŸš€ Version 1.0.0 Shipping Posture

In strict adherence to the theory's thesisâ€”that **shipping is an information-acquisition event rather than a declaration of completion**â€”this Version `1.0.0` manuscript is deliberately released in its conceptual working state. 

Prolonging internal polishing without external exposure would itself constitute a textbook instance of Shipment Recognition Failure. Releasing Version `1.0.0` establishes an immutable, timestamped baseline to collect real-world critique, adversarial testing, and community calibration.

---

## ðŸ“‚ Repository Contents

```text
â”œâ”€â”€ .github/workflows/
â”‚   â””â”€â”€ build-manuscript.yml    # Automated CI/CD pipeline compiling PDF/DOCX on push
â”œâ”€â”€ archive/
â”‚   â””â”€â”€ SRF_Development_...md   # Verbatim transcript of initial theory emergence & reflexivity
â”œâ”€â”€ figures/
â”‚   â”œâ”€â”€ fig1_shipment_loop.*    # The Shipment Loop (SVG & PNG)
â”‚   â”œâ”€â”€ fig2_evaluator_trust.*  # The Evaluator Trust Loop (SVG & PNG)
â”‚   â”œâ”€â”€ fig3_coupled_srf_*      # Coupled System Dynamics (SVG & PNG)
â”‚   â””â”€â”€ fig4_team_threshold_*   # Multi-Agent Team Dynamics (SVG & PNG)
â”œâ”€â”€ manuscript/
â”‚   â”œâ”€â”€ SRF_V1_Manuscript.md    # Primary source manuscript in GitHub Flavored Markdown
â”‚   â”œâ”€â”€ SRF_V1_Manuscript.pdf   # Publication-ready compiled PDF (XeLaTeX / pdflatex)
â”‚   â””â”€â”€ SRF_V1_Manuscript.docx  # Compiled Word document
â”œâ”€â”€ scripts/
â”‚   â”œâ”€â”€ build.ps1               # Local Windows PowerShell compilation script
â”‚   â””â”€â”€ build.sh                # Local POSIX / Linux / macOS compilation script
â”œâ”€â”€ zenodo/
â”‚   â”œâ”€â”€ zenodo_abstract.txt     # Plaintext abstract formatted for archive deposit
â”‚   â””â”€â”€ zenodo_metadata.json    # Preprint archive metadata payload
â”œâ”€â”€ .zenodo.json                # Root-level Zenodo release automation metadata
â”œâ”€â”€ BUILD.md                    # Compilation specifications and toolchain guide
â”œâ”€â”€ CITATION.cff                # Citation metadata specification
â”œâ”€â”€ LICENSE                     # Creative Commons Attribution 4.0 International
â””â”€â”€ README.md                   # Repository overview and specification
```

---

## ðŸ› ï¸ Automated Build Machinery

The PDF and DOCX manuscripts are strictly derived artifacts built directly from `manuscript/SRF_V1_Manuscript.md`:

- **Cloud CI/CD:** Any commit touching `manuscript/` or `figures/` automatically triggers the [GitHub Actions Build Workflow](.github/workflows/build-manuscript.yml), which provisions Pandoc and XeLaTeX, compiles the documents, and publishes the build artifacts.
- **Local Compilation:**
  ```powershell
  # Windows
  .\scripts\build.ps1
  ```
  ```bash
  # Linux / macOS
  ./scripts/build.sh
  ```

---

## ðŸ·ï¸ Versioning Policy

This repository adheres strictly to **[Semantic Versioning 2.0.0 (SemVer)](https://semver.org/spec/v2.0.0.html)**:
- **`MAJOR` (x.0.0):** Incompatible structural modifications to core definitions, rejection/replacement of central theoretical mechanisms, or major breaking revisions to propositions.
- **`MINOR` (1.x.0):** Additions of empirical study protocols, supplementary appendices, new causal loop figures, or non-breaking extensions to literature grounding.
- **`PATCH` (1.0.x):** Editorial corrections, typographic fixes, formatting adjustments, or automated build script refinements that leave theoretical models unaltered.

---

## ðŸ“– Citation

If you reference this conceptual framework, please cite it using the metadata in [`CITATION.cff`](CITATION.cff):

```bibtex
@article{beebe2026srf,
  author       = {Beebe, J.B.T.},
  title        = {Shipment Recognition Failure (SRF): A Theory of Over-Optimization and Calibration Delay in Human-AI Systems},
  journal      = {Nuera Research and Developmental Laboratories Preprints},
  year         = {2026},
  version      = {1.0.0},
  url          = {https://github.com/nueraresearch/Shipment-Recognition-Failure}
}
```

---

## ðŸ“„ License

This theoretical framework, manuscript, figures, and associated documentation are licensed under the **[Creative Commons Attribution 4.0 International License (CC BY 4.0)](LICENSE)**.

