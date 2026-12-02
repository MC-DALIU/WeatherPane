// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami
import "../../code/icons.js" as Icons
import "../../code/theme-icons.js" as ThemeIcons

// Renders a QWeather condition icon. Three sources, all falling back to the
// bundled mono font so a code is never blank:
//
//   "font"   – bundled "QWeather Icons" font, tinted with the theme text colour
//              (crisp at any size, works on light and dark)
//   "theme"  – the desktop's own weather-* icons (Breeze/Adwaita/Papirus…),
//              coloured, adapts to the active icon theme
//   "custom" – a folder of <code>.png / <code>.svg supplied by the user
Item {
    id: root

    property string code: ""
    property string source: "font"      // "font" | "theme" | "custom"
    property string customIconDir: ""
    property color color: Kirigami.Theme.textColor
    property real glyphScale: 0.95

    implicitWidth: Kirigami.Units.iconSizes.medium
    implicitHeight: implicitWidth

    readonly property string themeName: ThemeIcons.nameFor(root.code)
    readonly property bool useCustom: root.source === "custom" && root.customIconDir.length > 0
    readonly property string customBase: useCustom
        ? "file://" + String(root.customIconDir).replace(/\/+$/, "") + "/" + root.code
        : ""

    readonly property bool pngReady: useCustom && customPng.status === Image.Ready
    readonly property bool svgReady: useCustom && customSvg.status === Image.Ready
    readonly property bool showingCustom: pngReady || svgReady
    readonly property bool showingTheme: root.source === "theme" && root.themeName.length > 0

    FontLoader {
        id: iconFont
        source: "../../fonts/qweather-icons.ttf"
    }

    // Two static candidates instead of reactive re-assignment: probing by
    // rewriting `source` from onStatusChanged would bounce between png/svg and
    // trip QML's binding-loop detector.
    Image {
        id: customPng

        anchors.fill: parent
        visible: root.pngReady
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        source: root.customBase.length > 0 ? root.customBase + ".png" : ""
    }

    Image {
        id: customSvg

        anchors.fill: parent
        visible: root.useCustom && !root.pngReady && root.svgReady
        fillMode: Image.PreserveAspectFit
        smooth: true
        source: root.useCustom && !root.pngReady && root.customBase.length > 0
                ? root.customBase + ".svg"
                : ""
    }

    // Theme icons keep their own colours, so no tint is applied.
    Kirigami.Icon {
        anchors.fill: parent
        visible: !root.showingCustom && root.showingTheme
        source: root.themeName
    }

    Text {
        anchors.centerIn: parent
        visible: !root.showingCustom && !root.showingTheme
                 && iconFont.status === FontLoader.Ready && root.code.length > 0
        text: Icons.glyphFor(root.code)
        color: root.color
        font.family: iconFont.name
        font.pixelSize: Math.max(1, Math.round(Math.min(root.width, root.height) * root.glyphScale))
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        // The glyph font is designed on a 1em box; nudge it so the visual
        // centre matches the item centre instead of the baseline.
        y: (root.height - height) / 2 - Math.round(root.height * 0.02)
    }
}
