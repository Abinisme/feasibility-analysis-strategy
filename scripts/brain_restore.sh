#!/usr/bin/env bash
# 在新 Mac 上恢复 brain bundle
# 用法: bash 08_restore.sh <bundle目录> [workspace目标目录，默认 ~/feasibility-analysis-strategy]
set -euo pipefail

BUNDLE="${1:-$(cd "$(dirname "$0")" && pwd)}"
DEST="${2:-$HOME/feasibility-analysis-strategy}"

echo "bundle: $BUNDLE"
echo "workspace -> $DEST"
mkdir -p "$DEST"

echo "[1/5] 工作区..."
rsync -a "$BUNDLE/01_workspace/" "$DEST/"

echo "[2/5] data/..."
if [ -d "$BUNDLE/02_data" ]; then
  mkdir -p "$DEST/data"
  rsync -a "$BUNDLE/02_data/" "$DEST/data/"
fi

echo "[3/5] codebuddy 记忆..."
mkdir -p "$HOME/.codebuddy/projects/Users-yntwt-feasibility-analysis-strategy/memory" "$HOME/.codebuddy/memery"
[ -d "$BUNDLE/04_memory/codebuddy_project_memory" ] && rsync -a "$BUNDLE/04_memory/codebuddy_project_memory/" "$HOME/.codebuddy/projects/Users-yntwt-feasibility-analysis-strategy/memory/"
[ -d "$BUNDLE/04_memory/codebuddy_global_memery" ] && rsync -a "$BUNDLE/04_memory/codebuddy_global_memery/" "$HOME/.codebuddy/memery/"

echo "[4/5] workbuddy 身份与会话..."
mkdir -p "$HOME/.workbuddy/memory" "$HOME/.workbuddy/projects"
for f in SOUL.md IDENTITY.md USER.md BOOTSTRAP.md; do
  [ -f "$BUNDLE/05_workbuddy/$f" ] && cp "$BUNDLE/05_workbuddy/$f" "$HOME/.workbuddy/$f"
done
[ -d "$BUNDLE/04_memory/workbuddy_memory" ] && rsync -a "$BUNDLE/04_memory/workbuddy_memory/" "$HOME/.workbuddy/memory/"
[ -d "$BUNDLE/05_workbuddy/projects" ] && rsync -a "$BUNDLE/05_workbuddy/projects/" "$HOME/.workbuddy/projects/"
[ -f "$BUNDLE/05_workbuddy/workbuddy.db" ] && cp "$BUNDLE/05_workbuddy/workbuddy.db" "$HOME/.workbuddy/"
[ -d "$BUNDLE/05_workbuddy/config" ] && mkdir -p "$HOME/.codebuddy" && cp -n "$BUNDLE/05_workbuddy/config/"*.json "$HOME/.codebuddy/" 2>/dev/null || true

echo "[5/5] 技能..."
mkdir -p "$HOME/.agents/skills"
if [ -d "$BUNDLE/06_skills" ]; then
  for d in "$BUNDLE/06_skills"/*/; do
    [ -d "$d" ] && cp -R "$d" "$HOME/.agents/skills/" 2>/dev/null || true
  done
fi

echo
echo "恢复完成。"
echo "提示：TUSHARE_TOKEN / neodata token 没有打包，需要在新机器上重新配置："
echo "  export TUSHARE_TOKEN=xxx   （写进 ~/.zshrc 或 ~/.bash_profile）"
echo "  重新登录 WorkBuddy / CodeBuddy 以恢复登录态"
