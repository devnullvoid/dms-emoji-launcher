import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "emojiLauncher"

    Component.onCompleted: {
        const currentTrigger = root.loadValue("trigger", ":e");
        if (!currentTrigger || currentTrigger.trim().length === 0)
            root.saveValue("trigger", ":e");
    }

    StyledText {
        width: parent.width
        text: "Emoji & Unicode Launcher"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Font.Bold
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "Search and copy emojis and unicode characters directly from the launcher."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StringSetting {
        id: triggerSetting
        settingKey: "trigger"
        label: "Trigger"
        description: "Examples: :, ;, em, etc. Avoid triggers reserved by DMS or other plugins (e.g., / for file search)."
        placeholder: ":e"
        defaultValue: ":e"
    }

    SelectionSetting {
        settingKey: "defaultSkinTone"
        label: "Default Skin Tone"
        description: "Preferred skin tone shown first for people and hand emojis. Other tones remain available below."
        defaultValue: ""
        options: [
            { label: "None (yellow)",      value: "" },
            { label: "\uD83C\uDFFB Light",        value: "\uD83C\uDFFB" },
            { label: "\uD83C\uDFFC Medium-Light",  value: "\uD83C\uDFFC" },
            { label: "\uD83C\uDFFD Medium",        value: "\uD83C\uDFFD" },
            { label: "\uD83C\uDFFE Medium-Dark",   value: "\uD83C\uDFFE" },
            { label: "\uD83C\uDFFF Dark",          value: "\uD83C\uDFFF" }
        ]
    }

    SelectionSetting {
        settingKey: "searchLanguage"
        label: "Search Language"
        description: "Also match emoji names and keywords in this language (from Unicode CLDR). English search always works."
        defaultValue: "auto"
        options: [
            { label: "Automatic (system language)", value: "auto" },
            { label: "English only",               value: "" },
            { label: "Nederlands",                 value: "nl" },
            { label: "Deutsch",                    value: "de" },
            { label: "Français",                   value: "fr" },
            { label: "Español",                    value: "es" },
            { label: "Português",                  value: "pt" },
            { label: "Italiano",                   value: "it" },
            { label: "Polski",                     value: "pl" },
            { label: "Русский",                    value: "ru" },
            { label: "Türkçe",                     value: "tr" },
            { label: "日本語",                      value: "ja" },
            { label: "한국어",                      value: "ko" },
            { label: "简体中文",                    value: "zh" },
            { label: "繁體中文",                    value: "zh-Hant" }
        ]
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    ToggleSetting {
        id: pasteOnSelectToggle
        settingKey: "pasteOnSelect"
        label: "Paste on Select"
        description: value ? "Immediately paste as well as copying to the clipboard. Requires wtype" : "Use shift+return to directly paste."
        defaultValue: false
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    ToggleSetting {
        id: useDMSToggle
        settingKey: "useDMS"
        label: "Clipboard Program"
        description: value ? "Use DMS clipboard command (dms cl copy) with wl-copy fallback." : "Use wl-copy for clipboard operations."
        defaultValue: true
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StyledText {
        width: parent.width
        text: "Features"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Medium
        color: Theme.surfaceText
    }

    Column {
        width: parent.width
        spacing: Theme.spacingXS
        leftPadding: Theme.spacingM

        Repeater {
            model: ["1k+ emojis & unicode symbols (faces, tools, math, currency)", "Nerd Font glyph catalog for launcher / terminal icons", "Search by name, character, or keyword", "Click to copy to clipboard"]

            StyledText {
                required property string modelData
                text: "• " + modelData
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceVariantText
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StyledText {
        width: parent.width
        text: "Usage"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Medium
        color: Theme.surfaceText
    }

    Column {
        width: parent.width
        spacing: Theme.spacingXS
        leftPadding: Theme.spacingM
        bottomPadding: Theme.spacingL

        Repeater {
            model: ["1. Open Launcher (Ctrl+Space or click launcher button)", "2. Type your trigger (default: :e) to filter to emojis/unicode", "3. Search by typing: ':e smile', ':e heart', ':e copyright', etc.", "4. Press Enter to copy to clipboard", "5. Press Shift+Enter to paste directly into the focused app"]

            StyledText {
                required property string modelData
                text: modelData
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.surfaceVariantText
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.outline
        opacity: 0.3
    }

    StyledText {
        width: parent.width
        text: "Keyboard Shortcut"
        font.pixelSize: Theme.fontSizeMedium
        font.weight: Font.Medium
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "Open the emoji search with one key press, like Win+. on Windows: bind a shortcut to this command (Settings → Keybinds, action type Spawn, or your compositor config). It opens the launcher with your trigger already typed."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    Rectangle {
        width: parent.width
        height: commandText.implicitHeight + Theme.spacingS * 2
        radius: Theme.cornerRadius
        color: Theme.surfaceContainerHigh

        // Selectable so it can be copied into the keybind editor or a config file.
        TextEdit {
            id: commandText
            anchors.fill: parent
            anchors.margins: Theme.spacingS
            text: "dms ipc call emojiLauncher toggle"
            readOnly: true
            selectByMouse: true
            font.family: "monospace"
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.surfaceText
            selectionColor: Theme.primary
            selectedTextColor: Theme.primaryText
        }
    }

    StyledText {
        width: parent.width
        bottomPadding: Theme.spacingL
        text: "Use open instead of toggle to keep the launcher open when the shortcut is pressed again."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }
}
