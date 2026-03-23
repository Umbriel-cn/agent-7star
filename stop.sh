#!/bin/bash
# agent-7star 停止脚本

TASKS_PID_FILE="/tmp/agent-7star-tasks.pid"

echo ""
echo "🛑 停止 agent-7star 服务..."
echo ""

if [ -f "$TASKS_PID_FILE" ]; then
    PID=$(cat "$TASKS_PID_FILE")
    if kill -0 "$PID" 2>/dev/null; then
        kill "$PID"
        rm -f "$TASKS_PID_FILE"
        echo "✅ 任务看板已停止 (PID: $PID)"
    else
        rm -f "$TASKS_PID_FILE"
        echo "⚠️  任务看板进程已不存在"
    fi
else
    echo "⚠️  未发现运行中的服务"
fi

echo ""
echo "🦞 服务已停止"
echo ""
