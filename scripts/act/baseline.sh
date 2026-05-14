#!/usr/bin/env bash
set -euo pipefail

seed="${SEED:-1}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
demo_path="${DEMO_PATH:-$SCRIPT_DIR/../../datasets/atec_task_e/trajectory_filtered.hdf5}"

echo "$demo_path"
demos="${DEMOS:-8}"
total_iters="${TOTAL_ITERS:-2000}"
batch_size="${BATCH_SIZE:-64}"
log_freq="${LOG_FREQ:-100}"
save_freq="${SAVE_FREQ:-1000}"
wandb_entity="${WANDB_ENTITY:-}"
track_args=()
python_bin="${PYTHON_BIN:-python}"
if [[ "${TRACK:-0}" == "1" ]]; then
  track_args+=(--track --wandb_entity "$wandb_entity")
fi


# RGB based
"$python_bin" train_task_e.py \
    --demo_path $demo_path \
    --num_demos $demos \
    --include_rgb \
    --total_iters $total_iters \
    --batch_size $batch_size \
    --log_freq $log_freq \
    --save_freq $save_freq \
    --seed $seed \
    --exp_name "${EXP_NAME:-act-task-e-rgb-${demos}demos-seed${seed}-quick}" \
    "${track_args[@]}"
