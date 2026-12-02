// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "lib"
import "../code/format.js" as Fmt

// Root applet item. It owns the provider, wires the configuration into it and
// decides what the panel and the popup show.
PlasmoidItem {
    id: root

    readonly property var provider: _provider
    readonly property string cityName: Plasmoid.configuration.locationName

    // One translation instance for the whole applet; children receive it, and the
    // provider rebuilds its pre-formatted rows when the language changes.
    Translation {
        id: _i18n

        language: Plasmoid.configuration.uiLanguage
        userDir: Plasmoid.configuration.translationDir
    }

    WeatherProvider {
        id: _provider

        apiHost: Plasmoid.configuration.apiHost
        apiKey: Plasmoid.configuration.apiKey
        latitude: Plasmoid.configuration.latitude
        longitude: Plasmoid.configuration.longitude
        utcOffsetMinutes: Plasmoid.configuration.utcOffsetMinutes
        lang: _i18n.resolved.indexOf("zh") === 0 ? "zh" : "en"
        refreshMinutes: Plasmoid.configuration.refreshMinutes
        fetchHourly: Plasmoid.configuration.showHourly
        fetchDaily: Plasmoid.configuration.showDaily
        fetchAqi: Plasmoid.configuration.showAqi
        i18nRevision: _i18n.revision
    }

    // Refresh (TTL-respecting) whenever the popup is opened, so the numbers feel
    // live without polling the API needlessly while the popup is closed.
    onExpandedChanged: function (isExpanded) {
        if (isExpanded) {
            _provider.refresh();
        }
    }

    compactRepresentation: CompactRepresentation {
        appletItem: root
        i18n: _i18n
        provider: _provider
        cityName: root.cityName
        showCityName: Plasmoid.configuration.showCityName
        showAlertBadge: Plasmoid.configuration.notifyOnAlert
        iconSource: Plasmoid.configuration.iconSource
        customIconDir: Plasmoid.configuration.customIconDir
    }

    fullRepresentation: FullRepresentation {
        provider: _provider
        i18n: _i18n
        openSettings: function () {
            const action = Plasmoid.internalAction("configure");
            if (action) {
                action.trigger();
            }
        }
        cityName: root.cityName
        showAqi: Plasmoid.configuration.showAqi
        showHourly: Plasmoid.configuration.showHourly
        showDaily: Plasmoid.configuration.showDaily
        showAstro: Plasmoid.configuration.showAstro
        iconSource: Plasmoid.configuration.iconSource
        customIconDir: Plasmoid.configuration.customIconDir
        windFormat: Plasmoid.configuration.windFormat
        showTempBar: Plasmoid.configuration.showTempBar
    }

    toolTipMainText: {
        if (!_provider.configured) {
            return _i18n.t("panel.notConfigured");
        }
        if (_provider.hasData) {
            return root.cityName + " " + _provider.currentTempText + " " + _provider.current.text;
        }
        return _provider.errorText.length > 0 ? _provider.errorText : _i18n.t("panel.loading");
    }

    toolTipSubText: {
        if (!_provider.configured) {
            return _i18n.t("panel.hintConfigure");
        }
        if (_provider.hasData) {
            var dirKey = Fmt.windDirectionKey(Plasmoid.configuration.windFormat,
                                              _provider.current.windDegree, _provider.current.windCompass);
            var scale = Fmt.windScaleValue(_provider.current.windScale);
            var wind = [_i18n.t(dirKey),
                        isNaN(scale) ? "" : _i18n.t("wind.scale", Math.round(scale))]
                       .filter(function (x) { return x.length > 0; }).join(" ");
            var bits = [wind,
                        Fmt.humidityText(_provider.current.humidity),
                        _i18n.t("panel.updatedAt", _provider.updatedText)];
            return bits.filter(function (x) { return x.length > 0; }).join(" · ");
        }
        return _i18n.t("panel.hintClick");
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: _i18n.t("panel.refresh")
            icon.name: "view-refresh"
            onTriggered: _provider.refreshAll()
        }
    ]
}
