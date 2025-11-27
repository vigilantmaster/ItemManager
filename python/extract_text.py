import sys
import sys
import os
import torch
from PIL import Image
from transformers import MllamaForConditionalGeneration, AutoProcessor, BitsAndBytesConfig

def print_err(*args, **kwargs):
    """Print to stderr to avoid polluting the output captured by C#."""
    print(*args, file=sys.stderr, **kwargs)

# --- CONFIGURATION ---
# Using smaller 11B model - perfect for laptops with 16GB RAM
# The 90B model requires 64GB+ RAM even with quantization

# Check for local model first (for offline use)
LOCAL_MODEL_PATH = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'ItemManager', 'Resources', 'LlamaModel')
if os.path.exists(LOCAL_MODEL_PATH) and os.path.isdir(LOCAL_MODEL_PATH):
    # Check if model files exist
    config_file = os.path.join(LOCAL_MODEL_PATH, 'config.json')
    if os.path.exists(config_file):
        MODEL_ID = LOCAL_MODEL_PATH
        print_err(f"Using local model from: {MODEL_ID}")
        print_err("(Offline mode - no internet required)")
    else:
        # Local path exists but no model files - use HuggingFace
        MODEL_ID = os.environ.get('LLAMA_MODEL_PATH', 'meta-llama/Llama-3.2-11B-Vision-Instruct')
else:
    # No local model - use HuggingFace or environment variable
    MODEL_ID = os.environ.get('LLAMA_MODEL_PATH', 'meta-llama/Llama-3.2-11B-Vision-Instruct')

# If the path exists as a directory, use it directly. Otherwise download from HuggingFace
if os.path.isdir(MODEL_ID):
    print_err(f"Using local model from: {MODEL_ID}")
else:
    print_err(f"Using HuggingFace model: {MODEL_ID}")
    print_err("First run will download model (~8GB, may take 10-20 minutes)")
    print_err("Note: You may need to accept the Llama license at:")
    print_err(f"https://huggingface.co/{MODEL_ID}")
    # Model will be cached in: C:\Users\{user}\.cache\huggingface\hub\

def main():
    # 1. Check Arguments
    if len(sys.argv) < 2:
        print_err("Error: No image path provided.")
        sys.exit(1)
        
    image_path = sys.argv[1]
    if not os.path.exists(image_path):
        print_err(f"Error: Image not found at {image_path}")
        sys.exit(1)

    # 2. Configure 4-bit Quantization (optimized for 16GB laptop)
    # 11B model: ~8-12GB RAM usage with 4-bit quantization
    bnb_config = BitsAndBytesConfig(
        load_in_4bit=True,
        bnb_4bit_quant_type="nf4",
        bnb_4bit_compute_dtype=torch.bfloat16,
        bnb_4bit_use_double_quant=True  # Extra compression for laptops
    )

    try:
        print_err("Loading 11B Vision Model (optimized for laptops)...")
        print_err("First run will download ~8GB model (cached for future use)")
        
        # Load Processor
        processor = AutoProcessor.from_pretrained(MODEL_ID)

        # Load Model with 4-bit config
        model = MllamaForConditionalGeneration.from_pretrained(
            MODEL_ID,
            quantization_config=bnb_config,
            device_map="auto",  # Automatically uses CPU RAM
            low_cpu_mem_usage=True  # Optimize for 16GB systems
        )
        print_err("Model loaded successfully!")

    except Exception as e:
        print_err(f"ERROR loading model: {e}")
        print_err("This model requires ~12GB RAM. Close other apps and try again.")
        print_err("Or use the 3B model by setting: LLAMA_MODEL_PATH=meta-llama/Llama-3.2-3B-Vision-Instruct")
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