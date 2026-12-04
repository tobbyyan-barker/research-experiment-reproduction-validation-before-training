# Module Checklists

Detailed check procedures for the five core modules. Adapt to the project; mark non-applicable items `N/A`. Do not assume LMDB, DDP, or single-GPU — verify.

---

## Module 1 — Data Integrity & Code Consistency

### 1.1 Data Loading Flow
- Which files/databases supply original training data? Format (LMDB / HDF5 / JSON / CSV / NumPy / images / other)?
- Entry point: file, function, class of the loader.
- How are data sources joined? Which keys/IDs link them?
- Iteration order and sampling mechanism (shuffle, weighted, sequential, distributed split).
- Caching, preprocessing, or on-the-fly augmentation?
- Any automatic filtering/skipping of samples?

Multi-source joins often key on fields such as: instruction ID, trajectory ID, visual features, RGB/Depth, action sequence, ground truth, label. Confirm the real join fields for the project.

### 1.2 Data Completeness
Report, and keep distinct:
1. Raw dataset sample count.
2. Readable-by-code sample count.
3. Valid sample count.
4. Invalid/abnormal count (method depends on project).
5. Index/key completeness.
6. Cross-database missing or mismatched entries.
7. Duplicates, empty data, abnormal sequence lengths.
8. Coverage of all training scenes/splits required by the paper.

Separate **raw → filtered valid → actually trained** counts. For anomalies, output sample ID, anomaly type, location evidence, likely impact. Never delete/overwrite/modify raw data without authorization.

### 1.3 Local vs Cloud Code Consistency
Compare: training entry, Model dir, Utils dir, Dataset/DataLoader, config files, preprocessing, loss, optimizer/training loop. Use git commit/diff, file hashes, or other reliable methods.

Prefer git branches per module: modify/new module → branch → verify → merge to main.

Classify each diff:

| Category | Meaning |
|---|---|
| Official original | Unmodified paper implementation |
| Bug fix | Fixes a confirmed error |
| Performance optimization | Faster / less resource use |
| Logging & monitoring | Logs, comments, status output |
| Experiment config | Batch size, LR, etc. |
| Algorithm change | Model structure or algorithm logic changed |

For every diff state: what changed, why, affects training data?, affects parameter updates?, affects final results?, needs extra validation? Never assume a perf optimization is result-neutral.

---

## Module 2 — Original Architecture & Compute Resources

### 2.1 Original Training Architecture
Confirm from code/config:
1. Single or multi GPU for training?
2. DDP / DataParallel / other distributed?
3. Do GPUs handle different scenes/shards?
4. Gradient synchronization?
5. Fixed-GPU-count dependency?
6. Rank / world-size / other data partitioning?
7. Different parallelism for data collection vs training?

**Do not confuse multi-GPU data collection with multi-GPU distributed training.** Analyze them separately.

### 2.2 Current Hardware
Check:
- GPU model, count, memory.
- CPU cores.
- System RAM (`free -h`); note swap usage — swap is a last resort, flag heavy swap as a bottleneck.
- Disk capacity (`df -h`), read/write performance.
- CUDA / cuDNN / PyTorch versions.
- Current resource usage (other jobs on the box).

Evaluate: full model loadable? all data readable? original batch size runnable? GPU OOM risk? CPU/RAM bottleneck? I/O bottleneck? multi-GPU adaptation needed?

**GPU memory sufficiency ≠ ability to iterate the full dataset.** With batched loading, the full dataset need not fit in VRAM. Evaluate model memory, per-batch memory, host RAM, and disk separately.

`scripts/probe_env.sh` gives a fast read-only snapshot.

### 2.3 Single vs Multi GPU Differences
If environment differs from the authors: is training behavior equivalent? global batch size changed? optimizer/grad updates per epoch changed? LR schedule affected? grad accumulation needed? model/data compatibility issues?

Conclude: can the original experiment be faithfully reproduced on current hardware, and under what limits.

---

## Module 3 — Hyperparameters vs Official Config

### 3.1 Extract Official Hyperparameters
Per-GPU batch size, global batch size, effective batch size, LR, optimizer, weight decay, scheduler, epochs, steps/epoch, total optimizer updates, grad accumulation, grad clipping, seed, sequence length, loss function, loss weight, model structure params, pretrained weights, frozen/trainable layers.

Missing params → `not applicable` / `not found`. Do not fill defaults.

### 3.2 Consistency Review
1. Official vs current value consistent?
2. Directly reusable?
3. Hardware-driven adaptation needed?
4. Batch size change affects effective batch size?
5. Batch size change affects param updates per epoch?
6. Grad accumulation needed?
7. LR / scheduler / total steps mismatch?
8. Data filtering changes actual training steps?
9. `drop_last` used?
10. Random/repeat sampling or distributed splitting?

### 3.3 Parameter Comparison Table (required)

| Parameter | Official | Current | Code location | Consistent | Recommendation |
|---|---|---|---|---|---|
| Per-GPU Batch Size | | | file:line | | |
| Global Batch Size | | | file:line | | |
| Optimizer | | | file:line | | |
| Learning Rate | | | file:line | | |
| Scheduler | | | file:line | | |
| Epoch | | | file:line | | |
| Steps / Epoch | | | file:line | | |
| Total Updates | | | file:line | | |
| Gradient Clipping | | | file:line | | |
| Model Parameters | | | file:line | | |

Add project-specific rows as needed (example only, not mandatory): maxAction / maxInput, inflection weight, action space, instruction/state/RGB-Depth encoder, trainable params.

### 3.4 Change Recommendations
For each item: keep official? must change? basis? affects comparability? needs re-validation? Principle: **if the official config runs stably on current hardware, keep it — do not tune just for speed.**

---

## Module 4 — Static Checks & Small-Scale Validation

### 4.1 Static Checks (no full training)
- Dataloader initializes?
- Model loads?
- Input shapes match model?
- Abnormal sequence lengths?
- Empty samples / illegal labels?
- Loss computation risk?
- Optimizer connected to the right trainable params?
- Checkpoint save/load complete?

Mark items that cannot be confirmed statically as `needs run verification`.

### 4.2 Small-Scale Plan
- Prefer original training config.
- 1 epoch; extend to 3–5 if needed.
- Do not change model structure or core algorithm.
- Record data range, params, run conditions.

**Do not launch without authorization.** Generate the plan first; execute after approval.

### 4.3 Metrics to Record
| Check | Record |
|---|---|
| Training time | seconds / epoch |
| Throughput | samples/s, steps/s |
| Training loss | initial, mean, trend |
| GPU utilization | avg + peak |
| GPU memory | used + peak |
| CPU utilization | avg + peak |
| RAM | used + peak |
| Disk I/O | read + write |
| Checkpoint | saved ok? |
| Anomalies | OOM, NaN, cuDNN error, etc. |

Distinguish instantaneous vs avg vs peak utilization. Low GPU utilization alone does not prove GPU underperformance.

### 4.4 Error Localization
1. Collect full error. 2. Locate triggering data/code. 3. Analyze cause. 4. Compare original vs modified code. 5. Propose solutions. 6. Analyze each solution's effect on results. 7. Recommend + verification method.

Common: CUDA OOM, cuDNN error, NaN/Inf loss, data index error, illegal action-sequence length, input dim mismatch, checkpoint load failure, dataloader hang, low GPU utilization, CPU/RAM/IO bottleneck.

### 4.5 Error Handling Permission
Default: analyze only, do not auto-modify. If e.g. 6 abnormal samples are found, output: sample ID, anomaly type, code constraint, trigger cause, fixable?, delete/filter impact, recommended handling. Never delete data just to make it run. Any model/data/pipeline change must state impact on official baseline comparability.

---

## Module 5 — Final Plan & Go/No-Go

### 5.1 Plan Options
- **Plan A — Strict original config.** Conditions, expected time, resource needs, risks.
- **Plan B — Staged via checkpoint.** Keep original params and total target; split into continuous segments. Confirm weight/optimizer/scheduler/epoch/global-step resume, RNG & sampler state, reliable checkpoint location. Note gaps vs continuous training.
- **Plan C — Hardware adaptation.** Only if original config cannot run. State changes, basis, resource gains, comparability impact, extra control experiments, whether to rent/switch hardware.

Compare and recommend. Not all plans are required.

### 5.2 Time & Cost
Prefer measured throughput from small-scale run. Record: measured seconds/epoch, total epochs, estimated total time, GPU unit price, estimated cost, checkpoint/eval overhead. Cite the basis. Without measurements, do not present theory as actual runtime.

### 5.3 Resource Contention
If other jobs run during training (upload, unzip, feature collection, simulator, preprocessing): check GPU/CPU/RAM/disk/network contention, throughput impact, OOM risk, stability, whether parallelism really saves time/cost. Do not launch parallel jobs without permission.

### 5.4 Checkpoint & Resume
Check: saves checkpoint? weights? optimizer state? scheduler state? epoch + global step? correct resume entry? can keep saving? persistent reliable location? If resume is incomplete, state the risk; may propose minimal fix but do not modify directly.

### 5.5 Evaluation Plan
Determine per task (examples only, follow paper/code):
- Navigation: Val Seen/Unseen, SR, OSR, NE, SDTW.
- Detection: Precision, Recall, mAP.
- Classification: Accuracy, Precision, Recall, F1.

Check: eval script exists? val data complete? extra collection/feature caching needed? checkpoint loading? metrics match paper? hardware limits?
