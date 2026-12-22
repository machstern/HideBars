# HideBars

A tiny World of Warcraft: Forever addon that hides UI bars you don't need:

- **Bags bar** (backpack, bag slots, keyring)
- **Game menu bar** (the micro menu buttons; the queue icon stays visible)
- **Stance bar** (druid forms, warrior stances, stealth)
- **Pet bar**
- **XP bar** (a tracked reputation bar still shows)

All five are hidden by default. Keybinds keep working: B still opens bags, C/P/Esc still open their windows, and stance and pet keybinds still go to the hidden buttons.

It runs once at login and when you use the command. Nothing runs in the background.

## Install

Copy the `HideBars` folder into `World of Warcraft\_forever_\Interface\AddOns\`, then restart the game or type `/reload`.

## Commands

| Command | What it does |
| --- | --- |
| `/hidebars` | Lists each bar and whether it's hidden |
| `/hidebars bags` | Toggles the bags bar |
| `/hidebars menu` | Toggles the game menu bar |
| `/hidebars stance` | Toggles the stance bar |
| `/hidebars pet` | Toggles the pet bar |
| `/hidebars xp` | Toggles the XP bar |

`/hbars` works as a shorter alias. Settings are saved per character. If you toggle a bar during combat, the change happens when combat ends.

## License

MIT. See [LICENSE](LICENSE).
