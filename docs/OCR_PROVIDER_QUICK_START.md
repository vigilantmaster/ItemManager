# ?? OCR Provider Selector - Quick Start Guide

## ? What's New

**Scan button moved above Name field + OCR provider dropdown!**

Now you choose which OCR engine to use before scanning.

---

## ?? Quick Setup (Pick One)

### Option 1: Tesseract (Offline) ? EASIEST
1. Download eng.traineddata file
2. Place in: `%USERPROFILE%\Pictures\Item manager\tessdata\`
3. Done! ?

**Time: 2 minutes**

---

### Option 2: Gemini (Online) ?? MOST ACCURATE
1. Get API key: https://aistudio.google.com/app/apikey
2. Tools tab ? Save API key
3. Done! ?

**Time: 5 minutes**

---

### Option 3: Llama (Local AI) ?? MOST PRIVATE
1. Install Ollama: https://ollama.ai/download
2. Run: `ollama pull llava`
3. Done! ?

**Time: 10-30 minutes** (model download)

---

## ?? How to Use

### Step 1: Check Status
Look at the dropdown - is it ? green?
- **Yes** ? You're ready!
- **No** ? Click ?? Test button for help

### Step 2: Select Provider
Click dropdown ? Choose your preferred OCR engine

### Step 3: Scan!
1. Load image
2. Click **?? Scan** button
3. Text extracted!

---

## ?? New UI Layout

```
??????????????????????????????????????????
? [?? Scan] [Choose OCR ?] [?? Test]   ?  ? NEW!
?                                        ?
? Name                                   ?
? [_____________________________]        ?
??????????????????????????????????????????
```

---

## ? Quick Troubleshooting

### All Providers Red?
? Set up at least one (see Quick Setup above)

### "No internet connection"?
? Select Tesseract or Llama (work offline)

### "Model not found"?
? Run: `ollama pull llava`

### Want to test?
? Click **?? Test** button anytime!

---

## ?? Which to Use?

| Need | Use This |
|------|----------|
| Simple text + offline | Tesseract |
| Best accuracy + online OK | Gemini |
| Privacy + offline | Llama |

---

## ?? More Help

- **Full Guide:** OCR_PROVIDER_SELECTOR_COMPLETE.md
- **Llama Setup:** See "First-Time Setup" in full guide
- **Gemini Setup:** See WHERE_TO_PUT_API_KEY.md

---

**That's it! Select a provider and start scanning!** ??
