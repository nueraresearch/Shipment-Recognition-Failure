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
- LaTeX distribution:
  - Windows: [MiKTeX](https://miktex.org/) or [TeX Live](https://tug.org/texlive/)
  - Linux: `sudo apt install pandoc texlive-xetex texlive-latex-extra`
  - macOS: `brew install pandoc basictex`
