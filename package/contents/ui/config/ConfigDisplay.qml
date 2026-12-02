// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import "../lib"

// Which blocks the popup shows, and how the icons look.
Item {
    id: page

    // Interface language lives on the connection page but must also drive this
    // page; both read the same config keys.
    property string cfg_uiLanguage: "auto"
    property string cfg_translationDir: ""

    Translation {
        id: i18n

        language: page.cfg_uiLanguage
        userDir: page.cfg_translationDir
    }

    property string cfg_iconSource: "font"
    property alias cfg_customIconDir: customDirField.text

    readonly property var iconSourceValues: ["font", "theme", "custom"]
    property alias cfg_showCityName: cityNameBox.checked
    property alias cfg_showAqi: aqiBox.checked
    property alias cfg_showHourly: hourlyBox.checked
    property alias cfg_showDaily: dailyBox.checked
    property alias cfg_showAstro: astroBox.checked
    property alias cfg_showTempBar: tempBarBox.checked
    property alias cfg_notifyOnAlert: alertBox.checked
    property string cfg_windFormat: "16"

    readonly property var windValues: ["16", "16std", "8", "degree"]

    readonly property real contentWidth: Math.max(Kirigami.Units.gridUnit * 16,
                                                  Math.min(page.width - Kirigami.Units.gridUnit * 2.5,
                                                           Kirigami.Units.gridUnit * 26))

    FolderDialog {
        id: folderDialog
        title: i18n.t("settings.chooseDirTitle")
        onAccepted: page.cfg_customIconDir = String(selectedFolder).replace("file://", "")
    }

    Flickable {
        id: scroll

        anchors.fill: parent
        contentWidth: width
        contentHeight: content.implicitHeight + Kirigami.Units.largeSpacing * 2
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
        }

        ColumnLayout {
            id: content

            x: Math.max(0, (scroll.width - width) / 2)
            y: Kirigami.Units.largeSpacing
            width: page.contentWidth
            spacing: Kirigami.Units.smallSpacing

        PlasmaComponents3.Label {
            text: i18n.t("settings.panelTitle")
            font.bold: true
        }

        PlasmaComponents3.Label {
            text: i18n.t("settings.iconSource")
            font.bold: true
        }

        PlasmaComponents3.ComboBox {
            id: iconSourceBox

            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            model: [i18n.t("settings.iconFont"), i18n.t("settings.iconTheme"), i18n.t("settings.iconCustom")]
            currentIndex: Math.max(0, page.iconSourceValues.indexOf(page.cfg_iconSource))
            onActivated: function (index) {
                page.cfg_iconSource = page.iconSourceValues[index];
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            text: i18n.t("settings.iconHint")
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        RowLayout {
            Layout.fillWidth: true
            visible: page.cfg_iconSource === "custom"
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents3.TextField {
                id: customDirField

                Layout.fillWidth: true
                placeholderText: i18n.t("settings.iconDirPlaceholder")
            }

            PlasmaComponents3.Button {
                text: i18n.t("settings.choose")
                onClicked: folderDialog.open()
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            visible: page.cfg_iconSource === "custom"
            text: i18n.t("settings.iconNaming")
            textFormat: Text.StyledText
            linkColor: Kirigami.Theme.linkColor
            onLinkActivated: function (link) {
                Qt.openUrlExternally(link);
            }
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        PlasmaComponents3.CheckBox {
            id: cityNameBox
            text: i18n.t("settings.showCityName")
        }

        PlasmaComponents3.CheckBox {
            id: alertBox
            text: i18n.t("settings.alertBadge")
        }

        Kirigami.Separator {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
        }

        PlasmaComponents3.Label {
            text: i18n.t("settings.windTitle")
            font.bold: true
        }

        PlasmaComponents3.ComboBox {
            id: windBox

            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            model: [i18n.t("settings.wind16"), i18n.t("settings.wind16std"), i18n.t("settings.wind8"), i18n.t("settings.windDegree")]
            currentIndex: Math.max(0, page.windValues.indexOf(page.cfg_windFormat))
            onActivated: function (index) {
                page.cfg_windFormat = page.windValues[index];
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            text: i18n.t("settings.windHint")
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        Kirigami.Separator {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
        }

        PlasmaComponents3.Label {
            text: i18n.t("settings.popupTitle")
            font.bold: true
        }

        PlasmaComponents3.CheckBox {
            id: aqiBox
            text: i18n.t("settings.showAqi")
        }

        PlasmaComponents3.CheckBox {
            id: hourlyBox
            text: i18n.t("settings.showHourly")
        }

        PlasmaComponents3.CheckBox {
            id: dailyBox
            text: i18n.t("settings.showDaily")
        }

        PlasmaComponents3.CheckBox {
            id: astroBox
            text: i18n.t("settings.showAstro")
        }

        PlasmaComponents3.CheckBox {
            id: tempBarBox
            text: i18n.t("settings.showTempBar")
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            text: i18n.t("settings.tempBarHint")
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
            text: i18n.t("settings.sectionsHint")
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        }
    }
}
