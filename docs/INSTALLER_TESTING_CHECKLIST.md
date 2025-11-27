# ?? Installer Testing Checklist

## ?? Test Matrix

### Solution 1: 7-Zip SFX + BAT Wrapper
**Status:** ? READY TO TEST  
**Priority:** HIGH (Quick test)

#### Test Environment:
- [ ] Clean Windows 10 VM (no .NET 8)
- [ ] Clean Windows 11 VM (no .NET 8)
- [ ] Standard user account (no admin)

#### Test Steps:
1. [ ] Build installer with updated config (Install.bat instead of PowerShell)
   ```powershell
   .\CreateSingleFileInstaller_Clean.ps1
   ```

2. [ ] Copy installer to test VM

3. [ ] Double-click installer

4. [ ] Verify extraction happens

5. [ ] Verify Install.bat executes

6. [ ] Verify PowerShell script runs from BAT

7. [ ] Check .NET 8 installation

8. [ ] Verify ItemManager installs

9. [ ] Check desktop shortcut created

10. [ ] Launch ItemManager

11. [ ] Verify temp files cleaned up

#### Success Criteria:
- [ ] No manual intervention required
- [ ] Install.bat executes automatically
- [ ] PowerShell script runs successfully
- [ ] .NET 8 installs if missing
- [ ] ItemManager installs correctly
- [ ] Desktop shortcut works
- [ ] Temp files cleaned up

#### Expected Result:
? If BAT wrapper works, this is easiest fix (no new dependencies)  
? If it still fails, proceed to NSIS solution

---

### Solution 2: NSIS Installer
**Status:** ? READY TO TEST  
**Priority:** HIGH (Primary solution)

#### Prerequisites:
1. [ ] Download NSIS from https://nsis.sourceforge.io/
2. [ ] Install NSIS to default location
3. [ ] Verify installation:
   ```powershell
   & "C:\Program Files (x86)\NSIS\makensis.exe" /VERSION
   ```

#### Test Environment:
- [ ] Clean Windows 10 VM (no .NET 8)
- [ ] Clean Windows 11 VM (no .NET 8)
- [ ] Standard user account (no admin)
- [ ] Administrator account

#### Test Steps:

**Build Phase:**
1. [ ] Run CreateNSISInstaller.ps1
   ```powershell
   .\CreateNSISInstaller.ps1
   ```

2. [ ] Verify no build errors

3. [ ] Check output file exists:
   ```
   NSISInstaller\ItemManager_Setup_v1.0.0.exe
   ```

4. [ ] Verify file size (should be 70-130 MB)

**Installation Test:**
5. [ ] Copy installer to clean VM

6. [ ] Double-click installer

7. [ ] Verify welcome page appears

8. [ ] Click "Next" through wizard

9. [ ] Verify .NET 8 check happens

10. [ ] If .NET missing, verify automatic installation

11. [ ] Verify progress bar shows

12. [ ] Verify installation completes

13. [ ] Check "Launch ItemManager now" option

14. [ ] Click Finish

15. [ ] Verify ItemManager launches

**Verification:**
16. [ ] Check installation directory exists:
    ```
    %LOCALAPPDATA%\ItemManager\
    ```

17. [ ] Verify desktop shortcut works

18. [ ] Verify Start Menu shortcut works

19. [ ] Check Add/Remove Programs:
    - [ ] ItemManager appears in list
    - [ ] Shows correct version
    - [ ] Shows correct publisher

**Uninstaller Test:**
20. [ ] Go to Add/Remove Programs

21. [ ] Click Uninstall on ItemManager

22. [ ] Verify uninstaller launches

23. [ ] Verify prompt about user data

24. [ ] Choose "Yes" to remove data

25. [ ] Verify uninstallation completes

26. [ ] Check files removed:
    - [ ] %LOCALAPPDATA%\ItemManager\ deleted
    - [ ] Desktop shortcut deleted
    - [ ] Start Menu shortcuts deleted
    - [ ] User data folder deleted

27. [ ] Verify ItemManager removed from Add/Remove Programs

#### Success Criteria:
- [ ] Professional installer UI
- [ ] Automatic .NET 8 installation
- [ ] Progress bars work
- [ ] Installation completes successfully
- [ ] Shortcuts work
- [ ] Add/Remove Programs integration
- [ ] Uninstaller works correctly
- [ ] Clean removal of all files

---

## ?? Test Results Log

### Test #1: 7-Zip SFX + BAT Wrapper
**Date:** [TO BE FILLED]  
**Tester:** [TO BE FILLED]  
**Environment:** [TO BE FILLED]

**Results:**
```
[ ] PASS - Install.bat executed
[ ] PASS - PowerShell script ran
[ ] PASS - .NET 8 installed
[ ] PASS - ItemManager installed
[ ] PASS - Shortcuts created
[ ] PASS - Temp files cleaned
```

**Issues Found:**
- [List any problems]

**Conclusion:**
- [ ] ? Works - Use this solution
- [ ] ? Failed - Proceed to NSIS

---

### Test #2: NSIS Installer
**Date:** [TO BE FILLED]  
**Tester:** [TO BE FILLED]  
**Environment:** [TO BE FILLED]

**Build Results:**
```
[ ] PASS - Script ran without errors
[ ] PASS - Installer EXE created
[ ] PASS - File size correct
```

**Installation Results:**
```
[ ] PASS - Welcome screen showed
[ ] PASS - Installation wizard worked
[ ] PASS - .NET 8 check worked
[ ] PASS - .NET 8 installed (if needed)
[ ] PASS - Progress bar showed
[ ] PASS - ItemManager installed
[ ] PASS - Shortcuts created
[ ] PASS - Add/Remove Programs entry
```

**Uninstaller Results:**
```
[ ] PASS - Uninstaller launched
[ ] PASS - User data prompt showed
[ ] PASS - Files removed correctly
[ ] PASS - Registry cleaned
[ ] PASS - Shortcuts removed
```

**Issues Found:**
- [List any problems]

**User Experience Rating:**
- Installation UI: [1-5 stars]
- Installation Speed: [1-5 stars]
- Uninstaller Quality: [1-5 stars]
- Overall: [1-5 stars]

**Conclusion:**
- [ ] ? Recommended for production
- [ ] ?? Needs improvements
- [ ] ? Not suitable

---

## ?? Decision Criteria

After testing both solutions, choose based on:

### If BAT Wrapper Works:
**Pros:**
- No new dependencies
- Minimal changes needed
- Familiar 7-Zip SFX

**Cons:**
- No uninstaller
- Less professional UI
- No Add/Remove Programs

**Decision:** Use if simplicity is priority

---

### If NSIS Works:
**Pros:**
- Professional installer
- Built-in uninstaller
- Add/Remove Programs
- Better user experience
- Modern UI

**Cons:**
- Requires NSIS on build machine
- More complex setup

**Decision:** Use for production (recommended)

---

## ?? Final Recommendation

**Primary Choice:** NSIS Installer  
**Reason:** Professional quality, uninstaller support, better UX

**Fallback:** 7-Zip + BAT Wrapper  
**Reason:** If NSIS not feasible, BAT wrapper is simple fix

**Not Recommended:** Current 7-Zip + PowerShell direct  
**Reason:** Doesn't execute scripts reliably

---

## ?? Action Items

**Immediate:**
1. [ ] Test BAT wrapper approach (quick test)
2. [ ] Install NSIS
3. [ ] Test NSIS installer (primary solution)
4. [ ] Document test results above
5. [ ] Make final decision
6. [ ] Update documentation
7. [ ] Commit chosen solution to repository

**If NSIS Chosen:**
1. [ ] Update build documentation
2. [ ] Add NSIS requirement to README
3. [ ] Create build machine setup guide
4. [ ] Test on multiple Windows versions
5. [ ] Get user feedback
6. [ ] Iterate if needed

---

**Next Update:** After completing tests, fill in results above
