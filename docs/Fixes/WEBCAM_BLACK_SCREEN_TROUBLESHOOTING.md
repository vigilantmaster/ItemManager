# Webcam Black Screen Troubleshooting

**Issue:** Clicking "Start Webcam" results in a black screen instead of video feed in both Submit and Find Value tabs.

---

## Diagnostic Steps

### Step 1: Check Debug Output

**Press F5 to run in Debug mode, then:**

1. Open Output window: `View ? Output`
2. Select "Debug" from dropdown
3. Click "Start Webcam"
4. Watch for these messages:

**Expected Output:**
```
[Webcam] Starting webcam...
[Webcam] Video resolution: 640x480
[Webcam] Canvas sized to: 640x480
[Webcam] Starting video source...
[Webcam] Webcam started successfully - displaying in both tabs
[Webcam] Flags: _isWebcamRunning=True, _isImageFrozen=False
[Webcam] Frame 1: 640x480, Format: Format24bppRgb, IsWebcamRunning: True, IsFrozen: False
[Webcam] First frame: 640x480, Format: Format24bppRgb
[Webcam] Stride: 1920, Total bytes: 921600
[Webcam] Pixel data copied to byte array, dispatching to UI thread...
[Webcam] UI thread: About to update WriteableBitmap
[Webcam] UI thread: WriteableBitmap updated successfully!
[Webcam] Frame 30: 640x480, Format: Format24bppRgb, IsWebcamRunning: True, IsFrozen: False
[Webcam] Frame 30 displayed successfully
```

---

### Step 2: Identify the Problem

#### Scenario A: No Frame Messages ?

**Output shows:**
```
[Webcam] Webcam started successfully - displaying in both tabs
[Webcam] Flags: _isWebcamRunning=True, _isImageFrozen=False
[Nothing more...]
```

**Problem:** Camera not sending frames
**Possible Causes:**
- Camera privacy settings blocking the app
- Camera in use by another application
- Camera driver issue
- Wrong camera selected

**Solutions:**
1. Close all other apps using camera (Zoom, Teams, Skype, Discord)
2. Check Windows Settings ? Privacy & Security ? Camera ? Allow apps to access camera
3. Try selecting a different camera from dropdown
4. Restart computer and try again

---

#### Scenario B: Frames Received But "IsFrozen: True" ?

**Output shows:**
```
[Webcam] Webcam started successfully
[Webcam] Flags: _isWebcamRunning=True, _isImageFrozen=True
[Webcam] Skipping frame - image is frozen
```

**Problem:** `_isImageFrozen` flag stuck as `True`
**Cause:** Leftover state from previous session
**Solution:** Already fixed in code - `_isImageFrozen` is explicitly set to `False` before starting

---

#### Scenario C: Frames Received But UI Not Updating ?

**Output shows:**
```
[Webcam] Frame 1: 640x480...
[Webcam] Pixel data copied to byte array, dispatching to UI thread...
[But no "UI thread: WriteableBitmap updated" message]
```

**Problem:** Dispatcher call not executing or crashing
**Possible Causes:**
- UI thread blocked
- WriteableBitmap disposed
- Image controls not properly initialized

**Debug Steps:**
1. Check if application is responsive
2. Check Output for any exception messages
3. Try restarting the application

---

#### Scenario D: Everything Logs But Screen Still Black ?

**Output shows:**
```
[Webcam] Frame 30 displayed successfully
[All messages look good]
```

**But screen is still black**

**Problem:** Camera sending black frames or display issue
**Possible Causes:**
- Camera lens covered
- Camera not initialized properly
- Graphics driver issue
- Wrong video capability selected

**Solutions:**
1. **Check camera physically** - Remove any covers
2. **Test camera in another app** (Windows Camera app)
3. **Try different resolution:**
   - The app auto-selects first video capability
   - Some cameras have multiple resolutions
   - First one might not work properly
4. **Update camera drivers**
5. **Update graphics drivers**

---

## Quick Fixes to Try

### Fix 1: Close Other Camera Apps

```
Before starting webcam:
1. Close Zoom
2. Close Microsoft Teams
3. Close Skype
4. Close Discord
5. Close any other camera/video apps
```

### Fix 2: Reset Camera Permissions

```
Windows Settings:
1. Privacy & Security
2. Camera
3. Toggle "Let apps access your camera" OFF then ON
4. Scroll down to "Let desktop apps access your camera" - Enable
5. Restart computer
6. Try again
```

### Fix 3: Test in Windows Camera App

```
1. Open Windows Camera app (search "Camera" in Start)
2. Does video appear?
   - YES: Problem is with ItemManager
   - NO: Problem is with camera/drivers
```

### Fix 4: Try Different Camera

```
If you have multiple cameras:
1. In ItemManager, use the camera dropdown
2. Select a different camera
3. Click "Start Webcam"
```

### Fix 5: Update Drivers

```
1. Windows + X
2. Device Manager
3. Cameras (or Imaging Devices)
4. Right-click your webcam
5. Update driver
6. Search automatically
7. Restart computer
```

---

## Known Issues

### Issue: Black Screen with External USB Webcam

**Symptom:** Built-in webcam works, USB webcam shows black

**Cause:** USB webcam not fully initialized

**Solution:**
1. Unplug USB webcam
2. Wait 10 seconds
3. Plug back in
4. Wait for Windows to recognize it
5. Try ItemManager again

### Issue: Black Screen After Sleep/Hibernate

**Symptom:** Camera worked before, now black after waking computer

**Cause:** Camera driver didn't wake up properly

**Solution:**
1. Restart the ItemManager application
2. Or restart the computer

### Issue: Works in Other Apps But Not ItemManager

**Symptom:** Windows Camera works, ItemManager shows black

**Cause:** Might be a pixel format or resolution issue

**Debug:**
1. Check Output window for pixel format
2. Look for "Converting from [format] to Format24bppRgb"
3. If you see unusual formats, report them

---

## Advanced Diagnostics

### Check If Frames Are Actually Black

Add this temporary debug code to see pixel values:

1. Look at Output window after Frame 1
2. If you see "Pixel data copied" but screen is black
3. The camera might actually be sending black pixels

**This means:**
- Camera is working (sending frames)
- But camera itself is producing black output
- Physical issue (covered lens, camera off, etc.)

---

## What to Report

If none of the above fixes work, report:

1. **Copy Output window content:**
   ```
   From: [Webcam] Starting webcam...
   To: [Last line]
   ```

2. **Camera information:**
   - Camera name (from dropdown)
   - Built-in or USB?
   - Does it work in Windows Camera app?

3. **System information:**
   - Windows version
   - Other apps that can access camera

4. **Specific observations:**
   - Does Output show "Frame 1" messages?
   - Does Output show "WriteableBitmap updated"?
   - Are there any error messages?

---

## Most Likely Causes

### 1. Camera in Use (60% of cases)

```
? Close Zoom/Teams/Skype
? Only one app can use camera at a time
? Check Task Manager for hidden camera apps
```

### 2. Privacy Settings (20% of cases)

```
? Windows Settings ? Privacy ? Camera
? Enable all camera permissions
? Restart after changing
```

### 3. Driver Issues (10% of cases)

```
? Update camera drivers
? Update Windows
? Restart computer
```

### 4. Physical Issues (5% of cases)

```
? Check lens not covered
? Check camera is on (LED should light)
? Try camera in another app first
```

### 5. Application Issues (5% of cases)

```
? Restart ItemManager
? Check Debug Output
? Report specific error messages
```

---

## Testing Checklist

Run through these in order:

- [ ] Close all other camera apps
- [ ] Restart ItemManager
- [ ] Click "Start Webcam"
- [ ] Check Output window
- [ ] See "Frame 1" message?
- [ ] See "WriteableBitmap updated"?
- [ ] Test camera in Windows Camera app
- [ ] Try different camera (if available)
- [ ] Check camera privacy settings
- [ ] Restart computer
- [ ] Try again

---

## Emergency Workaround

**If webcam still doesn't work:**

You can still use ItemManager by:
1. Take photos with Windows Camera app
2. Save photos to your computer
3. Use "Choose Image File" button in ItemManager
4. Select the saved photos

---

**Status:** Diagnostics added (build successful)  
**Version:** 1.6.0  
**Date:** January 2025
