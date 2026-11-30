# qs-drawer [![Latest Release](https://img.shields.io/github/v/release/nsrbzkrt/qs-drawer?include_prereleases&style=flat-square&color=blue)](https://github.com/nsrbzkrt/qs-drawer/releases)

A new point of view to launchers.A new point of view to launchers?

`qs-drawer` is a sleek, touch-friendly, and dynamic application launcher built for [Quickshell](https://github.com/quickshell-mirror/quickshell). It sits discreetly at the bottom of your screen as an indicator bar and expands into a full application grid on hover or tap. I did this mainly for smaller screens like Notebook's to mimick even smaller screens like iPad's, because i like the lil bar.

## Previews

![Indicator Bar](readmepreview/preview-bar.jpg)
*When idle, its just a small bar at the bottom of the screen, only needs one popcorn.*

![Launcher Opened](readmepreview/preview-drawer.jpg)
*The expanded application grid with smart sorting features.*

![Animation](readmepreview/qs-drawer-preview.gif)
*Interaction and search, tried my best..*

![No Results](readmepreview/preview-notfound.jpg)
*Clean fallback state when no applications match the query.*

## Usage

- To **open,** hover over the bottom bar (or tap on it if using a touchscreen) to expand the launcher.
- To **search,** start typing directly with keyboard autofocus to the searchbar, for apps or its filters.
- To **launch** apps, click on an app or press `Enter` when you select your app.
- To **navigate** around, use arrow keys, `Tab` to autocomplete, and `Esc` to clear.
- To **close,** right click anywhere on the launcher, or press `Esc` twice, or once if the search input is empty.

## Features

- **Periodically** scans system, local, and Flatpak `.desktop` files using a Python backend.
- **Pinned** applications stay at the top, followed by recently used apps, and then alphabetical order.
- **Filter** applications by name or executable command in real-time.
- Full **keyboard** support (Arrow keys to navigate, `Enter` to launch, `Tab` to autocomplete, `Esc` to close).
- And for **touchscreens,** expanded hit areas, smooth flick-scrolling, and press-down visual feedback for tablet and touchscreen users (Experimental).

## Requirements

- [Quickshell](https://github.com/quickshell-mirror/quickshell) (git version is recommended)
- `python3`

## Configuration & More

To pin your favorite apps, open the QML file and edit the `pinnedApps` array (14th row). Make sure the names exactly match the names shown in the launcher.

```qml
  property var pinnedApps: ["Brave", "Alacritty"]
```
or if youre a hyprland user like me, type "hyprctl clients" on your terminal while the app you want to pin is opened in an active window and check its full or class name :D

Recently used applications are automatically tracked and saved in `~/.cache/quickshell-launcher-usage.json.`

## Installation and Setup :D

1. Clone the repository:

```bash
git clone https://github.com/nsrbzkrt/qs-drawer.git
```

2. Copy the launcher folder to your Quickshell configuration directory:

```bash
cp -r qs-drawer/qs-drawer ~/.config/quickshell/
```

3. Run it from the terminal to test:

```bash
qs -c ~/.config/quickshell/qs-drawer
```

## Autostart
To run qs-drawer automatically on startup, you can add the following command to your compositor's config (e.g., Hyprland's exec-once):

```bash
exec-once = qs -c ~/.config/quickshell/qs-drawer
```

## Quick Setup (All-in-one)
If you want to clone, copy, and run it in one go:

```
git clone https://github.com/nsrbzkrt/qs-drawer.git
cp -r qs-drawer/qs-drawer ~/.config/quickshell/
qs -c ~/.config/quickshell/qs-drawer
```
(but you still need to do the autostart part manually)

wow.. thanks for reading all this, hope you like it! If you have any suggestions, reach me via my links:

https://nsrbzkrt.dev/contact
