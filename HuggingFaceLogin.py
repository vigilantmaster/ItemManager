"""
HuggingFace Login Helper
Helps you authenticate with HuggingFace to download Llama models
"""

from huggingface_hub import login, get_token
import sys

print("=" * 60)
print("  HuggingFace Authentication for Llama Models")
print("=" * 60)
print()
print("You need a HuggingFace access token to download Llama models.")
print()
print("To get your token:")
print("1. Go to: https://huggingface.co/settings/tokens")
print("2. Click 'New token' or copy existing token")
print("3. Paste it below")
print()
print("=" * 60)
print()

try:
    # Try to get existing token
    existing_token = get_token()
    if existing_token:
        print("? You're already logged in!")
        print(f"  Token: {existing_token[:10]}...{existing_token[-5:]}")
        print()
        response = input("Use existing token? (Y/n): ").strip().lower()
        if response in ['', 'y', 'yes']:
            print()
            print("? Using existing token. You're all set!")
            print()
            print("You can now run ItemManager and scan images.")
            print("The Llama model will download on first scan (~8GB).")
            sys.exit(0)
    
    # Get new token
    print("Enter your HuggingFace token:")
    print("(Paste and press Enter)")
    print()
    token = input("Token: ").strip()
    
    if not token:
        print()
        print("? No token provided!")
        sys.exit(1)
    
    # Login
    print()
    print("Authenticating...")
    login(token=token, add_to_git_credential=True)
    
    print()
    print("=" * 60)
    print("? SUCCESS! You're logged in to HuggingFace")
    print("=" * 60)
    print()
    print("Next steps:")
    print("1. Run ItemManager")
    print("2. Click 'Scan' and draw green box")
    print("3. First scan will download Llama 11B model (~8GB)")
    print("4. Be patient - download takes 10-20 minutes")
    print("5. After download, scans are fast!")
    print()
    
except KeyboardInterrupt:
    print()
    print("? Cancelled by user")
    sys.exit(1)
except Exception as e:
    print()
    print(f"? Error: {e}")
    print()
    print("Try manual token setup:")
    print("  Set environment variable: HUGGING_FACE_HUB_TOKEN=your_token_here")
    sys.exit(1)
