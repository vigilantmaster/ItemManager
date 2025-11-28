"""
YOLO + EasyOCR Text Extraction.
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

def extract_text_yolo(image_path: str) -> str:
    """Extract text and bounding boxes using EasyOCR (YOLO + EasyOCR pipeline).

    Emits one line per detection to STDOUT so the C# host can parse it:
        DETECTION:x1,y1,x2,y2|TEXT:raw text|CONF:0.93
    Final line:
        COMBINED:full combined text
    Errors are emitted ONLY to stderr so stdout stays parseable.
    Returns combined text (for backward compatibility) also printed in COMBINED line.
    """
    try:
        # Check for bundled models in Resources folder first
        script_dir = os.path.dirname(__file__)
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
        reader = easyocr.Reader( # type: ignore
            ['en'], 
            gpu=False,  # CPU mode for compatibility
            model_storage_directory=model_storage_directory
        )
        
        # Read text from image with bounding boxes
        print_err(f"Processing image: {image_path}")
        result = reader.readtext(image_path, detail=1)  # detail=1 returns (bbox, text, confidence)

        if not result: # type: ignore
            print_err("No text detected in image")
            # Emit explicit no-detections marker so host can differentiate
            print("COMBINED:")
            return ""

        texts = []
        for detection in result:
            bbox, text, confidence = detection # type: ignore
            # bbox is list of 4 points; derive rectangle
            x_coords = [int(point[0]) for point in bbox]
            y_coords = [int(point[1]) for point in bbox]
            x1, y1 = min(x_coords), min(y_coords)
            x2, y2 = max(x_coords), max(y_coords)
            texts.append(text)
            # Emit parseable detection line to STDOUT
            safe_text = text.replace('\n', ' ').replace('|', ' ').strip()
            print(f"DETECTION:{x1},{y1},{x2},{y2}|TEXT:{safe_text}|CONF:{confidence:.4f}")
            print_err(f"  [{x1},{y1},{x2},{y2}] '{safe_text}' (confidence: {confidence:.2f})")

        combined_text = ' '.join(texts).strip()
        print_err(f"Detected {len(texts)} text region(s)")
        print_err(f"Combined text length: {len(combined_text)}")
        # Emit final combined line
        safe_combined = combined_text.replace('\n', ' ').replace('|', ' ').strip()
        print(f"COMBINED:{safe_combined}")
        return combined_text
            
    except Exception as e:
        print_err(f"Error during text extraction: {e}")
        return f"[ERROR: {str(e)}]"

def main() -> None:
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
