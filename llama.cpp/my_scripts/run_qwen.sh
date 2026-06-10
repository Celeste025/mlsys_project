# ./build_new/bin/llama-mtmd-cli -m local_model/Qwen2-VL-2B-Instruct-Q4_K_M.gguf  --mmproj local_model/mmproj-Qwen2-VL-2B-Instruct-f16.gguf -p "Describe this image" \
#     --image "local_model/flower_small.jpg" \
#     -t 15\
#     -n 512

./build_debug/bin/llama-mtmd-cli -m local_model/Qwen2-VL-2B-Instruct-Q4_K_M.gguf  --mmproj local_model/mmproj-Qwen2-VL-2B-Instruct-Q8_0.gguf -p "Describe this image" \
    --image "local_model/flower_small.jpg" \
    -t 15\
    -n 512

# ./build_new/bin/llama-mtmd-cli -m local_model/Qwen2-VL-2B-Instruct-Q4_K_M.gguf  --mmproj local_model/mmproj-Qwen2-VL-2B-Instruct-Q4_K_M.gguf -p "Describe this image" \
#     --image "local_model/flower_small.jpg" \
#     -t 15\
#     -n 512
    
# ./build_new/bin/llama-mtmd-cli -m local_model/Qwen2-VL-2B-Instruct-Q4_K_M.gguf  --mmproj local_model/mmproj-Qwen2-VL-2B-Instruct-f16.gguf -p "Describe this image" \
#     --image "local_model/flower_small.jpg" \
#     -t 20\
#     -n 512
# ./build/bin/llama-mtmd-cli -m /root/models/Qwen2-VL-2B-Instruct-Q4_K_M.gguf  --mmproj /root/models/mmproj-Qwen2-VL-2B-Instruct-Q8_0.gguf -p "Describe this image" \
#     --image "/root/models/flower_small.jpg" \
#     -t 4\
#     -n 512
# ./build_new/bin/llama-mtmd-cli -m local_model/Qwen2-VL-2B-Instruct-Q8_0.gguf  --mmproj local_model/mmproj-Qwen2-VL-2B-Instruct-f16.gguf -p "Describe this image" \
#     --image "local_model/flower_small.jpg" \
#     -t 20\
#     -n 512   

# ../llama.cpp_wrj/build/bin/llama-mtmd-cli -m local_model/Qwen2.5-VL-3B-Instruct-q2_k_s.gguf  --mmproj local_model/Qwen2.5-VL-3B-Instruct-mmproj-f16.gguf -p "Describe this image" \
#     --image "local_model/flower_small.jpg" \
#     -t 20\
#     --temp 0 \
#     -n 128

# ../llama.cpp_wrj/build/bin/llama-mtmd-cli -m local_model/Qwen2.5-VL-3B-Instruct-q4_k_m.gguf  --mmproj local_model/Qwen2.5-VL-3B-Instruct-mmproj-f16.gguf -p "Describe this image" \
#     --image "local_model/flower_small.jpg" \
#     -t 20\
#     --temp 0 \
#     -n 128

# ./build/bin/llama-mtmd-cli -m local_model/Qwen2.5-VL-3B-Instruct-q2_k_s.gguf  --mmproj local_model/Qwen2.5-VL-3B-Instruct-mmproj-f16.gguf -p "Describe this image" \
#     --image "local_model/flower_small.jpg" \
#     -t 20\
#     --temp 0 \
#     -n 128

# ./build/bin/llama-mtmd-cli -m local_model/Qwen2.5-VL-3B-Instruct-q4_k_m.gguf  --mmproj local_model/Qwen2.5-VL-3B-Instruct-mmproj-f16.gguf -p "Describe this image" \
#     --image "local_model/flower_small.jpg" \
#     -t 20\
#     --temp 0 \
#     -n 128
# ./build/bin/llama-mtmd-cli -m "/opt/pretrained_models/Qwen2.5-VL-3B-Instruct-GGUF/Qwen2.5-VL-3B-Instruct-q2_k_s.gguf" \
# --mmproj "/opt/pretrained_models/Qwen2.5-VL-3B-Instruct-GGUF/Qwen2.5-VL-3B-Instruct-mmproj-f16.gguf" \
# -p "Describe the image." --image "local_model/flower_small.jpg" -t 20 --temp 0