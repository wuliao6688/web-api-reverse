#!/usr/bin/env bash
# web-api-reverse skill 依赖一键安装脚本
# 用途:让任何 AI 智能体 clone 本 skill 后,跑一次本脚本即可装好全部依赖
# 用法:bash install.sh
set -euo pipefail

echo "═══ web-api-reverse 依赖安装 ═══"

# ── 1. 基础环境检查 ──────────────────────────────────────────────
echo ""
echo "[1/5] 基础环境检查"
python3 --version >/dev/null 2>&1 || { echo "❌ 需要 Python 3.10+"; exit 1; }
echo "  ✓ Python $(python3 --version 2>&1 | awk '{print $2}')"
node --version >/dev/null 2>&1 && echo "  ✓ Node $(node --version)" || echo "  ⚠️ Node 未装(仅 Node.js 方案需要)"
git --version >/dev/null 2>&1 || { echo "❌ 需要 git"; exit 1; }

# ── 2. 安装 camoufox-reverse MCP(35 个逆向工具) ─────────────────
echo ""
echo "[2/5] 安装 camoufox-reverse MCP(35 个逆向工具:launch_browser/hook_function/instrumentation/trace_property_access 等)"
MCP_DIR="${HOME}/camoufox-reverse-mcp"
if [ ! -d "$MCP_DIR" ]; then
  git clone --depth 1 https://github.com/WhiteNightShadow/camoufox-reverse-mcp.git "$MCP_DIR"
else
  echo "  ✓ 已存在 $MCP_DIR,跳过 clone"
fi
(cd "$MCP_DIR" && pip install -e . >/dev/null 2>&1)
echo "  ✓ camoufox-reverse-mcp 安装完成"

# ── 3. 下载 Camoufox 反检测浏览器 ────────────────────────────────
echo ""
echo "[3/5] 下载 Camoufox 反检测浏览器(~660MB)"
python3 -m camoufox fetch 2>&1 | tail -2
echo "  ✓ Camoufox 浏览器就绪"

# ── 4. (可选) 下载 camoufox-reverse 定制版浏览器(引擎层 trace) ──
echo ""
echo "[4/5] (可选) camoufox-reverse 定制版浏览器 — 提供引擎层 trace_property_access(JSVMP 不可检测)"
echo "  仅当需要 C++ 引擎层 DOM 属性追踪时才需安装(35 工具里 3 个 trace 工具依赖它)"
echo "  下载地址: https://github.com/WhiteNightShadow/camoufox-reverse/releases"
echo "  解压后替换 ~/.cache/camoufox/browsers/ 对应目录(版本需与 Camoufox 一致)"
echo "  ⏭️  跳过(非必需,不影响其余 32 个工具)"

# ── 5. (可选) Hermes 接入 MCP ────────────────────────────────────
echo ""
echo "[5/5] (可选) 接入 Hermes Agent(其余 AI 工具跳过此步)"
if command -v hermes >/dev/null 2>&1; then
  echo "  检测到 Hermes,添加 MCP server:"
  echo "  hermes mcp add camoufox-reverse --command $(which python3) --args -m camoufox_reverse_mcp"
  echo "  (交互式确认时回答 Y 启用全部 35 工具)"
else
  echo "  ⏭️  未检测到 Hermes,跳过(可在 Claude Code/Cursor/Codex 里手动配置 MCP)"
fi

echo ""
echo "═══ 安装完成 ═══"
echo "依赖清单:"
echo "  - camoufox-reverse-mcp (MCP server, 35 工具)"
echo "  - camoufox[geoip] (反检测浏览器 Python 包)"
echo "  - playwright (浏览器自动化)"
echo "  - esprima (JS 解析器, 源码级插桩用)"
echo "  - mcp (MCP Python SDK)"
echo ""
echo "验证:python3 -c 'import camoufox_reverse_mcp; print(\"OK\")'"
