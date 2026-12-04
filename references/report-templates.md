# Report Templates

Use these formats for the audit output. Adapt fields to the project; mark non-applicable items `N/A`. Every key conclusion carries an evidence tag (`[Code Confirmed]` / `[Log Confirmed]` / `[Measured]` / `[Inferred]` / `[Unknown]`).

Default output file: `experiment_audit_report.md` in the project root (or a user-specified path). One file containing all requested reports.

---

## Report 1 — Project & Data Check

- Project name
- Original paper / official code version (repo, commit, tag if known)
- Current code version (commit/hash)
- Dataset structure
- Data completeness (raw / readable / valid / invalid counts, coverage)
- Code differences (table by category, with what/why/impact)
- Confirmed issues

## Report 2 — Training Architecture Check

- Original training architecture
- GPU parallelism mechanism (single / DP / DDP / none)
- Data loading and sharding
- Current hardware resources
- Compatibility analysis (can original config be faithfully reproduced? limits?)

## Report 3 — Hyperparameter Comparison

| Parameter | Official | Current | Code location | Consistent | Recommendation |
|---|---|---|---|---|---|
| ... | ... | ... | file:line | ... | ... |

Explain every meaningful difference below the table.

## Report 4 — Small-Scale Validation

If not yet authorized: output the full small-scale test plan (scope, params, conditions, cost).
If historical logs exist: analyze existing logs first; do not repeat costly tests.
If authorized and run: output actual results — loss, GPU/CPU/RAM, training time, data read speed, checkpoint, anomalies.

| Check | Recorded |
|---|---|
| Training time (s/epoch) | |
| Throughput (samples/s, steps/s) | |
| Loss (initial / mean / trend) | |
| GPU util (avg / peak) | |
| GPU memory (used / peak) | |
| CPU util (avg / peak) | |
| RAM (used / peak) | |
| Disk I/O | |
| Checkpoint save | |
| Anomalies | |

## Report 5 — Anomalies & Risks

| Issue | Severity | Code basis | Possible impact | Recommendation |
|---|---|---|---|---|
| ... | ... | file:line | ... | ... |

Severity levels:
- **Critical** — may invalidate results, corrupt data, or waste major compute.
- **High** — may break reproduction correctness or cause training failure.
- **Medium** — may affect training efficiency or stability.
- **Low** — general issue not affecting core results.

## Report 6 — Final Recommendation

1. Recommended plan (A / B / C).
2. Rationale.
3. Official parameters to keep unchanged.
4. Issues that must be handled.
5. Optional optimizations.
6. Estimated time and cost (with basis).
7. Checkpoint and resume strategy.
8. Post-training evaluation plan.

---

## Pre-Training Checklist

### Data & code
- [ ] Dataset completeness confirmed
- [ ] Data relationships correct
- [ ] Abnormal samples recorded with handling plan
- [ ] Current vs official code diff reviewed
- [ ] Every result-affecting change has a basis

### Architecture & hyperparameters
- [ ] Original training architecture confirmed
- [ ] GPU config compatibility confirmed
- [ ] Batch size and effective batch size confirmed
- [ ] Optimizer / LR / scheduler confirmed
- [ ] Steps per epoch confirmed
- [ ] Total updates confirmed
- [ ] Model structure and pretrained weights confirmed

### Small-scale training
- [ ] Small-scale run succeeded
- [ ] Loss computes normally
- [ ] GPU memory sufficient
- [ ] CPU / RAM sufficient
- [ ] Data loading normal
- [ ] No unresolved serious anomaly

### Long-run safeguards
- [ ] Checkpoint saves correctly
- [ ] Resume capability confirmed
- [ ] Checkpoint restore tested, or risk explicitly stated
- [ ] Log location confirmed
- [ ] Estimated training time computed
- [ ] Estimated compute cost computed
- [ ] Validation set and eval dependencies confirmed

### Final
- [ ] No unresolved Critical issue
- [ ] All necessary config changes approved by user
- [ ] Clear formal training plan formed
- [ ] User has explicitly authorized starting formal training
