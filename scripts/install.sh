#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 mcdaliu
# SPDX-License-Identifier: GPL-3.0-or-later
# Install (or upgrade) the applet for the current user.
#
#   scripts/install.sh
#
# No root needed: the plasmoid goes to ~/.local/share/plasma/plasmoids.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGE="$ROOT/package"
ID="org.mcdaliu.plasma.weatherpane"

if [[ ! -f "$PACKAGE/metadata.json" ]]; then
    echo "错误：$PACKAGE/metadata.json 不存在" >&2
    exit 1
fi

if kpackagetool6 --type Plasma/Applet --list 2>/dev/null | grep -qx "$ID"; then
    echo "==> 已安装，执行升级"
    kpackagetool6 --type Plasma/Applet --upgrade "$PACKAGE"
else
    echo "==> 首次安装"
    kpackagetool6 --type Plasma/Applet --install "$PACKAGE"
fi

cat <<'EOF'

安装完成。接下来：

  1. 右键面板 → 添加或管理组件（或「编辑模式」→ 添加组件）
  2. 搜索「天气窗」，拖到面板
  3. 右键该组件 → 配置「天气窗」，填入 API Host 与 API KEY，搜索并选择城市

如果面板上已有旧的小组件在运行，重启一下 shell 以加载新代码：

  systemctl --user restart plasma-plasmashell.service
EOF
