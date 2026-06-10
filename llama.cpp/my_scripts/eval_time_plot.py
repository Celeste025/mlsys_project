import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

# 读取 CSV
df = pd.read_csv("my_scripts/mtmd_benchmark_rk3588.csv")

# 计算每条 run 的速度指标 (tokens/s)
df["image_slice_v"] = df["prompt_eval_tokens"] / df["image_slice_ms"] * 1000
df["image_decode_v"] = df["prompt_eval_tokens"] / df["image_decode_ms"] * 1000
df["AR_eval_v"] = df["eval_tokens"] / df["eval_ms"] * 1000
df["prefill_all_v"] = df["prompt_eval_tokens"] / df["prompt_eval_ms"] * 1000  # 新增折线

# 检查离群值并标记
outlier_info = []
thre = 2
def remove_outliers(group, cols, z_thresh):
    filtered_group = group.copy()
    for col in cols:
        vals = group[col]
        z_scores = (vals - vals.mean()) / vals.std()
        outliers = group[np.abs(z_scores) > z_thresh]
        if not outliers.empty:
            print(f"Outliers detected in column '{col}' for group {group.name if hasattr(group, 'name') else ''}:")
            print(outliers)
            outlier_info.append((group.name if hasattr(group, 'name') else '', col, outliers))
        filtered_group = filtered_group[np.abs(z_scores) <= z_thresh]
    return filtered_group

cols_to_check = ["image_slice_v", "image_decode_v", "AR_eval_v", "prefill_all_v"]
grouped_filtered = df.groupby(["model", "mmproj", "image", "t"]).apply(
    lambda g: remove_outliers(g, cols_to_check, z_thresh=thre)
).reset_index(drop=True)

# 按 model, mmproj, image, t 分组，取平均
grouped_avg = grouped_filtered.groupby(["model", "mmproj", "image", "t"]).mean().reset_index()

# 绘图
plt.figure(figsize=(8,5))
lines = []
# labels = ["image_slice_v", "AR_eval_v", "prefill_all_v", "image_decode_v"]
labels = ["image_slice_v", "AR_eval_v", "prefill_all_v"]
for col in labels:
    line, = plt.plot(grouped_avg["t"], grouped_avg[col], marker='o', label=col)
    lines.append((line, col))

# 在图上标出离群值，用对应折线颜色，不加label，三角形小一点
for line, col in lines:
    color = line.get_color()
    for _, row in df.iterrows():
        vals = df[df["t"]==row["t"]][col]
        z_scores = (vals - vals.mean()) / vals.std()
        if abs((row[col] - vals.mean()) / vals.std()) > thre:
            plt.scatter(row["t"], row[col], color=color, marker='^', s=40)

plt.xlabel("threads")
plt.ylabel("Speed (tokens/s)")
plt.title("Multimodal Performance vs threads")
plt.grid(True)
plt.legend()
plt.tight_layout()
plt.savefig("my_scripts/mtmd_benchmark_plot_rk3588.png")
plt.close()