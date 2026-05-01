# 1. 使用基础镜像
FROM docker.1ms.run/pytorch/pytorch:2.2.1-cuda11.8-cudnn8-devel

# 2. 更换 apt 源为清华源（加速系统依赖安装）
RUN cp /etc/apt/sources.list /etc/apt/sources.list.bak && \
    sed -i 's/archive.ubuntu.com/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list && \
    sed -i 's/security.ubuntu.com/mirrors.tuna.tsinghua.edu.cn/g' /etc/apt/sources.list && \
    apt-get update

# 3. 安装系统依赖（git, curl, OpenCV 图形库等）
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libgl1-mesa-glx \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender1 \
    && rm -rf /var/lib/apt/lists/*

# 4. 创建 /app 目录并复制项目代码
# 注意：这里假设你的项目代码（包括 omdet/, detectron2/, resources/, run_wsgi.py 等）都在宿主机当前目录下
WORKDIR /app
COPY . /app

# 5. 安装 Python 依赖（使用清华源）
RUN pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple

# 6. 安装 detectron2（进入 detectron2 目录并以可编辑模式安装）
# 注意：确保 detectron2 源码已经在 /app/detectron2 中（如果是从 GitHub 克隆的目录）
RUN cd /app/detectron2 && pip install -e . -i https://pypi.tuna.tsinghua.edu.cn/simple

# 7. 暴露端口
EXPOSE 8000

# 8. 启动服务
CMD ["python", "run_wsgi.py"]