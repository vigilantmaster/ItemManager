# ?? Quick Reference: Where to Put Your Gemini API Key

## ?? Location in ItemManager App

### Navigation Path:
```
ItemManager ? Tools Tab ? ?? Google Gemini OCR Settings
```

### Visual Guide:
1. Open ItemManager application
2. Click **"Tools"** tab (at the top)
3. Scroll down to find the blue-bordered section titled:
   **"?? Google Gemini OCR Settings"**
4. Look for the password field labeled **"API Key:"**
5. Paste your key there
6. Click **"?? Save API Key"**

---

## ?? Getting Your API Key (3 Minutes)

### Step-by-Step:

1. **Open Browser:**
   - Go to: https://aistudio.google.com/app/apikey

2. **Sign In:**
   - Use your Google account (any Gmail account works)

3. **Create Key:**
   - Click the blue **"Create API Key"** button
   - OR click **"Get API Key"** if you see that instead
   - Select a project (or create new one - it's free)

4. **Copy Key:**
   - Your key appears: `AIzaSy...` (39 characters long)
   - Click the copy icon next to it
   - OR select all text and Ctrl+C

5. **Return to ItemManager:**
   - Paste in the API Key field (Ctrl+V)
   - Click Save

---

## ? Verification

### After Saving, You Should See:
- Status changes to: **"? Gemini OCR Active"** (in green)
- Click **"?? Test Connection"** to verify it works
- Success message: **"? Connection successful!"**

### If Status is Still Red:
- Double-check you copied the entire key
- Make sure there are no extra spaces
- Try clicking Test Connection to see the error
- Generate a new key if needed

---

## ?? Your API Key is Stored Here:

**Encrypted Location:**
```
C:\Users\[YourName]\AppData\Local\ItemManager\config.json
```

**Quick Access:**
- Press `Win + R`
- Type: `%LOCALAPPDATA%\ItemManager`
- Press Enter

**Note:** The key is encrypted - even if someone gets this file, they can't read your key!

---

## ?? Need Help?

### Common Issues:

| Problem | Solution |
|---------|----------|
| Can't find Tools tab | It's at the top of the window, next to "Submit New Item" and "View Items" |
| API key field is empty | That's normal! It's a password field (hidden text) |
| Status stays red after saving | Click "Test Connection" to diagnose the issue |
| "API key format invalid" | Make sure key starts with "AIza" and is ~39 chars |
| Test connection fails | Check internet connection and key validity |

### Remove Key (Switch Back to Tesseract):
1. Go to Tools tab ? Gemini Settings
2. Click **"??? Remove Key"** button
3. Confirms removal
4. Status returns to red (Tesseract only)

---

## ?? Pro Tips

### Free Tier Limits:
- **15 requests per minute** (more than enough for normal use)
- **1,500 requests per day**
- **No credit card required**

### When to Use:
- **Use Gemini:** For best accuracy on product names
- **Use Tesseract:** Automatically used if Gemini is unavailable (no internet, rate limit, etc.)
- **Both Work:** App automatically chooses the best option

### Best Practices:
- ? Keep your API key private (don't share screenshots with it visible)
- ? Test connection after saving to confirm it works
- ? You can regenerate keys anytime at Google AI Studio
- ? If you stop using Gemini, remove the key for security

---

## ?? Screenshot Reference

### Where to Find in UI:
```
???????????????????????????????????????????????
? ItemManager                            [_][?][X] ?
???????????????????????????????????????????????
? [Submit New Item] [View Items] [Tools] [Help]? ? Click "Tools"
???????????????????????????????????????????????
?                                             ?
?  ??? Maintenance & Diagnostic Tools          ?
?                                             ?
?  ?? Backup Your Data                        ?
?  [?? Create Backup ZIP]                     ?
?                                             ?
?  ?????????????????????????????????????????? ?
?  ? ?? Google Gemini OCR Settings          ? ? ? Here!
?  ?                                        ? ?
?  ? Status: ? Gemini OCR Active          ? ?
?  ?                                        ? ?
?  ? API Key:                               ? ?
?  ? [???????????????????]               ? ? ? Paste here
?  ?                                        ? ?
?  ? [?? Save] [?? Test] [??? Remove]      ? ?
?  ?????????????????????????????????????????? ?
?                                             ?
???????????????????????????????????????????????
```

---

## ?? Resources

- **Get API Key:** https://aistudio.google.com/app/apikey
- **Gemini Docs:** https://ai.google.dev/gemini-api/docs
- **Pricing Info:** https://ai.google.dev/pricing
- **Support:** Check GEMINI_INTEGRATION_COMPLETE.md for detailed troubleshooting

---

**That's it! Your setup should take less than 5 minutes.** ??

*For complete documentation, see: GEMINI_INTEGRATION_COMPLETE.md*
