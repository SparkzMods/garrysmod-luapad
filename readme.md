![Luapad Advanced][ref-screenshot]

[![][ref-ws-view]][ref-workshop] [![][ref-ws-down]][ref-workshop] [![][ref-ws-date]][ref-ws-updt]

## Description

Luapad is an in-game scripting environment that lets you write, save and run Lua code without leaving Garry's Mod.
This advanced version overhauls the original editor with Notepad++ like functionality, multiple tabs, themes and
full localization. Code execution stays restricted to the people who should have it.

## Features

### Editor
 * Multi-tab editor that remembers its open tabs, the active tab and every per-tab setting between sessions
 * Lua syntax highlighting built from the live game. Global functions, libraries, enumerations and meta-tables are detected automatically
 * Syntax token cache rebuilt after a configurable number of days, or on demand with `luapad_syntax_reload`
 * Bundled [**JetBrains Mono NL**][ref-font-web] monospace font in six sizes (`Ctrl` + mouse wheel to zoom)
 * Word wrap, real tabs or spaces, adjustable tab size and an auto-fitting line number gutter
 * Show paragraph mode that draws spaces, tabs and line endings
 * Unlimited undo and redo for every edit, including trimming and case changes

### Navigation and editing tools
 * Search and replace in a separate window with match case, whole word, wrap around and Lua patterns
 * Find the next (`F3`) and previous (`Ctrl + F3`) match, even when the search window is closed
 * Bookmarks (`Ctrl + F2` to toggle, `F2` to jump) that follow the text when lines are added or removed
 * Go to row, trim trailing or leading spaces, block indent and upper / lower case conversion (`Ctrl + F5`)
 * Edit menus for trimming, tabs and spaces, title / camel / snake / kebab case, removing, ordering and sorting lines
 * Links in the code can be opened in the Steam overlay from the context menu

### Code execution
 * Run code on the client, on the server, on both (shared) or broadcast to every connected client
 * Server and broadcast execution are reserved for super-admins
 * Client execution respects `sv_allowcslua`

### Files
 * File browser for the `data`, `lua`, `addons`, `download` and `gamemodes` folders
 * Files outside the `data` folder open read-only, so game and addon files cannot be overwritten
 * Refresh, close or save the current tab, the tabs to the left or right, the others or all of them
 * Tab list for quick switching, plus tab sorting by name, path, type or content length
 * Custom tab labels and icons, plus copying of a file's name, path, date, size or theme

### Themes
 * Light and dark themes with bold variants, color inversion and themes taken from any installed Derma skin
 * Custom themes can be exported to a file and applied to one tab, or to all tabs at once (hold `Shift`)

### Settings and localization
 * User settings panel, plus an admin settings panel that applies values on the server
 * Admins decide whether file operations may reach the whole data or game folder
 * Every tooltip, menu item and status message can be translated through the localization files
 * Status bar with colored messages and sounds for success, warnings and errors

![Luapad menus][ref-context]

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| `Ctrl + N` | New file |
| `Ctrl + O` | Open |
| `Ctrl + S` | Save |
| `Ctrl + Alt + S` | Save as |
| `Ctrl + G` | Run on the client |
| `Ctrl + T` | Run on the server |
| `Ctrl + B` | Run shared |
| `Ctrl + F` | Search |
| `Ctrl + H` | Replace |
| `F3` / `Ctrl + F3` | Next / previous match |
| `Ctrl + F2` / `F2` | Toggle bookmark / jump to bookmark |
| `Ctrl + F5` | Upper / lower case conversion |
| `Ctrl + Z` / `Ctrl + Y` | Undo / redo |
| `Ctrl + A` | Select all |
| `Tab` / `Shift + Tab` | Indent / unindent the selection |
| `Ctrl + F4` | Close the tab |
| `Alt + F4` | Close the editor |
| `F1` | About |

## Server configuration

| ConVar | Description |
| --- | --- |
| `luapad_adminonly` | Makes the addon usable by admins only (enabled by default) |
| `luapad_endataorg` | Allows file operations in the whole `data` folder |
| `luapad_engameorg` | Allows file operations in the whole game folder |
| `luapad_chatmtime` | Delay between "access denied" chat messages |
| `luapad_autorenew` | Days after which the syntax cache is rebuilt (`0` disables it) |

## Installation

1. Download the repository, either with `git clone` or as a [ZIP file][ref-zip-rel].
2. Extract it into `garrysmod/addons/`, so the path looks like `garrysmod/addons/garrysmod-luapad/lua/...`.
3. Start the game and type `luapad` in the console. Binding it to a key is recommended:
   ```
   bind <key> luapad
   ```

## Issues

Found a bug or have a suggestion? [Report an issue here](https://github.com/dvdvideo1234/garrysmod-luapad/issues).

## Credits
 * Original Luapad by **DarKSunrise** aka Assassini, ported to GMod 13 by **SparkZ**
 * Editor based on the Wire Expression 2 editor by Andreas "Syranide" Svensson
 * Icons: [Silk icon set by Mark James][ref-icon-link] (CC BY 2.5)
 * Font: [JetBrains Mono NL by JetBrains][ref-font-web] (Fee License with credit)

### License disclaimer

Luapad was originally developed for an older version of Garry's Mod. This add-on started as a port of the
original when Garry's Mod moved to a newer version. If you are one of the original owners of this code and
wish to change the license, please get in touch.

Reuploading, source stealing and selling this addon is not allowed.

## Support

If you like what I do and want to support me: [paypal.me/DeyanVasilev](https://paypal.me/DeyanVasilev)

[ref-ws-view]: https://img.shields.io/steam/views/3855447076
[ref-ws-down]: https://img.shields.io/steam/downloads/3855447076
[ref-ws-date]: https://img.shields.io/steam/update-date/3855447076
[ref-workshop]: https://steamcommunity.com/sharedfiles/filedetails/?id=3855447076
[ref-ws-updt]: https://steamcommunity.com/sharedfiles/filedetails/changelog/3855447076
[ref-screenshot]: https://raw.githubusercontent.com/dvdvideo1234/garrysmod-luapad/refs/heads/optimize/data/luapad/tools/pictures/screenshot.jpg
[ref-context]: https://raw.githubusercontent.com/dvdvideo1234/garrysmod-luapad/refs/heads/optimize/data/luapad/tools/pictures/menu.gif
[ref-zip-rel]: https://github.com/dvdvideo1234/garrysmod-luapad/archive/optimize.zip
[ref-font-web]: https://www.jetbrains.com/lp/mono/#intro
[ref-icon-link]: https://heyter.github.io/js-famfamfam-search/
