#!/bin/bash

set -e

# 启动 dwz-server 服务

echo "========================================="
echo "🚀 启动 dwz-server 服务..."
echo "========================================="

# 定义变量
WORK_DIR="/srv/short-url"
LOG_FILE="${WORK_DIR}/logs/dwz-server.log"
PID_FILE="${WORK_DIR}/dwz-server.pid"

# 创建目录
mkdir -p "${WORK_DIR}/logs" "${WORK_DIR}/config"

# 检查可执行文件
if [ ! -f "${WORK_DIR}/dwz-server" ]; then
    echo "❌ 错误：找不到可执行文件 ${WORK_DIR}/dwz-server"
    exit 1
fi

# 检查是否已在运行
if [ -f "$PID_FILE" ]; then
    OLD_PID=$(cat "$PID_FILE")
    if kill -0 "$OLD_PID" 2>/dev/null; then
        echo "⚠️  服务已在运行（PID: $OLD_PID），无需重新启动"
        exit 0
    fi
fi

# 设置权限
chmod +x "${WORK_DIR}/dwz-server"

# 后台启动服务
cd "${WORK_DIR}"
nohup ./dwz-server > "$LOG_FILE" 2>&1 &
NEW_PID=$!

# 保存 PID
echo "$NEW_PID" > "$PID_FILE"

# 等待一秒让服务启动
sleep 1

# 验证进程是否成功启动
if kill -0 "$NEW_PID" 2>/dev/null; then
    echo "✅ 服务已启动（PID: $NEW_PID）"
    echo "📋 日志位置：$LOG_FILE"
    echo "🔍 查看日志：tail -f $LOG_FILE"
    exit 0
else
    echo "❌ 启动失败"
    cat "$LOG_FILE"
    exit 1
fi