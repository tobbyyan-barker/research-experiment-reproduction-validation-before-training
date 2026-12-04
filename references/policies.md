# Policies: Evidence, Permissions, Behavior

## Evidence Tags

Tag every key technical conclusion with its source:

| Tag | Meaning |
|---|---|
| `[Code Confirmed]` | Confirmed via code or config. |
| `[Log Confirmed]` | Confirmed via existing training logs / run results. |
| `[Measured]` | Confirmed via an actual test. |
| `[Inferred]` | Reasonable inference from code/info, not yet verified. |
| `[Unknown]` | Insufficient evidence; further checks needed. |

Examples:
> [Code Confirmed] The training entry runs single-GPU, single-process.
> [Measured] One epoch took 283 s.
> [Inferred] Low GPU utilization may be caused by data-loading bottleneck.

Never state an inference as confirmed fact. Code citations should include file path, function/class, config key, line number, and a short snippet when useful. If a location cannot be found, say so explicitly.

## Default Mode: Audit Only

When invoked, default to only: code review, config analysis, data-structure checks, log analysis, risk identification, training-plan design, and report generation.

Do NOT automatically: modify source, delete/filter raw data, change hyperparameters, start formal training, launch high-cost GPU jobs, or overwrite existing checkpoints.

## Permission Levels

### Level 1 — Read-only audit
Read code/config/data; run lightweight checks that do not change original files. This is the default.

### Level 2 — Small-scale validation
Requires explicit user authorization. Permits limited test training, resource tests, resume tests. State the test scope and likely compute cost beforehand.

### Level 3 — Code modification / bug fix
Requires explicit user authorization. Before modifying, state: location, reason, possible impact, verification method. Prefer preserving original code or keeping a rollback record.

### Level 4 — Formal training
Only after explicit user authorization. All formal training parameters, goals, and resource plans must be confirmed in advance.

## Data Safety

- Never delete, overwrite, or modify raw data without authorization.
- Never delete data merely to get the program to run.
- When suggesting data/model/pipeline changes, always state the impact on official-baseline comparability.
- Prefer new names (e.g. new checkpoint/run name) over deleting or overwriting existing artifacts.

## Reporting Discipline

- "It runs" does not prove correctness.
- Distinguish official code, modified code, and the actually-running config.
- Do not tune parameters just for speed when the official config runs stably.
- Cite evidence; keep known vs inferred vs unknown clearly separated.
- Produce a structured Markdown report suitable for the research record.
