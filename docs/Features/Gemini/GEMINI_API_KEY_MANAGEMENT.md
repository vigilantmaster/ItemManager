# Gemini API Key Management Guide

## Overview
This document explains how the Gemini API key is managed in the ItemManager application and provides guidance for different deployment scenarios.

---

## ?? Current Implementation (Recommended)

### How It Works
The application uses **per-user storage** for the Gemini API key:
- API key is stored in **User Settings** (`App.config`)
- Each user must configure their own API key
- Key is stored at: `%LOCALAPPDATA%\<Company>\<AppName>\<Version>\user.config`

### Advantages
? **Secure**: No hard-coded keys in the application
? **Compliant**: Follows Google's API terms of service
? **Flexible**: Each user can use their own quota
? **Safe**: Key is not exposed in source code or compiled binary
? **Multi-user**: Works correctly on shared computers

### User Experience
1. **First-time use**: User clicks "?? Find Value" button
2. **Setup dialog appears**: Guides user to get their API key
3. **Key is tested**: Optional validation before saving
4. **Key is saved**: Stored locally for future use

---

## ?? Alternative Approaches (Not Recommended)

### ? Option 1: Hard-Code in Application
**DON'T DO THIS!**

```csharp
// ? NEVER DO THIS!
private const string GEMINI_API_KEY = "AIzaSyC..."; // Bad!
```

**Why not:**
- Security risk: Anyone can decompile and extract the key
- Git exposure: Key would be in your repository
- TOS violation: Violates Google's terms of service
- Quota issues: All users share your personal quota
- No revocation: Can't revoke key without rebuilding app

---

### ?? Option 2: Include in Installer (Limited Use Cases)

**Only for specific enterprise scenarios:**

If you're deploying to a controlled environment where:
- You control all installations
- Users don't have internet access to get their own keys
- You have a shared enterprise API key with high quota

**Implementation:**

#### A. Create a configuration file template
```xml
<!-- GeminiConfig.template.xml -->
<GeminiConfiguration>
    <ApiKey></ApiKey>
    <ConfiguredBy></ConfiguredBy>
    <ConfiguredDate></ConfiguredDate>
</GeminiConfiguration>
```

#### B. Installer script (Inno Setup example)
```pascal
[Files]
Source: "GeminiConfig.template.xml"; DestDir: "{userappdata}\ItemManager"; Flags: onlyifdoesntexist

[Code]
procedure InitializeWizard;
begin
  // Add custom page to ask for API key during installation
  // Store it in the config file after installation
end;
```

#### C. Application reads from config
```csharp
private static string LoadInstallerProvidedKey()
{
    string configPath = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
        "ItemManager",
        "GeminiConfig.xml"
    );
    
    if (File.Exists(configPath))
    {
        var doc = XDocument.Load(configPath);
        return doc.Root?.Element("ApiKey")?.Value ?? string.Empty;
    }
    
    return string.Empty;
}
```

**Disadvantages:**
- Still exposes key in a file
- Requires custom installer logic
- Complex to maintain
- Users might share the file/key

---

### ?? Option 3: Environment Variable

**For enterprise deployments with centralized management:**

```csharp
private static string LoadFromEnvironment()
{
    return Environment.GetEnvironmentVariable("ITEMMANAGER_GEMINI_KEY") 
           ?? string.Empty;
}
```

**Set via:**
- Group Policy (Windows)
- Login scripts
- System-wide environment variables

**Advantages:**
- Centralized management
- Can be deployed via policy
- Not in source code

**Disadvantages:**
- Visible to all processes
- Requires admin rights to set system-wide
- Still exposed on the machine

---

### ? Option 4: Backend API Proxy (Best for Enterprise)

**For large-scale deployments:**

```
User -> ItemManager App -> Your Backend API -> Google Gemini
```

**How it works:**
1. Create your own backend service
2. Backend holds the Gemini API key
3. App communicates with your backend (with authentication)
4. Backend forwards requests to Gemini

**Implementation outline:**

```csharp
// In your backend service (ASP.NET Core)
[Authorize]
[ApiController]
[Route("api/gemini")]
public class GeminiProxyController : ControllerBase
{
    private readonly string _geminiKey; // From secure config
    
    [HttpPost("search-value")]
    public async Task<IActionResult> SearchValue([FromBody] ImageRequest request)
    {
        // Validate user
        // Apply rate limiting per user
        // Forward to Gemini API
        // Return result
    }
}

// In ItemManager app
public class GeminiProxyClient
{
    private async Task<string> SearchValue(byte[] imageData)
    {
        var response = await _httpClient.PostAsync(
            "https://yourdomain.com/api/gemini/search-value",
            new ByteArrayContent(imageData)
        );
        return await response.Content.ReadAsStringAsync();
    }
}
```

**Advantages:**
? No key exposure to users
? Centralized rate limiting
? Usage analytics
? Easy to revoke/rotate keys
? Can add caching

**Disadvantages:**
- Requires backend infrastructure
- Additional complexity
- Ongoing hosting costs

---

## ?? Recommended Approach by Scenario

### Personal/Small Business Use
**Use current implementation** (user-provided keys)
- Simple, secure, compliant
- Each user gets their own free tier

### Enterprise (< 50 users)
**Use environment variables or installer-provided key**
- Purchase enterprise API quota
- Deploy key via Group Policy
- Monitor usage centrally

### Enterprise (> 50 users) or SaaS
**Use backend API proxy**
- Build your own API service
- Implement authentication
- Add rate limiting and analytics

---

## ?? Implementation in Current App

### Check if Key Exists
```csharp
bool hasKey = !string.IsNullOrWhiteSpace(
    Properties.Settings.Default.GeminiApiKey
);
```

### Prompt for Key
```csharp
if (!hasKey)
{
    var setupDialog = new GeminiSetupDialog { Owner = this };
    setupDialog.ShowDialog();
}
```

### Store Key
```csharp
Properties.Settings.Default.GeminiApiKey = apiKey;
Properties.Settings.Default.Save();
```

### Retrieve Key
```csharp
string apiKey = Properties.Settings.Default.GeminiApiKey ?? string.Empty;
var geminiHelper = new GeminiHelper(apiKey);
```

---

## ?? Setup Dialog Features

The new `GeminiSetupDialog` provides:

1. **Instructions**: Step-by-step guide with link to Google AI Studio
2. **Key Entry**: Password-protected text box
3. **Test Connection**: Validates key before saving
4. **Skip Option**: Users can configure later
5. **Visual Feedback**: Clear success/error messages

---

## ?? Deployment Checklist

### Before Building Installer
- [ ] Verify no hard-coded API keys in code
- [ ] Test with empty settings (first-run experience)
- [ ] Test with invalid API key
- [ ] Test with valid API key
- [ ] Verify setup dialog appears on first use

### For Users
- [ ] Include setup guide in README
- [ ] Document where to get API key
- [ ] Explain free tier limits
- [ ] Provide support contact for issues

### For Enterprise
- [ ] Decide on key distribution method
- [ ] Document security procedures
- [ ] Set up usage monitoring
- [ ] Plan for key rotation

---

## ?? User Documentation

Include this in your user guide:

```
Setting Up Gemini API Key
=========================

1. Open ItemManager
2. Go to Submit New Item tab
3. Capture or select an image
4. Click "?? Find Value" button
5. Click "?? Open Google AI Studio" in the setup dialog
6. Sign in to your Google account
7. Click "Create API Key"
8. Copy the generated key
9. Paste it into ItemManager
10. Click "Test Connection" (optional)
11. Click "Save and Continue"

The API key is stored securely on your computer and is only used 
to communicate with Google's Gemini API for value estimation.

Free Tier Limits:
- 60 requests per minute
- 1,500 requests per day
- Learn more: https://ai.google.dev/pricing
```

---

## ?? Security Best Practices

### Do:
? Store keys in user settings
? Use HTTPS for all API calls
? Validate key format before saving
? Provide clear error messages
? Allow users to update/remove keys

### Don't:
? Hard-code keys in source code
? Commit keys to version control
? Share keys between users
? Store keys in plain text files in program directory
? Log API keys in error logs

---

## ??? Troubleshooting

### "API key not working"
1. Check internet connection
2. Verify key was copied completely
3. Ensure Gemini API is enabled in Google Cloud
4. Check for leading/trailing spaces

### "Quota exceeded"
- User has exceeded free tier limits
- Wait for quota reset or upgrade to paid tier

### "Invalid API key"
- Key was revoked in Google Cloud Console
- User needs to generate new key

---

## ?? Support

For issues with:
- **API key setup**: Check documentation at https://ai.google.dev/
- **Application issues**: Contact ItemManager support
- **Billing/quota**: Contact Google Cloud support

---

## Summary

The current implementation (user-provided API keys) is:
- ? **Secure**
- ? **Compliant with Google TOS**
- ? **Simple to implement**
- ? **Scalable for most use cases**

For enterprise scenarios requiring shared keys, consider:
- Backend API proxy (best)
- Environment variables (acceptable)
- Installer-provided keys (last resort)

**Never hard-code API keys in your application!**
