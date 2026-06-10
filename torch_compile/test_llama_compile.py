import torch
from transformers import AutoTokenizer, AutoModelForCausalLM
import time
from transformers import BitsAndBytesConfig

#quantization_config = BitsAndBytesConfig(load_in_8bit=True)

# 1. 下载模型和tokenizer (确保你有权限访问Meta的LLaMA模型)
model_name = "meta-llama/Llama-2-7b-chat-hf"  # 也可以换成其他LLaMA变体，如 "meta-llama/Llama-2-7b-chat-hf"
tokenizer = AutoTokenizer.from_pretrained(model_name)
model = AutoModelForCausalLM.from_pretrained(
    model_name,
    torch_dtype=torch.float16,  # 使用FP16减少内存占用
    device_map="auto",
    #quantization_config=quantization_config         
)
# model.to("cuda")  # 将模型移动到GPU
# 2. 准备输入
prompt = "Hello, it is a good day, how are you?"
inputs = tokenizer(prompt, return_tensors="pt", return_token_type_ids=False).to(model.device)


print(torch._dynamo.list_backends())
explanation = torch._dynamo.explain(model)(**inputs)
#print(explanation)

# 3. 不编译的基准测试
def benchmark_uncompiled(model, inputs, num_runs=5, log_name="llama2_7b"):
    print("=== 不编译模式 ===")
    latencies = []
    for _ in range(num_runs):
        start_time = time.time()
        with torch.no_grad():
            outputs = model.generate(**inputs, max_new_tokens=100)
            #outputs = model(**inputs)
        latency = time.time() - start_time
        latencies.append(latency)
        #print(f"生成结果: {tokenizer.decode(outputs[0], skip_special_tokens=True)}")
        print(f"耗时: {latency:.3f}s")
    avg_latency = sum(latencies) / num_runs
    print(f"平均延迟: {avg_latency:.3f}s\n")

    explanation = torch._dynamo.explain(model)(**inputs)
    with open(log_name + "_" + "previous_report.txt", "w") as f:
        f.write(str(explanation))  

# 4. 编译后的基准测试
def benchmark_compiled(model, inputs, num_runs=5, log_name="llama2_7b"):
    print("=== 编译模式 ===")
    compiled_model = torch.compile(model, backend="inductor", dynamic=True)  # 编译模型
    # compiled_model = torch.compile(
    #     model, 
    #     backend="tensorrt",
    #     options={"dynamic": True}
    # )
    # # 预热（第一次编译会有额外开销）
    # print("预热编译...")
    # with torch.no_grad():
    #     _ = compiled_model.generate(**inputs, max_new_tokens=100)
    
    latencies = []
    for _ in range(num_runs):
        start_time = time.time()
        with torch.no_grad():
            outputs = compiled_model.generate(**inputs, max_new_tokens=100)
            #outputs = compiled_model(**inputs)
        latency = time.time() - start_time
        latencies.append(latency)
        #print(f"生成结果: {tokenizer.decode(outputs[0], skip_special_tokens=True)}")
        print(f"耗时: {latency:.3f}s")
    avg_latency = sum(latencies) / num_runs
    print(f"平均延迟: {avg_latency:.3f}s\n")

    explanation = torch._dynamo.explain(compiled_model)(**inputs)
    with open(log_name + "_" + "compiled_report.txt", "w") as f:
        f.write(str(explanation))

# 运行测试
benchmark_uncompiled(model, inputs, num_runs=3)
benchmark_compiled(model, inputs, num_runs=10)  # 注意：首次运行会有编译开销
