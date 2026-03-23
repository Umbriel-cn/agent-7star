#!/bin/bash
# agent-7star 一键启动脚本
# 首次运行自动配置，后续直接启动

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/skill-config.json"
TASKS_DIR="$SCRIPT_DIR/tasks"
TASKS_PID_FILE="/tmp/agent-7star-tasks.pid"

echo ""
echo "🌟 ========================================"
echo "   agent-7star 北斗七星 Agent 体系"
echo "   版本：1.0.0"
echo "========================================"
echo ""

# ========== 检测 Python 环境 ==========
PYTHON=""
if command -v python3.11 &>/dev/null; then
    PYTHON="python3.11"
elif command -v python3 &>/dev/null; then
    PYTHON="python3"
elif command -v python &>/dev/null; then
    PYTHON="python"
fi

if [ -z "$PYTHON" ]; then
    echo "❌ 未检测到 Python 环境"
    echo ""
    echo "请先安装 Python 3.8+："
    echo "  Ubuntu/Debian: sudo apt install python3 python3-pip"
    echo "  CentOS/RHEL:   sudo yum install python3 python3-pip"
    echo "  macOS:         brew install python3"
    echo ""
    exit 1
fi

PYTHON_VERSION=$($PYTHON --version 2>&1 | awk '{print $2}')
echo "✅ Python 环境：$PYTHON ($PYTHON_VERSION)"

# ========== 检测并安装依赖 ==========
echo ""
echo "📦 检查依赖..."

$PYTHON -c "import fastapi; import uvicorn; import jinja2" 2>/dev/null
if [ $? -ne 0 ]; then
    echo "  正在安装依赖（fastapi uvicorn jinja2）..."
    pip3 install --user fastapi uvicorn jinja2 python-multipart >/dev/null 2>&1 || \
    $PYTHON -m pip install --user fastapi uvicorn jinja2 python-multipart >/dev/null 2>&1
    
    # 再次检查
    $PYTHON -c "import fastapi; import uvicorn; import jinja2" 2>/dev/null
    if [ $? -ne 0 ]; then
        echo "  ❌ 依赖安装失败，请手动运行："
        echo "     pip3 install fastapi uvicorn jinja2 python-multipart"
        exit 1
    fi
    echo "  ✅ 依赖安装成功"
else
    echo "  ✅ 依赖已就绪"
fi

# ========== 首次运行检测 ==========
if [ ! -f "$CONFIG_FILE" ]; then
    echo ""
    echo "🔧 检测到首次运行，启动配置向导..."
    echo ""
    
    if [ -f "$SCRIPT_DIR/configure.sh" ]; then
        bash "$SCRIPT_DIR/configure.sh"
    else
        echo "⚠️  配置向导脚本不存在，使用默认配置"
        cat > "$CONFIG_FILE" << 'DEFAULTCFG'
{
  "version": "1.0.0",
  "configured_at": "auto",
  "models": {"local_qwen": {"enabled": true}},
  "agent_names": {"scheme": "star"},
  "notification": {"daily_brief": {"enabled": false}}
}
DEFAULTCFG
    fi
    echo ""
fi

# ========== 启动任务看板 ==========
echo "📋 启动任务看板..."

# 检查是否已在运行
if [ -f "$TASKS_PID_FILE" ]; then
    OLD_PID=$(cat "$TASKS_PID_FILE")
    if kill -0 "$OLD_PID" 2>/dev/null; then
        echo "  ✅ 任务看板已在运行 (PID: $OLD_PID)"
    else
        rm -f "$TASKS_PID_FILE"
    fi
fi

if [ ! -f "$TASKS_PID_FILE" ]; then
    if [ -f "$TASKS_DIR/main.py" ]; then
        cd "$TASKS_DIR"
        nohup $PYTHON main.py > /tmp/agent-7star-tasks.log 2>&1 &
        TASKS_PID=$!
        echo "$TASKS_PID" > "$TASKS_PID_FILE"
        sleep 2
        
        # 验证启动
        if curl -s http://localhost:18888 >/dev/null 2>&1; then
            echo "  ✅ 任务看板已启动 (PID: $TASKS_PID)"
        else
            echo "  ⚠️  任务看板启动中，请稍等..."
            sleep 3
            if curl -s http://localhost:18888 >/dev/null 2>&1; then
                echo "  ✅ 任务看板已启动"
            else
                echo "  ❌ 任务看板启动失败，查看日志：cat /tmp/agent-7star-tasks.log"
            fi
        fi
        cd "$SCRIPT_DIR"
    else
        echo "  ⚠️  任务看板文件不存在，跳过"
    fi
fi

# ========== 验证 Agent 配置 ==========
echo ""
echo "🤖 验证 Agent 配置..."
AGENT_COUNT=0
for agent in chengying tianshu tianxuan tianji tianquan kaiyang yaoguang yuheng; do
    if [ -f "$SCRIPT_DIR/agents/$agent/SOUL.md" ]; then
        ((AGENT_COUNT++))
    fi
done
echo "  ✅ $AGENT_COUNT/8 个 Agent 配置就绪"

# ========== 启动完成 ==========
echo ""
echo "========================================"
echo "🎉 启动完成！"
echo "========================================"
echo ""
echo "📋 任务看板：http://localhost:18888"
echo "🤖 Agent 数量：$AGENT_COUNT 个"
echo "⚙️  配置文件：$CONFIG_FILE"
echo ""
echo "常用命令："
echo "  查看看板日志：cat /tmp/agent-7star-tasks.log"
echo "  停止看板服务：kill \$(cat $TASKS_PID_FILE)"
echo "  重新配置：    ./configure.sh"
echo "  验证状态：    ./verify.sh"
echo ""
echo "🦞 agent-7star 已就绪，开始使用吧！"
echo ""
