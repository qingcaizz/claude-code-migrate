# 新机器恢复清单

## 第一步：解压备份
```bash
tar -xzf claude-backup.tar.gz -C ~/
```

## 第二步：安装 Claude Code CLI
```bash
npm install -g @anthropic-ai/claude-code
```

## 第三步：登录账号
```bash
claude login
```
> 凭据未包含在备份包中，必须重新登录。

## 第四步：重装插件
```bash
npx skills add superpowers@claude-plugins-official
npx skills add double-shot-latte@superpowers-marketplace
npx skills add claude-mem@thedotmack
npx skills add frontend-design@claude-plugins-official
npx skills add fullstack-dev-skills@fullstack-dev-skills
npx skills add claude-hud@claude-hud
```

## 第五步：重建 skills 依赖
```bash
# gstack skill（如已安装）
cd ~/.claude/skills/gstack && npm install

# notebooklm skill（如已安装）
cd ~/.claude/skills/notebooklm && pip install -r requirements.txt
```

## 第六步：MCP 服务器
以下 MCP 首次使用时自动安装，无需手动操作：
- `browser-mcp` → `npx @browsermcp/mcp@latest`
- `chrome-devtools` → `npx chrome-devtools-mcp@latest`
- `playwright` → `npx @playwright/mcp@latest`
- `claude-mem` → 随插件自动配置

> ⚠️ **Pencil MCP** 需要单独安装 Pencil 桌面应用，安装后 MCP 自动注册。

## 第七步：安装运行时依赖
```bash
# Bun（claude-hud statusline 依赖）
curl -fsSL https://bun.sh/install | bash

# GitHub CLI（可选）
winget install --id GitHub.cli   # Windows
brew install gh                   # macOS
```

## 第八步：修复绝对路径（仅用户名不同时）
如果新机器的用户名与旧机器不同，需要替换配置中的旧用户名：

```bash
# 替换 settings.json 中的 Bun 路径（macOS/Linux）
OLD_USER="旧用户名"
NEW_USER="$(whoami)"
sed -i "s|/Users/$OLD_USER/|/Users/$NEW_USER/|g" ~/.claude/settings.json
sed -i "s|/Users/$OLD_USER/|/Users/$NEW_USER/|g" ~/.claude/settings.local.json

# Windows：手动搜索替换 "旧用户名" 为新用户名
```

## 验证

```bash
# 确认 MCP 服务器连接正常
claude mcp list

# 启动 Claude Code，确认 statusLine 正常显示
claude

# 测试 skill 是否可用（在 Claude Code 中执行）
# /github-trending-tracker
```

## 备份包包含 / 不包含

| 包含 ✓ | 不包含 ✗ |
|--------|----------|
| CLAUDE.md（全局指令）| .credentials.json（重新登录）|
| settings.json / settings.local.json | xhs-cookies.json（重新登录）|
| skills/（代码，不含依赖）| plugins/cache（重装后自动生成）|
| commands/、agents/、hooks/ | skills/*/node_modules（npm install 重建）|
| projects/.../memory/（所有记忆）| skills/notebooklm/.venv（pip install 重建）|
| github-trending/（历史报告）| sessions/（历史会话）|
| tasks/lessons.md（经验教训）| history.jsonl（命令历史）|
| todos/、get-shit-done/ | |
| statusline.ps1 / statusline.sh | |
