# ?? QUICK FIX: App Not Running on Other Computer

## Most Common Cause: Missing .NET Runtime

### ? **QUICK FIX (5 minutes):**

**On the target computer:**

1. **Download .NET 8 Desktop Runtime:**
   ```
   https://dotnet.microsoft.com/download/dotnet/8.0
   ```
   - Click: **".NET Desktop Runtime 8.0.x"**
   - Choose: **Windows x64 installer**

2. **Install it** (double-click the downloaded file)

3. **Restart** the app

? **This fixes 90% of deployment issues!**

---

## Other Quick Checks:

### ? **If App Still Won't Start:**

**Check #1: Verify .NET is installed**
```powershell
dotnet --list-runtimes
```
Should show: `Microsoft.WindowsDesktop.App 8.0.x`

**Check #2: Missing DLL files**
Look in your app folder for these files:
```
? ItemManager.exe
? ClosedXML.dll
? Tesseract.dll
? AForge.*.dll files
? runtimes\win-x64\native\tesseract50.dll
```

If any are missing, you need to re-copy from the dev computer.

---

## ?? **PROPER DEPLOYMENT (Do This Instead):**

### **On Development Computer:**

1. **Run the complete deployment script:**
   ```powershell
   .\PrepareCompleteDeployment.ps1
   ```

2. **This creates:** `C:\Temp\ItemManager_Complete_Deploy\`

3. **Copy that ENTIRE folder** to the target computer

### **On Target Computer:**

1. **Install .NET 8 Desktop Runtime** (if not already)

2. **Run:** `QuickStart.bat`
   - This checks requirements
   - Deploys data files
   - Starts the app

---

## ?? **Checklist Before Copying to Other Computer:**

From Development Computer, you need:

- [ ] **All EXE and DLL files** from `bin\Release\net8.0-windows\`
- [ ] **runtimes\** folder (contains Tesseract native DLLs)
- [ ] **Data files** (Inventory.xlsx, Images folder)
- [ ] **Deploy.bat** script

---

## ?? **Why Just Copying Debug Folder Fails:**

**Debug folder is missing:**
- ? Native DLLs (Tesseract OCR)
- ? Proper configuration
- ? Data files aren't in Debug folder

**Solution:** Use the deployment scripts provided!

---

## ?? **Diagnostic Tool:**

Created a diagnostic tool for you. On target computer, run:

```powershell
.\Diagnostic.ps1
```

This checks:
- ? .NET Runtime installed?
- ? All DLL files present?
- ? Native dependencies?
- ? Data files deployed?

---

## ?? **Still Having Issues?**

Tell me:
1. **What error message do you see?** (exact text)
2. **Output of:** `dotnet --list-runtimes`
3. **What files are in your app folder?** (list the .dll files)
4. **Did you run Deploy.bat?**

I'll provide a specific fix!

---

## ? **The Right Way (Summary):**

**Development Computer:**
```powershell
# Run this once
.\PrepareCompleteDeployment.ps1
```

**Copy to USB/Network:**
```
Copy: C:\Temp\ItemManager_Complete_Deploy\
```

**Target Computer:**
```cmd
1. Install .NET 8 Desktop Runtime
2. Run QuickStart.bat
3. Done! ?
```

---

**Most issues = Missing .NET Runtime. Install it first!** ??
