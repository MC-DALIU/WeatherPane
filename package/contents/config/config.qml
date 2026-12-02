// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import org.kde.plasma.configuration
import "../ui/lib" as AppletLib

ConfigModel {
    // Category names follow the system language: the config model has no access
    // to the applet's own settings, and an applet-level override that also
    // renames the dialog categories would be confusing anyway.
    readonly property var i18n: AppletLib.Translation {
        language: "auto"
    }

    ConfigCategory {
        name: i18n.t("settings.categoryConnection")
        icon: "network-connect"
        source: "config/ConfigGeneral.qml"
    }

    ConfigCategory {
        name: i18n.t("settings.categoryDisplay")
        icon: "preferences-desktop-display"
        source: "config/ConfigDisplay.qml"
    }
}
