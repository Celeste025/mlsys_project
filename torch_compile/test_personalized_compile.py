import torch
import torch.nn as nn
import time
import os
# os.environ["TORCH_INDUCTOR_TRACE"] = "1"
class OptimizableModel(nn.Module):
    def __init__(self, input_dim=1024, hidden_dim=1024, depth=12):
        super().__init__()
        self.layers = nn.ModuleList([
            nn.Sequential(
                nn.Linear(input_dim if i == 0 else hidden_dim, hidden_dim),
                nn.GELU(),
                nn.LayerNorm(hidden_dim),
                nn.Dropout(0.1)
            ) for i in range(depth)
        ])
        self.attention = nn.MultiheadAttention(hidden_dim, num_heads=16)
        self.final = nn.Linear(hidden_dim, 1)

    def forward(self, x):
        residual = x
        for layer in self.layers:
            x = layer(x) + residual
            residual = x
        
        x = x.permute(1, 0, 2)
        x, _ = self.attention(x, x, x)
        x = x.permute(1, 0, 2)
        
        return self.final(x).squeeze()

# 1. 初始化模型
model = OptimizableModel(
    input_dim=1024,
    hidden_dim=1024,
    depth=24
).to("cuda").half()

# 2. 生成输入
batch_size = 32
seq_len = 512
input = torch.randn(batch_size, seq_len, 1024, device="cuda").half()

# 3. 打印可用后端
backends = torch._dynamo.list_backends()
print("可用后端:", torch._dynamo.list_backends())

# 4. 基准测试函数，返回每次运行的时间
def benchmark_model(model, input, num_runs=10):
    # 预热
    # for _ in range(3):
    #     _ = model(input)
    
    latencies = []
    with torch.no_grad():
        for _ in range(num_runs):
            start = time.time()
            _ = model(input)
            torch.cuda.synchronize()
            latency = time.time() - start
            latencies.append(latency)
            print(f"单次耗时: {latency*1000:.2f}ms")  # 输出每次时间
    
    avg_time = sum(latencies) / num_runs
    print(f"平均耗时: {avg_time*1000:.2f}ms")
    return latencies

# 5. 进行多次测试
num_tests = 1  # 进行3次测试
uncompiled_all_times = []
compiled_all_times = []

# 未编译测试
print("\n=== 未编译多次测试 ===")
for test_num in range(num_tests):
    print(f"\n未编译测试 #{test_num+1}")
    times = benchmark_model(model, input)
    uncompiled_all_times.append(times)

# # 生成未编译报告
# print("\n生成未编译优化报告...")
# explanation = torch._dynamo.explain(model)(x=input)
# with open("personalized_uncompiled_report.txt", "w") as f:
#     f.write(str(explanation))

# 编译后测试
backend = "inductor"  
print(f"\nTesting backend: {backend}")
compiled_model = torch.compile(model, backend=backend)
print("\n=== 编译后多次测试 ===")
for test_num in range(num_tests):
    print(f"\n编译后测试 #{test_num+1}")
    times = benchmark_model(compiled_model, input)
    compiled_all_times.append(times)

# # 生成编译后报告
# print("\n生成编译后优化报告...")
# explanation = torch._dynamo.explain(compiled_model)(x=input)
# with open("personalized_compiled_report.txt", "w") as f:
#     f.write(str(explanation))