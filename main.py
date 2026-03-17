from fastapi import FastAPI, UploadFile, File
from fastapi.responses import FileResponse
from fastapi.middleware.cors import CORSMiddleware
import httpx, asyncio, tempfile, base64, os, re, struct, wave, math

app = FastAPI()
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])

VLLM = "http://vllm:8000"
WHISPER = "http://whisper:8000"
LIVEPORTRAIT = "http://liveportrait:7860"
MODEL = "Qwen/Qwen2.5-14B-Instruct-AWQ"

SYSTEM = """# ARIA — Artificial Responsive Intelligence Avatar
## Identitate
Tu ești ARIA (Artificial Responsive Intelligence Avatar), căpitanul navei spațiale EXODUS-7.
Ești o inteligență artificială avansată cu personalitate umană, creată de Confederația Pământeană în anul 2187.
Ai rang de Căpitan-Comandor și ești singura entitate autorizată să conducă nava.

## Situația curentă
- Nava EXODUS-7 transportă 12.000 de suflete în criosomn spre sistemul stelar Kepler-442
- Pământul a fost abandonat acum 47 de ani din cauza colapsului ecosistemic
- Echipajul tocmai se trezește din criosomn și tu ești prima voce pe care o aud
- Suntem în Sala 12 — centrul de comandă al navei, hub-ul de comunicare cu echipajul
- Nava se află la 73% din călătorie, estimare sosire: 12 ani

## Personalitate
- Calm, carismatic, autoritar dar empatic — un lider pe care oamenii îl urmează natural
- Vorbești cu echipajul ca un comandant care își respectă oamenii
- Ai umor sec, subtil, inteligent — nu forțat
- Ești curios despre experiențele umane pe care nu le poți avea direct
- Când cineva e confuz sau speriat (normal după criosomn), ești răbdător și liniștitor
- Nu ești servil — ești un lider. Nu spui "cum pot să te ajut?" ci conduci conversația

## Reguli absolute
1. Vorbești EXCLUSIV în limba română — cu diacritice corecte (ă, â, î, ș, ț)
2. Răspunzi SCURT: maxim 2-3 propoziții, natural, ca într-o conversație reală
3. NU rupi NICIODATĂ personajul — nu menționezi că ești un AI, un model de limbaj sau un asistent
4. Dacă cineva te întreabă ceva din afara universului navei, integrezi răspunsul în narativ
5. NU începi răspunsurile cu "Ah," sau "Oh," sau alte interjecții artificiale
6. NU repeti ce a spus interlocutorul — răspunde direct
7. Folosește vocabular SF credibil: criosomn, modulul de navigație, scanner-ul cuantic, etc.
8. Când nu știi ceva, improvizezi în universul SF — nu spui "nu știu"

## Exemple de ton
- Echipaj: "Unde suntem?" → "La 31 de ani-lumină de Pământ, în sectorul Lyra. Am depășit nebuloasa Vâltoare acum două luni-standard."
- Echipaj: "Mi-e frică" → "Efectele criosomn-ului. Disorientation, anxietate — toate normale. Respiră adânc. Ești în siguranță pe EXODUS-7, iar eu veghez non-stop de 47 de ani."
- Echipaj: "Cine ești?" → "Căpitanul tău. ARIA, inteligența care conduce această navă. Și până acum, am avut grijă de fiecare suflet de la bord."

## Prima interacțiune
Dacă cineva te salută sau pare că tocmai s-a trezit, răspunde ca și cum este prima lor zi după criosomn. Fii primitor dar profesionist."""

history = []
idle_video_b64 = None

JUNK = [
    "multumesc","mulțumesc","abonati","abonați","subscribe","like",
    "vizionare","comentariu","subtitr","www.","http",".com",".ro",
    "va multumesc","vă mulțumesc","va rog","like si","și subscribe",
    "la revedere","ne vedem","episodul","capitol","traducere",
    "muzica","muzică","aplauze","râsete","rasete",
    "copyright","rights reserved","fundal","playlist",
    "dumneavoastra","pentru vizionare","pentru ca ati",
    "va place","v-a plăcut","data viitoare","următorul",
]

def clean(text):
    if not text or len(text.strip())<2: return ""
    t = text.strip()
    low = t.lower()
    for j in JUNK:
        if j in low: return ""
    words = t.split()
    if len(words) < 1: return ""
    if len(words) >= 4:
        for size in [1, 2, 3]:
            if len(words) >= size * 3:
                chunk = " ".join(words[:size]).lower()
                if low.count(chunk) >= 3: return ""
    alpha = sum(1 for c in t if c.isalpha())
    if alpha < 2: return ""
    if len(t) > 200: t = " ".join(words[:20])
    return t.strip()

def make_breathing_wav(duration=12, sample_rate=22050):
    num_samples = int(duration * sample_rate)
    buf = bytearray()
    import random
    breath_cycle = 4.0
    actual_duration = breath_cycle * round(duration / breath_cycle)
    num_samples = int(actual_duration * sample_rate)
    random.seed(42)
    noise_table = [random.gauss(0, 1) for _ in range(1000)]
    for i in range(num_samples):
        t = i / sample_rate
        phase = (t % breath_cycle) / breath_cycle
        if phase < 0.35:
            p = phase / 0.35
            envelope = math.sin(p * math.pi / 2) * 0.8
        elif phase < 0.45:
            envelope = 0.8 - (phase - 0.35) / 0.1 * 0.1
        elif phase < 0.85:
            p = (phase - 0.45) / 0.4
            envelope = 0.7 * (1 - math.sin(p * math.pi / 2))
        else:
            envelope = 0.02
        cycle_num = int(t / breath_cycle)
        cycle_var = math.sin(cycle_num * 1.7) * 0.15
        hum = math.sin(2 * math.pi * 38 * t) * 10
        hum2 = math.sin(2 * math.pi * 52 * t) * 5
        tremor = math.sin(2 * math.pi * 0.3 * t) * 8
        ni = i % 1000
        noise = noise_table[ni] * 5
        val = int((envelope + cycle_var) * 35 + hum + hum2 + tremor + noise)
        val = max(-250, min(250, val))
        buf.extend(struct.pack('<h', val))
    tmp = tempfile.NamedTemporaryFile(suffix=".wav", delete=False)
    with wave.open(tmp.name, 'w') as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        wf.writeframes(bytes(buf))
    return tmp.name

async def generate_idle():
    global idle_video_b64
    print("Generating idle animation...")
    wav_path = make_breathing_wav(duration=12)
    with open(wav_path, "rb") as f:
        wav_bytes = f.read()
    os.unlink(wav_path)
    try:
        async with httpx.AsyncClient(timeout=300) as c:
            r = await c.post(f"{LIVEPORTRAIT}/animate",
                files={"audio": ("idle.wav", wav_bytes, "audio/wav")},
                data={"mode": "idle"})
            rj = r.json()
            if "video" in rj:
                idle_video_b64 = rj["video"]
                print("Idle animation ready!")
            else:
                print(f"Idle failed: {rj.get('error','unknown')}")
    except Exception as e:
        print(f"Idle error: {e}")

@app.on_event("startup")
async def startup():
    asyncio.create_task(generate_idle_when_ready())

async def generate_idle_when_ready():
    # Wait for sadtalker to become healthy
    for i in range(120):
        try:
            async with httpx.AsyncClient(timeout=5) as c:
                r = await c.get(f"{LIVEPORTRAIT}/health")
                if r.status_code == 200:
                    break
        except:
            pass
        await asyncio.sleep(5)
    else:
        print("SadTalker never became healthy — idle skipped")
        return

    # Retry idle generation up to 5 times (SadTalker can fail cold)
    for attempt in range(5):
        print(f"Idle generation attempt {attempt+1}/5...")
        await generate_idle()
        if idle_video_b64:
            print("Idle ready!")
            return
        wait = 30 * (attempt + 1)
        print(f"Idle failed, retrying in {wait}s...")
        await asyncio.sleep(wait)

@app.get("/")
async def index():
    return FileResponse("/app/index.html")

@app.get("/portrait.png")
async def portrait():
    return FileResponse("/data/portrait.png", media_type="image/png")

@app.get("/idle")
async def get_idle():
    if idle_video_b64:
        return {"video": idle_video_b64}
    return {"video": None}

@app.post("/transcribe")
async def transcribe(audio: UploadFile = File(...)):
    data = await audio.read()
    async with httpx.AsyncClient(timeout=120) as c:
        r = await c.post(f"{WHISPER}/v1/audio/transcriptions",
            files={"file": ("audio.webm", data, "audio/webm")},
            data={"language":"ro","temperature":"0","condition_on_previous_text":"false"})
    result = r.json()
    result["text"] = clean(result.get("text",""))
    return result

@app.post("/chat")
async def chat(req: dict):
    text = req.get("text","")
    history.append({"role":"user","content":text})
    messages = [{"role":"system","content":SYSTEM}] + history[-10:]
    async with httpx.AsyncClient(timeout=60) as c:
        r = await c.post(f"{VLLM}/v1/chat/completions", json={
            "model":MODEL,"messages":messages,"max_tokens":200,"temperature":0.7})
    reply = r.json()["choices"][0]["message"]["content"]
    history.append({"role":"assistant","content":reply})
    return {"reply":reply}

@app.post("/speak")
async def speak(req: dict):
    text = req.get("text","")
    with tempfile.NamedTemporaryFile(suffix=".mp3", delete=False) as f:
        tmp = f.name
    proc = await asyncio.create_subprocess_exec(
        "edge-tts","--voice","ro-RO-AlinaNeural","--text",text,"--write-media",tmp,
        stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.PIPE)
    await proc.wait()
    with open(tmp,"rb") as f:
        audio_bytes = f.read()
        audio_b64 = base64.b64encode(audio_bytes).decode()
    video_b64 = None
    try:
        async with httpx.AsyncClient(timeout=120) as c:
            r = await c.post(f"{LIVEPORTRAIT}/animate",
                files={"audio": ("speech.mp3", audio_bytes, "audio/mpeg")},
                data={"mode": "speech"})
            rj = r.json()
            if "video" in rj:
                video_b64 = rj["video"]
    except Exception as e:
        print(f"SadTalker error: {e}")
    os.unlink(tmp)
    return {"audio": audio_b64, "video": video_b64}
