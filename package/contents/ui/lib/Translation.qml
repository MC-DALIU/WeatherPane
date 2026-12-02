import QtQuick
import org.kde.plasma.plasma5support as P5Support
import "../../code/i18n.js" as I18n
import "../../translations/zh_CN.js" as Zh
import "../../translations/en.js" as En

// Reactive translation front-end.
//
// * Built-in languages ship as .pragma library dictionaries (zh_CN.js, en.js).
// * Extra / overriding languages are plain JSON files in `userDir`, named
//   `<code>.json` (e.g. ja.json). They are read by running `cat` through
//   Plasma's executable data engine, because QML cannot read arbitrary files.
// * `revision` is bumped whenever the dictionaries change; `t()` reads it, so
//   any binding that calls t() re-evaluates when the language changes.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    // "auto" | "zh_CN" | "en" | <code of a user JSON file>
    property string language: "auto"
    property string userDir: ""
    property int revision: 0
    property string resolved: "zh_CN"
    property string loadError: ""

    readonly property var builtin: ({
        "zh_CN": Zh.strings,
        "en": En.strings
    })

    Component.onCompleted: root.reload()
    onLanguageChanged: root.reload()
    onUserDirChanged: root.reload()

    function systemLanguage() {
        var name = String(Qt.locale().name || "");
        return name.indexOf("zh") === 0 ? "zh_CN" : "en";
    }

    function reload() {
        var code = root.language === "auto" ? root.systemLanguage() : String(root.language);
        root.resolved = code;
        root.loadError = "";

        var base = En.strings;
        var table = root.builtin[code] || {};   // partial for user-only languages
        I18n.install(base, table);
        root.revision += 1;

        if (root.userDir.length > 0) {
            root.loadUserFile(code);
        }
    }

    function loadUserFile(code) {
        var dir = String(root.userDir).replace(/\/+$/, "");
        if (dir.length === 0 || /[\n"'`$;&|<>(){}]/.test(dir)) {
            root.loadError = "invalid path";
            return;
        }
        var safe = dir.replace(/'/g, "'\\''");
        exec.run("cat '" + safe + "/" + code + ".json' 2>/dev/null");
    }

    function applyUserJson(text) {
        if (!text || text.trim().length === 0) {
            return;
        }
        var parsed = null;
        try {
            parsed = JSON.parse(text);
        } catch (e) {
            root.loadError = "invalid json";
            return;
        }
        if (!parsed || typeof parsed !== "object") {
            root.loadError = "invalid json";
            return;
        }
        var merged = root.builtin[root.resolved] || {};
        var copy = {};
        for (var k in merged) {
            copy[k] = merged[k];
        }
        for (var j in parsed) {
            if (j.charAt(0) === "_") {
                continue; // "_comment", "_name" etc. are metadata
            }
            copy[j] = parsed[j];
        }
        I18n.install(En.strings, copy);
        root.revision += 1;
    }

    P5Support.DataSource {
        id: exec

        engine: "executable"
        connectedSources: []

        function run(command) {
            root.pendingCommand = command;
            connectSource(command);
        }

        onNewData: function (source, data) {
            exec.disconnectSource(source);
            if (source !== root.pendingCommand) {
                return;
            }
            root.applyUserJson(data["stdout"] || "");
        }
    }

    property string pendingCommand: ""

    // ---------------------------------------------------------------- lookup
    // Reading `revision` here is what makes QML bindings depend on the language.
    function t(key, arg1, arg2) {
        if (revision < 0) {
            return "";
        }
        return I18n.t(key, arg1, arg2);
    }
}
