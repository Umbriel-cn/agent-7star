#!/bin/bash
# Agent 七星体系 - 配置向导脚本
# 版本：1.0.0

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/skill-config.json"

echo "🦞 ========================================"
echo "   Agent 七星体系 - 配置向导"
echo "   版本：1.0.0"
echo "========================================"
echo ""

# 初始化配置
cat > "$CONFIG_FILE" << 'EOF'
{
  "version": "1.0.0",
  "configured_at": "",
  "models": {},
  "agent_names": {},
  "notification": {}
}
EOF

# ========== 1. 模型配置 ==========
echo "📡 第一步：模型配置"
echo "----------------------------------------"
echo ""

# 本地模型
read -p "✅ 是否启用本地模型 (Qwen1.5-1.8B)? [Y/n]: " use_local
use_local=${use_local:-Y}
if [[ $use_local =~ ^[Yy]$ ]]; then
    echo "  ✓ 本地模型已启用 (零成本，推荐)"
    LOCAL_MODEL="true"
else
    echo "  ✗ 本地模型已禁用"
    LOCAL_MODEL="false"
fi

# 豆包
echo ""
read -p "🔹 是否启用豆包模型 (doubao-seed-2.0-pro)? [y/N]: " use_doubao
if [[ $use_doubao =~ ^[Yy]$ ]]; then
    read -p "请输入火山引擎 API Key: " DOUBAO_API_KEY
    echo "  ✓ 豆包模型已配置"
    DOUBAO_ENABLED="true"
else
    echo "  ✗ 豆包模型已跳过"
    DOUBAO_ENABLED="false"
    DOUBAO_API_KEY=""
fi

# Qwen
echo ""
read -p "🔹 是否启用 Qwen 模型 (qwen3.5-plus)? [y/N]: " use_qwen
if [[ $use_qwen =~ ^[Yy]$ ]]; then
    read -p "请输入阿里云 API Key: " QWEN_API_KEY
    echo "  ✓ Qwen 模型已配置"
    QWEN_ENABLED="true"
else
    echo "  ✗ Qwen 模型已跳过"
    QWEN_ENABLED="false"
    QWEN_API_KEY=""
fi

# GLM
echo ""
read -p "🔹 是否启用 GLM-4-Flash? [y/N]: " use_glm
if [[ $use_glm =~ ^[Yy]$ ]]; then
    read -p "请输入智谱 AI API Key: " GLM_API_KEY
    echo "  ✓ GLM-4-Flash 已配置 (限流 10 次/分钟)"
    GLM_ENABLED="true"
else
    echo "  ✗ GLM-4-Flash 已跳过"
    GLM_ENABLED="false"
    GLM_API_KEY=""
fi

# Step 3.5 Flash
echo ""
read -p "🔹 是否启用 Step 3.5 Flash (OpenRouter)? [y/N]: " use_step
if [[ $use_step =~ ^[Yy]$ ]]; then
    read -p "请输入 OpenRouter API Key: " STEP_API_KEY
    echo "  ✓ Step 3.5 Flash 已配置 (限流 60 次/分钟)"
    STEP_ENABLED="true"
else
    echo "  ✗ Step 3.5 Flash 已跳过"
    STEP_ENABLED="false"
    STEP_API_KEY=""
fi

# ========== 2. Agent 命名方案 ==========
echo ""
echo "🏷️  第二步：Agent 命名方案"
echo "----------------------------------------"
echo ""
echo "请选择命名方案："
echo "  1) 星宿版 (默认) - 承影/天枢/天璇/天玑/天权/开阳/摇光/玉衡"
echo "  2) 职能版 - 主理/调度/开发/数据/业务/内容/安全/备用"
echo "  3) 英文版 - Prime/Coordinator/Dev/Data/Business/Content/Security/Reserve"
echo "  4) 自定义 - 手动输入每个 Agent 的名称"
echo ""
read -p "请输入选择 [1-4]: " name_choice

case $name_choice in
    1)
        SCHEME="star"
        PRIME_NAME="承影"
        COORDINATOR_NAME="天枢"
        DEV_NAME="天璇"
        DATA_NAME="天玑"
        BUSINESS_NAME="天权"
        CONTENT_NAME="开阳"
        SECURITY_NAME="摇光"
        RESERVE_NAME="玉衡"
        echo "  ✓ 已选择：星宿版"
        ;;
    2)
        SCHEME="function"
        PRIME_NAME="主理"
        COORDINATOR_NAME="调度"
        DEV_NAME="开发"
        DATA_NAME="数据"
        BUSINESS_NAME="业务"
        CONTENT_NAME="内容"
        SECURITY_NAME="安全"
        RESERVE_NAME="备用"
        echo "  ✓ 已选择：职能版"
        ;;
    3)
        SCHEME="english"
        PRIME_NAME="Prime"
        COORDINATOR_NAME="Coordinator"
        DEV_NAME="Dev"
        DATA_NAME="Data"
        BUSINESS_NAME="Business"
        CONTENT_NAME="Content"
        SECURITY_NAME="Security"
        RESERVE_NAME="Reserve"
        echo "  ✓ 已选择：英文版"
        ;;
    4)
        SCHEME="custom"
        echo "  请输入每个 Agent 的名称："
        read -p "  主 Agent 名称： " PRIME_NAME
        read -p "  调度 Agent 名称： " COORDINATOR_NAME
        read -p "  开发 Agent 名称： " DEV_NAME
        read -p "  数据 Agent 名称： " DATA_NAME
        read -p "  业务 Agent 名称： " BUSINESS_NAME
        read -p "  内容 Agent 名称： " CONTENT_NAME
        read -p "  安全 Agent 名称： " SECURITY_NAME
        read -p "  备用 Agent 名称： " RESERVE_NAME
        echo "  ✓ 已选择：自定义命名"
        ;;
    *)
        echo "  ✗ 无效选择，使用默认星宿版"
        SCHEME="star"
        PRIME_NAME="承影"
        COORDINATOR_NAME="天枢"
        DEV_NAME="天璇"
        DATA_NAME="天玑"
        BUSINESS_NAME="天权"
        CONTENT_NAME="开阳"
        SECURITY_NAME="摇光"
        RESERVE_NAME="玉衡"
        ;;
esac

# ========== 3. 通知渠道配置 ==========
echo ""
echo "📬 第三步：通知渠道配置"
echo "----------------------------------------"
echo ""
echo "请选择每日简报发送渠道："
echo "  1) 飞书消息 (即时，推荐)"
echo "  2) 微信消息"
echo "  3) 短信通知"
echo "  4) 邮件通知"
echo "  5) 不需要每日简报"
echo ""
read -p "请输入选择 [1-5]: " notify_choice

case $notify_choice in
    1)
        DAILY_CHANNEL="feishu"
        DAILY_ENABLED="true"
        echo "  ✓ 已选择：飞书消息 (06:00 发送)"
        ;;
    2)
        DAILY_CHANNEL="wechat"
        DAILY_ENABLED="true"
        echo "  ✓ 已选择：微信消息 (06:00 发送)"
        ;;
    3)
        DAILY_CHANNEL="sms"
        DAILY_ENABLED="true"
        echo "  ✓ 已选择：短信通知 (06:00 发送)"
        ;;
    4)
        DAILY_CHANNEL="email"
        DAILY_ENABLED="true"
        read -p "  请输入接收邮箱： " EMAIL_ADDRESS
        echo "  ✓ 已选择：邮件通知 (发送至 $EMAIL_ADDRESS)"
        ;;
    5)
        DAILY_CHANNEL="none"
        DAILY_ENABLED="false"
        echo "  ✓ 已选择：关闭每日简报"
        ;;
    *)
        echo "  ✗ 无效选择，使用默认飞书消息"
        DAILY_CHANNEL="feishu"
        DAILY_ENABLED="true"
        ;;
esac

# ========== 生成配置文件 ==========
echo ""
echo "💾 正在生成配置文件..."

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

cat > "$CONFIG_FILE" << EOF
{
  "version": "1.0.0",
  "configured_at": "$TIMESTAMP",
  "models": {
    "local_qwen": {
      "enabled": $LOCAL_MODEL,
      "endpoint": "http://localhost:18080"
    },
    "doubao": {
      "enabled": $DOUBAO_ENABLED,
      "api_key": "$DOUBAO_API_KEY",
      "model_id": "doubao-seed-2.0-pro",
      "rate_limit": 1000
    },
    "qwen": {
      "enabled": $QWEN_ENABLED,
      "api_key": "$QWEN_API_KEY",
      "model_id": "qwen3.5-plus",
      "rate_limit": 1000
    },
    "glm": {
      "enabled": $GLM_ENABLED,
      "api_key": "$GLM_API_KEY",
      "model_id": "glm-4-flash",
      "rate_limit": 10
    },
    "step": {
      "enabled": $STEP_ENABLED,
      "api_key": "$STEP_API_KEY",
      "model_id": "stepfun/step-3.5-flash:free",
      "rate_limit": 60
    }
  },
  "agent_names": {
    "scheme": "$SCHEME",
    "names": {
      "prime": "$PRIME_NAME",
      "coordinator": "$COORDINATOR_NAME",
      "dev": "$DEV_NAME",
      "data": "$DATA_NAME",
      "business": "$BUSINESS_NAME",
      "content": "$CONTENT_NAME",
      "security": "$SECURITY_NAME",
      "reserve": "$RESERVE_NAME"
    }
  },
  "notification": {
    "daily_brief": {
      "enabled": $DAILY_ENABLED,
      "channel": "$DAILY_CHANNEL",
      "time": "06:00",
      "email": "${EMAIL_ADDRESS:-}"
    },
    "alerts": {
      "p0": {"channel": "sms", "immediate": true},
      "p1": {"channel": "$DAILY_CHANNEL", "within_minutes": 10},
      "p2": {"channel": "$DAILY_CHANNEL", "daily_brief": true},
      "p3": {"channel": "log", "notify": false}
    }
  }
}
EOF

echo "  ✓ 配置文件已生成：$CONFIG_FILE"

# ========== 验证配置 ==========
echo ""
echo "✅ 配置完成！正在验证..."
echo ""
echo "📋 配置摘要："
echo "----------------------------------------"
echo "模型配置:"
[[ $LOCAL_MODEL == "true" ]] && echo "  ✓ 本地 Qwen1.5-1.8B"
[[ $DOUBAO_ENABLED == "true" ]] && echo "  ✓ 豆包 doubao-seed-2.0-pro"
[[ $QWEN_ENABLED == "true" ]] && echo "  ✓ Qwen qwen3.5-plus"
[[ $GLM_ENABLED == "true" ]] && echo "  ✓ GLM-4-Flash"
[[ $STEP_ENABLED == "true" ]] && echo "  ✓ Step 3.5 Flash"
echo ""
echo "Agent 命名方案：$SCHEME 版"
echo "  主 Agent: $PRIME_NAME"
echo "  调度 Agent: $COORDINATOR_NAME"
echo "  开发 Agent: $DEV_NAME"
echo "  数据 Agent: $DATA_NAME"
echo "  业务 Agent: $BUSINESS_NAME"
echo "  内容 Agent: $CONTENT_NAME"
echo "  安全 Agent: $SECURITY_NAME"
echo "  备用 Agent: $RESERVE_NAME"
echo ""
echo "通知渠道:"
if [[ $DAILY_ENABLED == "true" ]]; then
    echo "  ✓ 每日简报：$DAILY_CHANNEL (06:00)"
else
    echo "  ✗ 每日简报：已关闭"
fi
echo "----------------------------------------"
echo ""
echo "🎉 配置向导完成！"
echo ""
echo "下一步："
echo "  1. 运行验证：./verify.sh"
echo "  2. 启动服务：openclaw gateway restart"
echo "  3. 测试对话：openclaw send '你好'"
echo ""
echo "如需重新配置，请再次运行：./configure.sh"
echo ""
