import QtQuick
import Quickshell.Io
import qs.Services
import qs.Modules.Plugins

// Background surface: DMS creates it at startup, unlike the launcher component, which is
// only created on first use. It exposes an IPC target so a single keyboard shortcut can
// open the launcher with the emoji trigger already typed:
//   dms ipc call emojiLauncher toggle
PluginComponent {
    id: root

    // The user's trigger from the plugin settings, so a custom trigger keeps working.
    function query() {
        const trigger = PluginService.getPluginTrigger("emojiLauncher");
        return trigger ? trigger + " " : "";
    }

    IpcHandler {
        target: "emojiLauncher"

        function open(): string {
            PopoutService.openDankLauncherV2WithQuery(root.query());
            return "EMOJI_LAUNCHER_OPEN_SUCCESS";
        }

        function toggle(): string {
            PopoutService.toggleDankLauncherV2WithQuery(root.query());
            return "EMOJI_LAUNCHER_TOGGLE_SUCCESS";
        }
    }
}
