// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

// QWeather's terms require the data source to be visible wherever the data is
// shown; the icons additionally need a CC BY 4.0 credit.
RowLayout {
    id: root

    property var i18n: null

    Layout.fillWidth: true
    Layout.topMargin: Kirigami.Units.smallSpacing

    PlasmaComponents3.Label {
        Layout.fillWidth: true
        text: root.i18n ? root.i18n.t("popup.attribution") : ""
        textFormat: Text.StyledText
        linkColor: Kirigami.Theme.linkColor
        font: Kirigami.Theme.smallFont
        opacity: 0.65
        wrapMode: Text.Wrap
        onLinkActivated: function (link) {
            Qt.openUrlExternally(link);
        }
    }
}
