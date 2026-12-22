import QtQuick
import Quickshell
import Quickshell.Io
import "." as Plugin

ShellRoot {
    id: testRoot

    QtObject {
        id: settings
        property string language: ""
        signal pluginDataChanged(string pluginId)
        function loadPluginState(pluginId, key, fallback) { return key === "recentEmojis" ? "" : fallback; }
        function savePluginState(pluginId, key, value) {}
        function loadPluginData(pluginId, key, fallback) { return key === "searchLanguage" ? language : fallback; }
        function savePluginData(pluginId, key, value) { throw new Error("Unexpected settings write: " + key); }
    }
    Plugin.EmojiLauncher { id: launcher; pluginService: settings }

    property FileView completionFile: FileView {
        path: Quickshell.env("DMS_EMOJI_TEST_RESULT")
        blockWrites: true
    }

    property var steps: []
    property int step: 0

    function first(query) {
        const items = launcher.getItems(query);
        return items.length > 0 ? items[0].action : "";
    }

    function check(condition, message) {
        if (!condition)
            throw new Error(message);
    }

    function fail(error) {
        console.error("FAIL: " + error.message);
        Qt.exit(1);
    }

    // Each step switches the language, then waits for the locale file to load.
    function setLanguage(language, next) {
        const previous = launcher.localizedKeywords;
        settings.language = language;
        settings.pluginDataChanged("emojiLauncher");
        let tries = 0;
        const poll = function () {
            try {
                const loaded = launcher.localizedKeywords;
                if (loaded !== previous && (language === "") === (Object.keys(loaded).length === 0)) {
                    next();
                    return;
                }
                check(++tries < 200, "Locale " + language + " did not load");
                pollTimer.callback = poll;
                pollTimer.restart();
            } catch (error) {
                fail(error);
            }
        };
        poll();
    }

    Timer { id: pollTimer; interval: 20; property var callback: null; onTriggered: callback() }

    Component.onCompleted: Qt.callLater(function () {
        try {
            check(launcher.resolveSearchLanguage("auto", "nl_NL") === "nl", "auto nl_NL");
            check(launcher.resolveSearchLanguage("auto", "en_US") === "", "auto en_US");
            check(launcher.resolveSearchLanguage("auto", "zh_TW") === "zh-Hant", "auto zh_TW");
            check(launcher.resolveSearchLanguage("auto", "zh_CN") === "zh", "auto zh_CN");
            check(launcher.resolveSearchLanguage("", "nl_NL") === "", "English only");
            check(launcher.resolveSearchLanguage("xx", "nl_NL") === "", "unknown language");
            check(launcher.resolveSearchLanguage("de", "nl_NL") === "de", "explicit language");

            const englishHeart = launcher.getItems("heart").map(item => item.action);
            check(!launcher.getItems("rood hart").some(item => item.action === "copy:❤️"), "English-only search matched Dutch");

            setLanguage("nl", function () {
                check(first("rood hart") === "copy:❤️", "nl: rood hart -> " + first("rood hart"));
                const heart = launcher.getItems("rood hart")[0];
                check(heart.name === "Rood hart", "nl: localized name " + heart.name);
                check(heart.comment.startsWith("Red Heart · "), "nl: English name in comment " + heart.comment);
                check(launcher.getItems("").every(item => item.name.length > 0), "nl: empty query names");
                check(launcher.getItems("zwaaiende hand").some(item => item.action === "copy:👋"), "nl: zwaaiende hand");
                check(launcher.getItems("grijnzend").some(item => item.action === "copy:😀"), "nl: grijnzend");
                check(launcher.getItems("heart")[0].action === englishHeart[0], "nl: English top result changed");
                setLanguage("ja", function () {
                    check(launcher.getItems("ハート").some(item => item.action === "copy:❤️" && item.name === "赤いハート"), "ja: ハート");
                    check(!launcher.getItems("rood hart").some(item => item.action === "copy:❤️"), "ja: Dutch keywords still active");
                    setLanguage("", function () {
                        check(!launcher.getItems("rood hart").some(item => item.action === "copy:❤️"), "English only: Dutch matched");
                        check(launcher.getItems("red heart")[0].name === "Red Heart", "English only: name not restored");
                        console.log("PASS: localized search");
                        completionFile.setText("passed");
                        Qt.exit(0);
                    });
                });
            });
        } catch (error) {
            fail(error);
        }
    })
}
