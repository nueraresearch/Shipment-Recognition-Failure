# Build Pipeline for Shipment Recognition Failure Manuscript

This project includes automated local build scripts (PowerShell & Bash/Makefile) and an automated GitHub Actions CI/CD workflow to compile the manuscript from Markdown into publication-ready PDF and DOCX formats.

## 1. Automated GitHub Actions CI/CD

Whenever changes are pushed to `manuscript/**` or `figures/**` on `main` (or triggered manually via `workflow_dispatch`), the GitHub Action at `.github/workflows/build-manuscript.yml` automatically:
1. Provisions an Ubuntu container with `pandoc` and `texlive-xetex`.
2. Compiles `manuscript/SRF_V1_Manuscript.md` into `SRF_V1_Manuscript.pdf` and `SRF_V1_Manuscript.docx`.
3. Attaches the binaries as workflow build artifacts.
4. Automatically commits and updates the compiled files on the `main` branch.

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
