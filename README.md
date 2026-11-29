# qs-drawer
A new point of view to launchers?

`qs-drawer` is a sleek, touch-friendly, and dynamic application launcher built for [Quickshell](https://github.com/quickshell-mirror/quickshell). It sits discreetly at the bottom of your screen as an indicator bar and expands into a full application grid on hover or tap. I did this mainly for smaller screens like Notebook's to mimick even smaller screens like iPad's, because i like the lil bar.

## Previews

![Indicator Bar](readmepreview/preview-bar.jpg)
*The minimal indicator bar sitting idle at the bottom of the screen.*

![Launcher Opened](readmepreview/preview-drawer.jpg)
*The expanded application grid with smart sorting.*

![Animation](readmepreview/qs-drawer-preview.gif)
*Interaction and search animation.*

![No Results](readmepreview/preview-notfound.jpg)
*Clean fallback state when no applications match the query.*

## Features

- **Dynamic App Discovery:** Automatically scans system, local, and Flatpak `.desktop` files using a Python backend.
- **Smart Sorting:** Pinned applications stay at the top, followed by recently used apps, and then alphabetical order.
- **Instant Search:** Filter applications by name or executable command in real-time.
- **Keyboard Navigation:** Full keyboard support (Arrow keys to navigate, `Enter` to launch, `Tab` to autocomplete, `Esc` to close).
- **Touchscreen Ready:** Expanded hit areas, smooth flick-scrolling, and press-down visual feedback for tablet and touchscreen users (Still working on this part).

## Requirements

- [Quickshell](https://github.com/quickshell-mirror/quickshell)
- `python3`

## Usage

- **Open:** Hover over the bottom bar (or tap on it if using a touchscreen) to expand the launcher.
- **Search:** Start typing to filter applications.
- **Launch:** Click on an app or press `Enter` to launch it.
- **Navigation:** Use arrow keys to navigate the grid, `Tab` to autocomplete the name, and `Esc` to clear the search or close the launcher.
- **Close:** Right-click anywhere on the launcher, or press `Esc` twice, or once if the search input is empty.

## Configuration

To pin your favorite apps, open the QML file and edit the `pinnedApps` array. Make sure the names exactly match the names shown in the launcher.

```qml
  property var pinnedApps: ["Brave", "Alacritty"]
```
or if youre a hyprland user like me, type "hyprctl clients" on your terminal while the app you want to pin is opened in an active window and check its class name :D

Recently used applications are automatically tracked and saved in ~/.cache/quickshell-launcher-usage.json.
