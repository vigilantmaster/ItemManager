import os
from transformers import AutoProcessor, MllamaForConditionalGeneration
import torch

model_name = 'meta-llama/Llama-3.2-11B-Vision-Instruct'
save_path = r'C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager\Resources\LlamaModel'

print(f'Downloading model: {model_name}')
print(f'Saving to: {save_path}')
print('')

try:
    # Download processor
    print('Downloading processor...')
    processor = AutoProcessor.from_pretrained(model_name)
    processor.save_pretrained(save_path)
    print('? Processor downloaded')
    
    # Download model (this takes time)
    print('')
    print('Downloading model (this will take 10-20 minutes)...')
    print('Progress may appear frozen - this is normal for large models')
    print('')
    
    model = MllamaForConditionalGeneration.from_pretrained(
        model_name,
        torch_dtype=torch.bfloat16,
        device_map='cpu'
    )
    model.save_pretrained(save_path)
    print('')
    print('? Model downloaded successfully!')
    
    # Check size
    import os
    total_size = 0
    for dirpath, dirnames, filenames in os.walk(save_path):
        for f in filenames:
            fp = os.path.join(dirpath, f)
            total_size += os.path.getsize(fp)
    
    size_gb = total_size / (1024**3)
    print(f'? Total size: {size_gb:.2f} GB')
    print('')
    print('SUCCESS!')
    
except Exception as e:
    print(f'ERROR: {e}')
    exit(1)
