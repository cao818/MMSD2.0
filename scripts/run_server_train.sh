#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-python}"
DEVICE="${DEVICE:-0}"
TEXT_NAME="${TEXT_NAME:-text_json_final}"
OUTPUT_DIR="${OUTPUT_DIR:-$ROOT_DIR/output_dir_server}"
LOG_DIR="${LOG_DIR:-$ROOT_DIR/logs}"
LOG_FILE="${LOG_FILE:-$LOG_DIR/train_${TEXT_NAME}_$(date +%Y%m%d_%H%M%S).log}"
TRAIN_BATCH_SIZE="${TRAIN_BATCH_SIZE:-32}"
DEV_BATCH_SIZE="${DEV_BATCH_SIZE:-32}"
NUM_TRAIN_EPOCHS="${NUM_TRAIN_EPOCHS:-10}"
LAYERS="${LAYERS:-3}"
LEARNING_RATE="${LEARNING_RATE:-5e-4}"
CLIP_LEARNING_RATE="${CLIP_LEARNING_RATE:-1e-6}"
WEIGHT_DECAY="${WEIGHT_DECAY:-0.05}"
DROPOUT_RATE="${DROPOUT_RATE:-0.1}"
WARMUP_PROPORTION="${WARMUP_PROPORTION:-0.2}"
IMAGE_SIZE="${IMAGE_SIZE:-768}"
TEXT_SIZE="${TEXT_SIZE:-512}"
OPTIMIZER_NAME="${OPTIMIZER_NAME:-adam}"
LOCAL_FILES_ONLY="${LOCAL_FILES_ONLY:-0}"
WANDB_DISABLED="${WANDB_DISABLED:-true}"

mkdir -p "$LOG_DIR" "$OUTPUT_DIR"
cd "$ROOT_DIR"

ARGS=(
  src/main.py
  --device "$DEVICE"
  --model MV_CLIP
  --text_name "$TEXT_NAME"
  --weight_decay "$WEIGHT_DECAY"
  --train_batch_size "$TRAIN_BATCH_SIZE"
  --dev_batch_size "$DEV_BATCH_SIZE"
  --learning_rate "$LEARNING_RATE"
  --clip_learning_rate "$CLIP_LEARNING_RATE"
  --num_train_epochs "$NUM_TRAIN_EPOCHS"
  --layers "$LAYERS"
  --max_grad_norm 5
  --dropout_rate "$DROPOUT_RATE"
  --optimizer_name "$OPTIMIZER_NAME"
  --text_size "$TEXT_SIZE"
  --image_size "$IMAGE_SIZE"
  --warmup_proportion "$WARMUP_PROPORTION"
  --output_dir "$OUTPUT_DIR"
)

if [[ "$LOCAL_FILES_ONLY" == "1" ]]; then
  ARGS+=(--local_files_only)
fi

echo "Starting training"
echo "  root: $ROOT_DIR"
echo "  python: $PYTHON_BIN"
echo "  device: $DEVICE"
echo "  output: $OUTPUT_DIR"
echo "  log: $LOG_FILE"

nohup env WANDB_DISABLED="$WANDB_DISABLED" \
  HF_HUB_OFFLINE="${HF_HUB_OFFLINE:-0}" \
  TRANSFORMERS_OFFLINE="${TRANSFORMERS_OFFLINE:-0}" \
  "$PYTHON_BIN" "${ARGS[@]}" > "$LOG_FILE" 2>&1 &

echo $! > "$LOG_DIR/train.pid"
echo "PID: $(cat "$LOG_DIR/train.pid")"
echo "Log: $LOG_FILE"
