#!/usr/bin/env bash
# 打包「A股复盘 agent 的整颗脑」到指定目录（如移动硬盘）
# 用法: bash scripts/make_brain_backup.sh "/Volumes/My Precious/agent-brain-20261217"
set -euo pipefail

DEST="${1:?用法: make_brain_backup.sh <目标目录>}"
SRC="$HOME/feasibility-analysis-strategy"
MEM_PROJECT="$HOME/.codebuddy/projects/Users-yntwt-feasibility-analysis-strategy/memory"
MEM_GLOBAL="$HOME/.codebuddy/memery"
WB="$HOME/.workbuddy"
SKILLS_SRC="$HOME/.agents/skills"
LEGACY="$HOME/WorkBuddy/Claw"
SKILL_LIST="akshare neodata-financial-search news-aggregator-skill openviking tavily-search tushare"

if [ ! -d "$SRC" ]; then echo "找不到工作区 $SRC"; exit 1; fi
if [ ! -d "$(dirname "$DEST")" ]; then echo "目标父目录不存在: $(dirname "$DEST")"; exit 1; fi

echo "[1/9] 建目录 $DEST"
mkdir -p "$DEST"/{01_workspace,02_data,04_memory/{codebuddy_project_memory,codebuddy_global_memery,workbuddy_memory},05_workbuddy/{config,projects},06_skills,07_legacy}

echo "[2/9] 工作区（排除 .git / node_modules / data / __pycache__ / .DS_Store）"
rsync -a --delete \
  --exclude '.git' --exclude 'node_modules' --exclude 'data' --exclude '__pycache__' --exclude '.DS_Store' \
  "$SRC/" "$DEST/01_workspace/"

echo "[3/9] data/ 原始数据"
rsync -a --delete "$SRC/data/" "$DEST/02_data/"

echo "[4/9] git bundle（完整历史，可离线恢复）"
git -C "$SRC" bundle create "$DEST/03_git.bundle" --all >/dev/null 2>&1 || echo "（bundle 生成失败，可改用 git clone 远端）"

echo "[5/9] codebuddy 记忆"
[ -d "$MEM_PROJECT" ] && rsync -a --delete "$MEM_PROJECT/" "$DEST/04_memory/codebuddy_project_memory/"
[ -d "$MEM_GLOBAL" ] && rsync -a --delete "$MEM_GLOBAL/" "$DEST/04_memory/codebuddy_global_memery/"
[ -d "$WB/memory" ] && rsync -a --delete "$WB/memory/" "$DEST/04_memory/workbuddy_memory/"

echo "[6/9] workbuddy 身份 + 配置 + 会话"
for f in SOUL.md IDENTITY.md USER.md BOOTSTRAP.md; do
  [ -f "$WB/$f" ] && cp "$WB/$f" "$DEST/05_workbuddy/"
done
for f in settings.json mcp.json expert-history.json; do
  [ -f "$HOME/.codebuddy/$f" ] && cp "$HOME/.codebuddy/$f" "$DEST/05_workbuddy/config/"
done
[ -f "$HOME/.agents/.skill-lock.json" ] && cp "$HOME/.agents/.skill-lock.json" "$DEST/05_workbuddy/config/"
[ -d "$WB/projects" ] && rsync -a --delete "$WB/projects/" "$DEST/05_workbuddy/projects/"
[ -f "$WB/workbuddy.db" ] && cp "$WB/workbuddy.db" "$DEST/05_workbuddy/"

echo "[7/9] 6 个技能（真实文件，解引用符号链接）"
for s in $SKILL_LIST; do
  if [ -d "$SKILLS_SRC/$s" ]; then rsync -aL "$SKILLS_SRC/$s/" "$DEST/06_skills/$s/"; fi
done

echo "[8/9] 旧任务库（Claw）"
[ -d "$LEGACY" ] && rsync -a --delete "$LEGACY/" "$DEST/07_legacy/Claw/"

echo "[9/9] 说明文件 + 清单 + 校验和"
[ -f "$SRC/scripts/brain_backup_README.md" ] && cp "$SRC/scripts/brain_backup_README.md" "$DEST/00_START_HERE.md"
[ -f "$SRC/scripts/brain_restore.sh" ] && cp "$SRC/scripts/brain_restore.sh" "$DEST/08_restore.sh" && chmod +x "$DEST/08_restore.sh"

{
  echo "# 清单 · $(date '+%Y-%m-%d %H:%M')"
  echo
  echo "| 目录 | 文件数 | 大小 |"
  echo "|---|---:|---:|"
  for d in 01_workspace 02_data 04_memory 05_workbuddy 06_skills 07_legacy; do
    n=$(find "$DEST/$d" -type f 2>/dev/null | wc -l | tr -d ' ')
    s=$(du -sh "$DEST/$d" 2>/dev/null | cut -f1)
    echo "| $d | $n | $s |"
  done
  echo
  echo "01_workspace 内：复盘 md $(ls "$DEST/01_workspace"/A股*.md 2>/dev/null | wc -l | tr -d ' ') 篇，复盘 html $(ls "$DEST/01_workspace"/复盘html/*.html 2>/dev/null | wc -l | tr -d ' ') 篇，scripts $(ls "$DEST/01_workspace"/scripts 2>/dev/null | wc -l | tr -d ' ') 个，.codebuddy/memory $(ls "$DEST/01_workspace"/.codebuddy/memory 2>/dev/null | wc -l | tr -d ' ') 个。"
  echo "02_data：$(ls -d "$DEST"/02_data/*/ 2>/dev/null | wc -l | tr -d ' ') 个交易日目录。"
  echo "03_git.bundle：$(du -sh "$DEST/03_git.bundle" 2>/dev/null | cut -f1)，$(git -C "$SRC" log --oneline | wc -l | tr -d ' ') 条提交。"
  echo "05_workbuddy/projects：$(ls -d "$DEST"/05_workbuddy/projects/*/ 2>/dev/null | wc -l | tr -d ' ') 个会话目录。"
} > "$DEST/MANIFEST.md"

( cd "$DEST" && find . -type f ! -name MANIFEST.sha256 -print0 | sort -z | xargs -0 shasum -a 256 > MANIFEST.sha256 2>/dev/null || true )

echo "完成：$DEST"
du -sh "$DEST"
