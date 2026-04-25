#!/bin/bash

# 停止 dwz-server 服务

echo "========================================="
echo "🛑 停止 dwz-server 服务..."
echo "========================================="

# 查找进程 PID
PID=$(pgrep -f "./dwz-server" || echo "")

if [ -z "$PID" ]; then
    echo "⚠️  服务未运行（未找到进程）"
    exit 0
fi

echo "找到进程 PID: $PID"
echo "正在停止服务..."

# 先尝试优雅关闭（SIGTERM）
kill -TERM "$PID" 2>/dev/null || true
sleep 2

# 检查是否还在运行
if kill -0 "$PID" 2>/dev/null; then
    echo "⚠️  优雅关闭失败，强制杀死进程..."
    kill -9 "$PID" 2>/dev/null || true
    sleep 1
fi

# 验证进程已停止
if pgrep -f "./dwz-server" > /dev/null; then
    echo "❌ 停止失败"
    exit 1
else
    echo "✅ 服务已停止"
    exit 0
fi