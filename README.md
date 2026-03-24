# claude-code-migrate

将 Claude Code 配置完整迁移到新机器的 Skill，沉淀自实际迁移经验（踩坑版）。

## 解决什么问题

直接 `tar -czf backup.tar.gz ~/.claude/` 会有 3 个坑：

| 坑 | 后果 |
|----|------|
| 没排除 `projects/` | auto-memory 记忆一起没了 |
| 没排除 `.credentials.json` | API 凭据暴露在压缩包里 |
| 没排除 `node_modules`/`.venv` | 包体积虚胖 130MB+ |

本 Skill 内置了正确的排除规则，并在打包后自动验证。

## 使用方式

### 在 Claude Code 中触发

说"帮我备份 Claude Code 配置"或"我要迁移到新机器"，Skill 会自动激活并引导你完成备份 → 恢复两步流程。

### 直接运行备份脚本

```bash
bash ~/.claude/skills/claude-code-migrate/scripts/backup.sh
# 输出：~/claude-backup.tar.gz
```

支持自定义输出路径：

```bash
bash ~/.claude/skills/claude-code-migrate/scripts/backup.sh /path/to/mybackup.tar.gz
```

### 新机器恢复

参见 [references/restore-checklist.md](references/restore-checklist.md)，逐步完成：解压 → 安装 CLI → 登录 → 重装插件 → 重建依赖。

## 备份内容

**包含 ✓**
- `CLAUDE.md`、`settings.json`、`settings.local.json`
- `skills/`（代码，不含依赖）、`commands/`、`agents/`、`hooks/`
- `projects/.../memory/`（所有跨会话记忆，**关键**）
- `github-trending/`、`tasks/`、`todos/`、`get-shit-done/`
- `statusline.ps1` / `statusline.sh`

**不包含 ✗**（需新机器重新操作）
- `.credentials.json` → `claude login`
- `xhs-cookies.json` → 重新登录小红书
- `plugins/cache`、`plugins/marketplaces` → 重装插件自动生成
- `skills/*/node_modules` → `npm install`
- `skills/notebooklm/.venv` → `pip install -r requirements.txt`
- `sessions/`、`history.jsonl` → 历史会话，无需迁移

## 安装此 Skill

```bash
npx skills add https://github.com/qingcaizz/claude-code-migrate
```
