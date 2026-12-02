#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 mcdaliu
# SPDX-License-Identifier: GPL-3.0-or-later
# Remove the applet for the current user.
set -euo pipefail

ID="org.mcdaliu.plasma.weatherpane"

if ! kpackagetool6 --type Plasma/Applet --list 2>/dev/null | grep -qx "$ID"; then
    echo "未安装：$ID"
    exit 0
fi

kpackagetool6 --type Plasma/Applet --remove "$ID"
echo "已卸载 $ID（面板上的实例需要手动删除，必要时重启 plasma-plasmashell）"
