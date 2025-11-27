# ?? Testing Required - Gemini OCR Integration

## ? What's Done
- All code implementation complete
- Build successful (no errors)
- UI added to Tools tab
- API key management implemented
- Encryption working
- Auto-fallback to Tesseract ready

## ? What Needs Testing (User Action Required)

### 1?? API Key Setup Test
**Task:** Verify API key can be saved and loaded correctly

**Steps:**
1. Get API key from https://aistudio.google.com/app/apikey
2. Open ItemManager
3. Go to Tools tab
4. Find "?? Google Gemini OCR Settings"
5. Paste API key
6. Click "?? Save API Key"

**Expected Result:**
- Success message appears
- Status changes to "? Gemini OCR Active" (green)
- No errors in console

**If Fails:**
- Check GEMINI_INTEGRATION_COMPLETE.md troubleshooting section
- Check error log at: `C:\Users\[You]\Pictures\Item manager\error_log.txt`

---

### 2?? Connection Test
**Task:** Verify API can be reached

**Steps:**
1. After saving API key (from Test 1)
2. Click "?? Test Connection" button
3. Wait for progress window

**Expected Result:**
- Progress window shows "Testing connection..."
- Success message: "? Connection successful! Gemini API is responding."
- No errors

**If Fails:**
- Check internet connection
- Verify API key is correct
- Check if Gemini API is enabled in Google Cloud Console

---

### 3?? OCR Scan Test - With Gemini
**Task:** Test actual OCR scanning with Gemini API

**Steps:**
1. Ensure API key is saved and status is green
2. Go to "Submit New Item" tab
3. Load an image with text (product label, packaging, etc.)
4. Click "?? Scan" button
5. Wait for scan to complete

**Expected Result:**
- Progress window shows "Scanning..."
- Text is extracted from image
- Product name appears in Name field
- OR message: "No text detected" if image has no text
- Check Debug output for "[GeminiOCR]" messages

**If Fails:**
- Error message should explain the issue
- App should automatically try Tesseract as fallback
- Check error log for details

**Test Images to Try:**
- Product box with clear text
- Food packaging label
- Book cover
- Handwritten text (harder)
- Receipt (harder)

---

### 4?? Fallback Test - Tesseract Backup
**Task:** Verify Tesseract fallback works when Gemini fails

**Steps:**
1. Configure API key and confirm working (Test 1-3)
2. Disconnect from internet (turn off WiFi)
3. Try to scan an image with text
4. Wait for scan to complete

**Expected Result:**
- Gemini fails (no internet)
- App automatically switches to Tesseract
- OCR still works (may be less accurate)
- No crash or freeze
- Debug log shows: "[OCR] Gemini failed, falling back to Tesseract"

**If Fails:**
- Check if Tesseract data (eng.traineddata) exists
- Check error log for details
- Verify fallback logic in OcrHelper.cs

---

### 5?? Remove Key Test
**Task:** Verify API key can be removed

**Steps:**
1. With API key saved and status green
2. Click "??? Remove Key" button
3. Confirm removal in dialog
4. Observe status change

**Expected Result:**
- Confirmation dialog appears
- After confirming, success message shown
- Status changes to "?? Not Configured (Using Tesseract)"
- Config file updated (encrypted key removed)

**If Fails:**
- Check error log
- Manually delete config: `%LOCALAPPDATA%\ItemManager\config.json`

---

### 6?? No API Key Test - Tesseract Only
**Task:** Verify app works without Gemini API key

**Steps:**
1. Ensure no API key is saved (remove if needed)
2. Status should show "?? Not Configured"
3. Go to Submit New Item tab
4. Load image with text
5. Click "?? Scan"

**Expected Result:**
- OCR works using Tesseract (offline)
- Text is extracted (may be less accurate than Gemini)
- No errors about missing API key
- Normal OCR workflow

**If Fails:**
- Check if Tesseract data exists
- Verify Tesseract OCR worked before this integration

---

### 7?? Security Test - Key Encryption
**Task:** Verify API key is encrypted in storage

**Steps:**
1. Save API key
2. Open File Explorer
3. Navigate to: `%LOCALAPPDATA%\ItemManager`
4. Open `config.json` in Notepad
5. Look at the "EncryptedApiKey" value

**Expected Result:**
- File exists: `config.json`
- Contains JSON with "EncryptedApiKey"
- Value is NOT your actual API key
- Value is encrypted gibberish like: "AQAAANCMnd8BFdERj..."
- Cannot read your real API key from the file

**If Fails:**
- API key might be stored in plain text (security issue)
- Report this immediately

---

### 8?? UI State Test - Status Updates
**Task:** Verify status indicator updates correctly

**Test Scenarios:**

| Action | Expected Status |
|--------|----------------|
| App first launch, no key saved | ?? Not Configured (Using Tesseract) |
| After saving valid API key | ? Gemini OCR Active |
| After removing API key | ?? Not Configured (Using Tesseract) |
| After app restart with key saved | ? Gemini OCR Active |

**Steps:**
1. For each scenario above, check the status text
2. Verify color is correct (red vs green)

**Expected Result:**
- Status always matches actual state
- Updates immediately after actions
- Persists across app restarts

---

### 9?? Error Handling Test
**Task:** Test various error conditions

**Test Cases:**

#### A) Invalid API Key Format
1. Enter garbage text in API key field: "xyz123"
2. Click Save
3. **Expected:** Warning about invalid format, option to save anyway

#### B) Invalid API Key (Wrong Key)
1. Enter fake but valid-looking key: "AIzaFakeKey123456789012345678901234567"
2. Click Save (bypass format check)
3. Click Test Connection
4. **Expected:** Error message about authentication failure

#### C) Rate Limit Exceeded
1. With valid key, make many rapid scan requests (15+ in 1 minute)
2. **Expected:** Either error message OR automatic fallback to Tesseract

#### D) Network Timeout
1. With valid key, disconnect internet mid-scan
2. **Expected:** Timeout error, automatic fallback to Tesseract

---

### ?? Integration Test - Full Workflow
**Task:** Test complete item submission with Gemini OCR

**Steps:**
1. Start ItemManager with API key configured
2. Go to Submit New Item tab
3. Choose or capture image with product name
4. Click "?? Scan" button
5. Wait for Gemini to extract text
6. Product name appears in Name field
7. Fill in other fields (Category, Value, etc.)
8. Click "Submit Item"
9. Check View Items tab to verify item saved
10. Verify image displays correctly

**Expected Result:**
- Entire workflow completes without errors
- OCR accurately extracts product name
- Item is saved successfully
- Image is visible in grid

---

## ?? Testing Checklist

Print this and check off as you test:

```
[ ] 1. API Key Setup Test
[ ] 2. Connection Test  
[ ] 3. OCR Scan Test - With Gemini
[ ] 4. Fallback Test - Tesseract Backup
[ ] 5. Remove Key Test
[ ] 6. No API Key Test - Tesseract Only
[ ] 7. Security Test - Key Encryption
[ ] 8. UI State Test - Status Updates
[ ] 9. Error Handling Test
    [ ] A) Invalid format
    [ ] B) Wrong key
    [ ] C) Rate limit
    [ ] D) Network timeout
[ ] 10. Integration Test - Full Workflow
```

---

## ?? Bug Report Template

If you find issues during testing, please document:

```
**Test Number:** [e.g., Test 3 - OCR Scan with Gemini]

**Steps Taken:**
1. 
2. 
3. 

**Expected Result:**


**Actual Result:**


**Error Messages:**


**Screenshots:** [if applicable]

**Error Log Location:**
C:\Users\[You]\Pictures\Item manager\error_log.txt

**Error Log Contents:**
[paste relevant errors]

**System Info:**
- Windows Version: 
- .NET Version: 
- Internet Connection: Yes/No
- Tesseract Data Available: Yes/No
```

---

## ?? Success Criteria

### Must Pass:
? All 10 tests complete without crashes
? API key saves and loads correctly
? OCR works with Gemini when configured
? OCR falls back to Tesseract when Gemini fails
? API key is encrypted in storage
? UI status reflects actual state

### Nice to Have:
? OCR accuracy is better with Gemini than Tesseract
? Response time is acceptable (< 5 seconds)
? Error messages are clear and helpful
? No memory leaks during repeated scans

---

## ?? Priority Testing Order

**High Priority (Do First):**
1. Test 1 - API Key Setup
2. Test 2 - Connection Test
3. Test 3 - OCR Scan with Gemini
4. Test 7 - Security/Encryption

**Medium Priority:**
5. Test 4 - Fallback to Tesseract
6. Test 10 - Full Integration

**Low Priority (If Time):**
7. Test 5 - Remove Key
8. Test 6 - Tesseract Only
9. Test 8 - UI States
10. Test 9 - Error Handling

---

## ?? After Testing

### If All Tests Pass:
1. Mark integration as complete ?
2. Update README.md with Gemini instructions
3. Consider documenting any quirks or best practices discovered
4. Optional: Share results or feedback

### If Tests Fail:
1. Document the failure using Bug Report Template
2. Check GEMINI_INTEGRATION_COMPLETE.md for troubleshooting
3. Review error logs
4. Check code in relevant files (listed in plan)

---

## ?? Debug Information Locations

**Application Logs:**
- Path: `C:\Users\[You]\Pictures\Item manager\error_log.txt`
- Contains: Crash logs, exceptions, errors

**Debug Console:**
- In Visual Studio: View ? Output ? Debug
- Look for lines starting with `[OCR]` or `[GeminiOCR]` or `[Gemini]`

**Config File:**
- Path: `%LOCALAPPDATA%\ItemManager\config.json`
- Contains: Encrypted API key, preferences

---

**Ready to test? Start with Test 1! Good luck! ??**

*For questions, see: GEMINI_INTEGRATION_COMPLETE.md or WHERE_TO_PUT_API_KEY.md*
