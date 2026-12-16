# Changelog

Notable changes to this repository, newest first. Versions follow
[Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html) under the policy in
[README.md](README.md). The manuscript is a conceptual working paper,
so a patch release corrects how the model is presented, not what it claims.

## [1.1.2] — 2026-12-16

### Added

- **§4.4 includes a named personal communication.** A reader described the same priority
  from his own work: he is the owner who makes the call, but written criteria decide when
  the work ships. The quote is attributed to J. Rodriquez (personal communication, December
  15, 2026), with his written permission. It illustrates the distinction between ownership
  and a readiness criterion; it is not a test of it.

## [1.1.1] — 2026-12-16

### Added

- **§2.3 Productive procrastination.** Perry's structured procrastination is now in the literature
  review (Perry, 2012). The new subsection separates it from SRF on two points: the substitute
  activity is another task in structured procrastination and the same work product in SRF, and the
  structured procrastinator knows which task matters while the SRF case is a readiness judgment.
- **§2.5 Construct proliferation.** The subsection states the objection that SRF may be a new name
  for an old process, cites the discriminant-validity guidance of Shaffer et al. (2016), and names
  the three answers: a process-level claim, discriminant testing in one sample, and a stated
  condition under which the label should be retired. Subsections 2.3 and 2.4 are renumbered to 2.4
  and 2.6.

### Changed

- **§2.2 now states temporal motivation theory in full.** The review named only delay; it now covers
  expectancy, value, impulsiveness, and the comparison of two courses of action, and says what SRF
  adds: the readiness criterion and the evaluator set the two values, and the comparison is between
  another revision and exposure of the same product.
- **§9 answers the P4 objection and states the narrowed prediction in P4 itself.** More revision
  can raise confidence, so P4 now covers only delays that consist of non-traceable revisions: a
  traceable revision is correction and is expected to raise confidence. Reverse causation is met
  with a fixed independent readiness judgment, uncertainty measured before and after the interval,
  and a delay the producer does not choose.
- **P5 now makes ownership an enforcer, not an independent moderator.** The proposition now says
  that a named shipment owner weakens the association between threshold ambiguity and
  post-readiness delay only by enforcing the rule that a request for further work must name the
  criterion it believes unmet, or an explicit readiness criterion. This matches §4.4, which
  already says ownership is not monotone in delay.

### Fixed

- **§3.1 gave two labels for one episode.** The classification sentence called an episode SRF
  when its revisions were non-traceable *or* traceable yet late, while the counting rule required
  a non-traceable revision *and* a cost proxy. An episode with only traceable late revisions and
  a cost proxy was SRF under the first rule and indeterminate under the second. Both now state one
  rule: SRF needs a non-traceable revision and a cost proxy, and an episode whose revisions are all
  traceable is correction, reported as *correction past the window* where a cost proxy was met.
  The cost-window paragraph no longer treats lateness alone as a candidate instance.
- **The counting rule is now ordered.** Predominance is tested first, then correction, then SRF.
  Before, its first sentence could label Appendix A's episode correction while its own
  "otherwise" clause and A.7 called it indeterminate. Appendix A's verdict is unchanged.
- **§3.1, P4 and the P4 answer use one set of terms.** A criterion is one written down before the
  episode began; a revision that no such criterion required is non-traceable; a traceable revision
  is correction. P4 and the paragraph below it now use those terms.

## [1.1.0] — 2026-11-29

### Added

- **§3.1, operationalizing the construct.** Two scoring axes — criterion-traceability, and cost
  against the evaluation window measured by three observable proxies rather than by the
  unobservable net-value comparison — an episode-level aggregation rule with three outcomes
  (correction, SRF, indeterminate), and a requirement to report counts with every label.
- **Appendix A, a post-readiness iteration case.** Applies the scheme to this repository's own
  release history: sixteen pre-deposit commits, twelve of them after the author's archival
  declaration, then ten post-deposit commits in ninety-five minutes. Classified indeterminate.
- **`VERSION` and `scripts/set-version.sh`.** One command rewrites every published version
  string, regenerates the Zenodo payload copy, and sweeps for the superseded version;
  `--check` fails when a surface declares the wrong version. Each build writes
  `manuscript/BUILD-INFO` (version, manuscript and figure hashes, toolchain) and
  `--check-build` compares that record with `VERSION` and the sources before a commit or deposit.

### Changed

- §11 points at §3.1; §8 points at Appendix A.
- The manuscript's `Publication Status` and every metadata file move together because they are
  generated from `VERSION`, not maintained by hand.
- **Build:** the DOCX is compiled from `manuscript/` so its four figures embed instead of being
  replaced by alt text; the PDF engine is chosen by running each candidate (`xelatex`, then
  `tectonic`, then `pdflatex`); the artifact check moved out of the build into
  `release.sh`, and `.docx`/`.pdf` are rebuilt at 1.1.0.
- **Figures:** the four diagrams no longer carry their titles inside the image, so each title is
  printed once, as the caption. Figure 3 now follows the paragraph that discusses it, as figures
  1 and 4 already did. Figures 1 and 2 are placed in place; figures 3 and 4 float to the top of
  the following page, so no page holds two diagrams and no figure page is left without prose:
  every figure page now carries 199–250 words. The PDF is 16 pages. Each image carries an
  explicit `width=6.5in`, so the PDF and DOCX render the four diagrams at the same size instead
  of 6.50in and 5.83in.

### Fixed

- **Appendix A counted an unwritten criterion as traceable.** §3.1 makes a revision traceable
  only to a criterion *stated* before the episode, but A.3 scored C1 — structural, and never
  written down — as qualifying. The rule is now the governing reading: C1, C2 and C5 are
  recorded as criteria but do not qualify, and a row required by several criteria takes the
  least favourable verdict. Row 1 moves from traceable to indeterminate, so the counts are
  **three traceable, six indeterminate, none non-traceable**, and A.7's remark that the
  classification would become correction at two thirds no longer holds: six in nine meets the
  bound at one third, one half and two thirds alike, so the verdict no longer depends on the
  threshold.
- **Figure 2's closing node was ambiguous.** It read `Additional Evaluation`, so the R2 loop
  could be read as distrust driving *requests* for external evaluation — the opposite of P2,
  which predicts that a more credible external evaluator makes that request more likely. The
  node now reads `Internal Re-assessment`, and §5.2 states that the figure diagrams the
  internal branch only and does not model the decision to approach an outside evaluator. The
  PNG is re-rendered from its SVG at 1950 px wide with 300 DPI metadata.

### Notes

- Release dates are still edited by hand; the script reports the four locations.
- The PDF and DOCX in `manuscript/` are built by the maintainer for this release. CI remains
  blocked by the account billing lock.

## [1.0.1] — 2026-11-29

### Fixed

- **`Grützner` was double-encoded** in `manuscript/SRF_V1_Manuscript.md`, so the compiled
  PDF and DOCX printed `GrÃ¼tzner`. A repository-wide sweep found no other damaged text.
- **DOCX builds lost their figure paths on Linux and macOS.** `scripts/build.sh` ran the
  DOCX conversion from the repository root without `--resource-path`, so the manuscript's
  `../figures/...` references resolved outside the tree. It now passes `.:..`, matching the
  PDF step and `scripts/build.ps1`.
- **The Windows build preferred `pdflatex`.** `scripts/build.ps1` selected `pdflatex`
  whenever MiKTeX exposed it, which routes `Grützner` and the manuscript's em dashes
  through `inputenc` and can abort the compile. It now prefers `xelatex` and keeps
  `pdflatex` only as a warned fallback.
- **`BUILD.md` described a pipeline that does not run.** It claimed CI rebuilt and committed
  the artifacts on every push and advertised a Makefile alongside the two scripts. The
  section now records that GitHub Actions has never started on this account (billing lock)
  and that the local scripts are the reference build; the Makefile reference is gone.
- **Removed the orphan `manuscript/SRF_V1_Manuscript.html`.** No script or workflow produced
  it, it appeared in no manifest, and its author metadata was stale.

### Changed

- **Figures 1–4 regenerated** from their SVGs at 1950 px wide with 300 DPI metadata, so each
  prints at the 6.5 in text width. The previous PNGs were 800×600 (about 96 DPI) and did not
  match the SVG frames, so the built PDF never showed what the sources contained.
- **Figures 1–3 now read as causal loop diagrams:** every link carries a `+` or `−` marker
  and each loop carries an `R1`/`R2`/`R3` identifier. Link signs follow the manuscript's own
  wording; no links were added or removed.
- **Fig. 4 typography refitted** so its longest labels fit inside their frames.
- **README aligned with the manuscript:** the propositions are `P1`–`P5` as in §9, the notice
  no longer calls the stop rule a formal model, and the CI description matches reality.
- **Version and date metadata** moved to 1.0.1 and 2026-11-29 in `README.md`, `CITATION.cff`,
  `.zenodo.json`, `zenodo/zenodo_metadata.json` and the manuscript front matter.

### Notes

- No theoretical claim changed. The model is still conceptual and empirically unvalidated,
  and all three loops remain reinforcing — the gap of a missing balancing loop stands.
- The PDF and DOCX are derived artifacts, not sources. Rebuild them with `./scripts/build.sh`
  or `.\scripts\build.ps1` after pulling this release; CI cannot do it while the account
  billing lock stands.
- `10.5281/zenodo.24641139` is the **version** DOI of the frozen 1.0.0 record, not a concept
  DOI. Its concept DOI is `10.5281/zenodo.24641137`. The 1.0.1 deposit will mint a new
  version DOI.

## [1.0.0] — 2026-11-28

### Added

- Initial public release and Zenodo deposit of the conceptual working paper: definitions,
  four candidate mechanisms, four causal loop diagrams, propositions P1–P5, boundary
  conditions, limitations, and an empirical approach for assessing post-readiness delay.
- Local build scripts (`scripts/build.sh`, `scripts/build.ps1`) and a GitHub Actions
  workflow intended to compile the PDF and DOCX.
