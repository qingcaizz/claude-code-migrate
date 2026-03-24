#!/bin/bash
# Claude Code 配置备份脚本
# 用法：bash ~/.claude/skills/claude-code-migrate/scripts/backup.sh [输出路径]

OUTPUT="${1:-$HOME/claude-backup.tar.gz}"
CLAUDE_DIR="$HOME/.claude"

echo "📦 开始备份 Claude Code 配置..."
echo "   源目录：$CLAUDE_DIR"
echo "   输出文件：$OUTPUT"

# 检查 .claude 目录是否存在
if [ ! -d "$CLAUDE_DIR" ]; then
  echo "❌ 错误：未找到 $CLAUDE_DIR 目录"
  exit 1
fi

# 如果已有同名文件，先删除
[ -f "$OUTPUT" ] && rm "$OUTPUT"

# 打包（排除敏感文件和可重建内容）
cd "$HOME" && tar -czf "$OUTPUT" \
  --exclude='.claude/.credentials.json' \
  --exclude='.claude/xhs-cookies.json' \
  --exclude='.claude/plugins/cache' \
  --exclude='.claude/plugins/marketplaces' \
  --exclude='.claude/sessions' \
  --exclude='.claude/cache' \
  --exclude='.claude/statsig' \
  --exclude='.claude/telemetry' \
  --exclude='.claude/stats-cache.json' \
  --exclude='.claude/history.jsonl' \
  --exclude='.claude/paste-cache' \
  --exclude='.claude/shell-snapshots' \
  --exclude='.claude/usage-data' \
  --exclude='.claude/backups' \
  --exclude='.claude/debug' \
  --exclude='**/node_modules' \
  --exclude='**/.venv' \
  --exclude='.claude/projects/*/sessions' \
  .claude/

EXIT_CODE=$?
if [ $EXIT_CODE -ne 0 ]; then
  echo "❌ 打包失败（exit code: $EXIT_CODE）"
  exit $EXIT_CODE
fi

echo ""
echo "✅ 打包完成：$(ls -lh "$OUTPUT" | awk '{print $5}') "
echo ""

# === 安全验证 ===
echo "🔍 验证备份内容..."

# 1. memory 必须在包内
MEMORY_COUNT=$(tar -tzf "$OUTPUT" 2>/dev/null | grep "memory/MEMORY.md" | wc -l)
if [ "$MEMORY_COUNT" -gt 0 ]; then
  echo "   ✓ auto-memory 记忆文件已包含（${MEMORY_COUNT} 个）"
else
  echo "   ⚠️  未找到 memory/MEMORY.md，记忆可能丢失"
fi

# 2. 凭据不能在包内
if tar -tzf "$OUTPUT" 2>/dev/null | grep -q "\.credentials\.json"; then
  echo "   ❌ 警告：.credentials.json 在包内！请手动删除后重新打包"
else
  echo "   ✓ API 凭据未包含（安全）"
fi

# 3. node_modules 检查
NM_COUNT=$(tar -tzf "$OUTPUT" 2>/dev/null | grep "node_modules" | wc -l)
if [ "$NM_COUNT" -gt 0 ]; then
  echo "   ⚠️  发现 node_modules 文件（${NM_COUNT} 个），可能未完全排除"
else
  echo "   ✓ node_modules 未包含"
fi

echo ""
echo "📋 备份完成！将以下文件复制到新机器："
echo "   $OUTPUT"
echo "   参见 restore-checklist.md 完成恢复步骤"
