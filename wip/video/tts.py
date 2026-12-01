import sys, json, os, wave
import numpy as np, sherpa_onnx
sys.path.insert(0, os.path.dirname(__file__))
from segments import SEGMENTS
M = "/tmp/claude-0/tts/kokoro-multi-lang-v1_0"
cfg = sherpa_onnx.OfflineTtsConfig(model=sherpa_onnx.OfflineTtsModelConfig(
  kokoro=sherpa_onnx.OfflineTtsKokoroModelConfig(model=f"{M}/model.onnx", voices=f"{M}/voices.bin", tokens=f"{M}/tokens.txt", data_dir=f"{M}/espeak-ng-data", dict_dir=f"{M}/dict", lexicon=f"{M}/lexicon-us-en.txt", lang="en-us"),
  num_threads=4))
tts = sherpa_onnx.OfflineTts(cfg)
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "audio"); os.makedirs(out, exist_ok=True)
sid = int(sys.argv[1]) if len(sys.argv) > 1 else 3
dur = {}
for k, text in SEGMENTS:
    a = tts.generate(text, sid=sid, speed=0.95)
    x = np.array(a.samples, dtype=np.float32)
    with wave.open(f"{out}/{k}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(a.sample_rate); w.writeframes((np.clip(x, -1, 1)*32767).astype(np.int16).tobytes())
    dur[k] = len(x)/a.sample_rate; print(k, round(dur[k], 2))
json.dump(dur, open(f"{out}/durations.json", "w"))
