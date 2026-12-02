// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

// Horizontally paged 24 hour forecast. On a desktop the wheel belongs to the
// vertical popup scroller, so paging is offered with two arrow buttons instead
// of relying on horizontal scrolling gestures.
RowLayout {
    id: root

    property var rows: []
    property var i18n: null
    property string iconSource: "font"
    property string customIconDir: ""

    Layout.fillWidth: true
    spacing: 0

    readonly property bool overflowing: list.contentWidth > list.width + 1

    function pageBy(direction) {
        const maxX = Math.max(0, list.contentWidth - list.width);
        pageAnim.stop();
        pageAnim.from = list.contentX;
        pageAnim.to = Math.max(0, Math.min(maxX, list.contentX + direction * list.width * 0.8));
        pageAnim.start();
    }

    PlasmaComponents3.ToolButton {
        Layout.alignment: Qt.AlignVCenter
        icon.name: "arrow-left"
        visible: root.overflowing && list.contentX > 0
        onClicked: root.pageBy(-1)

        PlasmaComponents3.ToolTip {
            text: root.i18n ? root.i18n.t("popup.scrollPrev") : ""
        }
    }

    ListView {
        id: list

        Layout.fillWidth: true
        Layout.preferredHeight: Kirigami.Units.gridUnit * 5.4
        orientation: ListView.Horizontal
        spacing: Math.round(Kirigami.Units.smallSpacing * 0.5)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.rows

        delegate: ColumnLayout {
            id: cell

            required property var modelData
            required property int index

            width: Math.max(Kirigami.Units.gridUnit * 2.3,
                            (list.width / 8) - Kirigami.Units.smallSpacing)
            spacing: 0

            PlasmaComponents3.Label {
                Layout.alignment: Qt.AlignHCenter
                text: cell.modelData.label
                font: Kirigami.Theme.smallFont
                opacity: 0.75
                horizontalAlignment: Text.AlignHCenter
            }

            WeatherIcon {
                Layout.alignment: Qt.AlignHCenter
                source: root.iconSource
                customIconDir: root.customIconDir
                implicitWidth: Math.round(Kirigami.Units.gridUnit * 1.35)
                implicitHeight: implicitWidth
                code: cell.modelData.code
            }

            PlasmaComponents3.Label {
                Layout.alignment: Qt.AlignHCenter
                text: cell.modelData.temp
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
            }

            PlasmaComponents3.Label {
                Layout.alignment: Qt.AlignHCenter
                text: cell.modelData.pop
                visible: cell.modelData.pop.length > 0
                font: Kirigami.Theme.smallFont
                color: Kirigami.Theme.linkColor
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    PlasmaComponents3.ToolButton {
        Layout.alignment: Qt.AlignVCenter
        icon.name: "arrow-right"
        visible: root.overflowing && list.contentX < list.contentWidth - list.width - 1
        onClicked: root.pageBy(1)

        PlasmaComponents3.ToolTip {
            text: root.i18n ? root.i18n.t("popup.scrollNext") : ""
        }
    }

    NumberAnimation {
        id: pageAnim
        target: list
        property: "contentX"
        duration: Kirigami.Units.longDuration
        easing.type: Easing.InOutQuad
    }
}
