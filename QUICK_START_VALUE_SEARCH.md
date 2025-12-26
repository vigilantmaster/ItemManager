# Quick Start Guide: Google Gemini Value Search

## Getting Started

### 1. Get Your Gemini API Key
1. Visit [Google AI Studio](https://aistudio.google.com/app/apikey)
2. Sign in with your Google account
3. Click "Create API Key"
4. Copy the API key (you'll need it in step 3)

### 2. Launch the Application
- Start ItemManager
- The application will load with the familiar interface

### 3. Configure Gemini (First Time Only)
When you first try to use the value search feature:
1. You'll be prompted to enter your Gemini API key
2. Paste the API key you copied in step 1
3. The key will be stored securely in your user settings

## Using the Value Search Feature

### Quick Method (From Submit New Item Tab)
1. **Capture or load an image** of your item
   - Use "Start Webcam" and "Take Picture", OR
   - Click "Choose Image File"
   
2. **Optionally crop** the image to focus on the product
   - Click "Enable Crop Mode"
   - Draw a rectangle around the item
   - Click "?? Crop"

3. **Click the "?? Find Value" button** next to the Value field
   - The app will switch to the Find Value tab
   - If you're online, it will start the search automatically

4. **Review the results**
   - Gemini will identify the product
   - Provide an estimated market value
   - Explain the valuation

5. **Transfer the value** back
   - Modify the value if needed
   - Click "? Transfer Value to Submit Tab"
   - Continue filling out other fields
   - Click "Submit Item"

### Manual Method (From Find Value Tab)
1. Go to the "Find Value" tab
2. Make sure you have an image loaded in Submit New Item tab first
3. Click "Search for Value"
4. Follow steps 4-5 above

## Advanced Features

### Follow-up Questions
After getting a value estimation:
1. Type your question in the "Ask Follow-up Question" field
   - Examples: "Is this a rare item?"
   - "What year was this made?"
   - "What condition affects the value?"
2. Click "Ask Question"
3. The response will be appended to the search results

### Manual Value Adjustment
- The "Estimated Value" field is editable
- You can modify the AI's suggestion before transferring
- Useful when you have additional information or local market knowledge

### Category Persistence
The app now remembers your last used category:
- When you submit an item with a category
- That category will be pre-filled next time
- Works with both dropdown selections and custom entries
- Persists across application restarts

## Troubleshooting

### "No internet connection detected"
- Check your internet connection
- Try opening a web browser to verify connectivity
- The app will re-check when you return to the tab

### "Gemini is not configured"
- You need to set up your API key
- Go through the configuration steps again
- Check that you copied the entire API key

### "Gemini is not available"
- The Google Gemini service might be temporarily down
- Check [Google Cloud Status](https://status.cloud.google.com/)
- Try again in a few minutes

### "No image available"
- Make sure you've captured or selected an image first
- The image must be visible in the Submit New Item tab
- Try taking a new picture or selecting a different file

## Tips for Best Results

### Image Quality
- Use clear, well-lit photos
- Fill the frame with the item
- Avoid cluttered backgrounds
- Multiple angles can help with identification

### Cropping
- Crop out irrelevant parts of the image
- Focus on brand names, model numbers, or distinctive features
- This helps Gemini focus on the important details

### Value Interpretation
- Gemini provides estimates based on general market data
- Local market conditions may vary
- Use the value as a starting point
- Adjust based on condition, rarity, and local demand

### Follow-up Questions
- Be specific in your questions
- Ask about aspects that affect value
- Request comparisons with similar items
- Inquire about authentication marks or features

## API Usage and Limits

### Free Tier
- Google Gemini offers a free tier with limits
- Check current limits at [Google AI Studio](https://aistudio.google.com/)
- Rate limits may apply

### Paid Tier
- For heavy usage, consider Google Cloud billing
- See [Google Cloud Pricing](https://cloud.google.com/vertex-ai/generative-ai/pricing)

## Privacy and Security

### API Key Storage
- Your API key is stored locally on your computer
- Located in your user settings (not in the application folder)
- Never shared or transmitted except to Google's servers

### Image Data
- Images are sent to Google's Gemini API for analysis
- Google's privacy policy applies
- No images are permanently stored by this application

## Support

### Issues or Questions
- Check the main documentation
- Review error messages carefully
- Ensure your API key is valid and hasn't expired

### Feature Requests
- This is a new feature - feedback welcome!
- Suggest improvements via the project repository

## Summary

The Google Gemini Value Search feature makes it easy to:
? Quickly estimate item values using AI
? Get detailed product information
? Ask follow-up questions for more context
? Maintain consistent categories across sessions
? Streamline the inventory submission process

Enjoy using your new AI-powered value estimation tool!
