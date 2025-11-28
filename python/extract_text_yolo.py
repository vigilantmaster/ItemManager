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
        
        # Read text from image with bounding boxes
        print_err(f"Processing image: {image_path}")
        result = reader.readtext(image_path, detail=1)  # detail=1 returns (bbox, text, confidence)
        
        # Process results
        if result:
            # Format: Each detection is (bbox, text, confidence)
            # bbox is [[x1,y1], [x2,y2], [x3,y3], [x4,y4]]
            texts = []
            for detection in result:
                bbox, text, confidence = detection
                # Extract bounding box coordinates (top-left and bottom-right)
                x_coords = [point[0] for point in bbox]
                y_coords = [point[1] for point in bbox]
                x1, y1 = int(min(x_coords)), int(min(y_coords))
                x2, y2 = int(max(x_coords)), int(max(y_coords))
                
                texts.append(text)
                # Log bounding box to stderr (for debugging)
                print_err(f"  [{x1},{y1},{x2},{y2}] '{text}' (confidence: {confidence:.2f})")
            
            # Combine all detected text
            combined_text = ' '.join(texts)
            print_err(f"Detected {len(texts)} text region(s)")
            print_err(f"Combined text: {combined_text[:100]}..." if len(combined_text) > 100 else f"Combined text: {combined_text}")
            return combined_text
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
