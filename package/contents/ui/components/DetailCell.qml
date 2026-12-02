// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

// One "label over value" pair, used for humidity/wind/pressure and friends.
ColumnLayout {
    id: root

    property string label: ""
    property string value: ""
    property string hint: ""

    spacing: 0

    PlasmaComponents3.Label {
        text: root.label
        font: Kirigami.Theme.smallFont
        opacity: 0.65
        elide: Text.ElideRight
        Layout.fillWidth: true
    }

    PlasmaComponents3.Label {
        text: root.value
        textFormat: Text.PlainText
        font.bold: true
    }

    PlasmaComponents3.Label {
        visible: root.hint.length > 0
        text: root.hint
        font: Kirigami.Theme.smallFont
        opacity: 0.65
        textFormat: Text.PlainText
    }
}
