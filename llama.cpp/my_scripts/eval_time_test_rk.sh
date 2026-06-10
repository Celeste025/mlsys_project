#!/bin/bash
export LD_LIBRARY_PATH=~/workspace/wjq/libs:$LD_LIBRARY_PATH

# ===================== 参数配置 =====================
# models=("models/Qwen2.5-VL-3B-Instruct-q2_k_s.gguf" "models/Qwen2-VL-2B-Instruct-Q2_K.gguf" "models/Qwen2-VL-2B-Instruct-Q4_K_M.gguf" "models/Qwen2-VL-2B-Instruct-Q8_0.gguf"  )
# mmprojs=("models/Qwen2.5-VL-3B-Instruct-mmproj-f16.gguf" "models/mmproj-Qwen2-VL-2B-Instruct-f16.gguf" "models/mmproj-Qwen2-VL-2B-Instruct-f16.gguf" "models/mmproj-Qwen2-VL-2B-Instruct-f16.gguf"  )
models=("models/Qwen2.5-VL-3B-Instruct-q4_k_m.gguf" )
mmprojs=("models/Qwen2.5-VL-3B-Instruct-mmproj-f16.gguf"  )
images=("models/flower_small.jpg")
t_values=(4 6)
repeat=5
output_csv="my_scripts/mtmd_benchmark_rk3588_2.csv"

TEMP_THRESHOLD=75  # 超过开始冷却
SAFE_TEMP=65       # 冷却目标
CPU_TEMP_FILE="/sys/devices/virtual/thermal/thermal_zone0/temp"

# ===================== 函数定义 =====================
get_cpu_temp() {
    if [ -f "$CPU_TEMP_FILE" ]; then
        temp_raw=$(cat "$CPU_TEMP_FILE" 2>/dev/null)
        if [ -n "$temp_raw" ]; then
            echo $((temp_raw / 1000))
            return
        fi
    fi
    echo "N/A"
}

wait_for_cooldown() {
    local waited=0
    local MAX_WAIT=60
    while true; do
        cpu_temp=$(get_cpu_temp)
        if [ "$cpu_temp" = "N/A" ]; then
            echo "Cannot read CPU temperature, proceeding..."
            break
        fi
        if [ "$cpu_temp" -le "$SAFE_TEMP" ]; then
            break
        fi
        echo "CPU still hot ($cpu_temp°C), waiting 5s..."
        sleep 5
        waited=$((waited + 5))
        if [ $waited -ge $MAX_WAIT ]; then
            echo "Max cooldown wait reached ($MAX_WAIT s), proceeding anyway..."
            break
        fi
    done
}

# ===================== 初始化 CSV =====================
mkdir -p "$(dirname "$output_csv")"
echo "model,mmproj,image,t,run,image_slice_ms,image_decode_ms,prompt_eval_ms,prompt_eval_tokens,eval_ms,eval_tokens,cpu_temp_after_run" > "$output_csv"

# ===================== 循环运行 =====================
for idx in "${!models[@]}"; do
    model="${models[$idx]}"
    mmproj="${mmprojs[$idx]}"

    for image in "${images[@]}"; do
        for t in "${t_values[@]}"; do
            echo "=== Model=$model, MMProj=$mmproj, Image=$image, t=$t ==="

            for i in $(seq 1 $repeat); do
                echo "--- Run $i ---"

                # 执行命令并捕获输出
                stdout=$(./bin/llama-mtmd-cli \
                    -m "$model" \
                    --mmproj "$mmproj" \
                    -p "Describe the image" \
                    --image "$image" \
                    -t "$t" \
                    -n 128 \
                    --temp 0 2>&1)
                cmd_exit=$?

                # 检查程序是否报错
                if [ $cmd_exit -ne 0 ]; then
                    echo "ERROR: llama-mtmd-cli exited with code $cmd_exit"
                    echo "STDOUT:"
                    echo "$stdout"
                fi

                # 提取性能字段（宽松正则）
                image_slice_ms=$(echo "$stdout" | grep -oE "image slice encoded in [0-9.]+ ms" | sed -E 's/.*in ([0-9.]+) ms/\1/' | head -n1)
                image_decode_ms=$(echo "$stdout" | grep -oE "image decoded.*in [0-9.]+ ms" | sed -E 's/.*in ([0-9.]+) ms/\1/' | head -n1)
                prompt_line=$(echo "$stdout" | grep -oE "prompt eval time *= *[0-9.]+ ms */ *[0-9]+ tokens" | head -n1)
                eval_line=$(echo "$stdout" | grep -oE "eval time *= *[0-9.]+ ms */ *[0-9]+ runs" | head -n1)

                # 提示未捕获字段
                if [ -z "$image_slice_ms" ]; then
                    echo "WARNING: image_slice_ms not captured!"
                fi
                if [ -z "$image_decode_ms" ]; then
                    echo "WARNING: image_decode_ms not captured!"
                fi
                if [ -z "$prompt_line" ]; then
                    echo "WARNING: prompt_eval info not captured!"
                fi
                if [ -z "$eval_line" ]; then
                    echo "WARNING: eval info not captured!"
                fi

                # 解析 prompt_eval
                if [ -n "$prompt_line" ]; then
                    prompt_eval_ms=$(echo "$prompt_line" | sed -E 's/.*= *([0-9.]+) ms.*/\1/')
                    prompt_eval_tokens=$(echo "$prompt_line" | sed -E 's/.* ([0-9]+) tokens/\1/')
                else
                    prompt_eval_ms=""
                    prompt_eval_tokens=""
                fi

                # 解析 eval_time
                if [ -n "$eval_line" ]; then
                    eval_ms=$(echo "$eval_line" | sed -E 's/.*= *([0-9.]+) ms.*/\1/')
                    eval_tokens=$(echo "$eval_line" | sed -E 's/.* ([0-9]+) runs/\1/')
                else
                    eval_ms=""
                    eval_tokens=""
                fi

                # ===================== CPU 温度 & 冷却 =====================
                cpu_temp=$(get_cpu_temp)
                echo "CPU temperature after run $i: ${cpu_temp}°C"

                if [ "$cpu_temp" != "N/A" ] && [ "$cpu_temp" -ge "$TEMP_THRESHOLD" ]; then
                    echo "CPU is hot (>=${TEMP_THRESHOLD}°C), waiting to cool down..."
                    wait_for_cooldown
                else
                    sleep 5
                fi

                # 写入 CSV
                echo "$model,$mmproj,$image,$t,$i,$image_slice_ms,$image_decode_ms,$prompt_eval_ms,$prompt_eval_tokens,$eval_ms,$eval_tokens,$cpu_temp" >> "$output_csv"
            done
        done
    done
done

echo "All runs finished, results saved to $output_csv"


