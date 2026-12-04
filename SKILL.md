---
name: research-experiment-reproduction-validation-before-training
description: Pre-training audit for ML/DL research reproduction. Systematically verifies data integrity, code-vs-official consistency, training architecture and parallelism, hyperparameters, hardware resources, small-scale validation, checkpoint/resume, and evaluation plans before committing to a long or costly run. Use when reproducing a paper baseline, migrating a training environment, adapting single/multi-GPU setups, training on offline datasets (LMDB/HDF5/NumPy/etc.), or doing a go/no-go review before extended high-cost training. Defaults to read-only audit and never modifies code, deletes data, changes hyperparameters, or starts training without explicit user authorization.
---

# Research Experiment Reproduction & Validation Before Training

A read-only pre-flight audit workflow for research experiments. It reviews data, code, architecture, hyperparameters, hardware, a small-scale validation run, and the evaluation plan, then produces a structured report and a training go/no-go decision. The skill is framework- and format-agnostic; adapt every check to the actual project and mark non-applicable items `N/A` rather than assuming LMDB, DDP, or a single GPU.

## When This Skill Applies

- Reproducing a paper baseline or official implementation.
- Migrating a training environment (local ↔ cloud, new GPU).
- Adapting single-GPU ↔ multi-GPU training.
- Training on offline datasets or precomputed features.
- Validating an existing training pipeline before a long, expensive run.

## Core Principles

1. Preserve the authors' original model structure, training logic, and hyperparameters first.
2. Every configuration change needs an explicit code basis and technical reason.
3. Distinguish official code, modified code, and the configuration actually running.
4. "It runs" does not prove the reproduction is correct.
5. AI checks, analyzes, and proposes; the user makes the final technical decision.
6. Without explicit authorization, never modify code, delete data, start training, or run high-cost compute.
7. Every conclusion must trace to source code, config, run logs, or measured data.

## Operating Mode: Audit Only (default)

By default this skill only reads, analyzes, plans, and reports. It does NOT modify source, filter/delete data, change hyperparameters, launch training, launch costly GPU jobs, or overwrite checkpoints.

Permission levels (escalate only with explicit user authorization):
- **Level 1 — Read-only audit**: read code/config/data, run lightweight non-mutating checks.
- **Level 2 — Small-scale validation**: limited test training, resource probe, resume test. State scale and cost first.
- **Level 3 — Code modification / bug fix**: state location, reason, impact, verification method; keep rollback/records.
- **Level 4 — Full training**: only after explicit authorization with confirmed parameters, goals, resources.

See `references/policies.md` for the full rule set.

## Core Workflow

Run the five modules in order. Each module maps to a report; a user may request a subset.

1. **Module 1 — Data integrity & code consistency**: how data loads, sample counts (raw / readable / valid / invalid), index/key completeness, cross-source joins (e.g. instruction↔trajectory↔features↔action↔label), duplicates/empty/abnormal lengths, scene coverage; local-vs-cloud code diff classified by category (official / bugfix / perf / logging / config / algorithm change). Ask of each diff: what, why, affects data? affects param updates? affects results? needs re-validation?
2. **Module 2 — Original architecture & compute resources**: single vs multi GPU, DDP/DataParallel, gradient sync, fixed-GPU-count assumptions, rank/world-size data sharding. Keep data-collection parallelism separate from training parallelism. Probe GPU model/memory, CPU cores, RAM and swap, disk capacity/IO, CUDA/cuDNN/PyTorch. Evaluate model memory, per-batch memory, CPU RAM, disk separately.
3. **Module 3 — Hyperparameters vs official config**: per-GPU / global / effective batch size, LR, optimizer, weight decay, scheduler, epochs, steps/epoch, total updates, grad accumulation, grad clipping, seed, sequence length, loss and weights, model structure, pretrained weights, frozen/trainable layers. Produce the parameter comparison table. Mark missing params `not applicable` / `not found`; never invent defaults.
4. **Module 4 — Static checks & small-scale validation**: static checks (dataloader init, model load, input shapes, abnormal lengths, empty samples/illegal labels, loss risk, optimizer↔trainable params, checkpoint save/load). Then propose a 1-epoch (extend to 3–5 if needed) validation using original config and record the metrics table. Do not launch it without authorization. On errors, analyze first; never delete data to make it run.
5. **Module 5 — Final plan & go/no-go**: propose Plan A (strict original config), Plan B (staged training via checkpoint), Plan C (hardware adaptation, only if needed); estimate time/cost from measured throughput; analyze resource contention; verify checkpoint/resume completeness; define the evaluation plan.

Detailed per-module checklists: `references/modules.md`.

## Evidence Tagging (required on every key conclusion)

- `[Code Confirmed]` — confirmed via code or config.
- `[Log Confirmed]` — confirmed via existing logs/results.
- `[Measured]` — confirmed by actual test.
- `[Inferred]` — reasonable inference, not yet verified.
- `[Unknown]` — insufficient evidence.

Never present inference as confirmed fact. Cite file path, function/class, config key, and line number when possible.

## Reports & Checklist

Produce the six reports and the pre-training checklist in `references/report-templates.md`:
Report 1 project & data, Report 2 training architecture, Report 3 hyperparameter table, Report 4 small-scale validation, Report 5 risk list (Critical/High/Medium/Low), Report 6 final recommendation, plus the go/no-go checklist.

Save results as a structured Markdown report (default `experiment_audit_report.md` under the project or a user-specified path) for the research record.

## Running a Single Module

If the user asks for one module only (e.g. "just check hyperparameters"), run only that module and emit only its report, still applying the evidence tags and Audit-Only rules. Mark out-of-scope modules `N/A (not requested)`.

## Resource Probe

`scripts/probe_env.sh` is a read-only helper that prints GPU, CPU, RAM/swap, disk, and CUDA/PyTorch versions in a compact, LLM-friendly format. Run it for Module 2 when a quick hardware snapshot helps. Prefer existing project scripts (`scripts/train.sh`, `scripts/eval.sh`, etc.) over re-implementing what the project already has.

## Resources

- `references/modules.md` — detailed checklists for all five modules.
- `references/report-templates.md` — Report 1–6 and checklist formats.
- `references/policies.md` — evidence, permission levels, and behavior rules.
- `scripts/probe_env.sh` — read-only hardware/environment probe.
