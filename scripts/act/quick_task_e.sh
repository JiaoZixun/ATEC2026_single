#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-/home/data/isaac_sim_45/isaac-sim/python.sh}"
ISAAC_SIM_ROOT="${ISAAC_SIM_ROOT:-/home/data/isaac_sim_45/isaac-sim}"
USD_LIB="${USD_LIB:-$ISAAC_SIM_ROOT/extscache/omni.usd.libs-1.0.1+d02c707b.lx64.r.cp310}"
DATA_DIR="${DATA_DIR:-$ROOT_DIR/datasets/atec_task_e_quick}"
NUM_DEMOS="${NUM_DEMOS:-4}"
MAX_ATTEMPTS="${MAX_ATTEMPTS:-$((NUM_DEMOS * 5))}"
TOTAL_ITERS="${TOTAL_ITERS:-500}"
BATCH_SIZE="${BATCH_SIZE:-32}"
EXP_NAME="${EXP_NAME:-act-task-e-quick}"

cd "$ROOT_DIR"
export PYTHONPATH="$USD_LIB:${PYTHONPATH:-}"
export LD_LIBRARY_PATH="$USD_LIB/bin:${LD_LIBRARY_PATH:-}"

"$PYTHON_BIN" scripts/act/collect_demos_task_e.py \
  --pick_objects 1 2 3 \
  --num_demos "$NUM_DEMOS" \
  --output_dir "$DATA_DIR" \
  --headless \
  --enable_cameras \
  --save_images \
  --only_success \
  --max_attempts "$MAX_ATTEMPTS"

"$PYTHON_BIN" scripts/act/filter_demos.py \
  --input "$DATA_DIR/trajectory.hdf5" \
  --output "$DATA_DIR/trajectory_filtered.hdf5" \
  --threshold 0.001

(
  cd scripts/act
  PYTHON_BIN="$PYTHON_BIN" \
  DEMO_PATH="$DATA_DIR/trajectory_filtered.hdf5" \
  DEMOS="$NUM_DEMOS" \
  TOTAL_ITERS="$TOTAL_ITERS" \
  BATCH_SIZE="$BATCH_SIZE" \
  EXP_NAME="$EXP_NAME" \
  bash baseline.sh
)

"$PYTHON_BIN" scripts/act/export_task_e_policy.py \
  --checkpoint "scripts/act/runs/$EXP_NAME/checkpoints/best_loss.pt" \
  --output demo/policy_act.pt

"$PYTHON_BIN" scripts/play_atec_task.py \
  --task ATEC-TaskE-Piper \
  --headless \
  --enable_cameras \
  --disable_fabric \
  --debug \
  --video \
  --video_length 240
