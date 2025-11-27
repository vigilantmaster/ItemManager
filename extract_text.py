import sys
import os
import torch
from PIL import Image
from transformers import MllamaForConditionalGeneration, AutoProcessor, BitsAndBytesConfig

def print_err(*args, **kwargs):
    """Print to stderr to avoid polluting the output captured by C#."""
    print(*args, file=sys.stderr, **kwargs)

# --- CONFIGURATION ---
# Check environment variable first, then use default
# The C# code can set LLAMA_MODEL_PATH environment variable
MODEL_ID = os.environ.get('LLAMA_MODEL_PATH', r'C:\llama\Llama-3.2-90B-Vision-Instruct')
# If the path exists as a directory, use it directly. Otherwise try as HuggingFace model ID
if os.path.isdir(MODEL_ID):
    print_err(f"Using local model from: {MODEL_ID}")
else:
    print_err(f"Using HuggingFace model ID: {MODEL_ID}")
    # If you downloaded it manually to a folder, set LLAMA_MODEL_PATH environment variable
    # or update the default path above

def main():
    # 1. Check Arguments
    if len(sys.argv) < 2:
        print_err("Error: No image path provided.")
        sys.exit(1)
        
    image_path = sys.argv[1]
    if not os.path.exists(image_path):
        print_err(f"Error: Image not found at {image_path}")
        sys.exit(1)

    # 2. Configure 4-bit Quantization (CRITICAL for 90B)
    # This reduces memory usage from ~180GB to ~60GB
    bnb_config = BitsAndBytesConfig(
        load_in_4bit=True,
        bnb_4bit_quant_type="nf4",
        bnb_4bit_compute_dtype=torch.bfloat16
    )

    try:
        print_err("Loading 90B Model (this will take time)...")
        
        # Load Processor
        processor = AutoProcessor.from_pretrained(MODEL_ID)

        # Load Model with 4-bit config
        model = MllamaForConditionalGeneration.from_pretrained(
            MODEL_ID,
            quantization_config=bnb_config,
            device_map="auto" # Automatically spreads across GPUs or offloads to CPU
        )
        print_err("Model loaded successfully.")

    except Exception as e:
        print_err(f"CRITICAL ERROR loading model: {e}")
        print_err("Ensure you have installed 'bitsandbytes' and have at least 64GB VRAM (or enough CPU RAM).")
        sys.exit(1)

    # 3. Prepare Image and Prompt
    try:
        image = Image.open(image_path).convert("RGB")
        
        # Llama 3.2 Specific Conversation Format
        messages = [
            {"role": "user", "content": [
                {"type": "image"},
                {"type": "text", "text": "Extract all text from this image exactly as it appears. Do not add commentary."}
            ]}
        ]
        
        # Apply the chat template
        input_text = processor.apply_chat_template(messages, add_generation_prompt=True)
        
        # Create inputs
        inputs = processor(
            image,
            input_text,
            return_tensors="pt"
        ).to(model.device)

    except Exception as e:
        print_err(f"Error preparing inputs: {e}")
        sys.exit(1)

    # 4. Generate Output
    print_err("Generating extraction...")
    with torch.no_grad():
        output = model.generate(
            **inputs, 
            max_new_tokens=2048, 
            do_sample=False, # Deterministic (better for OCR)
            temperature=0.0
        )

    # 5. Decode and Print Result
    try:
        # Decode only the new tokens (skipping the prompt)
        generated_text = processor.decode(output[0][inputs["input_ids"].shape[-1]:], skip_special_tokens=True)
        
        # Send ONLY the result to stdout for C# to capture
        print(generated_text.strip())
        
    except Exception as e:
        print_err(f"Error decoding output: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()