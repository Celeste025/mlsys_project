scp -i ~/.ssh/id_ed25519_rk3588 \
    /data/home/jinqiwen/workspace/mlsys/llama.cpp/local_model/llama-2-7b.Q8_0.gguf \
    root@162.105.19.222:/root/workspace/models/


# scp -i ~/.ssh/id_ed25519_rk3588 -P 22222 \
#     /data/home/jinqiwen/workspace/mlsys/llama.cpp/local_model/Qwen2-VL-2B-Instruct-Q2_K.gguf \
#     root@10.129.165.201:/root/models/
# scp -i ~/.ssh/id_ed25519_rk3588 -P 22222 \
#     /data/home/jinqiwen/workspace/mlsys/llama.cpp/local_model/Qwen2-VL-2B-Instruct-Q4_K_M.gguf \
#     root@10.129.165.201:/root/models/
# scp -i ~/.ssh/id_ed25519_rk3588 -P 22222 \
#     /data/home/jinqiwen/workspace/mlsys/llama.cpp/local_model/Qwen2-VL-2B-Instruct-Q8_0.gguf \
#     root@10.129.165.201:/root/models/
# scp -i ~/.ssh/id_ed25519_rk3588 -P 2222 \
#     /data/home/jinqiwen/workspace/mlsys/llama.cpp/local_model/mmproj-Qwen2-VL-2B-Instruct-Q4_0.gguf \
#     root@10.129.165.201:/root/workspace/models/

# scp -r -i ~/.ssh/id_ed25519_rk3588 -P 11111 \
#     /data/home/jinqiwen/workspace/mlsys/T-MAC \
#     root@10.129.165.201:/root/workspace/wjq/T-MAC