# Server Run Guide

This project is ready to run on a Linux GPU server with the real MMSD2.0 image dataset.

## 1. Upload the project

Copy the whole repository to the server, including:

- `src/`
- `data/text_json_final/`
- `data/text_json_clean/`
- `data/dataset_image/`

## 2. Create the environment

Example with conda:

```bash
conda create -y -n mmsd2 python=3.10
conda activate mmsd2
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu121
pip install transformers scikit-learn wandb tqdm pillow numpy
```

If your server uses a different CUDA version, replace the PyTorch install line with the matching command from the official PyTorch selector.

## 3. Warm the Hugging Face cache

If the server has internet access, run this once:

```bash
python -c "from transformers import CLIPProcessor, CLIPModel; CLIPProcessor.from_pretrained('openai/clip-vit-base-patch32'); CLIPModel.from_pretrained('openai/clip-vit-base-patch32'); print('ok')"
```

If the server is offline, copy your local Hugging Face cache to the server and then run with:

```bash
export HF_HUB_OFFLINE=1
export TRANSFORMERS_OFFLINE=1
export LOCAL_FILES_ONLY=1
```

## 4. Start training

Use the helper script:

```bash
chmod +x scripts/run_server_train.sh
PYTHON_BIN=$(which python) DEVICE=0 IMAGE_SIZE=768 ./scripts/run_server_train.sh
```

Recommended values:

- `DEVICE=0` for a single GPU server
- `IMAGE_SIZE=768` when your `transformers` / CLIP output shape matches the original paper setup
- `IMAGE_SIZE=512` if you hit a CLIP pooler dimension mismatch with your local package versions
- `TRAIN_BATCH_SIZE=32` on a larger GPU
- `TRAIN_BATCH_SIZE=8` or `16` if you hit OOM

Offline example:

```bash
HF_HUB_OFFLINE=1 TRANSFORMERS_OFFLINE=1 LOCAL_FILES_ONLY=1 DEVICE=0 IMAGE_SIZE=768 ./scripts/run_server_train.sh
```

## 5. Monitor training

```bash
tail -f logs/train.pid
tail -f logs/train_*.log
```

## 6. Stop training

```bash
kill $(cat logs/train.pid)
```

## Notes

- The training entry is `src/main.py`.
- The best checkpoint is written under `output_dir_server/MV_CLIP/model.pt` by default.
- `WANDB_DISABLED` defaults to `true` in this repository. Set `WANDB_DISABLED=false` if you want Weights & Biases logging.
- The code now supports `--local_files_only` so a server can run cleanly from a prewarmed Hugging Face cache.
