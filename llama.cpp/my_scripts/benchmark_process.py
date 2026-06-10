import sys
import pandas as pd

REQUIRED_COLS = [
    "model", "mmproj", "image", "t",
    "image_slice_ms", "image_decode_ms",
    "prompt_eval_ms", "prompt_eval_tokens",
    "eval_ms", "eval_tokens"
]
in_csv = "my_scripts/mtmd_benchmark_rk3588.csv"
out_csv = "my_scripts/mtmd_benchmark_rk3588_processed.csv"
def main(in_csv = in_csv, out_csv = out_csv):
    # 读数据
    df = pd.read_csv(in_csv)

    # 校验列
    missing = [c for c in REQUIRED_COLS if c not in df.columns]
    if missing:
        raise ValueError(f"缺少必要列: {missing}")

    # 数值列转为数值类型
    num_cols = [
        "t", "image_slice_ms", "image_decode_ms",
        "prompt_eval_ms", "prompt_eval_tokens", "eval_ms", "eval_tokens"
    ]
    df[num_cols] = df[num_cols].apply(pd.to_numeric, errors="coerce")
    df = df.dropna(subset=num_cols)

    # 分组取平均（按 model, mmproj, image, t 分组）
    g = (
        df.groupby(["model", "mmproj", "image", "t"], as_index=False)
          .agg({
              "image_slice_ms": "mean",
              "image_decode_ms": "mean",
              "prompt_eval_tokens": "mean",
              "eval_ms": "mean",
              "eval_tokens": "mean"
          })
    )

    # 计算指标（基于分组平均后的数值）
    g["image_slice_v"]  = g["prompt_eval_tokens"] / g["image_slice_ms"] * 1000
    g["image_decode_v"] = g["prompt_eval_tokens"] / g["image_decode_ms"] * 1000
    g["AR_decode_v"]    = g["eval_tokens"] / g["eval_ms"] * 1000

    # 组织输出列并重命名 t -> thread
    out = g[["model", "t", "image_slice_v", "image_decode_v", "AR_decode_v"]].rename(columns={"t": "thread"})

    # 可选：四舍五入，保留6位小数（需要就取消注释）
    # out[["image_slice_v", "image_decode_v", "AR_decode_v"]] = out[["image_slice_v", "image_decode_v", "AR_decode_v"]].round(6)

    out.to_csv(out_csv, index=False)
    print(f"已写入 {len(out)} 行到 {out_csv}")

if __name__ == "__main__":
    main()