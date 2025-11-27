# ?? Gemini OCR - Quick Troubleshooting Guide

## ?? Common Issues & Solutions

---

### ? Problem: Status Shows "?? Not Configured"

**Symptoms:**
- Red status indicator in Tools tab
- Says "Using Tesseract" instead of "Gemini OCR Active"

**Causes & Solutions:**

1. **No API Key Saved**
   - ? **Solution:** Go to Tools tab ? Paste API key ? Click "Save API Key"
   - ? **Verify:** Status should turn green after saving

2. **API Key Corrupted**
   - ? **Solution:** Remove and re-save the API key
   - ? **Steps:** Click "Remove Key" ? Re-enter key ? Save again

3. **Config File Issue**
   - ? **Solution:** Delete config file and start fresh
   - ? **Path:** `%LOCALAPPDATA%\ItemManager\config.json`
   - ? **Steps:** Delete file ? Restart app ? Save key again

---

### ? Problem: "Test Connection" Fails

**Symptoms:**
- Error message when clicking "Test Connection"
- Says "Connection failed" or "API Error"

**Diagnostic Steps:**

#### Step 1: Check Internet Connection
```
? Open web browser
? Go to google.com
? If it works, internet is fine ? Go to Step 2
? If it doesn't work ? Fix internet first
```

#### Step 2: Verify API Key
```
? Go to https://aistudio.google.com/app/apikey
? Find your API key
? Copy it again (whole thing)
? Paste in ItemManager
? Click Save
? Try Test Connection again
```

#### Step 3: Check API Key Format
```
Valid format: AIzaSy...  (starts with "AIza", ~39 chars)
Invalid: 
  - Too short
  - Doesn't start with "AIza"
  - Has spaces or line breaks
  - Truncated (incomplete)
```

#### Step 4: Verify API Enabled
```
? Go to: https://console.cloud.google.com
? Select your project
? APIs & Services ? Library
? Search for "Generative Language API"
? Ensure it's ENABLED
? If not, click Enable
```

---

### ? Problem: OCR Scan Returns No Text

**Symptoms:**
- Scan completes but shows "No text detected"
- Or shows blank result

**Solutions:**

1. **Image Has No Text**
   - ? **Check:** Does the image actually contain readable text?
   - ? **Try:** A different image with clear text

2. **Text Too Small/Blurry**
   - ? **Solution:** Use higher quality image
   - ? **Try:** Zoom in or use larger image
   - ? **Tip:** Clean, clear photos work best

3. **Wrong Image Format**
   - ? **Solution:** Ensure image is .jpg, .png, or .jpeg
   - ? **Convert:** If needed, save as .jpg

4. **Try Manual Selection**
   - ? **Solution:** Use crop tool to select text area
   - ? **Steps:** 
     - Click "Enter Crop Mode"
     - Draw box around text
     - Click "Scan Selected Area"

---

### ? Problem: "[ERROR: ...]" Message During Scan

**Error Types & Solutions:**

#### `[ERROR: API returned 403]`
**Meaning:** API key is invalid or API not enabled

**Solutions:**
1. Verify API key is correct
2. Check API is enabled in Google Cloud Console
3. Try generating a new API key

---

#### `[ERROR: Network error]`
**Meaning:** Can't reach Google servers

**Solutions:**
1. Check internet connection
2. Check firewall settings
3. Try again in a moment
4. App should auto-fallback to Tesseract

---

#### `[ERROR: Request timed out]`
**Meaning:** Request took too long (>30 seconds)

**Solutions:**
1. Check internet speed
2. Try smaller image
3. Try again (might be temporary)
4. App should auto-fallback to Tesseract

---

#### `[ERROR: Tesseract data not found]`
**Meaning:** Fallback to Tesseract failed because data missing

**Solutions:**
1. Check if file exists: `%USERPROFILE%\Pictures\Item manager\tessdata\eng.traineddata`
2. If missing, download from: https://github.com/tesseract-ocr/tessdata
3. Place `eng.traineddata` in tessdata folder

---

### ? Problem: OCR Works But Results Are Inaccurate

**Symptoms:**
- Gets text but wrong words
- Missing words
- Garbled output

**Solutions:**

1. **Improve Image Quality**
   - ? Better lighting
   - ? Higher resolution
   - ? Clear focus
   - ? Straight angle (not tilted)

2. **Use Crop Selection**
   - ? Draw box around just the text you want
   - ? Exclude background noise
   - ? Click "Scan Selected Area"

3. **Try Different Images**
   - ? Some fonts work better than others
   - ? Printed text usually better than handwritten
   - ? Dark text on light background is best

4. **Compare Providers**
   - ? Try with Gemini (online, better)
   - ? Try with Tesseract (offline, decent)
   - ? One might work better for your specific image

---

### ? Problem: Rate Limit Exceeded

**Symptoms:**
- Error about "quota exceeded"
- "Too many requests"
- Happens after many scans

**Solutions:**

1. **Wait 1 Minute**
   - ? Free tier: 15 requests per minute
   - ? Wait 60 seconds
   - ? Try again

2. **App Auto-Fallback**
   - ? Should automatically use Tesseract
   - ? Check error log to confirm

3. **Reduce Scan Frequency**
   - ? Don't spam the scan button
   - ? Review results before re-scanning

---

### ? Problem: API Key Won't Save

**Symptoms:**
- Click "Save" but nothing happens
- Or get error message
- Status stays red

**Solutions:**

1. **Check Permissions**
   - ? Run as Administrator (one time)
   - ? Config folder: `%LOCALAPPDATA%\ItemManager`
   - ? Should be writable

2. **Check Disk Space**
   - ? Ensure you have free disk space
   - ? Config file is tiny, but check anyway

3. **Check Error Log**
   - ? Path: `%USERPROFILE%\Pictures\Item manager\error_log.txt`
   - ? Look for save errors
   - ? Will tell you exact problem

4. **Manual Config**
   - ? Create folder: `%LOCALAPPDATA%\ItemManager`
   - ? Give write permissions
   - ? Try saving again

---

### ? Problem: App Crashes When Scanning

**Symptoms:**
- App closes/freezes during scan
- No response
- Has to force close

**Solutions:**

1. **Check Error Log**
   - ? Path: `%USERPROFILE%\Pictures\Item manager\error_log.txt`
   - ? Look at bottom for crash details

2. **Try Smaller Image**
   - ? Resize image to <5MB
   - ? Lower resolution if very high

3. **Restart App**
   - ? Close completely
   - ? Reopen
   - ? Try again

4. **Check Memory**
   - ? Close other apps
   - ? Free up RAM
   - ? Restart computer if needed

---

### ? Problem: Can't Find Tools Tab

**Symptoms:**
- Don't see Tools tab
- Can't find Gemini settings

**Solution:**

```
? At top of window, tabs are:
   [Submit New Item] [View Items] [Tools] [Help]

? Click the [Tools] tab (3rd one)

? Scroll down in Tools tab to find:
   "?? Google Gemini OCR Settings"
   (Blue-bordered section)
```

If tabs are missing:
- Window might be too small
- Maximize window
- Or resize wider

---

### ? Problem: Status is Green But Scan Fails

**Symptoms:**
- Status says "? Gemini OCR Active"
- But scan returns errors
- Connection test works

**Possible Causes:**

1. **Network Issue During Scan**
   - ? Internet dropped during request
   - ? Should auto-fallback to Tesseract
   - ? Try again

2. **Image Format Issue**
   - ? Some formats might not work
   - ? Convert to .jpg and try again

3. **Image Too Large**
   - ? Gemini has size limits
   - ? Resize image to <10MB
   - ? Try again

4. **API Quota**
   - ? Might have hit daily limit (1,500/day)
   - ? Check Google Cloud Console quotas
   - ? Should fallback to Tesseract

---

## ?? Diagnostic Commands

### Check Config File:
```powershell
notepad %LOCALAPPDATA%\ItemManager\config.json
```

### Check Error Log:
```powershell
notepad "%USERPROFILE%\Pictures\Item manager\error_log.txt"
```

### Open Config Folder:
```powershell
explorer %LOCALAPPDATA%\ItemManager
```

### Open Data Folder:
```powershell
explorer "%USERPROFILE%\Pictures\Item manager"
```

---

## ?? Diagnostic Checklist

Run through this when debugging:

```
[ ] Internet connection working?
    Test: Open google.com in browser

[ ] API key saved?
    Check: Tools tab status indicator

[ ] API key correct?
    Test: Click "Test Connection" button

[ ] Config file exists?
    Path: %LOCALAPPDATA%\ItemManager\config.json

[ ] Tesseract data exists? (for fallback)
    Path: %USERPROFILE%\Pictures\Item manager\tessdata\eng.traineddata

[ ] Error log shows anything?
    Path: %USERPROFILE%\Pictures\Item manager\error_log.txt

[ ] Tried restarting app?

[ ] Tried different image?
```

---

## ?? Still Not Working?

### Information to Collect:

1. **Status Indicator:**
   - What does it say? (Red or Green?)
   - Screenshot helpful

2. **Error Messages:**
   - Exact text of any errors
   - When they appear

3. **Error Log:**
   - Last 20 lines of error_log.txt
   - Any entries with [Gemini] or [OCR]

4. **Config File:**
   - Does it exist?
   - What does it contain? (don't share actual API key!)

5. **Steps to Reproduce:**
   - What you did
   - What you expected
   - What actually happened

### Where to Get Help:

1. **Read Documentation:**
   - GEMINI_INTEGRATION_COMPLETE.md (full guide)
   - WHERE_TO_PUT_API_KEY.md (setup guide)
   - TESTING_CHECKLIST.md (testing info)

2. **Check Error Log:**
   - Usually tells you exactly what's wrong
   - Path listed above

3. **Review Checklist:**
   - TESTING_CHECKLIST.md has 10 tests
   - See which test corresponds to your issue
   - Follow the test steps

---

## ?? Pro Tips

### Prevention is Best:

1. ? **Always test connection** after saving API key
2. ? **Save key immediately** after getting it
3. ? **Keep backup** of your API key somewhere safe
4. ? **Test with simple image** first (clear text, good light)
5. ? **Check error log** periodically
6. ? **Keep app updated**

### Performance Tips:

1. ? **Use appropriate image size** (not too big, not too small)
2. ? **Good lighting** in photos
3. ? **Clear text** (not blurry)
4. ? **Crop to text area** for better accuracy
5. ? **Stable internet** for Gemini
6. ? **Have Tesseract ready** as backup

---

## ?? Reset Everything

If all else fails, start fresh:

### Complete Reset Steps:

1. **Remove API Key:**
   - Click "Remove Key" in Tools tab
   - OR delete: `%LOCALAPPDATA%\ItemManager\config.json`

2. **Restart App:**
   - Close ItemManager completely
   - Open again

3. **Re-setup:**
   - Get new API key from Google
   - Save in Tools tab
   - Test connection
   - Try scan

4. **Still Broken?**
   - Check error log for clues
   - Verify Tesseract works (without Gemini)
   - May be system/network issue

---

**Most issues are solved by:**
1. Verifying API key is correct ?
2. Checking internet connection ?
3. Reading error messages carefully ?

**Good luck! ??**
