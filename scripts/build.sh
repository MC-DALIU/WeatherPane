#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 mcdaliu
# SPDX-License-Identifier: GPL-3.0-or-later
# Build a KDE Store ready archive: dist/org.mcdaliu.plasma.weatherpane-<version>.tar.gz
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

VERSION="$(python3 -c 'import json,sys; print(json.load(open("package/metadata.json"))["KPlugin"]["Version"])')"
OUT="dist/org.mcdaliu.plasma.weatherpane-${VERSION}.tar.gz"

mkdir -p dist
# kpackagetool6 expects metadata.json at the archive root.
tar -czf "$OUT" -C package metadata.json contents

# The release archive must contain the applet only: tests, docs, scripts and the
# dev mock server stay in the repository.
if tar -tzf "$OUT" | grep -qE '^(tests|docs|scripts)/'; then
    echo "错误：$OUT 里混进了开发文件" >&2
    exit 1
fi
echo "已生成 $OUT"
echo "上传到 https://store.kde.org 时选择 Plasma 6 → 小程序（Applets）"
