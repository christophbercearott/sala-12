"""
FasterLivePortrait + JoyVASA — FastAPI wrapper for Sala 12 ARIA avatar
Audio-driven full face animation: lips + eyes + eyebrows + head + expressions
Uses ONNX inference mode (no TensorRT compilation needed)
Base image: shaoguo/faster_liveportrait:v3 (custom onnxruntime-gpu pre-built)

Pipeline:
  audio → JoyVASA (generates motion sequences from audio via diffusion)
        → LivePortrait ONNX (renders animation on portrait image)
        → mp4 output

Expected ~3-8s per 5s clip on RTX 4080 (ONNX mode, not TRT)
"""

from fastapi import FastAPI, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
import subprocess, os, sys, uuid, base64, glob, time, shutil, asyncio

app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], allow_methods=["*"], allow_headers=["*"]
)

PORTRAIT       = "/data/portrait.png"
WORK_DIR       = "/root/FasterLivePortrait"
CHECKPOINTS    = f"{WORK_DIR}/checkpoints"
CFG_ONNX       = f"{WORK_DIR}/configs/onnx_infer.yaml"

# Global pipeline — loaded once at startup, reused for all requests
_pipeline = None
_pipeline_lock = asyncio.Lock()


def _load_pipeline():
    """Load FasterLivePortrait pipeline with JoyVASA audio mode."""
    global _pipeline
    sys.path.insert(0, WORK_DIR)
    try:
        from src.pipelines.gradio_live_portrait_pipeline import GradioLivePortraitPipeline
        pipeline = GradioLivePortraitPipeline(
            cfg=CFG_ONNX,
            src_image=PORTRAIT,
        )
        print("[startup] FasterLivePortrait pipeline loaded OK")
        return pipeline
    except Exception as e:
        print(f"[startup] Pipeline load failed: {e}")
        return None


@app.on_event("startup")
async def startup():
    global _pipeline
    loop = asyncio.get_event_loop()
    _pipeline = await loop.run_in_executor(None, _load_pipeline)


@app.get("/health")
def health():
    return {
        "status": "ok",
        "engine": "faster-liveportrait-joyvasa",
        "mode": "onnx",
        "pipeline_loaded": _pipeline is not None,
    }


async def _run_joyvasa(audio_path: str, out_dir: str) -> str | None:
    """
    Run JoyVASA audio-driven animation via subprocess.
    FasterLivePortrait's run.py supports --audio_path for JoyVASA mode.
    Returns path to output mp4 or None.
    """
    output_path = os.path.join(out_dir, "output.mp4")
    cmd = [
        sys.executable, "run.py",
        "--src_image", PORTRAIT,
        "--audio_path", audio_path,     # JoyVASA audio-driven mode
        "--cfg", CFG_ONNX,
        "--output_dir", out_dir,
        "--paste_back",                 # paste animated face back onto full portrait
    ]
    print(f"[animate] CMD: {' '.join(cmd)}")
    proc = await asyncio.create_subprocess_exec(
        *cmd,
        cwd=WORK_DIR,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.PIPE,
    )
    try:
        stdout, stderr = await asyncio.wait_for(proc.communicate(), timeout=120)
    except asyncio.TimeoutError:
        proc.kill()
        print("[animate] TIMEOUT after 120s")
        return None

    stdout_s = stdout.decode(errors="replace")
    stderr_s = stderr.decode(errors="replace")
    print(f"[animate] rc={proc.returncode}")
    if proc.returncode != 0:
        print(f"[animate] STDERR:\n{stderr_s[-2000:]}")
    else:
        print(f"[animate] STDOUT tail:\n{stdout_s[-300:]}")

    # Find output video
    videos = sorted(
        glob.glob(f"{out_dir}/**/*.mp4", recursive=True),
        key=os.path.getmtime,
    )
    if videos:
        return videos[-1]

    # Also check default output location
    if os.path.exists(output_path):
        return output_path

    return None


@app.post("/animate")
async def animate(audio: UploadFile = File(...), mode: str = Form("speech")):
    uid        = str(uuid.uuid4())[:8]
    audio_path = f"/tmp/aria_{uid}.wav"
    out_dir    = f"/tmp/aria_out_{uid}"
    os.makedirs(out_dir, exist_ok=True)
    t0 = time.time()

    raw = await audio.read()
    with open(audio_path, "wb") as f:
        f.write(raw)

    print(f"[animate] uid={uid} mode={mode} audio={len(raw)}b")

    video_path = await _run_joyvasa(audio_path, out_dir)

    if not video_path or not os.path.exists(video_path):
        try: os.remove(audio_path)
        except: pass
        return {"error": "generation failed"}

    # Re-encode: add original audio back (animation output is silent)
    final = video_path.replace(".mp4", "_final.mp4")
    ff = await asyncio.create_subprocess_exec(
        "ffmpeg", "-y",
        "-i", video_path,
        "-i", audio_path,
        "-c:v", "libx264", "-preset", "fast", "-crf", "16",
        "-profile:v", "high",
        "-c:a", "aac", "-b:a", "128k",
        "-movflags", "+faststart",
        "-shortest",
        final,
        stdout=asyncio.subprocess.DEVNULL,
        stderr=asyncio.subprocess.DEVNULL,
    )
    await ff.wait()
    output = final if ff.returncode == 0 and os.path.exists(final) else video_path

    elapsed = time.time() - t0
    print(f"[animate] total={elapsed:.1f}s → {output}")

    with open(output, "rb") as f:
        video_b64 = base64.b64encode(f.read()).decode()

    try: os.remove(audio_path)
    except: pass
    try: shutil.rmtree(out_dir, ignore_errors=True)
    except: pass

    return {
        "video": video_b64,
        "time": round(elapsed, 1),
        "engine": "faster-liveportrait-joyvasa",
    }
