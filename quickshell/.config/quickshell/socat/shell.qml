//@ pragma UseQApplication
//@ pragma IconTheme breeze-dark
import Quickshell
import qs.modules.bar
import qs.modules.overlays
import qs.modules.ipc
import qs.modules.desktop
import qs.modules.dock
import qs.modules.daemons

ShellRoot {
    Ipc {}
    Bottom {}
    DesktopWidgets {}
    IslandCatcher {}
    Bar {}
    StatusPill {}
    Dock {}
    Top {}
    ThemeWindow {}
    WallpaperWindow {}
    VolumeWindow {}
    NotificationWindow {}
    LockScreen {}
    PolkitWindow {}
    Idle {}
    GameWatch {}
}
