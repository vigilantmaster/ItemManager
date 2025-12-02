# ?? .NET 8 MANUAL DOWNLOAD GUIDE

## ?? Automatic Download Failed

If you see this error:
```
? Failed to download .NET 8: The remote server returned an error: (400) Bad Request
```

**Don't worry!** This is common due to firewall/network restrictions.

---

## ? Manual Download Solution (5 minutes)

### Step 1: Open Download Page

**Go to:** https://dotnet.microsoft.com/download/dotnet/8.0

**Or click:** `Prerequisites\DOWNLOAD_DOTNET_HERE.bat` (created by the script)

---

### Step 2: Find the Right Download

On the page, scroll to find:

```
???????????????????????????????????????
? .NET Desktop Runtime 8.0.x          ?
???????????????????????????????????????
? Windows                             ?
?   • x64    ? CLICK THIS ONE!        ?
?   • x86                             ?
?   • Arm64                           ?
???????????????????????????????????????
```

**Click:** The **"x64"** link under "Windows"

---

### Step 3: Save the File

**Save as:** `windowsdesktop-runtime-8.0.x-win-x64.exe`

**Save to:** Your ItemManager project folder

**Example:**
```
C:\Users\YourName\Projects\ItemManager\
??? windowsdesktop-runtime-8.0.11-win-x64.exe  ? Place here
```

**File size:** Should be around 55-60 MB

---

### Step 4: Run Script Again

```powershell
# The script will find the file automatically!
.\CreateSingleFileInstaller.ps1
```

**Output:**
```
[6/10] Downloading .NET 8 Desktop Runtime...
  ? Found existing: windowsdesktop-runtime-8.0.11-win-x64.exe (54.8 MB)
  ? .NET 8 Runtime included in package
```

**Success!** ?

---

## ?? Quick Reference

### What to Download:
- **Product:** .NET Desktop Runtime
- **Version:** 8.0.x (any 8.0 version works)
- **Architecture:** x64
- **Platform:** Windows

### Where to Save:
- **Folder:** ItemManager project root
- **Filename:** `windowsdesktop-runtime-8.0.x-win-x64.exe`
- **Keep version number:** The "x" can be any number (10, 11, 12, etc.)

### Then:
- Run: `.\CreateSingleFileInstaller.ps1`
- Script finds it automatically
- Package includes .NET 8 ?

---

## ?? Why Download Fails

Common reasons:
1. **Corporate firewall** - Blocks automated downloads
2. **Antivirus** - Flags large downloads
3. **Network restrictions** - Requires authentication
4. **Proxy server** - Intercepts direct downloads
5. **Rate limiting** - Microsoft CDN blocks rapid requests

**Solution:** Manual download always works! ??

---

## ?? Alternative: Skip .NET 8 for Now

If you want to proceed without .NET 8:

```powershell
# When asked: "Download .NET 8 now? [Y/n]"
# Type: n
# Press: Enter
```

**Result:**
- Package created without .NET 8
- Installer will download .NET 8 when user runs it
- Requires user to have internet during installation

**Pros:**
- ? Package is smaller (~75 MB vs ~130 MB)
- ? Always gets latest .NET 8 version
- ? No manual download needed now

**Cons:**
- ? User needs internet to install
- ? Installation takes longer
- ? Not truly "offline" installer

---

## ?? Comparison

| Method | Size | User Experience | Your Effort |
|--------|------|----------------|-------------|
| **With .NET 8** | 130 MB | ????? Best | Download once |
| **Without .NET 8** | 75 MB | ??? Good | None |

**Recommendation:** Download .NET 8 manually for best user experience! ?

---

## ?? Step-by-Step Visual Guide

### 1. Open Download Page
```
Browser ? https://dotnet.microsoft.com/download/dotnet/8.0
```

### 2. Scroll to Find
```
.NET Desktop Runtime 8.0.11
  Windows
    [x64] ? Click here
```

### 3. Download Starts
```
Downloading: windowsdesktop-runtime-8.0.11-win-x64.exe
Size: ~55 MB
Time: 1-2 minutes
```

### 4. Save to Project
```
Downloads folder
    ? Move to ?
ItemManager folder
    ?
windowsdesktop-runtime-8.0.11-win-x64.exe
```

### 5. Run Script
```
.\CreateSingleFileInstaller.ps1
    ?
? Found existing file
    ?
? Package includes .NET 8
    ?
Done! ??
```

---

## ? Verification

### After downloading, check:

**File exists:**
```powershell
Get-ChildItem windowsdesktop-runtime-8.0.*.exe
```

**Expected output:**
```
Name: windowsdesktop-runtime-8.0.11-win-x64.exe
Size: ~55 MB
```

**File size is correct:**
- Should be 50-60 MB
- If smaller (< 10 MB), it's an error page
- Re-download if needed

---

## ?? Troubleshooting

### Q: File downloaded but script doesn't find it?

**A:** Check filename pattern:
```
? Good: windowsdesktop-runtime-8.0.11-win-x64.exe
? Good: windowsdesktop-runtime-8.0.10-win-x64.exe
? Bad: dotnet-8.0.11.exe
? Bad: desktop-runtime.exe
```

**Fix:** Rename to match pattern: `windowsdesktop-runtime-8.0.X-win-x64.exe`

---

### Q: Downloaded wrong version?

**A:** Any .NET 8.0.x version works!
- 8.0.10 ?
- 8.0.11 ?
- 8.0.12 ?
- 8.1.x ? (won't work)
- 9.0.x ? (won't work)

**Just make sure it's 8.0.something**

---

### Q: Still can't download?

**A:** Alternative sources:

1. **Microsoft Visual Studio CDN:**
   ```
   https://dotnetcli.azureedge.net/dotnet/WindowsDesktop/8.0.11/windowsdesktop-runtime-8.0.11-win-x64.exe
   ```

2. **Ask a colleague** to download and share via USB/network

3. **Use a different network** (home vs work)

4. **Try a different browser** (Chrome, Firefox, Edge)

---

## ?? Summary

### Manual Download in 4 Steps:

1. **Go to:** https://dotnet.microsoft.com/download/dotnet/8.0
2. **Click:** "x64" under Desktop Runtime
3. **Save to:** ItemManager project folder
4. **Run:** `.\CreateSingleFileInstaller.ps1`

**Time:** 5 minutes  
**Size:** ~55 MB  
**Result:** Perfect offline installer! ?

---

## ?? Quick Commands

### Check if file exists:
```powershell
Get-ChildItem windowsdesktop-runtime-8.0.*.exe
```

### Open download page:
```powershell
start https://dotnet.microsoft.com/download/dotnet/8.0
```

### Run installer script:
```powershell
.\CreateSingleFileInstaller.ps1
```

---

**That's it!** Manual download is quick and reliable. ??

Your installer will include .NET 8 and work perfectly offline! ?
