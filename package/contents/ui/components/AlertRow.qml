// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import "../../code/format.js" as Fmt

// One active weather warning (from /weatheralert/v1/current).
Item {
    id: root

    property var info: null
    property var i18n: null

    Layout.fillWidth: true
    implicitHeight: content.implicitHeight + Kirigami.Units.smallSpacing * 2

    readonly property string tint: root.info ? root.info.color : "#f0a500"

    Rectangle {
        anchors.fill: parent
        radius: Kirigami.Units.smallSpacing
        color: root.tint
        opacity: 0.14
    }

    Rectangle {
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
        }
        width: 3
        radius: 1.5
        color: root.tint
    }

    ColumnLayout {
        id: content

        anchors {
            fill: parent
            leftMargin: Kirigami.Units.smallSpacing * 1.5
            rightMargin: Kirigami.Units.smallSpacing * 1.5
            topMargin: Kirigami.Units.smallSpacing
            bottomMargin: Kirigami.Units.smallSpacing
        }
        spacing: Math.round(Kirigami.Units.smallSpacing * 0.5)

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents3.Label {
                text: root.info && root.i18n ? root.i18n.t(Fmt.severityKey(root.info.severity)) : ""
                color: root.tint
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                font.bold: true
            }

            PlasmaComponents3.Label {
                text: root.info ? root.info.headline : ""
                textFormat: Text.PlainText
                font.bold: true
                Layout.fillWidth: true
                elide: Text.ElideRight
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            visible: root.info && root.info.description.length > 0
            text: root.info ? root.info.description : ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            font: Kirigami.Theme.smallFont
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            visible: text.length > 0
            text: {
                if (!root.info) {
                    return "";
                }
                var bits = [];
                if (root.info.sender) {
                    bits.push(root.info.sender);
                }
                if (root.info.expire) {
                    bits.push(root.i18n ? root.i18n.t("popup.alertExpires", root.info.expire) : root.info.expire);
                }
                return bits.join(" · ");
            }
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }
    }
}
