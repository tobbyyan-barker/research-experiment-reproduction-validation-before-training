#!/usr/bin/env bash
# Read-only hardware/environment probe for research-experiment-reproduction-validation-before-training (Module 2).
# Prints a compact, LLM-friendly snapshot. Never mutates system state.
set -u

have() { command -v "$1" >/dev/null 2>&1; }

echo "=== Experiment Reproducibility: Environment Probe ==="
echo "host: $(hostname 2>/dev/null)  date: $(date '+%Y-%m-%d %H:%M:%S')"
echo

echo "--- GPU ---"
if have nvidia-smi; then
  if nvidia-smi -L >/tmp/_probe_gpu 2>/dev/null && [ -s /tmp/_probe_gpu ]; then
    nvidia-smi --query-gpu=index,name,memory.total,memory.used,utilization.gpu \
      --format=csv,noheader 2>/dev/null | sed 's/^/  /'
    echo "  cuda_driver: $(nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null | head -1)"
    echo "  cuda_runtime: $(nvidia-smi 2>/dev/null | grep -o 'CUDA Version: [0-9.]*' | head -1 | sed 's/CUDA Version: //')"
  else
    echo "  nvidia-smi present but no GPU detected"
  fi
else
  echo "  nvidia-smi: not found (CPU-only or driver missing)"
fi
rm -f /tmp/_probe_gpu
echo

echo "--- CPU ---"
if have nproc; then echo "  logical_cores: $(nproc)"; fi
if have lscpu; then
  lscpu 2>/dev/null | grep -E 'Model name|Socket|Core\(s\) per socket' | sed 's/^[[:space:]]*/  /'
fi
echo

echo "--- RAM / SWAP ---"
if have free; then
  free -h 2>/dev/null | sed 's/^/  /'
  echo "  note: high swap usage indicates memory pressure (last-resort, flag as bottleneck)"
fi
echo

echo "--- DISK ---"
if have df; then
  df -h 2>/dev/null | awk 'NR==1 || /^\// || $6=="/"' | sed 's/^/  /'
fi
echo

echo "--- PYTHON / FRAMEWORK ---"
PYTHON_BIN="${PYTHON:-python3}"
if have "$PYTHON_BIN"; then
  "$PYTHON_BIN" - <<'PY' 2>/dev/null || echo "  $PYTHON_BIN present; framework versions unavailable"
import importlib, sys
print("  python:", sys.version.split()[0])
for m in ("torch","tensorflow","numpy","h5py","lmdb"):
    try:
        mod = importlib.import_module(m)
        print(f"  {m}: {getattr(mod,'__version__','?')}")
        if m == "torch":
            try:
                print("  torch.cuda.available:", mod.cuda.is_available())
                print("  torch.cuda.count:", mod.cuda.device_count())
                print("  torch.version.cuda:", mod.version.cuda)
                for i in range(mod.cuda.device_count()):
                    print(f"  gpu[{i}]:", mod.cuda.get_device_name(i))
            except Exception as e:
                print("  torch.cuda probe failed:", type(e).__name__)
    except Exception:
        pass
PY
else
  echo "  $PYTHON_BIN: not found"
fi
echo
echo "=== End Probe ==="
