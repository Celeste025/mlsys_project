import subprocess
import re
import csv
from itertools import product

# 直接设置参数列表
models = ["/opt/pretrained_models/Qwen2.5-VL-3B-Instruct-GGUF/Qwen2.5-VL-3B-Instruct-q4_k_m.gguf"]
mmprojs = ["/opt/pretrained_models/Qwen2.5-VL-3B-Instruct-GGUF/Qwen2.5-VL-3B-Instruct-mmproj-f16.gguf"]
images = ["/home/wrj/llama.cpp/test_image/car1.jpg"]
t_values = [20]
repeat = 5
output_csv = "/home/wrj/llama.cpp/benmark_result/qwen2.5VL-q4_k_m.csv"

# 正则匹配时间信息（加上 llama_perf_context_print: 前缀）
regex_patterns = {
    "image_slice": re.compile(r"image slice encoded in (\d+\.?\d*) ms"),
    "image_decode": re.compile(r"image decoded.*in (\d+\.?\d*) ms"),
    "prompt_eval": re.compile(r"llama_perf_context_print:\s*prompt eval time\s*=\s*(\d+\.?\d*) ms / *(\d+) tokens"),
    "eval_time": re.compile(r"llama_perf_context_print:\s*eval time\s*=\s*(\d+\.?\d*) ms / *(\d+) runs")
}

with open(output_csv, "w", newline="") as csvfile:
    fieldnames = ["model", "mmproj", "image", "t", "run",
                  "image_slice_ms", "image_decode_ms",
                  "prompt_eval_ms", "prompt_eval_tokens",
                  "eval_ms", "eval_tokens", "prefill_speed", "decode_speed"]
    writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
    writer.writeheader()

    for model, mmproj, image, t in product(models, mmprojs, images, t_values):
        print(f"=== Model={model}, MMProj={mmproj}, Image={image}, t={t} ===")
        cmd_base = [
            "./build/bin/llama-mtmd-cli",
            "-m", model,
            "--mmproj", mmproj,
            "-p", "Describe the image",
            "--image", image,
            "-t", str(t),
            "--temp", "0"
        ]

        for i in range(1, repeat + 1):
            print(f"--- Run {i} ---")
            result = subprocess.run(cmd_base, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            stdout = result.stdout

            data = {
                "model": model,
                "mmproj": mmproj,
                "image": image,
                "t": t,
                "run": i,
                "image_slice_ms": None,
                "image_decode_ms": None,
                "prompt_eval_ms": None,
                "prompt_eval_tokens": None,
                "eval_ms": None,
                "eval_tokens": None,
                "prefill_speed": None,
                "decode_speed":None
            }

            m = regex_patterns["image_slice"].search(stdout)
            if m: 
                data["image_slice_ms"] = float(m.group(1))

            m = regex_patterns["image_decode"].search(stdout)
            if m: 
                data["image_decode_ms"] = float(m.group(1))

            m = regex_patterns["prompt_eval"].search(stdout)
            if m:
                data["prompt_eval_ms"] = float(m.group(1))
                data["prompt_eval_tokens"] = int(m.group(2))
            else:
                print(f"Warning: prompt_eval not found in run {i}")

            m = regex_patterns["eval_time"].search(stdout)
            if m:
                data["eval_ms"] = float(m.group(1))
                data["eval_tokens"] = int(m.group(2))
            else:
                print(f"Warning: eval_time not found in run {i}")

            data["prefill_speed"] = data["prompt_eval_tokens"] / ((data["prompt_eval_ms"] - data["image_slice_ms"]) / 1000.0)
            data["decode_speed"] = data["eval_tokens"] / (data["eval_ms"] / 1000.0)

            writer.writerow(data)
            print(f"Run {i} data: {data}")

print(f"\nAll runs finished, results saved to {output_csv}")