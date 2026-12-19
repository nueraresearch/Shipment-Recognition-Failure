# Build Pipeline for Shipment Recognition Failure Manuscript

This project includes local build scripts (`scripts/build.ps1` for Windows, `scripts/build.sh` for Linux and macOS) and a GitHub Actions workflow that is intended to compile the manuscript from Markdown into publication-ready PDF and DOCX formats.

## 1. GitHub Actions CI/CD (configured, currently not executing)

Whenever changes land on `manuscript/**` or `figures/**` on `main` (or are triggered manually via `workflow_dispatch`), the workflow at `.github/workflows/build-manuscript.yml` is configured to:
1. Provision an Ubuntu runner with `pandoc` and `texlive-xetex`.
2. Compile `manuscript/SRF_V1_Manuscript.md` into `SRF_V1_Manuscript.pdf` and `SRF_V1_Manuscript.docx`.
3. Attach the binaries as workflow build artifacts.
4. Commit the compiled files back to the `main` branch.

> **Status (29 November 2026):** every run to date has failed before executing a single step, with GitHub reporting *"The job was not started because your account is locked due to a billing issue."* **No committed PDF or DOCX has been produced by CI.** Until that is resolved, build locally with the scripts in section 2. They invoke the same `pandoc` commands, so their output is the reference build.

---

## 2. Local Build Scripts

### PowerShell (Windows)
Run from repo root or inside `scripts/`:
```powershell
.\scripts\build.ps1
```

### Bash / POSIX (Linux / macOS)
```bash
./scripts/build.sh
```

### Prerequisites for Local Compilation:
- [Pandoc](https://pandoc.org/) (>= 2.19)
- A LaTeX engine, one of:
  - Windows: [MiKTeX](https://miktex.org/) or [TeX Live](https://tug.org/texlive/)
  - Linux: `sudo apt install pandoc texlive-xetex texlive-latex-extra`
  - macOS: `brew install pandoc basictex`
  - Anywhere, no root and no TeX distribution: [Tectonic](https://tectonic-typesetting.github.io/), a single static binary that fetches its own packages

`scripts/build.sh` tests each engine by running it, preferring `xelatex`, then `tectonic`, then `pdflatex`, and fails with a clear message if none starts. Testing matters: a TeX binary can be installed yet unable to run (a missing shared library), and a bare `pdflatex` install can lack styles such as `caption.sty`.

Both outputs are compiled from inside `manuscript/` so the manuscript's `../figures/...` references resolve; compiling the DOCX from the repository root silently replaces every figure with its alt text.

The DOCX build uses `manuscript/reference.docx` as its `--reference-doc` input, which sets Letter page geometry with 1in margins. Pandoc's built-in reference document declares no page size or margins, so pandoc assumes 1.33in margins and clamps every image to the resulting 5.83in text width — the PDF, with its 1in margins, renders the same figures at 6.50in. The reference document is a build input; `BUILD-INFO` hashes it with the manuscript and figures.

### Artifact provenance

On success, both build scripts write `manuscript/BUILD-INFO`, recording the version, a SHA-256 of the manuscript, a SHA-256 of the reference document, a digest of the figures, the pandoc version, the PDF engine used and the build time. Commit that file with the artifacts: it is the record of how they were produced.

```
version=<VERSION>
source_sha256=<hash of manuscript/SRF_V1_Manuscript.md>
reference_sha256=<hash of manuscript/reference.docx>
figures_sha256=<digest over figures/*.png then figures/*.svg>
pandoc=pandoc <version>
engine=xelatex
built=<ISO-8601 UTC timestamp>
```

`./scripts/set-version.sh --check-build` compares the stamp with `VERSION` and with the current source, reference-document and figure hashes. It fails when the stamp is missing, when the stamp's version is not `VERSION`, or when the manuscript, the reference document or a figure has changed since the build — so it catches a stale artifact whether or not the version moved. It reads no PDF text, so it needs no extractor; `pdftotext` and `unzip` are no longer prerequisites.

The check is **not** part of the ordinary build. A compile should fail only for compile reasons; the check runs from `scripts/release.sh` before the commit and deposit steps, and can be run by hand at any time. On Windows, run it in Git Bash.
