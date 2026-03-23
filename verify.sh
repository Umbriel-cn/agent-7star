#!/bin/bash
# Agent 七星体系 - 验证脚本
# 检查配置是否正确，服务是否正常

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/skill-config.json"
WORKSPACE="$HOME/.openclaw/workspace"

echo "🦞 ========================================"
echo "   Agent 七星体系 - 验证脚本"
echo "========================================"
echo ""

ERRORS=0
WARNINGS=0

# ========== 1. 检查配置文件 ==========
echo "📋 检查配置文件..."
if [[ -f "$CONFIG_FILE" ]]; then
    echo "  ✓ 配置文件存在：$CONFIG_FILE"
    
    # 检查必要字段
    if grep -q '"models"' "$CONFIG_FILE" && grep -q '"agent_names"' "$CONFIG_FILE"; then
        echo "  ✓ 配置字段完整"
    else
        echo "  ✗ 配置字段缺失"
        ((ERRORS++))
    fi
else
    echo "  ✗ 配置文件不存在，请先运行 ./configure.sh"
    ((ERRORS++))
fi

# ========== 2. 检查 Agent 配置 ==========
echo ""
echo "🤖 检查 Agent 配置..."
AGENTS=("chengying" "tianshu" "tianxuan" "tianji" "tianquan" "kaiyang" "yaoguang" "yuheng")
for agent in "${AGENTS[@]}"; do
    if [[ -d "$WORKSPACE/agents/$agent" ]]; then
        if [[ -f "$WORKSPACE/agents/$agent/SOUL.md" ]]; then
            echo "  ✓ $agent 配置完整"
        else
            echo "  ⚠ $agent 缺少 SOUL.md"
            ((WARNINGS++))
        fi
    else
        echo "  ✗ $agent 目录不存在"
        ((ERRORS++))
    fi
done

# ========== 3. 检查模型服务 ==========
echo ""
echo "📡 检查模型服务..."

# 本地模型
if curl -s http://localhost:18080/health | grep -q "ok"; then
    echo "  ✓ 本地 Qwen 模型服务正常 (port 18080)"
else
    echo "  ⚠ 本地 Qwen 模型服务未启动 (非必需)"
    ((WARNINGS++))
fi

# ========== 4. 检查任务看板 ==========
echo ""
echo "📋 检查任务看板..."
if curl -s http://localhost:18888 | grep -q "任务看板"; then
    echo "  ✓ 任务看板服务正常 (port 18888)"
else
    echo "  ⚠ 任务看板服务未启动 (可选)"
    ((WARNINGS++))
fi

# ========== 5. 检查规则文档 ==========
echo ""
echo "📜 检查规则文档..."
RULES_FILES=(
    "$WORKSPACE/对话规则体系_整理版.md"
    "$WORKSPACE/AGENTS.md"
    "$WORKSPACE/TOOLS.md"
)
for file in "${RULES_FILES[@]}"; do
    if [[ -f "$file" ]]; then
        echo "  ✓ $file"
    else
        echo "  ⚠ $file 不存在"
        ((WARNINGS++))
    fi
done

# ========== 6. 检查记忆目录 ==========
echo ""
echo "🧠 检查记忆目录..."
if [[ -d "$WORKSPACE/memory" ]]; then
    echo "  ✓ memory 目录存在"
    TODAY=$(date +%Y-%m-%d)
    if [[ -f "$WORKSPACE/memory/$TODAY.md" ]]; then
        echo "  ✓ 今日记忆文件已创建"
    else
        echo "  ⚠ 今日记忆文件未创建 (可手动创建)"
        ((WARNINGS++))
    fi
else
    echo "  ✗ memory 目录不存在"
    ((ERRORS++))
fi

# ========== 总结 ==========
echo ""
echo "========================================"
echo "验证结果："
echo "  ❌ 错误：$ERRORS"
echo "  ⚠️  警告：$WARNINGS"
echo "========================================"

if [[ $ERRORS -gt 0 ]]; then
    echo ""
    echo "❌ 验证失败！请修复以上错误后重试。"
    echo ""
    echo "建议操作："
    [[ ! -f "$CONFIG_FILE" ]] && echo "  1. 运行 ./configure.sh 完成配置"
    echo "  2. 检查缺失的文件和目录"
    echo ""
    exit 1
elif [[ $WARNINGS -gt 0 ]]; then
    echo ""
    echo "⚠️  验证通过（有警告），基本功能可用。"
    echo ""
    echo "建议操作："
    echo "  - 处理警告项以获得完整体验"
    echo "  - 重启服务：openclaw gateway restart"
    echo ""
    exit 0
else
    echo ""
    echo "✅ 验证通过！所有检查项正常。"
    echo ""
    echo "下一步："
    echo "  1. 重启服务：openclaw gateway restart"
    echo "  2. 测试对话：openclaw send '你好'"
    echo "  3. 访问看板：http://localhost:18888"
    echo ""
    exit 0
fi
