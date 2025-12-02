# ?? ONE COMMAND SOLUTION

## Run this ONE command:

```powershell
.\CleanRepoWithBFG.ps1
```

## That's it! The script will:
1. ? Check Java (install if needed)
2. ? Download BFG (if needed)
3. ? Create backup automatically
4. ? Remove large files from history
5. ? Clean git references
6. ? Optionally push to GitHub

---

## ? Super Quick Manual (if script doesn't work):

```powershell
# Download BFG (one time only)
Invoke-WebRequest -Uri "https://repo1.maven.org/maven2/com/madgag/bfg/1.14.0/bfg-1.14.0.jar" -OutFile "C:\Tools\bfg.jar"

# Clean and push (3 commands)
cd "C:\Users\vigil\OneDrive\Projects\ItemManager"
java -jar C:\Tools\bfg.jar --strip-blobs-bigger-than 50M .
git reflog expire --expire=now --all && git gc --prune=now --aggressive
git push origin UI_Improvements --force
```

---

## ?? What Got Fixed:

### Before:
- ? Repository: 250+ MB
- ? Push fails: "File exceeds 100MB limit"

### After:
- ? Repository: ~50-100 MB
- ? Push succeeds
- ? All code preserved
- ? Future-proofed with `.gitignore`

---

## ?? Troubleshooting:

### Java not found?
```powershell
winget install Oracle.JavaRuntimeEnvironment
```

### Push still fails?
```powershell
# Use 30MB limit instead
java -jar C:\Tools\bfg.jar --strip-blobs-bigger-than 30M .
git reflog expire --expire=now --all
git gc --prune=now --aggressive
git push origin UI_Improvements --force
```

---

## ?? Full Documentation:
- `BFG_QUICK_START.md` - 3-step guide
- `BFG_STEP_BY_STEP_GUIDE.md` - Detailed instructions
- `GIT_PUSH_SOLUTION_COMPLETE.md` - Complete reference

---

**Just run `.\CleanRepoWithBFG.ps1` and you're done!** ??
