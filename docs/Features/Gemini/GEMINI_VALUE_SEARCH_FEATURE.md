# Google Gemini Value Search Feature

## Overview
This feature integrates Google Gemini AI to help users automatically find the market value of items they want to add to their inventory.

## Key Features

### 1. Find Value Tab
- New tab between "Submit New Item" and "View Items"
- Shares image state with Submit New Item tab
- Provides Google Gemini-powered value estimation

### 2. Seamless Integration
- Button next to Value field in Submit New Item tab (?? Find Value)
- Automatically transfers image state between tabs
- Preserves webcam, crop, and editing actions

### 3. Intelligent Value Extraction
- Analyzes product images using Gemini Vision API
- Extracts price ranges from responses
- Calculates median value for ranges
- Allows manual value adjustment before transfer

### 4. Follow-up Questions
- Ask additional questions about the item
- Maintains conversation context
- Can reference the image in follow-up questions

### 5. Category Persistence
- Remembers the last used category
- Persists across application restarts
- Works for both dropdown selections and custom entries

## How to Use

### Setup
1. Get a Google Gemini API key from [Google AI Studio](https://aistudio.google.com/app/apikey)
2. The API key will be stored in user settings (first time you use the feature, you'll be prompted)

### Workflow
1. **From Submit New Item Tab:**
   - Capture or select an image of your item
   - Optionally crop the image to focus on the product
   - Click the "?? Find Value" button next to the Value field
   
2. **In Find Value Tab:**
   - The system automatically checks internet connectivity
   - If online and Gemini is configured, click "Search for Value"
   - Gemini analyzes the image and provides:
     - Product identification
     - Market value estimation
     - Explanation of the valuation
   
3. **Review and Adjust:**
   - Check the estimated value in the "Estimated Value" field
   - Modify the value if needed
   - Ask follow-up questions for more information
   
4. **Transfer Back:**
   - Click "? Transfer Value to Submit Tab"
   - Value is copied to the Submit New Item tab
   - Image state is preserved
   - Continue filling out other fields and submit

### Offline Behavior
- If no internet connection is detected, the tab displays a message
- Prompts user to connect to the internet
- All other tab functionality remains available

### Error Handling
- If Gemini API is not configured: Prompts for setup
- If Gemini is unavailable: Displays error message
- If no image is available: Requests user to capture/select image first

## Technical Details

### Image State Sharing
The feature maintains a shared image state between tabs:
- Current displayed image (including crops)
- Original uncropped image
- Crop rectangle coordinates
- Webcam active status
- File path if loaded from file

### Value Extraction Algorithm
1. Searches for dollar amounts ($XX.XX format)
2. Falls back to "XX USD" or "XX dollars" format
3. For multiple values (price ranges):
   - Extracts all numeric values
   - Calculates median or average
   - Returns as decimal with 2 places

### Category Persistence
- Stored in `Properties.Settings.Default.LastCategory`
- Saved automatically when submitting an item
- Loaded on application startup
- Used when resetting form after submission

## Settings Storage

### App.config
```xml
<userSettings>
  <ItemManager.Properties.Settings>
    <setting name="LastCategory" serializeAs="String">
      <value />
    </setting>
    <setting name="GeminiApiKey" serializeAs="String">
      <value />
    </setting>
  </ItemManager.Properties.Settings>
</userSettings>
```

### Properties/Settings.Designer.cs
Auto-generated properties for:
- `LastCategory` - string, user scope
- `GeminiApiKey` - string, user scope

## API Integration

### Endpoint
`https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent`

### Request Format
```json
{
  "contents": [{
    "parts": [
      { "text": "prompt text" },
      {
        "inline_data": {
          "mime_type": "image/png",
          "data": "base64_encoded_image"
        }
      }
    ]
  }]
}
```

### Response Parsing
Extracts text from:
```json
{
  "candidates": [{
    "content": {
      "parts": [{
        "text": "response text"
      }]
    }
  }]
}
```

## Files Modified/Created

### New Files
1. `ItemManager\GeminiHelper.cs` - Gemini API integration
2. `ItemManager\MainWindow.FindValue.cs` - Find Value tab logic

### Modified Files
1. `ItemManager\MainWindow.xaml` - Added Find Value tab UI
2. `ItemManager\MainWindow.xaml.cs` - Added Gemini initialization and category persistence
3. `ItemManager\MainWindow.Actions.cs` - Added SaveLastCategory call
4. `ItemManager\Properties\Settings.Designer.cs` - Added settings properties
5. `ItemManager\App.config` - Added user settings configuration
6. `ItemManager\ItemManager.csproj` - Added Mscc.GenerativeAI package (for dependencies, using direct HTTP now)

## Future Enhancements
- API key management UI in settings dialog
- Value history/tracking
- Multiple AI model support
- Batch value estimation
- Price trend analysis

## Notes
- Requires internet connection for Gemini API calls
- API key is stored locally in user settings
- First run will prompt for API key configuration
- Free tier API has rate limits - check Google's documentation
