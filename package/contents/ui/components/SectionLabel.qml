// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

// Small dimmed section title used between the popup blocks.
PlasmaComponents3.Label {
    Layout.fillWidth: true
    Layout.topMargin: Kirigami.Units.smallSpacing
    font.pointSize: Kirigami.Theme.smallFont.pointSize
    font.bold: true
    opacity: 0.7
}
