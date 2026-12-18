# Estilo Mac Dock

Replacement dock with window previews, app indicators, and minimize animations.

![Desktop preview of Estilo Mac Dock](preview.png)

## Install

Requires Omarchy 4.6.1 or newer. Tested against Omarchy 4.6.1.

```sh
omarchy plugin add https://github.com/MarcianoDeHolanda/omarchy-estilo-mac-dock.git --enable
```

## Usage

Enabling this plugin switches from the built-in Omarchy dock. Hover over an app with multiple windows to choose a window from its previews. Click the focused app to minimize its window, or click it again to restore it. Use the dock settings menu to choose **Always shown** and **Glassy** for the Estilo Mac look.

Thumbnail previews depend on Hyprland and Quickshell's window capture support. The dock uses Omarchy's current app icon set and theme colors.

Based on the [Omarchy dock](https://github.com/omacom/omarchy/tree/master/shell/plugins/dock), with modifications. Disabling or removing this plugin restores the built-in dock.

## Disable or remove

```sh
omarchy plugin disable notta.estilo-mac-dock
# Or uninstall it
omarchy plugin remove notta.estilo-mac-dock
```

[Estilo Mac theme](https://github.com/MarcianoDeHolanda/omarchy-estilo-mac-theme) · [MIT License](LICENSE)

## Preview credit

The preview wallpaper is [Snowy mountain peaks under a pink sky by Diego PH](https://unsplash.com/photos/snowy-mountain-peaks-under-pink-sky-VmRxRz0gD_s), available under the [Unsplash License](https://unsplash.com/license). The preview uses demo content.
