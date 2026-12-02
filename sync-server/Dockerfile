FROM python:3.12-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .

ENV DATA_DIR=/data
ENV PORT=8787
EXPOSE 8787

# 数据目录在运行时挂载，镜像里不存放用户资料
RUN mkdir -p /data
CMD ["sh", "-c", "uvicorn app:app --host 0.0.0.0 --port ${PORT:-8787}"]
