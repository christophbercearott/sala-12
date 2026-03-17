#!/bin/bash
set -e
cd /root/FasterLivePortrait
echo "[entrypoint] Checking models..."
/root/miniconda3/bin/python3.10 /root/FasterLivePortrait/download_models.py
echo "[entrypoint] Starting API..."
exec /root/miniconda3/bin/uvicorn api_sala12:app --host 0.0.0.0 --port 7860
