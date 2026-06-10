import os
import torch
import torch.nn as nn
from torch.fx import symbolic_trace
import numpy as np
class SimpleNet(nn.Module):
    def __init__(self):
        super().__init__()
        self.fc1 = nn.Linear(10, 128)
        self.norm = nn.LayerNorm(128)  # 添加归一化层
        self.fc2 = nn.Linear(128, 64)
        self.gelu = nn.GELU()          # 添加GELU激活
        self.fc3 = nn.Linear(64, 5)
    
    def forward(self, x):
        x = self.fc1(x)
        x = self.norm(x)       # 可优化模式
        x = self.gelu(x)       # 可融合操作
        x = self.fc2(x)
        x = self.gelu(x)       # 再次提供优化机会
        return self.fc3(x)

model = SimpleNet().to("cuda")
traced = symbolic_trace(model)
print("原始 FX Graph:")
print(traced)
optimized_model = torch.compile(model, backend="inductor", mode="max-autotune")
input = torch.randn(1, 10).to("cuda")
optimized_model(input)  # 触发编译
explanation = torch._dynamo.explain(optimized_model)(input)
print(explanation)

# 获取优化后的 FX 图
from torch._dynamo import export
fx_graph, guards = export(optimized_model, torch.randn(1, 10).cuda())

# 打印 FX 图代码
print("="*50 + "\n优化后的 FX Graph:\n" + "="*50)
print(fx_graph)

