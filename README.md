# mlsys_project

MLSys 相关实验的**代码存档**（不含模型权重、交叉编译工具链、编译产物）。

本仓库只保留自写项目和对 upstream 仓库的**局部修改**。在新机器上需要先 clone 对应的 upstream，再用本仓库中的文件覆盖同路径。

---

## 目录说明

| 路径 | 内容 |
|------|------|
| `et-nanogpt/` | ExecTorch nanoGPT 导出与 C++ runner 源码 |
| `torch_compile/` | PyTorch `torch.compile` 实验脚本与文本报告 |
| `llama.cpp/` | 对 [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp) 的局部修改 |
| `llama.cpp_wrj/` | 对 llama.cpp 量化相关修改与评估脚本 |
| `llama.cpp_rk3588/` | RK3588 交叉编译 cmake 配置 |
| `llama.cpp.qwen2.5vl/` | Qwen2-VL llava 预处理脚本 |
| `T-MAC/set_cenv.sh` | [microsoft/T-MAC](https://github.com/microsoft/T-MAC) 编译环境脚本 |
| `solve_cenv.sh` | 通用 conda/CUDA 环境变量（ExecTorch 等） |

---

## 新机器恢复步骤

### 1. et-nanogpt

**依赖：** Linux、CMake、C++17、conda 环境 [ExecTorch](https://github.com/pytorch/executorch)

```bash
git clone https://github.com/Celeste025/mlsys_project.git
cd mlsys_project/et-nanogpt

# 拉取 ExecTorch 到 third-party/（与本地开发时相同）
mkdir -p third-party && git clone https://github.com/pytorch/executorch third-party/executorch

# 导出模型（需自行准备或训练 model.pt）
python export_nanogpt.py

# 编译
mkdir -p cmake-out && cd cmake-out
cmake .. && cmake --build . -j
```

`vocab.json` 已包含在仓库中；`model.pt` / `nanogpt.pte` 需本地生成或从 HuggingFace 获取。

### 2. torch_compile

**依赖：** PyTorch 2.x、CUDA（可选）

```bash
cd mlsys_project/torch_compile
pip install torch
python test_llama_compile.py   # 或其他 test_*.py
```

### 3. llama.cpp 系列修改

先 clone upstream，再覆盖本仓库中的文件：

```bash
# 示例：llama.cpp 主 fork
git clone https://github.com/ggerganov/llama.cpp.git
cp mlsys_project/llama.cpp/src/llama-model.cpp llama.cpp/src/
cp mlsys_project/llama.cpp/src/llama-quant.cpp   llama.cpp/src/
cp -r mlsys_project/llama.cpp/my_scripts         llama.cpp/
cp    mlsys_project/llama.cpp/rebuild.sh         llama.cpp/

cd llama.cpp && cmake -B build && cmake --build build -j
# GGUF 模型从 HuggingFace 下载后放入 local_model/ 或指定 -m 路径
```

| 本仓库路径 | Upstream |
|-----------|----------|
| `llama.cpp/` | https://github.com/ggerganov/llama.cpp |
| `llama.cpp_wrj/` | https://github.com/ggml-org/llama.cpp |
| `llama.cpp_rk3588/` | https://github.com/ggerganov/llama.cpp + Linaro aarch64 toolchain |
| `llama.cpp.qwen2.5vl/` | https://github.com/HimariO/llama.cpp.qwen2.5vl |

### 4. T-MAC

```bash
git clone https://github.com/microsoft/T-MAC.git
cp mlsys_project/T-MAC/set_cenv.sh T-MAC/
cd T-MAC && source set_cenv.sh
# 按 T-MAC 官方 README 继续安装与编译
```

---

## 未包含（需自行准备）

- 模型权重（`local_model/`、`local_models/`、`*.pt`、`*.gguf` 等）
- 交叉编译工具链（`toolchains/`，可从 Linaro 官网下载）
- `build/`、`cmake-out/` 等编译中间产物
- 完整 upstream 源码树（SpecEE、PowerInfer、ggml 等请直接 clone 官方仓库）
