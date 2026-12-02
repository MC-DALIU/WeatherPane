// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import "../lib"
import org.kde.plasma.extras as PlasmaExtras
import "../../code/qweather.js" as QW

// Credentials, city search and refresh interval.
//
// The content is a centred column with a maximum width: the configuration
// dialog can be very wide, and stretching every field edge to edge looks sloppy.
Item {
    id: page

    // ---- values persisted by the config dialog -------------------------------
    property alias cfg_apiHost: hostField.text
    property alias cfg_apiKey: keyField.text
    property string cfg_locationName: "北京"
    property string cfg_locationDetail: ""
    property real cfg_latitude: 39.92
    property real cfg_longitude: 116.41
    property int cfg_utcOffsetMinutes: 480
    property string cfg_uiLanguage: "auto"
    property string cfg_translationDir: ""
    property int cfg_refreshMinutes: 10

    Translation {
        id: i18n

        language: page.cfg_uiLanguage
        userDir: page.cfg_translationDir
    }

    readonly property var uiLanguageValues: ["auto", "zh_CN", "en"]

    // ---- page-local state ----------------------------------------------------
    property var results: []
    property bool searching: false
    property string searchStatus: ""
    property string testStatus: ""
    property bool testOk: false
    // The API returns localised condition/alert text, so it follows the
    // interface language (QWeather only offers zh/en).
    readonly property string apiLang: {
        var code = page.cfg_uiLanguage === "auto" ? Qt.locale().name : page.cfg_uiLanguage;
        return String(code).indexOf("zh") === 0 ? "zh" : "en";
    }
    readonly property var refreshValues: [5, 10, 15, 30, 60]

    // Keep the form readable instead of stretching it across the whole dialog.
    readonly property real contentWidth: Math.max(Kirigami.Units.gridUnit * 18,
                                                  Math.min(page.width - Kirigami.Units.gridUnit * 2.5,
                                                           Kirigami.Units.gridUnit * 30))

    function selectLocation(loc) {
        cfg_locationName = loc.name;
        cfg_locationDetail = loc.detail;
        cfg_latitude = loc.lat;
        cfg_longitude = loc.lon;
        if (!isNaN(loc.offsetMinutes)) {
            cfg_utcOffsetMinutes = loc.offsetMinutes;
        }
        results = [];
        searchStatus = i18n.t("settings.selected", loc.name + (loc.detail ? " · " + loc.detail : ""));
        searchField.text = "";
    }

    // Convenience entry point (also used by tests/preview-config.qml).
    function searchFor(query) {
        searchField.text = query;
        doSearch();
    }

    function doSearch() {
        const query = searchField.text.trim();
        if (query.length === 0) {
            return;
        }
        if (!cfg_apiHost || !cfg_apiKey) {
            searchStatus = i18n.t("settings.needCredentials");
            return;
        }
        searching = true;
        searchStatus = i18n.t("settings.searching");
        QW.request(cfg_apiKey, QW.cityLookupUrl(cfg_apiHost, query, page.apiLang, 6), function (err, json) {
            page.searching = false;
            if (err) {
                page.results = [];
                var info = QW.errorInfo(err);
                page.searchStatus = info ? i18n.t(info.key, info.arg) : "";
                return;
            }
            page.results = QW.normalizeLocations(json);
            page.searchStatus = page.results.length > 0
                ? i18n.t("settings.searchFound", page.results.length)
                : i18n.t("settings.searchNone", query);
        });
    }

    function doTest() {
        if (!cfg_apiHost || !cfg_apiKey) {
            testOk = false;
            testStatus = i18n.t("settings.needCredentials");
            return;
        }
        testOk = false;
        testStatus = i18n.t("settings.testing");
        QW.request(cfg_apiKey, QW.currentUrl(cfg_apiHost, cfg_latitude, cfg_longitude, page.apiLang), function (err, json) {
            if (err) {
                page.testOk = false;
                var info = QW.errorInfo(err);
                page.testStatus = info ? i18n.t(info.key, info.arg) : "";
                return;
            }
            const current = QW.normalizeCurrent(json);
            page.testOk = true;
            page.testStatus = i18n.t("settings.testOk", current.text, Math.round(current.temp) + current.tempUnit);
        });
    }

    // The configuration dialog does NOT scroll its pages, so a long result list
    // used to be clipped at the bottom. This page brings its own scrolling.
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

            // Centred column with a maximum width: the dialog can be very wide,
            // and stretching every field edge to edge looks sloppy.
            x: Math.max(0, (scroll.width - width) / 2)
            y: Kirigami.Units.largeSpacing
            width: page.contentWidth
            spacing: Kirigami.Units.smallSpacing

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            text: i18n.t("settings.intro")
            textFormat: Text.StyledText
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.85
            onLinkActivated: function (link) {
                Qt.openUrlExternally(link);
            }
        }

        Kirigami.FormLayout {
            // Always labels-left/fields-right: without this the layout falls back
            // to one column once the dialog is narrower than the form's implicit
            // width, which put every label above its field and doubled the height.
            wideMode: true
            Layout.fillWidth: true

            PlasmaComponents3.TextField {
                id: hostField

                Kirigami.FormData.label: "API Host"
                placeholderText: "abcxyz.qweatherapi.com"
                Layout.fillWidth: true
            }

            PlasmaExtras.PasswordField {
                id: keyField

                Kirigami.FormData.label: "API KEY"
                placeholderText: i18n.t("settings.keyPlaceholder")
                Layout.fillWidth: true
            }

            RowLayout {
                Kirigami.FormData.label: " "

                PlasmaComponents3.Button {
                    text: i18n.t("settings.test")
                    onClicked: page.doTest()
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: page.testStatus
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    font: Kirigami.Theme.smallFont
                    color: page.testOk ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
                    visible: page.testStatus.length > 0
                }
            }

            RowLayout {
                Kirigami.FormData.label: i18n.t("settings.uiLanguage")

                PlasmaComponents3.ComboBox {
                    id: langBox

                    Layout.preferredWidth: Kirigami.Units.gridUnit * 9
                    model: [i18n.t("settings.uiLanguageAuto"), "中文", "English"]
                    currentIndex: Math.max(0, page.uiLanguageValues.indexOf(page.cfg_uiLanguage))
                    onActivated: function (index) {
                        page.cfg_uiLanguage = page.uiLanguageValues[index];
                    }
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            RowLayout {
                Kirigami.FormData.label: i18n.t("settings.translationDir")

                PlasmaComponents3.TextField {
                    id: translationDirField

                    Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                    text: page.cfg_translationDir
                    placeholderText: i18n.t("settings.translationPlaceholder")
                    onTextChanged: page.cfg_translationDir = text
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: i18n.t("settings.translationHint")
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                wrapMode: Text.Wrap
            }

            RowLayout {
                Kirigami.FormData.label: i18n.t("settings.autoRefresh")

                PlasmaComponents3.ComboBox {
                    id: refreshBox

                    Layout.preferredWidth: Kirigami.Units.gridUnit * 9
                    model: [5, 10, 15, 30, 60].map(function (m) { return i18n.t("settings.minutes", m); })
                    currentIndex: Math.max(0, page.refreshValues.indexOf(page.cfg_refreshMinutes))
                    onActivated: function (index) {
                        page.cfg_refreshMinutes = page.refreshValues[index];
                    }
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: i18n.t("settings.refreshHint")
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                    elide: Text.ElideRight
                }
            }
        }

        Kirigami.Separator {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
        }

        PlasmaComponents3.Label {
            text: i18n.t("settings.city")
            font.bold: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents3.TextField {
                id: searchField

                Layout.fillWidth: true
                placeholderText: i18n.t("settings.searchPlaceholder")
                onAccepted: page.doSearch()
            }

            PlasmaComponents3.Button {
                text: page.searching ? i18n.t("settings.searching") : i18n.t("settings.search")
                enabled: !page.searching
                onClicked: page.doSearch()
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            visible: page.searchStatus.length > 0
            text: page.searchStatus
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }

        Repeater {
            model: page.results

            delegate: PlasmaComponents3.ItemDelegate {
                id: resultRow

                required property var modelData

                Layout.fillWidth: true
                text: resultRow.modelData.name + (resultRow.modelData.detail ? "  ·  " + resultRow.modelData.detail : "")
                onClicked: page.selectLocation(resultRow.modelData)
            }
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
            text: i18n.t("settings.currentCity", page.cfg_locationName)
                  + (page.cfg_locationDetail ? "（" + page.cfg_locationDetail + "）" : "")
                  + "  " + page.cfg_latitude.toFixed(2) + ", " + page.cfg_longitude.toFixed(2)
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }

        PlasmaComponents3.Label {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
            text: i18n.t("settings.disclaimer")
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.6
        }
    }
    }
}
