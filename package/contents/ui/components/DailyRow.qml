// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

// One row of the seven day forecast: day, icon, condition, rain chance and a
// min..max temperature bar so the trend is readable at a glance.
RowLayout {
    id: root

    property var info: null
    property var i18n: null
    property string iconSource: "font"
    property string customIconDir: ""
    property bool showBar: true
    // "12° – 29°", the span the grey track represents; shown in the tooltip so the
    // bar explains itself on hover.
    property string weekRange: ""

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    PlasmaComponents3.Label {
        id: dayLabel

        // Wide enough for "Today"/"Tomorrow" but grows for longer translations
        // instead of eliding them to "Day …".
        Layout.preferredWidth: Math.max(Math.round(Kirigami.Units.gridUnit * 2.2),
                                        implicitWidth)
        Layout.maximumWidth: Math.round(Kirigami.Units.gridUnit * 4.5)
        text: root.info ? root.info.label : ""
        elide: Text.ElideRight
    }

    WeatherIcon {
        Layout.alignment: Qt.AlignVCenter
        source: root.iconSource
        customIconDir: root.customIconDir
        implicitWidth: Math.round(Kirigami.Units.gridUnit * 1.5)
        implicitHeight: implicitWidth
        code: root.info ? root.info.code : ""
    }

    PlasmaComponents3.Label {
        Layout.fillWidth: true
        Layout.minimumWidth: Math.round(Kirigami.Units.gridUnit * 2)
        text: root.info ? root.info.text : ""
        textFormat: Text.PlainText
        elide: Text.ElideRight
        opacity: 0.85
    }

    PlasmaComponents3.Label {
        Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 2)
        visible: text.length > 0
        text: root.info ? root.info.pop : ""
        color: Kirigami.Theme.linkColor
        font: Kirigami.Theme.smallFont
        horizontalAlignment: Text.AlignRight
    }

    PlasmaComponents3.Label {
        Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 1.9)
        text: root.info ? root.info.min : ""
        horizontalAlignment: Text.AlignRight
        opacity: 0.7
    }

    // Temperature range bar: the grey track spans the whole week's min..max, the
    // coloured segment is this day's min..max. Its position and length are the
    // information; the section header shows what the track spans and hovering
    // spells the day out.
    Item {
        id: barBox

        Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 3.4)
        Layout.preferredHeight: Math.round(Kirigami.Units.gridUnit * 0.35)
        Layout.alignment: Qt.AlignVCenter
        visible: root.showBar

        HoverHandler {
            id: barHover
        }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Kirigami.Theme.textColor
            opacity: 0.15
        }

        Rectangle {
            height: parent.height
            radius: height / 2
            x: Math.max(0, Math.round(parent.width * (root.info ? root.info.minRatio : 0)))
            width: Math.max(height, Math.round(parent.width * ((root.info ? root.info.maxRatio : 1) - (root.info ? root.info.minRatio : 0))))
            color: Kirigami.Theme.highlightColor
        }

        PlasmaComponents3.ToolTip {
            visible: barHover.hovered && root.info !== null
            text: {
                if (!root.info) {
                    return "";
                }
                var range = root.info.min + " – " + root.info.max;
                if (!root.i18n) {
                    return range;
                }
                return root.info.remaining
                    ? root.i18n.t("popup.barTipRemaining", range, root.info.fullRange, root.weekRange)
                    : root.i18n.t("popup.barTip", range, root.weekRange);
            }
        }
    }

    PlasmaComponents3.Label {
        Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 1.9)
        text: root.info ? root.info.max : ""
        font.bold: true
        horizontalAlignment: Text.AlignRight
    }
}
