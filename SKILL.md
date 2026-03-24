---
name: claude-code-migrate
description: 迁移或备份 Claude Code 配置到新机器。触发词：迁移 Claude Code、移植配置、备份 Claude、换电脑、新机器配置。执行两步流程：备份（scripts/backup.sh）→ 恢复（references/restore-checklist.md）。
---

# Claude Code 配置迁移

将当前机器的 Claude Code 配置（插件、Skills、设置、记忆）打包，迁移到新机器。

## 两步流程

### 步骤一：备份（旧机器执行）

运行打包脚本：

```bash
bash ~/.claude/skills/claude-code-migrate/scripts/backup.sh
```

脚本会在 `~/` 下生成 `claude-backup.tar.gz`，并自动验证关键内容。

**安全规则（已内置在脚本中）：**
- 排除 `.credentials.json`（新机器重新 `claude login`）
- 排除 `xhs-cookies.json` 等 cookies（新机器重新登录）
- 排除 `plugins/cache` 和 `plugins/marketplaces`（重装插件后自动生成）
- 排除 `**/node_modules` 和 `**/.venv`（新机器 `npm install`/`pip install` 重建）
- 排除 `sessions/`、`history.jsonl`（历史会话，无需迁移）
- ⚠️ **不排除** `projects/.../memory/`（包含 auto-memory 记忆，必须保留）

### 步骤二：恢复（新机器执行）

参见 `references/restore-checklist.md` 逐步操作。

核心流程：
1. 解压备份：`tar -xzf claude-backup.tar.gz -C ~/`
2. 安装 Claude Code CLI：`npm install -g @anthropic-ai/claude-code`
3. 登录：`claude login`
4. 重装插件（见 checklist）
5. 重建 skills 依赖
6. 若用户名不同，替换配置中的绝对路径

## 常见坑

| 坑 | 原因 | 避免方法 |
|----|------|----------|
| memory 丢失 | `--exclude='.claude/projects'` 把 memory 也排除了 | 脚本只排除 `projects/*/sessions`，保留 memory |
| 凭据泄露 | `.credentials.json` 被打进压缩包 | 脚本已排除，新机器重新登录 |
| 包体积过大 | `node_modules`/`.venv` 被打包 | 脚本已排除，新机器重建 |
| statusLine 报错 | Bun 绝对路径不同 | 参见 checklist 第七步 |
