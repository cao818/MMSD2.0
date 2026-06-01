# Local Run Notes

This repository has been smoke-tested on Miniforge with Python 3.10.

## Environment

```bash
mamba create -y -n mmsd2 python=3.10 pytorch torchvision transformers scikit-learn wandb tqdm pillow numpy -c conda-forge
```

Use the environment Python directly:

```bash
/opt/homebrew/Caskroom/miniforge/base/envs/mmsd2/bin/python
```

## Smoke Test

The full dataset requires the images linked from `data/dataset_image/README.md`.
For a quick code-path check, generate six placeholder images:

```bash
/opt/homebrew/Caskroom/miniforge/base/envs/mmsd2/bin/python src/prepare_smoke_images.py
```

Run one tiny CPU epoch:

```bash
HF_HUB_OFFLINE=1 TRANSFORMERS_OFFLINE=1 /opt/homebrew/Caskroom/miniforge/base/envs/mmsd2/bin/python src/main.py \
  --device -1 \
  --limit 2 \
  --num_train_epochs 1 \
  --train_batch_size 1 \
  --dev_batch_size 1 \
  --layers 1 \
  --image_size 512 \
  --output_dir ./output_dir \
  --text_name text_json_final
```

`--image_size 512` is needed with the current conda-forge `transformers` package because its CLIP pooler output is 512-dimensional.
