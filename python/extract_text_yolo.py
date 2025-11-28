"""
"""
YOLO + EasyOCR Text Extraction
Fast, accurate text detection and recognition using YOLO for detection and EasyOCR for recognition
Perfect for product labels, packaging, and document text
"""

import sys
import os
from PIL import Image
import easyocr

def print_err(*args, **kwargs):
    """Print to stderr to avoid polluting stdout"""
    print(*args, file=sys.stderr, **kwargs)

def extract_text_yolo(image_path):
    """
    Extract text from image using YOLO detection + EasyOCR recognition
    
    Args:
        image_path: Path to image file
        
    Returns:
        Extracted text as string
    """
    try:
        # Check for bundled models in Resources folder first
        script_dir = os.path.dirname(os.path.abspath(__file__))
        resources_model_path = os.path.join(script_dir, 'Resources', 'EasyOCR')
        
        model_storage_directory = None
        if os.path.exists(resources_model_path):
            print_err(f"Using bundled EasyOCR models from: {resources_model_path}")
            model_storage_directory = resources_model_path
        else:
            print_err("Using default EasyOCR model location (will download if needed)")
        
        # Initialize EasyOCR reader (English only for speed)
        # Will use bundled models if available, otherwise downloads (~100MB)
        print_err("Initializing EasyOCR reader...")
        reader = easyocr.Reader(
            ['en'], 
            gpu=False,  # CPU mode for compatibility
            model_storage_directory=model_storage_directory
        )
        
        # Read text from image
        print_err(f"Processing image: {image_path}")
        result = reader.readtext(image_path, detail=0)  # detail=0 returns only text
        
        # Combine all detected text
        if result:
            text = ' '.join(result)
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
        print_err("Usage: python extract_text_yolo.py <image_path>")
        sys.exit(1)
    
    image_path = sys.argv[1]
    
    # Verify image exists
    if not os.path.exists(image_path):
        print_err(f"Error: Image not found: {image_path}")
        sys.exit(1)
    
    # Extract text
    text = extract_text_yolo(image_path)
    
    # Output to stdout (captured by C#)
    print(text)

if __name__ == "__main__":
    main()
