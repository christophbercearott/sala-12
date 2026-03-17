#!/usr/bin/env python3
"""Run at container startup to download models if not present."""
import os, sys

CHECKPOINTS = "/root/FasterLivePortrait/checkpoints"

def need_download():
    # Check if main model files exist
    return not os.path.exists(f"{CHECKPOINTS}/appearance_feature_extractor.onnx") and \
           not os.path.exists(f"{CHECKPOINTS}/liveportrait/appearance_feature_extractor.pth")

if not need_download():
    print("[models] Already downloaded, skipping.")
    sys.exit(0)

print("[models] Downloading models...")
os.makedirs(f"{CHECKPOINTS}/JoyVASA/.huggingface/download", exist_ok=True)
os.makedirs(f"{CHECKPOINTS}/chinese-hubert-base/.huggingface/download", exist_ok=True)
os.makedirs(f"{CHECKPOINTS}/.huggingface/download", exist_ok=True)

from huggingface_hub import snapshot_download

print("[models] FasterLivePortrait ONNX...")
snapshot_download("warmshao/FasterLivePortrait", local_dir=CHECKPOINTS, ignore_patterns=["*.git*"])

print("[models] JoyVASA...")
snapshot_download("jdh-algo/JoyVASA", local_dir=f"{CHECKPOINTS}/JoyVASA", ignore_patterns=["*.git*"])

print("[models] chinese-hubert-base...")
snapshot_download("TencentGameMate/chinese-hubert-base", local_dir=f"{CHECKPOINTS}/chinese-hubert-base", ignore_patterns=["*.git*"])

print("[models] Done!")
