# Research Experiment Reproduction & Validation Before Training

一个用于**机器学习 / 深度学习科研复现**的 Qoder Skill。在正式启动长时间、高成本的模型训练之前，对项目的代码、数据、训练配置、硬件资源与实验流程进行系统性只读审查，产出结构化报告与"是否可启动训练"的决策依据。

> 默认模式为 **Audit Only（只读审查）**：不修改代码、不删除数据、不改超参数、不启动训练，除非获得用户明确授权。

## 触发条件（When to use）

当出现以下场景时应使用本 Skill：

- 复现论文 Baseline 或官方实现
- 训练环境迁移（本机 ↔ 云服务器、更换 GPU）
- 单 GPU ↔ 多 GPU 训练适配
- 在离线数据集 / 预计算特征上训练（LMDB、HDF5、NumPy、JSON、CSV、图像等）
- 长时间、高成本训练任务启动前的 go / no-go 审查
- 验证现有训练流程是否正确、可执行、资源是否足够

也可显式调用：`/research-experiment-reproduction-validation-before-training`

## 五个核心模块

工作流：数据与代码检查 → 训练架构与资源审查 → 超参数一致性 → 小规模验证与异常定位 → 正式方案决策。

| 模块 | 内容 |
|---|---|
| **Module 1 — 数据完整性与代码一致性** | 数据加载流程、raw / 可读 / 有效 / 异常样本计数、跨数据源关联、本地与云端代码差异分类（官方 / Bugfix / 性能 / 日志 / 配置 / 算法） |
| **Module 2 — 训练架构与计算资源** | 单 / 多 GPU、DDP/DataParallel、梯度同步、rank/world-size 数据分片；GPU/CPU/RAM/swap/磁盘/CUDA/PyTorch 检查 |
| **Module 3 — 超参数与官方一致性** | Per-GPU/Global/Effective Batch Size、LR、Optimizer、Scheduler、Epoch、Steps、Total Updates、梯度累积/裁剪、Seed、损失、模型结构、预训练权重等对照表 |
| **Module 4 — 静态检查与小规模验证** | 数据加载器/模型/输入形状/标签/损失/优化器/Checkpoint 静态检查；1 Epoch（必要时 3–5）小规模训练方案与指标记录、异常定位 |
| **Module 5 — 正式方案与启动决策** | 方案 A（严格原始配置）/ B（Checkpoint 分阶段）/ C（硬件适配）、耗时成本估算、资源竞争、断点续训、评测计划 |

## 输出报告与检查清单

| 报告 | 内容 |
|---|---|
| Report 1 | 项目与数据检查 |
| Report 2 | 训练架构检查 |
| Report 3 | 超参数对照表 |
| Report 4 | 小规模验证报告 |
| Report 5 | 异常与风险清单（Critical / High / Medium / Low） |
| Report 6 | 正式训练建议 |
| Checklist | 训练前检查清单（数据与代码、架构与超参数、小规模训练、长时保障、最终确认） |

报告默认保存为项目根目录的 `experiment_audit_report.md`（可指定其它路径），便于科研记录。

## 使用方式

### 安装

将本目录复制到 Qoder 的用户级或项目级 skills 目录：

```bash
# 用户级（跨项目复用）
cp -r research-experiment-reproduction-validation-before-training ~/.qoder-cn/skills/

# 或项目级
cp -r research-experiment-reproduction-validation-before-training <project>/.qoder/skills/
```

然后在 Qoder 中重启会话或执行 `/skills reload`，用 `/skills list` 确认已注册。

### 调用示例

```text
# 完整审查（默认只读）
/research-experiment-reproduction-validation-before-training 在正式训练前完整审查当前复现配置

# 只跑单个模块
/research-experiment-reproduction-validation-before-training 只做超参数对照，输出 Report 3
/research-experiment-reproduction-validation-before-training 只检查数据完整性与本地/云端代码一致性
```

单独运行模块时只输出对应报告，其余标注 `N/A (not requested)`。

### 资源探测脚本（只读）

```bash
# 使用项目 conda 环境的解释器可读到 torch/CUDA 版本
PYTHON=$(which python) bash scripts/probe_env.sh
```

输出 GPU、CPU、RAM/swap、磁盘、Python 及框架版本的紧凑快照，用于 Module 2。

## 权限模型

| 级别 | 能力 | 授权要求 |
|---|---|---|
| Level 1 | 只读审查（默认） | 无 |
| Level 2 | 小规模验证 / 资源测试 / 恢复测试 | 用户明确授权，事先说明规模与成本 |
| Level 3 | 代码修改 / 异常修复 | 用户明确授权，说明位置/原因/影响/验证方式 |
| Level 4 | 正式训练 | 用户明确授权，确认参数/目标/资源 |

## 证据标注规范

所有关键结论标注来源：

- `[Code Confirmed]` 代码或配置确认
- `[Log Confirmed]` 日志或运行结果确认
- `[Measured]` 实测确认
- `[Inferred]` 合理推断、尚未验证
- `[Unknown]` 证据不足

不得将推断表述为已确认事实。

## 目录结构

```
research-experiment-reproduction-validation-before-training/
├── SKILL.md                         # 主入口：流程、原则、权限、证据规范
├── references/
│   ├── modules.md                   # 五模块详细检查清单
│   ├── report-templates.md          # Report 1–6 + Checklist 模板
│   └── policies.md                  # 证据标签、权限分级、行为规范
└── scripts/
    └── probe_env.sh                 # 只读硬件 / 环境探测
```

## 适用范围

支持但不限于 PyTorch、TensorFlow、LMDB、HDF5、NumPy、JSON、CSV、图像数据集等。检查项按项目实际适配，不强制假设 LMDB / DDP / 单 GPU，不适用项标注 `N/A`。

## 设计原则

1. 优先保持论文作者的原始模型结构、训练逻辑与超参数。
2. 任何配置修改都需明确的代码依据与技术理由。
3. 区分官方代码、已修改代码与实际运行配置。
4. "能跑通"不等于"复现正确"。
5. AI 负责检查、分析、提方案，用户做最终技术决策。
6. 未经授权不修改代码、不删除数据、不启动训练或高成本计算。
