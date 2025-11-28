"""
Tesseract OCR Text Extraction
Simple, fast, offline OCR using Tesseract
No dependencies, works offline
"""

import sys
import os
from PIL import Image
import pytesseract

def print_err(*args, **kwargs):
    """Print to stderr to avoid polluting stdout"""
    print(*args, file=sys.stderr, **kwargs)

def extract_text_tesseract(image_path):
    """
    Extract text from image using Tesseract OCR
    
    Args:
        image_path: Path to image file
        
    Returns:
        Extracted text as string
    """
    try:
        # Open image
        img = Image.open(image_path)
        
        # Extract text using Tesseract
        print_err(f"Processing image with Tesseract: {image_path}")
        text = pytesseract.image_to_string(img)
        
        # Clean up whitespace
        text = text.strip()
        
        if text:
            print_err(f"Detected text: {text[:100]}..." if len(text) > 100 else f"Detected text: {text}")
            return text
        else:
            print_err("No text detected in image")
            return ""
            
    except Exception as e:
        print_err(f"Error during text extraction: {e}")
        return f"[ERROR: {str(e)}]"

def main():
    # Check arguments
    if len(sys.argv) < 2:
        print_err("Error: No image path provided")
        print_err("Usage: python extract_text_tesseract.py <image_path>")
        sys.exit(1)
    
    image_path = sys.argv[1]
    
    # Verify image exists
    if not os.path.exists(image_path):
        print_err(f"Error: Image not found: {image_path}")
        sys.exit(1)
    
    # Extract text
    text = extract_text_tesseract(image_path)
    
    # Output to stdout (captured by C#)
    print(text)

if __name__ == "__main__":
    main()
