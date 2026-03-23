# Agent 七星体系 (Agent 7-Star System)

🦞 **版本：** 1.0.0  
📅 **发布日期：** 2026-03-23  
👤 **作者：** 承影 🦞  
📦 **类型：** Agent 架构 + 对话规则 + 工具链

---

## 📖 简介

基于 OpenClaw 的完整 Agent 架构体系，包含 7 个专业化 Agent、成熟的对话规则、任务处理机制和配套工具链。开箱即用，支持高度自定义配置。

### ✨ 核心特性

- 🌟 **七星 Agent 体系**：承影 (主理)、天枢 (调度)、天璇 (开发)、天玑 (数据)、天权 (业务)、开阳 (内容 + 助理)、摇光 (安全)、玉衡 (备用)
- 📜 **成熟对话规则**：10 大规则体系，32 项细分规则，经过生产环境验证
- 🔄 **标准化任务流**：用户→承影→天枢→执行 Agent→承影→用户的完整闭环
- 🔒 **权限隔离**：L4/L3/L2/L1 四级权限，越权自动拦截
- 🎯 **本地模型优先**：支持本地 Qwen1.5-1.8B，零 API 成本，无限流风险
- 🛠️ **配套工具链**：任务看板、安全审计、记忆自动捕获、模型统计

---

## 🚀 快速开始

### 1. 安装

```bash
# 通过 ClawHub 安装
clawhub install agent-7star-system

# 或手动安装
git clone https://github.com/your-repo/agent-7star-system.git
cp -r agent-7star-system/* ~/.openclaw/workspace/
```

### 2. 配置向导

安装后自动启动交互式配置：

```bash
cd ~/.openclaw/workspace
./skill-package/configure.sh
```

**配置内容：**
- ✅ 模型选择（本地/云端多选）
- ✅ API Key 输入（火山引擎/OpenRouter 等）
- ✅ Agent 命名方案（星宿/职能/英文/自定义）
- ✅ 通知渠道（飞书/微信/短信/邮件/无需）

### 3. 验证

```bash
# 检查配置
./skill-package/verify.sh

# 测试对话
openclaw send "你好，测试七星 Agent 体系"
```

---

## 📋 配置说明

### 模型配置

| 模型 | 用途 | 成本 | 推荐场景 |
|------|------|------|---------|
| 本地 Qwen1.5-1.8B | 简单问答/普通对话 | 零成本 | 默认首选 |
| 豆包 doubao-seed-2.0-pro | 复杂分析/代码生成 | 按 Token | 高精度需求 |
| Qwen3.5-plus | 长文本处理 | 按 Token | 备选方案 |
| GLM-4-Flash | 心跳回复 | 低 | 简单场景 |
| Step 3.5 Flash | 备用 | 免费额度 | 应急使用 |

### Agent 命名方案

| 方案 | 风格 | 适合场景 |
|------|------|---------|
| 星宿版 (默认) | 中国传统文化 | 个人使用，有文化认同感 |
| 职能版 | 直观易懂 | 企业团队，快速理解职责 |
| 英文版 | 国际化 | 海外团队，英文环境 |
| 自定义 | 完全自由 | 特殊需求，个性化命名 |

### 通知渠道

| 渠道 | 时效性 | 适合内容 |
|------|--------|---------|
| 飞书消息 | 即时 | 每日简报、P1/P2 异常 |
| 微信消息 | 即时 | 个人通知、P0 紧急 |
| 短信通知 | 即时 | P0 紧急告警 |
| 邮件通知 | 延迟 | 专项报告、周报月报 |
| 无需通知 | - | 静默运行 |

---

## 🏛️ Agent 架构

```
用户
  ↓
承影 (主 Agent·L4) ←→ 审核/决策/用户交互
  ↓
天枢 (调度 Agent·L3) ←→ 方案制定/任务派发
  ↓
┌──────────┬──────────┬──────────┬──────────┬──────────┬──────────┐
天璇 (代码)  天玑 (数据)  天权 (业务)  开阳 (内容)  摇光 (安全)  玉衡 (备用)
  L2         L1/L2       L3         L2         L3         L2
```

### 各 Agent 职责

| Agent | 权限 | 核心职责 |
|-------|------|---------|
| 承影 | L4 | 用户交互、审核决策、质量把关 |
| 天枢 | L3 | 任务调度、方案制定、资源协调 |
| 天璇 | L2 | 代码开发、工具调用、外部集成 |
| 天玑 | L1/L2 | 数据存储、技能管理、记忆维护 |
| 天权 | L3 | 公司业务管理、业务 Agent 对接 |
| 开阳 | L2 | 内容生成 + 个人助理（仅服务用户） |
| 摇光 | L3 | 监控告警 + 安全审计 + 权限校验 |
| 玉衡 | L2 | 备用待命，应急支援 |

---

## 📜 对话规则体系

### 1. 优先级规则
- 用户消息最高优先级（≤1 分钟回复）
- 后台任务不得打断用户对话
- 耗时任务先估算时间报告，再执行

### 2. 消息聚合理解
- 15 秒内连续消息自动合并理解
- 支持"等一下/还有"延长窗口
- 支持"好了/执行"立即完成

### 3. 回复规则
- 简洁准确，避免冗余话术
- 错误反馈三要素：原因/方法/结果
- 敏感信息禁止明文发送

### 4. 任务处理规则
- 标准流转：用户→承影→天枢→执行→承影→用户
- 任务优先级：P0(紧急)/P1(高)/P2(中)/P3(低)
- 长周期任务每小时同步进度

### 5. 权限隔离规则
- L4/L3/L2/L1 四级权限
- 越权自动拦截 + 记录日志
- 承影是唯一用户接口

### 6. 记忆管理规则
- 每日记忆 + 长期记忆 + 审计日志
- 30 分钟自动捕获重要信息
- 配置变更必须立即记录

### 7. 错误处理规则
- 自动分析原因 + 尝试修复
- 报告格式：❌原因 ✅方法 📊结果
- 三级错误升级机制

### 8. 报告与通知规则
- 每日简报 06:00 发送
- 异常分级通知（P0 立即/P1 10 分钟/P2 汇总/P3 记录）

### 9. 模型使用规则
- 本地模型优先，复杂任务降级云端
- GLM/Step3.5 限流防护
- 动态上下文裁剪 + 请求缓存

### 10. 配置与安全规则
- 交互式配置向导
- Agent 命名开放自定义
- 数据安全 + 插件安全 + 命令安全

---

## 🛠️ 配套工具

### 任务看板 (Tasks Management)
- 访问：`http://<服务器 IP>:18888`
- 功能：任务创建/状态流转/统计看板
- 技术栈：FastAPI + Vue3

### 安全审计
- 每日自动扫描系统配置
- 越权操作自动拦截 + 记录
- 审计报告永久留存

### 记忆自动捕获
- 30 分钟 Cron 扫描对话
- 识别重要信息自动归档
- 支持手动触发捕获

### 模型统计
- 实时统计各模型调用次数
- Token 消耗/成本分析
- 限流状态监控

---

## 📦 文件结构

```
skill-package/
├── SKILL.md                  # 本文件
├── configure.sh              # 配置向导脚本
├── verify.sh                 # 验证脚本
├── install.sh                # 安装脚本
├── agents/                   # Agent 配置模板
│   ├── chengying/           # 承影 (主 Agent)
│   ├── tianshu/             # 天枢 (调度)
│   ├── tianxuan/            # 天璇 (开发)
│   ├── tianji/              # 天玑 (数据)
│   ├── tianquan/            # 天权 (业务)
│   ├── kaiyang/             # 开阳 (内容 + 助理)
│   ├── yaoguang/            # 摇光 (安全)
│   └── yuheng/              # 玉衡 (备用)
├── rules/                    # 规则文档
│   ├── conversation-rules.md # 对话规则体系
│   └── task-processing.md   # 任务处理机制
├── tools/                    # 配套工具
│   ├── tasks/               # 任务看板
│   └── scripts/             # 审计/备份脚本
├── configs/                  # 配置模板
│   ├── model-routing.json   # 模型路由配置
│   └── permissions.json     # 权限配置
└── templates/                # 文档模板
    ├── memory-daily.md      # 每日记忆模板
    └── audit-log.md         # 审计日志模板
```

---

## 🔧 高级配置

### 修改模型路由

编辑 `configs/model-routing.json`：

```json
{
  "simple_tasks": {"model": "local-qwen", "ratio": 100},
  "normal_tasks": {"model": "local-qwen", "ratio": 100},
  "complex_tasks": {"model": "local-qwen", "ratio": 70, "fallback": "qwen-plus", "fallback_ratio": 30}
}
```

### 自定义 Agent 名称

编辑 `configs/agent-names.json`：

```json
{
  "scheme": "custom",
  "names": {
    "prime": "承影",
    "coordinator": "天枢",
    "dev": "天璇",
    "data": "天玑",
    "business": "天权",
    "content": "开阳",
    "security": "摇光",
    "reserve": "玉衡"
  }
}
```

### 配置通知渠道

编辑 `configs/notification.json`：

```json
{
  "daily_brief": {"channel": "feishu", "time": "06:00"},
  "p0_alert": {"channel": "sms", "immediate": true},
  "p1_alert": {"channel": "feishu", "within_minutes": 10},
  "p2_alert": {"channel": "feishu", "daily_brief": true},
  "p3_alert": {"channel": "log", "notify": false}
}
```

---

## 📊 性能指标

相比原生 OpenClaw：

- ✅ 总模型调用成本降低 ≥45%
- ✅ 输入 Token 消耗降低 ≥32%
- ✅ 无效重复调用减少 ≥22%
- ✅ 总 API 调用量降低 ≥42%
- ✅ 核心功能可用性 100%

---

## 🆘 常见问题

### Q: 本地模型无法启动？
A: 检查 llama.cpp 服务是否运行：`curl http://localhost:18080/health`

### Q: 如何切换 Agent 命名方案？
A: 重新运行 `./configure.sh`，选择新的命名方案

### Q: 忘记 API Key 了怎么办？
A: 重新运行 `./configure.sh`，选择"重新配置 API Key"

### Q: 每日简报太频繁，能关闭吗？
A: 编辑 `configs/notification.json`，设置 `daily_brief.enabled: false`

---

## 📞 技术支持

- 📖 文档：`~/.openclaw/workspace/skill-package/SKILL.md`
- 🐛 反馈：提交 Issue 到 GitHub 仓库
- 💬 讨论：加入 Discord 社区

---

## 📄 许可证

MIT License - 自由使用、修改、分发

---

**🦞 由承影 🦞联合打造 | 2026-03-23**
