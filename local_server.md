从HF下载模型文件之后　从仓库的configs得到OmDet-Turbo_tiny_SWIN_T.yaml，整合到　resources
拉取detectron2　到本地

podman build -t omdet-api:built -f Dockerfile .


# 直接运行镜像服务
podman run -d \
  --name omdet-final \
  -p 8000:8000 \
  --device nvidia.com/gpu=all \
  omdet-api:built


## 查看容器日志，确认服务已启动
podman logs  -f omdet-final

## 测试API服务是否可达
curl http://localhost:8000/docs 


## 进入容器
podman exec -it omdet-final /bin/bash

## 在容器内执行
## 测试包含足球运动员的图像，物体明显
curl -X POST "http://localhost:8000/inf_predict" \
  -H "Content-Type: application/json" \
  -d '{
    "model_id": "OmDet-Turbo_tiny_SWIN_T",
    "data": ["http://images.cocodataset.org/val2017/000000000139.jpg"],
    "src_type": "url",
    "task": "detection",
    "labels": ["person", "sports ball"],
    "threshold": 0.1,
    "nms_threshold": 0.5
  }'
