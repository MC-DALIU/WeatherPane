// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "components"

// Panel representation: weather icon plus the current temperature. In a
// vertical panel the two stack instead of sitting side by side.
Item {
    id: root

    property var provider: null
    // The applet root (PlasmoidItem). `expanded` lives on the applet *item*
    // (AppletQuickItem), not on the Plasmoid attached object, so the root has to
    // be handed down for the click handler to open the popup.
    property var appletItem: null
    property string cityName: ""
    property bool showCityName: false
    property bool showAlertBadge: true
    property var i18n: null
    property string iconSource: "font"
    property string customIconDir: ""
    // Test hook: tests/preview-compact.qml cannot create a vertical panel.
    property bool forceVertical: false

    readonly property bool vertical: {
        if (forceVertical) {
            return true;
        }
        const formFactor = Plasmoid.formFactor;
        if (typeof formFactor === "number") {
            return formFactor === PlasmaCore.Types.Vertical;
        }
        const location = Plasmoid.location;
        if (typeof location === "number") {
            return location === PlasmaCore.Types.LeftEdge || location === PlasmaCore.Types.RightEdge;
        }
        return false;
    }
    readonly property var current: provider ? provider.current : null
    readonly property int alertCount: provider ? provider.alertRows.length : 0
    readonly property bool hasAlert: alertCount > 0 && showAlertBadge
    // Deterministic size: derive it from the panel's own metrics, never from
    // measuring parent items. Measuring used to make the icon grow after the
    // first layout, so the panel had already allotted a narrower slot and the
    // content spilled out of both sides (into the neighbour on the left, off the
    // screen on the right).
    readonly property int iconSize: Math.round(Kirigami.Units.gridUnit * (vertical ? 1.05 : 1.4))
    readonly property int textSize: Math.max(12, Math.round(iconSize * (vertical ? 0.5 : 0.6)))
    readonly property int hPadding: Kirigami.Units.smallSpacing

    // Report the size through both channels: implicit* for plain containers and
    // Layout hints for the panel, which is a layout and re-runs when they change.
    implicitWidth: Math.ceil(layout.implicitWidth + hPadding * 2)
    implicitHeight: Math.ceil(layout.implicitHeight)
    Layout.minimumWidth: vertical ? 0 : implicitWidth
    Layout.preferredWidth: vertical ? 0 : implicitWidth
    Layout.minimumHeight: vertical ? implicitHeight : 0
    Layout.preferredHeight: vertical ? implicitHeight : 0

    GridLayout {
        id: layout

        anchors.centerIn: parent
        columns: root.vertical ? 1 : (root.showCityName ? 3 : 2)
        columnSpacing: Math.round(Kirigami.Units.smallSpacing * 0.6)
        rowSpacing: 0

        // Icon and alert badge share a box so the badge never overlaps the text.
        Item {
            Layout.alignment: Qt.AlignCenter
            implicitWidth: root.iconSize
            implicitHeight: root.iconSize

            WeatherIcon {
                anchors.fill: parent
                // No data yet: a dimmed cloud reads as "weather widget, nothing
                // loaded" — QWeather's "999" artwork is literally "N/A".
                source: root.current ? root.iconSource : "font"
                customIconDir: root.customIconDir
                code: root.current ? root.current.code : "101"
                opacity: root.current ? 1 : 0.3
            }

            Rectangle {
                visible: root.hasAlert
                width: Math.round(Kirigami.Units.gridUnit * 0.36)
                height: width
                radius: width / 2
                color: Kirigami.Theme.negativeTextColor
                anchors {
                    top: parent.top
                    right: parent.right
                }
            }
        }

        Text {
            id: cityLabel

            visible: root.showCityName && root.cityName.length > 0
            Layout.alignment: Qt.AlignCenter
            text: root.cityName
            color: Kirigami.Theme.textColor
            opacity: 0.75
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: root.textSize
            elide: Text.ElideRight
            Layout.maximumWidth: Math.round(Kirigami.Units.gridUnit * 6)
        }

        Text {
            id: temperature

            Layout.alignment: Qt.AlignCenter
            text: root.provider ? root.provider.currentTempText : "—"
            color: Kirigami.Theme.textColor
            opacity: root.provider && root.provider.hasData ? 1 : 0.5
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: root.textSize
            font.bold: true
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: function (mouse) {
            if (mouse.button === Qt.MiddleButton) {
                if (root.provider) {
                    root.provider.refreshAll();
                }
                return;
            }
            if (root.appletItem) {
                root.appletItem.expanded = !root.appletItem.expanded;
            }
        }
    }
}
