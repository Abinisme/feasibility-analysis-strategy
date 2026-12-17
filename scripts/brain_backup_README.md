# Agent 脑迁移包 · 2026-12-17

这个包把「一个负责 A 股深度复盘的 agent」的完整上下文打包：**工作区、记忆、workbuddy 身份与会话、技能、git 历史**。目标是：换一台机器，另一个 agent 读完这个包就能接着干活。

---

## 一、包里有什么

| 目录 | 内容 | 说明 |
|---|---|---|
| `00_START_HERE.md` | 本文件 | 先读这个 |
| `01_workspace/` | 复盘工作区 | 102 篇 `A股深度复盘_*.md`、181 篇 `复盘html/`、`复盘合集/`、`scripts/`（30 个脚本，含 `fetch_daily.py`、`md2html.js`）、`replay_index.html`、`.codebuddy/memory/`（47 篇每日操作记忆） |
| `02_data/` | `data/` 原始数据 | 50 个交易日目录，每天一份 `stocks_merged.csv` + 指数/资金流/融资余额/涨停表 |
| `03_git.bundle` | 完整 git 历史 | 192 条提交，可离线 `git clone` / `git unbundle` |
| `04_memory/` | 三层记忆 | 见下 |
| `05_workbuddy/` | workbuddy 身份与会话 | `SOUL.md` `IDENTITY.md` `USER.md` `BOOTSTRAP.md`、`memory/`、`config/`、`projects/`（会话记录）、`workbuddy.db` |
| `06_skills/` | 6 个技能 | akshare、tushare、neodata-financial-search、news-aggregator-skill、tavily-search、openviking |
| `07_legacy/` | 旧任务库 | `~/WorkBuddy/Claw/`（金融股票任务库 + 知识库） |
| `08_restore.sh` | 恢复脚本 | 在新 Mac 上一键放回原位 |
| `MANIFEST.md` / `MANIFEST.sha256` | 清单与校验 | 文件数、大小、哈希 |

### 04_memory 的三层

| 子目录 | 原路径 | 内容 |
|---|---|---|
| `codebuddy_project_memory/` | `~/.codebuddy/projects/Users-yntwt-feasibility-analysis-strategy/memory/` | `MEMORY.md` 索引 + 3 个主题文件（数据通道、交付偏好、持仓更新） |
| `codebuddy_global_memery/` | `~/.codebuddy/memery/` | 全局记忆（13KB，含用户画像/偏好） |
| `workbuddy_memory/` | `~/.workbuddy/memory/` | WorkBuddy 侧的 `*_memory.md`（8.7KB） |

工作区内部还有第四层：`01_workspace/.codebuddy/memory/`（47 篇按日期的操作记录），恢复后随工作区一起生效。

---

## 二、快速恢复（新 Mac，约 1 分钟）

```bash
# 假设移动硬盘挂在 /Volumes/My Precious
bash "/Volumes/My Precious/agent-brain-20261217/08_restore.sh" \
     "/Volumes/My Precious/agent-brain-20261217" \
     "$HOME/feasibility-analysis-strategy"
```

脚本会做四件事：工作区 → `~/feasibility-analysis-strategy/`；`02_data` → 工作区 `data/`；记忆 → `~/.codebuddy/...`；身份 → `~/.workbuddy/`；技能 → `~/.agents/skills/`。

## 三、手动恢复（5 步）

```bash
# 1. 工作区
rsync -a "/Volumes/My Precious/agent-brain-20261217/01_workspace/" ~/feasibility-analysis-strategy/
# 2. 数据
rsync -a "/Volumes/My Precious/agent-brain-20261217/02_data/" ~/feasibility-analysis-strategy/data/
# 3. 记忆
mkdir -p ~/.codebuddy/projects/Users-yntwt-feasibility-analysis-strategy/memory ~/.codebuddy/memery
rsync -a "/Volumes/My Precious/agent-brain-20261217/04_memory/codebuddy_project_memory/" ~/.codebuddy/projects/Users-yntwt-feasibility-analysis-strategy/memory/
rsync -a "/Volumes/My Precious/agent-brain-20261217/04_memory/codebuddy_global_memery/" ~/.codebuddy/memery/
# 4. workbuddy 身份（如有）
mkdir -p ~/.workbuddy/memory ~/.workbuddy/projects
cp "/Volumes/My Precious/agent-brain-20261217/05_workbuddy/"{SOUL.md,IDENTITY.md,USER.md,BOOTSTRAP.md} ~/.workbuddy/ 2>/dev/null
rsync -a "/Volumes/My Precious/agent-brain-20261217/04_memory/workbuddy_memory/" ~/.workbuddy/memory/
rsync -a "/Volumes/My Precious/agent-brain-20261217/05_workbuddy/projects/" ~/.workbuddy/projects/
# 5. 技能
mkdir -p ~/.agents/skills && rsync -a "/Volumes/My Precious/agent-brain-20261217/06_skills/" ~/.agents/skills/
# 可选：从 bundle 恢复 git 历史
cd ~/feasibility-analysis-strategy && git init -q && git remote add origin https://github.com/Abinisme/feasibility-analysis-strategy.git && git fetch "/Volumes/My Precious/agent-brain-20261217/03_git.bundle" 'refs/heads/*:refs/remotes/bundle/*'
```

---

## 四、给新 agent 的第一条指令（复制即用）

> 你先读 `~/feasibility-analysis-strategy/scripts/brain_backup_README.md`（或本包 `00_START_HERE.md`），然后读 `~/.codebuddy/projects/Users-yntwt-feasibility-analysis-strategy/memory/MEMORY.md` 及其链接的 3 个文件、`~/.workbuddy/memory/*_memory.md`，再读 `~/feasibility-analysis-strategy/.codebuddy/memory/` 最近 5 天的文件。之后按 `review_delivery.md` 里的复盘流程开始工作：每天收盘后跑 `python3 scripts/fetch_daily.py YYYYMMDD` → 拉数据 → 写 `A股深度复盘_*.md` → `node scripts/md2html.js` → 更新 `replay_index.html` → `git commit && git push`。

**必须知道的 5 个坑（都在 MEMORY.md 里）**：

1. 东财（eastmoney）接口在本机不通；数据通道是 **腾讯行情 + 同花顺 + tushare**，见 `data_channels.md`。
2. `fetch_daily.py` 依赖环境变量 `TUSHARE_TOKEN`；有时 17:30 前 `pro.daily()` 返回空，是数据还没发布，等一会重试即可（12/10 遇到过）。
3. 复盘交付是超详细、带三维验证、MA5/RSI5/风险回报率表格、md→html→索引→push 的固定流程，见 `review_delivery.md`。
4. 代码里的 `amount_yi` 单位是亿元，`total_mv_yi` 才是总市值列（没有 `total_mv`）。
5. 同花顺「融资融券」概念净额 ≠ 上交所融资余额，两者经常背离，报告里两个口径都写。

---

## 五、旧机 → 新机 路径对照

| 旧机路径 | 包里位置 | 恢复目标 |
|---|---|---|
| `/Users/yntwt/feasibility-analysis-strategy` | `01_workspace/` + `02_data/` | `~/feasibility-analysis-strategy/` |
| `~/feasibility-analysis-strategy/data` | `02_data/` | `~/feasibility-analysis-strategy/data/` |
| `~/.codebuddy/projects/Users-yntwt-feasibility-analysis-strategy/memory/` | `04_memory/codebuddy_project_memory/` | 同路径 |
| `~/.codebuddy/memery/` | `04_memory/codebuddy_global_memery/` | 同路径 |
| `~/.workbuddy/memory/` | `04_memory/workbuddy_memory/` | 同路径 |
| `~/.workbuddy/{SOUL,IDENTITY,USER,BOOTSTRAP}.md`、`projects/`、`workbuddy.db` | `05_workbuddy/` | 同路径 |
| `~/.agents/skills/{6 个}` | `06_skills/` | `~/.agents/skills/` |
| `~/WorkBuddy/Claw/` | `07_legacy/Claw/` | `~/WorkBuddy/Claw/`（按需） |

---

## 六、包里没有的东西（需要手动补）

| 项目 | 原因 | 怎么补 |
|---|---|---|
| `TUSHARE_TOKEN` 环境变量、`~/.workbuddy/.tushare_token` | 密钥，不落移动硬盘 | 新机器 `export TUSHARE_TOKEN=...` 或写进 shell profile |
| `~/.workbuddy/.neodata_token`、`auth/`、`.runtime/` | 密钥/登录态 | 重新登录 |
| `~/.workbuddy/{binaries,app,plugins,remote-package,...}`（约 2.6G） | 是程序本体，不是"记忆" | 重装 WorkBuddy |
| `node_modules/`、`__pycache__` | 可重建 | `npm i`；`pip install akshare tushare pandas` |

---

## 七、安全提醒

`05_workbuddy/projects/` 是完整聊天记录（127MB 的 jsonl），内含你的持仓、资金、个人偏好。**这块移动硬盘请勿外借或外传**；拷完可以给移动硬盘加密码/加密卷。

---

## 八、校验（可选）

```bash
cd "/Volumes/My Precious/agent-brain-20261217" && shasum -a 256 -c MANIFEST.sha256 | tail -3
```
