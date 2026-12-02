#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 mcdaliu
# SPDX-License-Identifier: GPL-3.0-or-later
# Everything that can be verified without a running desktop shell.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> 纯逻辑测试 (Node)"
node --test tests/ 2>&1 | tail -8

echo
echo "==> 启动本地假 API"
nohup python3 scripts/mock-api.py --port 8899 >/tmp/qweather-mock.log 2>&1 &
MOCK_PID=$!
trap 'kill "$MOCK_PID" 2>/dev/null || true' EXIT
sleep 1

OUTDIR="${1:-/tmp/qweather-previews}"
mkdir -p "$OUTDIR"

echo "==> 切换城市回归测试（连续改两个属性只发一轮、坐标一致）"
QT_ASSUME_STDERR_HAS_CONSOLE=1 QT_QPA_PLATFORM=offscreen timeout 40 \
    qml6 tests/test-provider-race.qml 2>&1 \
    | grep -Ev "^(QObject|kf\.windowsystem)" || true

echo "==> 渲染弹窗（正常 / 错误）与面板"
for mode in normal error; do
    QT_ASSUME_STDERR_HAS_CONSOLE=1 QT_QPA_PLATFORM=offscreen timeout 30 \
        qml6 tests/preview-full.qml -- --mode "$mode" --out "$OUTDIR/full-$mode.png" 2>&1 \
        | grep -Ev "^(QObject|kf\.windowsystem)|saved" || true
done

QT_ASSUME_STDERR_HAS_CONSOLE=1 QT_QPA_PLATFORM=offscreen timeout 30 \
    qml6 tests/preview-compact.qml -- --out "$OUTDIR/compact.png" 2>&1 \
    | grep -Ev "^(QObject|kf\.windowsystem)|saved" || true

QT_ASSUME_STDERR_HAS_CONSOLE=1 QT_QPA_PLATFORM=offscreen timeout 30 \
    qml6 tests/preview-config.qml -- --out "$OUTDIR/config.png" 2>&1 \
    | grep -Ev "^(QObject|kf\.windowsystem)|saved" || true

QT_ASSUME_STDERR_HAS_CONSOLE=1 QT_QPA_PLATFORM=offscreen timeout 30 \
    qml6 tests/preview-display.qml -- --out "$OUTDIR/display.png" 2>&1 \
    | grep -Ev "^(QObject|kf\.windowsystem)|saved" || true

echo "截图输出目录：$OUTDIR"
