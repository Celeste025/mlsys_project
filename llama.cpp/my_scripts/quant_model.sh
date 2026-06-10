# ./build/bin/llama-quantize local_model/Qwen2-VL-2B-Instruct-f16.gguf local_model/my_qwen2-vl-2b-instruct-q2_k_s.gguf  Q2_K_S
./build/bin/llama-quantize --imatrix Qwen2-VL-2B-Instruct.imatrix  local_model/Qwen2-VL-2B-Instruct-f16.gguf local_model/my_qwen2-vl-2b-instruct-q2_k_s.gguf  Q2_K_S
# ./build/bin/llama-quantize \
#     --tensor-type "blk.0.*=Q4_K" \
#     --tensor-type "blk.1.*=Q5_K" \
#     --tensor-type "blk.2.*=Q8_0" \
#     local_model/Qwen2-VL-2B-Instruct-f16.gguf \
#     local_model/my_qwen2-vl-2b-mix.gguf \
#     Q2_K