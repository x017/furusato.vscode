# Furusato for PyCharm / JetBrains IDEs

> **"Furusato" (ふるさと)** — _a cozy place you return to._

A dark, modern theme for PyCharm and all JetBrains IDEs (IntelliJ, WebStorm, GoLand, Rider, etc.) with soft blues, greys, and subtle contrasts. Ported from the [Furusato VS Code theme](https://github.com/x017/furusato-vscode).

## Contents

```
pycharm/
├── furusato-theme.jar       ← Install this file (Plugin from Disk)
├── furusato-theme/          ← Plugin source (used by build.sh)
│   ├── META-INF/
│   │   └── plugin.xml
│   └── themes/
│       ├── Furusato.theme.json
│       └── Furusato.icls
├── Furusato.icls            ← Standalone editor scheme (manual import)
├── Furusato.theme.json      ← Standalone UI theme (reference)
├── build.sh                 ← Rebuilds the JAR after edits
├── install.sh               ← Automated installer (Linux/macOS)
├── uninstall.sh             ← Uninstaller
└── README.md
```

## Installation

### Option 1: Install from JAR (Recommended)

1. Open your JetBrains IDE
2. Go to **Settings** (`Ctrl+Alt+S` / `Cmd+,`) → **Plugins**
3. Click the ⚙️ gear icon → **Install Plugin from Disk...**
4. Select **`furusato-theme.jar`** from this directory
5. Click **OK** and **restart** the IDE
6. Go to **Settings → Appearance & Behavior → Appearance**
7. Select **Furusato** from the **Theme** dropdown
8. Go to **Settings → Editor → Color Scheme** and select **Furusato**

### Option 2: Automated Install (Linux/macOS)

```bash
cd pycharm/
chmod +x install.sh
./install.sh
```

The script detects your installed JetBrains IDEs and copies the JAR into the correct `plugins/` directory.

### Option 3: Editor Scheme Only (Quick)

If you only want syntax highlighting without the full UI theme:

1. Open **Settings** → **Editor → Color Scheme**
2. Click ⚙️ → **Import Scheme...**
3. Select `Furusato.icls` from this directory
4. Click **Apply**

## Rebuilding the JAR

If you edit the theme files in `furusato-theme/themes/`, rebuild the JAR:

```bash
cd pycharm/
chmod +x build.sh
./build.sh
```

Then reinstall it via the steps above.

## Palette

| Element | Color | Usage |
|---|---|---|
| **Background** | `#090b0d` | Editor, panels |
| **Foreground** | `#adbac7` | Default text, variables |
| **Comments** | `#8a949e` | Line/block/doc comments |
| **Strings** | `#647f9e` | String literals |
| **Keywords** | `#8f8fb3` *(italic)* | Keywords, control flow |
| **Functions** | `#8f8fb3` *(italic)* | Function names, calls |
| **Types/Classes** | `#7a8db0` | Class names, type references |
| **Numbers** | `#6f6f87` | Numeric literals, constants |
| **Tags** | `#54657d` | HTML/XML tags, attributes |
| **Properties** | `#7fa8c9` | JSON keys, YAML keys, fields |
| **Errors** | `#B86A6A` | Error underlines, error stripe |
| **Warnings** | `#f2d49e` | Warning underlines, highlights |
| **Accent** | `#64778d` | Buttons, badges, links, focus |

## Features

- Complete IDE UI theming: toolbars, tool windows, dialogs, menus, popups, notifications
- Editor color scheme with syntax highlighting for Python, JavaScript, TypeScript, HTML/CSS, JSON, YAML, XML, Markdown, and more
- Console / terminal ANSI colors matching the VS Code theme
- Diff viewer colors
- Debugger highlighting (breakpoints, execution point)
- Rainbow bracket colors
- Git/VCS log colors
- Inline parameter hints
- Code inspection underlines (errors, warnings, info)

## Compatibility

- PyCharm 2022.2+
- IntelliJ IDEA 2022.2+
- WebStorm 2022.2+
- GoLand 2022.2+
- Rider 2022.2+
- CLion 2022.2+
- Any JetBrains IDE from 2022.2 onwards

## Uninstall

**Via IDE**: Settings → Plugins → Installed → Furusato Theme → Uninstall → Restart

**Via script**:
```bash
chmod +x uninstall.sh
./uninstall.sh
```

## Troubleshooting

**Theme doesn't appear in the Theme dropdown?**
- Make sure you installed `furusato-theme.jar` (the JAR file), not the `furusato-theme` folder
- Fully restart the IDE (kill the process, don't just close the window)
- Check the plugin is enabled: Settings → Plugins → Installed → Furusato Theme → should be checked

**"Install Plugin from Disk" OK button is greyed out?**
- You may have selected the `furusato-theme` folder instead of the `furusato-theme.jar` file
- The dialog requires a `.jar` or `.zip` file — select `furusato-theme.jar`

**Editor colors don't change?**
- After selecting the Furusato theme in Appearance, also go to Editor → Color Scheme and select Furusato
- Or re-import the `.icls` file: Settings → Editor → Color Scheme → ⚙️ → Import Scheme

## License

MIT
