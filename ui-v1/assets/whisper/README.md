# Whisper Model Download Instructions

## Download the Whisper Model

You need to download the Whisper model file and place it in this directory.

### Option 1: Download from HuggingFace (Recommended)

1. Visit: https://huggingface.co/ggerganov/whisper.cpp/tree/main
2. Download: `ggml-base.en.bin` (for English-only, ~142 MB)
   - Or `ggml-small.en.bin` for better accuracy (~466 MB)
   - Or `ggml-medium.en.bin` for best accuracy (~1.5 GB)
3. Place the downloaded file in this directory: `assets/whisper/ggml-base.en.bin`

### Option 2: Using curl (Windows PowerShell)

```powershell
# Create directory if it doesn't exist
New-Item -ItemType Directory -Force -Path "assets\whisper"

# Download the model
Invoke-WebRequest -Uri "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.en.bin" -OutFile "assets\whisper\ggml-base.en.bin"
```

### Option 3: Using curl (Linux/Mac)

```bash
mkdir -p assets/whisper
curl -L "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.en.bin" -o assets/whisper/ggml-base.en.bin
```

## Model Sizes

- **base.en** (~142 MB): Fast, good accuracy, English only
- **small.en** (~466 MB): Better accuracy, English only
- **medium.en** (~1.5 GB): Best accuracy, English only

For Moments of Meeting, `base.en` is recommended for speed and good accuracy.

## After Download

1. Ensure the file is named exactly: `ggml-base.en.bin`
2. The file should be in: `assets/whisper/ggml-base.en.bin`
3. Run `flutter pub get` to ensure assets are registered
4. The app will automatically load the model on first use

## Verification

After downloading, verify the file exists:
- Windows: `dir assets\whisper\ggml-base.en.bin`
- Linux/Mac: `ls -lh assets/whisper/ggml-base.en.bin`

The file should be approximately 142 MB for base.en model.







