#!/bin/bash
# ⚔️ 圆桌骑士 · 安装脚本
# 用法：./install.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "⚔️  圆桌骑士团 · 安装程序"
echo "========================"
echo ""

# 检查 OpenClaw 是否安装
if ! command -v openclaw &> /dev/null; then
    echo "❌ 未检测到 OpenClaw，请先安装："
    echo "   brew install openclaw"
    echo "   或访问：https://openclaw.ai"
    exit 1
fi

echo "✅ OpenClaw 已安装：$(openclaw --version)"
echo ""

# 检查是否已配置 API Key
echo "📋 检查 API Key 配置..."
MAIN_AUTH=$(find ~/.openclaw/agents -name auth-profiles.json 2>/dev/null | head -1)
if [[ -z "$MAIN_AUTH" ]]; then
    echo "⚠️  未检测到 API Key 配置"
    echo ""
    echo "请先配置至少一个 Agent 的 API Key："
    echo "   openclaw agents add king"
    echo ""
    read -p "配置完成后按回车继续..."
    MAIN_AUTH=$(find ~/.openclaw/agents -name auth-profiles.json 2>/dev/null | head -1)
    if [[ -z "$MAIN_AUTH" ]]; then
        echo "❌ 仍未检测到 API Key，退出安装"
        exit 1
    fi
fi
echo "✅ API Key 已配置"
echo ""

# 创建 Agent 工作空间
echo "🏰 创建骑士团工作空间..."
AGENTS=("king" "merlin" "lancelot" "gawain" "galahad")
AGENT_LABELS=("亚瑟王" "梅林" "兰斯洛特" "高文" "加拉哈德")

for i in "${!AGENTS[@]}"; do
    agent_id="${AGENTS[$i]}"
    agent_label="${AGENT_LABELS[$i]}"

    echo "   创建 ${agent_label} (${agent_id})..."

    # 检查是否已存在
    if [[ -d "$HOME/.openclaw/agents/$agent_id" ]]; then
        echo "   ⚠️  ${agent_label} 已存在，跳过创建"
        continue
    fi

    # 创建工作空间
    openclaw agents add "$agent_id" --non-interactive 2>/dev/null || {
        # 如果失败，手动创建目录结构
        mkdir -p "$HOME/.openclaw/agents/$agent_id/agent"
        mkdir -p "$HOME/.openclaw/agents/$agent_id/skills"
    }

    # 复制 SOUL.md
    if [[ -d "$HOME/.openclaw/agents/$agent_id" ]]; then
        cp "agents/$agent_id/SOUL.md" "$HOME/.openclaw/agents/$agent_id/" 2>/dev/null || true
    fi

    # 同步 API Key
    if [[ -n "$MAIN_AUTH" ]] && [[ -d "$HOME/.openclaw/agents/$agent_id/agent" ]]; then
        cp "$MAIN_AUTH" "$HOME/.openclaw/agents/$agent_id/agent/auth-profiles.json" 2>/dev/null || true
    fi
done

echo "✅ 骑士团工作空间创建完成"
echo ""

# 注册 Agent 到 openclaw.json
echo "📜 注册骑士团到 openclaw.json..."

OCLAW_CONFIG="$HOME/.openclaw/openclaw.json"

if [[ ! -f "$OCLAW_CONFIG" ]]; then
    echo "   创建 openclaw.json..."
    cat > "$OCLAW_CONFIG" << 'EOF'
{
  "agents": [],
  "permissions": {},
  "skills": {}
}
EOF
fi

# 使用 Python 脚本注册 Agent（更可靠）
python3 - << 'PYTHON_SCRIPT'
import json
import os
from pathlib import Path

config_path = Path.home() / '.openclaw' / 'openclaw.json'

# 读取配置
if config_path.exists():
    with open(config_path) as f:
        config = json.load(f)
else:
    config = {"agents": [], "permissions": {}, "skills": {}}

# 圆桌骑士定义
knights = [
    {"id": "king", "label": "亚瑟王", "description": "决策者/召集人"},
    {"id": "merlin", "label": "梅林", "description": "魔法/工具调用"},
    {"id": "lancelot", "label": "兰斯洛特", "description": "最强战力"},
    {"id": "gawain", "label": "高文", "description": "忠诚可靠"},
    {"id": "galahad", "label": "加拉哈德", "description": "质量检查"},
]

# 权限矩阵
permissions = {
    "king": ["merlin", "lancelot", "gawain", "galahad"],
    "merlin": ["king", "lancelot", "gawain", "galahad"],
    "lancelot": ["king", "merlin", "gawain", "galahad"],
    "gawain": ["king", "merlin", "lancelot", "galahad"],
    "galahad": ["king", "merlin", "lancelot", "gawain"],
}

# 添加 Agent
existing_ids = {a.get("id") for a in config.get("agents", [])}
for knight in knights:
    if knight["id"] not in existing_ids:
        config.setdefault("agents", []).append({
            "id": knight["id"],
            "label": knight["label"],
            "description": knight["description"],
            "allowAgents": permissions.get(knight["id"], []),
        })
        print(f"   注册 {knight['label']} ({knight['id']})")

# 保存配置
with open(config_path, "w") as f:
    json.dump(config, f, indent=2, ensure_ascii=False)

print("✅ 骑士团注册完成")
PYTHON_SCRIPT

echo ""

# 安装 Skills
echo "⚔️  安装骑士技能..."

SKILLS_DIR="$SCRIPT_DIR/skills"
if [[ -d "$SKILLS_DIR" ]]; then
    for skill_dir in "$SKILLS_DIR"/*/; do
        skill_name=$(basename "$skill_dir")
        echo "   安装技能：$skill_name"

        # 复制技能到各 Agent 的 skills 目录
        for agent_id in "${AGENTS[@]}"; do
            agent_skills="$HOME/.openclaw/agents/$agent_id/skills"
            if [[ -d "$agent_skills" ]]; then
                cp -r "$skill_dir" "$agent_skills/" 2>/dev/null || true
            fi
        done
    done
    echo "✅ 技能安装完成"
else
    echo "⚠️  技能目录不存在，跳过技能安装"
fi

echo ""

# 创建数据目录
echo "📁 初始化数据目录..."
mkdir -p "$SCRIPT_DIR/data"
mkdir -p "$SCRIPT_DIR/logs"
echo "✅ 数据目录初始化完成"
echo ""

# 输出使用说明
echo "========================"
echo "🎉 圆桌骑士团安装完成!"
echo ""
echo "📋 下一步:"
echo ""
echo "1. 启动 OpenClaw Gateway:"
echo "   openclaw gateway start"
echo ""
echo "2. 配置消息渠道 (可选):"
echo "   openclaw channels add --type feishu --agent king"
echo ""
echo "3. 下达任务:"
echo "   给 king Agent 发送消息即可"
echo ""
echo "⚔️  骑士团已就绪，随时准备出征!"
echo ""
