import torch
import torch.onnx

# 定义简单模型
class Model(torch.nn.Module):
    def __init__(self):
        super().__init__()
        self.fc = torch.nn.Linear(10, 5)
    def forward(self, x):
        return torch.relu(self.fc(x))

model = Model()
dummy_input = torch.randn(1, 10)
torch.onnx.export(model, dummy_input, "model.onnx")

import onnx

model = onnx.load("model.onnx")
print(model)