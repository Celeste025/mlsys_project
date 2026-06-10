# scp -P 22222 -r build/bin    root@10.129.165.201:~/workspace/wjq/
# file="local_model/Qwen2.5-VL-3B-Instruct-q4_k_m.gguf"
# scp -P 22222 "$file" root@10.129.165.201:~/workspace/wjq/models

# file="local_model/flower_small.jpg"
# scp -P 22222 "$file" root@10.129.165.201:~/workspace/wjq/models


# file="my_scripts/eval_time_test_rk.sh"
# scp -P 22222 "$file" root@10.129.165.201:~/workspace/wjq/
# scp -P 22222 root@10.129.165.201:~/workspace/wjq/my_scripts/mtmd_benchmark_rk3588.csv ./my_scripts
scp -P 22222 root@10.129.165.201:~/workspace/wjq/my_scripts/mtmd_benchmark_rk3588_2.csv ./my_scripts