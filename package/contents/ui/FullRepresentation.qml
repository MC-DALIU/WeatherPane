// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import "../code/format.js" as Fmt
import "lib"
import "components"

// The popup shown when the applet is clicked: current conditions, active
// warnings, air quality, 24 h strip, 7 day forecast and the sun/moon summary.
//
// Everything is read from `provider` (and the show* switches), never from
// Plasmoid.configuration directly, so this file can be rendered standalone in
// tests/preview-full.qml.
PlasmaExtras.Representation {
    id: root

    property var provider: null
    property string cityName: ""
    property bool showAqi: true
    property bool showHourly: true
    property bool showDaily: true
    property bool showAstro: true
    // Callers should pass the applet's Translation instance; this fallback keeps
    // the popup readable (system language) if one is ever forgotten, instead of
    // silently rendering every label as an empty string.
    property var i18n: fallbackI18n
    // Injected by main.qml: opens the applet configuration dialog. Kept as a
    // callback so this file stays renderable outside a running plasmoid.
    property var openSettings: null

    // Guard both failure modes: the caller omits the property (default applies)
    // and the caller passes null/undefined (which would otherwise overwrite it).
    onI18nChanged: {
        if (!i18n || typeof i18n.t !== "function") {
            i18n = fallbackI18n;
        }
    }

    Translation {
        id: fallbackI18n
        language: "auto"
    }
    property string iconSource: "font"
    property string customIconDir: ""
    // "16" | "8" | "degree" — how the wind direction is spelled out.
    property string windFormat: "16"
    property bool showTempBar: true

    readonly property var current: provider ? provider.current : null
    readonly property var today: provider ? provider.todayRow : null
    readonly property bool needSetup: provider ? !provider.configured : true
    readonly property bool hasError: provider ? provider.errorText.length > 0 : false
    readonly property bool ready: provider ? provider.hasData : false

    // Explicit implicit* values keep the popup from taking its size from the
    // Flickable below (which would be zero and would also form a binding loop).
    implicitWidth: Kirigami.Units.gridUnit * 24
    implicitHeight: Math.min(Kirigami.Units.gridUnit * 42, chromeHeight)

    readonly property real chromeHeight: body.implicitHeight
                                        + (header && header.visible ? header.implicitHeight : 0)
                                        + topPadding + bottomPadding
                                        + Kirigami.Units.smallSpacing

    Layout.minimumWidth: Kirigami.Units.gridUnit * 21
    Layout.preferredWidth: Kirigami.Units.gridUnit * 24
    Layout.minimumHeight: Kirigami.Units.gridUnit * 12
    Layout.preferredHeight: implicitHeight

    collapseMarginsHint: true

    header: PlasmaExtras.PlasmoidHeading {
        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: root.cityName.length > 0 ? root.cityName : (root.i18n ? root.i18n.t("popup.cityNone") : "")
                    font.bold: true
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                    elide: Text.ElideRight
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: {
                        if (!root.provider) {
                            return "";
                        }
                        if (root.provider.busy) {
                            return root.i18n ? root.i18n.t("popup.updating") : "";
                        }
                        return root.provider.updatedAt > 0
                            ? (root.i18n ? root.i18n.t("panel.updatedAt", root.provider.updatedText) : "")
                            : (root.i18n ? root.i18n.t("popup.notFetched") : "");
                    }
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                    elide: Text.ElideRight
                }
            }

            PlasmaComponents3.BusyIndicator {
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
                visible: root.provider ? root.provider.busy : false
                running: visible
            }

            PlasmaComponents3.ToolButton {
                icon.name: "settings-configure"
                visible: root.openSettings !== null
                onClicked: {
                    if (root.openSettings) {
                        root.openSettings();
                    }
                }

                PlasmaComponents3.ToolTip {
                    text: root.i18n ? root.i18n.t("popup.configure") : ""
                }
            }

            PlasmaComponents3.ToolButton {
                icon.name: "view-refresh"
                enabled: root.provider ? !root.provider.busy : false
                onClicked: {
                    if (root.provider) {
                        root.provider.refreshAll();
                    }
                }

                PlasmaComponents3.ToolTip {
                    text: root.i18n ? root.i18n.t("popup.refreshNow") : ""
                }
            }
        }
    }

    contentItem: Flickable {
        id: scroll

        contentWidth: width
        contentHeight: body.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
        }

        ColumnLayout {
            id: body

            // Leave the overlay scrollbar its strip so right-aligned numbers are
            // never drawn underneath it.
            width: scroll.width - Kirigami.Units.gridUnit * 0.5
            spacing: Kirigami.Units.smallSpacing

            // ---------------------------------------------------- error banner
            // Neutral first-run state (no credentials yet).
            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                visible: root.needSetup
                implicitHeight: setupColumn.implicitHeight + Kirigami.Units.smallSpacing * 2
                radius: Kirigami.Units.smallSpacing
                color: Kirigami.Theme.alternateBackgroundColor

                ColumnLayout {
                    id: setupColumn

                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: Kirigami.Units.smallSpacing
                    }
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.5)

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        text: root.i18n ? root.i18n.t("popup.setupTitle") : ""
                        font.bold: true
                    }

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        text: root.i18n ? root.i18n.t("popup.setupBody") : ""
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }

                    PlasmaComponents3.Button {
                        Layout.topMargin: Kirigami.Units.smallSpacing
                        visible: root.openSettings !== null
                        icon.name: "settings-configure"
                        text: root.i18n ? root.i18n.t("popup.openSettings") : ""
                        onClicked: {
                            if (root.openSettings) {
                                root.openSettings();
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: banner

                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                visible: root.hasError && !root.needSetup
                implicitHeight: bannerColumn.implicitHeight + Kirigami.Units.smallSpacing * 2
                radius: Kirigami.Units.smallSpacing
                color: Kirigami.Theme.negativeBackgroundColor
                border.width: 1
                border.color: Kirigami.Theme.negativeTextColor

                ColumnLayout {
                    id: bannerColumn

                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: Kirigami.Units.smallSpacing
                    }
                    spacing: Math.round(Kirigami.Units.smallSpacing * 0.5)

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        text: root.provider ? root.provider.errorText : ""
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        font.bold: true
                    }

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        visible: root.provider && root.provider.errorHint
                                 && root.provider.errorHint.length > 0
                        text: (root.provider && root.provider.errorHint) ? root.provider.errorHint : ""
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        font: Kirigami.Theme.smallFont
                    }

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        visible: root.provider ? root.provider.fatal : false
                        text: root.i18n ? root.i18n.t("popup.errorHint") : ""
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        font: Kirigami.Theme.smallFont
                    }
                }
            }

            // ------------------------------------------------ current block
            RowLayout {
                Layout.fillWidth: true
                visible: root.ready
                Layout.topMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing

                WeatherIcon {
                    implicitWidth: Math.round(Kirigami.Units.gridUnit * 3.4)
                    implicitHeight: implicitWidth
                    source: root.iconSource
                    customIconDir: root.customIconDir
                    code: root.current ? root.current.code : ""
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing

                        PlasmaComponents3.Label {
                            text: root.provider ? root.provider.currentTempText : "—"
                            font.pixelSize: Math.round(Kirigami.Units.gridUnit * 2.2)
                            font.bold: true
                        }

                        PlasmaComponents3.Label {
                            text: root.current ? root.current.text : ""
                            textFormat: Text.PlainText
                            font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                        }
                    }

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        text: {
                            if (!root.provider) {
                                return "";
                            }
                            var bits = [];
                            if (root.provider.currentFeelsText) {
                                bits.push(root.provider.currentFeelsText);
                            }
                            if (root.provider.currentRangeText) {
                                bits.push(root.provider.currentRangeText);
                            }
                            return bits.join(" · ");
                        }
                        font: Kirigami.Theme.smallFont
                        opacity: 0.75
                    }
                }
            }

            // ---------------------------------------------------- warnings
            Repeater {
                model: root.provider ? root.provider.alertRows : []

                delegate: AlertRow {
                    required property var modelData
                    i18n: root.i18n
                    info: modelData
                }
            }

            // ----------------------------------------------- air quality
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                visible: root.showAqi && root.provider && root.provider.aqiText.length > 0
                spacing: Kirigami.Units.smallSpacing

                Rectangle {
                    Layout.alignment: Qt.AlignTop
                    implicitWidth: Math.round(Kirigami.Units.gridUnit * 2.3)
                    implicitHeight: implicitWidth
                    radius: Kirigami.Units.smallSpacing
                    color: root.provider ? root.provider.aqiColor : "transparent"

                    PlasmaComponents3.Label {
                        anchors.centerIn: parent
                        text: root.provider ? root.provider.aqiText : ""
                        color: "black"
                        font.bold: true
                        font.pixelSize: Math.round(Kirigami.Units.gridUnit * 0.85)
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    PlasmaComponents3.Label {
                        text: root.i18n ? root.i18n.t("popup.aqiTitle", root.provider ? root.provider.aqiCategory : "") : ""
                        font.bold: true
                    }

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        text: root.provider ? root.provider.aqiDetail : ""
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        font: Kirigami.Theme.smallFont
                        opacity: 0.7
                    }
                }
            }

            // --------------------------------------------- detail grid
            GridLayout {
                Layout.fillWidth: true
                visible: root.ready && root.current !== null
                Layout.topMargin: Kirigami.Units.smallSpacing
                columns: 3
                columnSpacing: Kirigami.Units.gridUnit
                rowSpacing: Kirigami.Units.smallSpacing

                DetailCell {
                    label: root.i18n ? root.i18n.t("popup.humidity") : ""
                    value: root.current ? Fmt.humidityText(root.current.humidity) : "—"
                }

                DetailCell {
                    label: root.i18n ? root.i18n.t("popup.wind") : ""
                    value: {
                        if (!root.current || !root.i18n) {
                            return "—";
                        }
                        var dirKey = Fmt.windDirectionKey(root.windFormat, root.current.windDegree, root.current.windCompass);
                        var dir = dirKey.length > 0 ? root.i18n.t(dirKey) : "";
                        if (root.windFormat === "degree" && !isNaN(Fmt.windDegrees(root.current.windDegree, root.current.windCompass))) {
                            dir = Fmt.windDegrees(root.current.windDegree, root.current.windCompass) + "°";
                        }
                        var scale = Fmt.windScaleValue(root.current.windScale);
                        var scaleText = isNaN(scale) ? "" : root.i18n.t("wind.scale", Math.round(scale));
                        return [dir, scaleText].filter(function (x) { return x.length > 0; }).join(" ") || "—";
                    }
                    hint: {
                        if (!root.current) {
                            return "";
                        }
                        var bits = [];
                        if (!isNaN(root.current.windSpeed)) {
                            bits.push(Math.round(root.current.windSpeed) + " " + root.current.windSpeedUnit);
                        }
                        // The bearing is already the main value in "degree" mode.
                        if (root.windFormat !== "degree" && !isNaN(root.current.windDegree)) {
                            bits.push(Math.round(root.current.windDegree) + "°");
                        }
                        return bits.join(" · ");
                    }
                }

                DetailCell {
                    label: root.i18n ? root.i18n.t("popup.pressure") : ""
                    value: root.current && !isNaN(root.current.pressure)
                           ? Math.round(root.current.pressure) + " " + root.current.pressureUnit
                           : "—"
                }

                DetailCell {
                    label: root.i18n ? root.i18n.t("popup.visibility") : ""
                    value: {
                        if (!root.current || isNaN(root.current.visibility)) {
                            return "—";
                        }
                        return (root.current.visibility / 1000).toFixed(1) + " km";
                    }
                }

                DetailCell {
                    label: root.i18n ? root.i18n.t("popup.uv") : ""
                    value: root.current && !isNaN(root.current.uvIndex)
                           ? String(root.current.uvIndex)
                           : "—"
                    hint: root.current && root.i18n ? root.i18n.t(Fmt.uvKey(root.current.uvIndex)) : ""
                }

                DetailCell {
                    label: root.i18n ? root.i18n.t("popup.precip") : ""
                    value: {
                        if (!root.current || isNaN(root.current.precipAmount)) {
                            return "—";
                        }
                        return root.current.precipAmount.toFixed(1) + " mm";
                    }
                    hint: root.current && root.i18n ? root.i18n.t(Fmt.precipKey(root.current.precipType)) : ""
                }
            }

            // --------------------------------------------------- hourly
            SectionLabel {
                text: root.i18n ? root.i18n.t("popup.sectionHourly") : ""
                visible: root.showHourly && root.provider && root.provider.hourlyRows.length > 0
            }

            HourlyStrip {
                i18n: root.i18n
                visible: root.showHourly && root.provider && root.provider.hourlyRows.length > 0
                rows: root.provider ? root.provider.hourlyRows : []
                iconSource: root.iconSource
                customIconDir: root.customIconDir
            }

            // ----------------------------------------------------- daily
            RowLayout {
                Layout.fillWidth: true
                visible: root.showDaily && root.provider && root.provider.dailyRows.length > 0

                SectionLabel {
                    Layout.fillWidth: true
                    text: root.i18n ? root.i18n.t("popup.sectionDaily") : ""
                }

                PlasmaComponents3.Label {
                    text: root.provider && root.provider.weekRangeText.length > 0
                          ? (root.i18n ? root.i18n.t("popup.weekRange", root.provider.weekRangeText) : "")
                          : ""
                    font: Kirigami.Theme.smallFont
                    opacity: 0.65
                }
            }

            Repeater {
                model: root.showDaily && root.provider ? root.provider.dailyRows : []

                delegate: DailyRow {
                    required property var modelData
                    i18n: root.i18n
                    visible: root.showDaily
                    info: modelData
                    iconSource: root.iconSource
                    customIconDir: root.customIconDir
                    showBar: root.showTempBar
                    weekRange: root.provider ? root.provider.weekRangeText : ""
                }
            }

            // ------------------------------------------------- astronomy
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                visible: root.showAstro && root.provider && root.provider.astroSunrise.length > 0
                spacing: Kirigami.Units.smallSpacing

                PlasmaComponents3.Label {
                    text: root.i18n ? root.i18n.t("popup.sunrise", root.provider ? root.provider.astroSunrise : "") : ""
                    font: Kirigami.Theme.smallFont
                }

                PlasmaComponents3.Label {
                    text: "·"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.5
                }

                PlasmaComponents3.Label {
                    text: root.i18n ? root.i18n.t("popup.sunset", root.provider ? root.provider.astroSunset : "") : ""
                    font: Kirigami.Theme.smallFont
                }

                PlasmaComponents3.Label {
                    text: "·"
                    font: Kirigami.Theme.smallFont
                    opacity: 0.5
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: root.provider ? root.provider.astroMoon : ""
                    font: Kirigami.Theme.smallFont
                    elide: Text.ElideRight
                }
            }

            AttributionFooter {
                i18n: root.i18n
            }
        }
    }
}
