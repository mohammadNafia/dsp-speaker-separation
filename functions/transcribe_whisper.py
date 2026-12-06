# Local (offline) speech-to-text with OpenAI Whisper, called from MATLAB.
# Usage: python transcribe_whisper.py input.wav output.txt ar
# Install once:  pip install openai-whisper   (also needs ffmpeg on PATH)
import sys
import whisper

wav, out, lang = sys.argv[1], sys.argv[2], (sys.argv[3] if len(sys.argv) > 3 else "ar")
model = whisper.load_model("small")          # "base" = faster, "medium" = more accurate
res = model.transcribe(wav, language=lang, fp16=False)
with open(out, "w", encoding="utf-8") as f:
    f.write(res["text"].strip())
