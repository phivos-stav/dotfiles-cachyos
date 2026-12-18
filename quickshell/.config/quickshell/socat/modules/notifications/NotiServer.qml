pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import qs.modules.Services
import qs.settings

Singleton {
    id: root
    property list<Notification> notifications: server.trackedNotifications.values
    property var history: [] // JS objects can't be carried over a reload, so only the count below is
    // kept across QML reloads
    property alias unread: keep.unread
    property alias dnd: keep.dnd

    PersistentProperties {
        id: keep
        reloadableId: "notiserver"
        property int unread: 0
        property bool dnd: false
        property bool pomodoroHeld: false
        property bool dndBeforePomodoro: false
    }

    onDndChanged: Island.showToggle("moon", "Do Not Disturb", dnd)

    // Pomodoro focus blocks: Do Not Disturb on, then back to what it was before.
    property alias pomodoroHeld: keep.pomodoroHeld
    property alias dndBeforePomodoro: keep.dndBeforePomodoro
    Connections {
        target: Pomodoro
        function onFocusModeChanged() {
            if (Pomodoro.focusMode) {
                if (!root.pomodoroHeld)
                    root.dndBeforePomodoro = root.dnd;
                root.pomodoroHeld = true;
                root.dnd = true;
            } else if (root.pomodoroHeld) {
                root.pomodoroHeld = false;
                root.dnd = root.dndBeforePomodoro;
            }
        }
    }

    NotificationServer {
        id: server
        actionsSupported: true
        imageSupported: true
        bodyImagesSupported: true

        onNotification: notification => {
            const info = {
                appName: notification.appName,
                summary: notification.summary,
                body: notification.body,
                image: notification.image,
                appIcon: notification.appIcon,
                time: new Date()
            };
            if (!root.dnd) {
                notification.tracked = true;
                // drop it out of the island like an iOS banner (the card window stays as the fallback)
                if (Config.cfg.island.banners)
                    Island.pushBanner(notification);
            }
            root.history = [info].concat(root.history).slice(0, 20);
            if (!Island.open)
                root.unread++;
        }
    }
}
