# The information boundary

**Working note — 15 December 2026. Not part of the manuscript.**

**Claim.** SRF is continued internal revision after internal work can no longer supply readiness evidence for the next evaluation. The producer treats an external-evidence problem as an internal-work problem.

## 1. The boundary

Readiness is how a named evaluator or test will respond. Before the boundary, revision can resolve an unmet criterion, so the expected verdict can change. After it, revision recycles evidence in the artifact and changes the draft, not uncertainty about the verdict; only exposure can settle that.

The boundary depends on where evidence is missing, not time, effort, or revision count; a revision that only shows "how the draft looks" is past. Under §3.1, these are criterion-required or evidence-responsive revisions, with indeterminate revisions reported apart, versus potential SRF revisions.

## 2. TMT against the source-error account

TMT compares two courses by expectancy, value, delay, and impulsiveness (Steel, 2007). If revision is more certain, closer, or more valuable than submitting, TMT predicts revision. That covers ordinary delay.

Source error differs: the actor misreads where evidence is missing and believes a pass can answer what only the evaluator can answer.

Before each choice, measure TMT for revise and submit: expectancy (chance of earning the bonus) and value (bonus importance), plus delay and trait impulsiveness. Items ignore what revision reveals; EVSI follows.

## 3. One experiment

Participants write a document against a published rubric. An independent assessor judges it ready for a named evaluator. Every choice follows this gate: all written criteria are met; no condition removes a criterion or adds a pre-readiness repair.

Each participant makes one choice: a 30-minute internal revision or submission now. Both take 30 minutes and have no fee. After the chosen action, the participant decides release or hold; matching S earns bonus b, otherwise 0. State S is later acceptance by a separate blind panel (prior 0<p<1), not readiness. V is the named evaluator's accept/reject verdict (base rate q); it tracks S: P(V=accept|S=accept) is above q, and P(V=accept|S=reject) is below q, with marginal q fixed. Submission reveals V; revision gives no V; polish has no other payoff; no evidence-location cue is given. TMT is measured for each course, not held equal.

**EVSI and bias.** A calibration sample records V and later S for certified and matched revised drafts, giving p, q, and P(V|S); revision does not shift V. With no fee, EVSI is expected bonus gain from using V to guide the release decision. Submission EVSI is positive; revision EVSI is 0, so revision bias equals the revision estimate. After TMT items, participants report four chances from 0 to 1 (shown as 0–100%) that their final decision matches S: with and without V (submission), and with and without the revised draft's evidence (revision). EVSI estimate = b × max(0, chance_with − chance_without). **Bias = estimate − benchmark.**

**Design and order.** One trial per person, so no block-order check; N=400; target power 0.80 for a d=0.35 effect of revision bias on choice at alpha=.05.

**Predictions.** The contrast is direct. If TMT is sufficient, its course-specific scores and payoffs explain choice; revision bias adds nothing. If source error is real, positive revision bias predicts revision beyond TMT.

## 4. Why AI makes the boundary sharp

An LLM revising in one context resamples its own evidence; the missing evidence is outside that window. Another pass has near-zero information gain; exposure is required. This tests value of information, not TMT.
