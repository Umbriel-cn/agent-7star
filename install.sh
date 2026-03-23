#!/bin/bash
# Agent 七星体系 - 安装脚本
# 一键安装部署

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$HOME/.openclaw/workspace"

echo "🦞 ========================================"
echo "   Agent 七星体系 - 安装脚本"
echo "   版本：1.0.0"
echo "========================================"
echo ""

# ========== 1. 备份现有配置 ==========
echo "📦 第一步：备份现有配置"
echo "----------------------------------------"
BACKUP_DIR="$WORKSPACE/backups/skill-install-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

if [[ -d "$WORKSPACE/agents" ]]; then
    cp -r "$WORKSPACE/agents" "$BACKUP_DIR/" 2>/dev/null || true
    echo "  ✓ 已备份 agents 目录"
fi

if [[ -f "$WORKSPACE/AGENTS.md" ]]; then
    cp "$WORKSPACE/AGENTS.md" "$BACKUP_DIR/" 2>/dev/null || true
    echo "  ✓ 已备份 AGENTS.md"
fi

if [[ -f "$WORKSPACE/TOOLS.md" ]]; then
    cp "$WORKSPACE/TOOLS.md" "$BACKUP_DIR/" 2>/dev/null || true
    echo "  ✓ 已备份 TOOLS.md"
fi

echo "  备份位置：$BACKUP_DIR"
echo ""

# ========== 2. 复制 Agent 配置 ==========
echo "🤖 第二步：部署 Agent 配置"
echo "----------------------------------------"
AGENTS=("chengying" "tianshu" "tianxuan" "tianji" "tianquan" "kaiyang" "yaoguang" "yuheng")

for agent in "${AGENTS[@]}"; do
    if [[ -d "$SCRIPT_DIR/../agents/$agent" ]]; then
        mkdir -p "$WORKSPACE/agents/$agent"
        cp -r "$SCRIPT_DIR/../agents/$agent/"* "$WORKSPACE/agents/$agent/" 2>/dev/null || true
        echo "  ✓ $agent 已部署"
    else
        echo "  ⚠ $agent 配置不存在，跳过"
    fi
done
echo ""

# ========== 3. 复制规则文档 ==========
echo "📜 第三步：部署规则文档"
echo "----------------------------------------"
if [[ -f "$WORKSPACE/../对话规则体系_整理版.md" ]]; then
    cp "$WORKSPACE/../对话规则体系_整理版.md" "$WORKSPACE/" 2>/dev/null || true
    echo "  ✓ 对话规则体系已部署"
fi

if [[ -f "$SCRIPT_DIR/../SKILL.md" ]]; then
    cp "$SCRIPT_DIR/../SKILL.md" "$WORKSPACE/skill-package/" 2>/dev/null || true
    echo "  ✓ SKILL.md 已部署"
fi
echo ""

# ========== 4. 复制配置文件 ==========
echo "⚙️  第四步：部署配置文件"
echo "----------------------------------------"
if [[ -d "$SCRIPT_DIR/../configs" ]]; then
    mkdir -p "$WORKSPACE/skill-package/configs"
    cp -r "$SCRIPT_DIR/../configs/"* "$WORKSPACE/skill-package/configs/" 2>/dev/null || true
    echo "  ✓ 配置文件已部署"
else
    echo "  ⚠ 配置文件目录不存在，跳过"
fi
echo ""

# ========== 5. 复制任务看板 ==========
echo "📋 第五步：部署任务看板"
echo "----------------------------------------"
if [[ -d "$SCRIPT_DIR/../tools/tasks" ]]; then
    if [[ -d "$WORKSPACE/tasks" ]]; then
        echo "  ⚠ 任务看板已存在，跳过"
    else
        cp -r "$SCRIPT_DIR/../tools/tasks" "$WORKSPACE/"
        echo "  ✓ 任务看板已部署"
    fi
else
    echo "  ⚠ 任务看板不存在，跳过"
fi
echo ""

# ========== 6. 启动配置向导 ==========
echo "🎯 第六步：启动配置向导"
echo "----------------------------------------"
if [[ -f "$SCRIPT_DIR/configure.sh" ]]; then
    echo "即将启动配置向导..."
    echo ""
    read -p "是否现在运行配置向导？[Y/n]: " run_config
    run_config=${run_config:-Y}
    if [[ $run_config =~ ^[Yy]$ ]]; then
        "$SCRIPT_DIR/configure.sh"
    else
        echo "  稍后可手动运行：./configure.sh"
    fi
else
    echo "  ⚠ 配置向导脚本不存在"
fi
echo ""

# ========== 7. 验证安装 ==========
echo "✅ 第七步：验证安装"
echo "----------------------------------------"
if [[ -f "$SCRIPT_DIR/verify.sh" ]]; then
    "$SCRIPT_DIR/verify.sh"
else
    echo "  ⚠ 验证脚本不存在，跳过"
fi
echo ""

# ========== 安装完成 ==========
echo "========================================"
echo "🎉 安装完成！"
echo "========================================"
echo ""
echo "备份位置：$BACKUP_DIR"
echo ""
echo "下一步："
echo "  1. 如果还没配置，运行：./configure.sh"
echo "  2. 重启服务：openclaw gateway restart"
echo "  3. 测试对话：openclaw send '你好'"
echo "  4. 访问看板：http://localhost:18888"
echo ""
echo "如需卸载，请手动删除以下目录："
echo "  - \$WORKSPACE/agents/ 下的 Agent 配置"
echo "  - \$WORKSPACE/skill-package/"
echo "  - \$WORKSPACE/对话规则体系_整理版.md"
echo ""
echo "🦞 感谢使用 Agent 七星体系！"
echo ""
