# ============================================================
# Dockerfile for Qwen2.5-0.5B-Instruct with vLLM 0.6.3.post1
# 小模型版：用于快速跑通 EdgeOne 边缘推理整条链路
# （跑通后改回 Llama-3.2-3B，见文件末尾注释）
# ============================================================

# 使用 vLLM 官方 OpenAI 兼容镜像作为基础镜像
FROM vllm/vllm-openai:v0.6.3.post1

# 设置环境变量，跳过 HuggingFace Hub 在线验证（离线模式）
ENV HF_HUB_OFFLINE=1
ENV HF_HOME=/data/models
ENV TRANSFORMERS_CACHE=/data/models

# 安装 modelscope 用于下载模型（使用国内镜像源加速）
RUN pip3 install --no-cache-dir modelscope -i https://pypi.tuna.tsinghua.edu.cn/simple

# 创建模型目录并下载模型文件（Qwen2.5-0.5B-Instruct，约 1GB）
RUN mkdir -p /data/models/Qwen/Qwen2.5-0.5B-Instruct && \
    python3 -c "from modelscope import snapshot_download; snapshot_download('Qwen/Qwen2.5-0.5B-Instruct', local_dir='/data/models/Qwen/Qwen2.5-0.5B-Instruct')"

# 暴露推理服务端口
EXPOSE 8000

# 启动参数说明：
# --host 0.0.0.0       监听所有网络接口
# --port 8000          服务监听端口
# --model              模型文件路径
# --trust-remote-code  信任远程代码（部分模型需要）
# --dtype half         使用半精度推理，降低显存占用
# --max-model-len 4096 最大上下文长度（小模型测试用 4096 足够）
CMD ["--host", "0.0.0.0", \
     "--port", "8000", \
     "--model", "/data/models/Qwen/Qwen2.5-0.5B-Instruct", \
     "--trust-remote-code", \
     "--dtype", "half", \
     "--max-model-len", "4096"]

# ============================================================
# 跑通后切回大模型，把上面的模型相关行改回：
#   下载：snapshot_download('LLM-Research/Llama-3.2-3B-Instruct', local_dir='/data/models/LLM-Research/Llama-3.2-3B-Instruct')
#   --model /data/models/LLM-Research/Llama-3.2-3B-Instruct
#   --max-model-len 8192
# ============================================================
