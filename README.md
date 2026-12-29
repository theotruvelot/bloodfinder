# bloodfinder

> [!WARNING]
> **This project is vibecoded.** Nearly all of it was written by an AI agent (Claude Code), so don't assume a human has checked every line. It moves, renames and trashes your files: expect bugs, keep backups, and use it at your own risk.

A keyboard file manager for macOS, with a graph of your files and an MCP server. All of it is written in [Blood](https://github.com/anomalyco/blood), with no Swift or Objective-C.

**The interface is in French only for now.**

```sh
./install.sh             # build, install in ~/Applications and open
./install.sh --uninstall # remove the app; your settings stay
```

You need Blood 0.0.25 and an Apple Silicon Mac. On a Mac where the project was never built, run `blood pkg fetch` first.

The app looks like a small machine: keys at the bottom, which can be clicked too, a black screen for what you look at, a counter for what is going on. The four round knobs show the line, the sort order, the share of marked files and what you can undo; they don't turn. Each colour is a kind of file.

On first launch, six cards show the essentials. macOS then asks for access to Documents, Desktop or Downloads the first time you go there.

**Nothing is overwritten or deleted for good.** A name that is taken stays with its file, "delete" means "move to the trash", and `u` undoes.

## Shortcuts

`?` shows them all, `:` runs any action by its name. After a first key such as `g`, a hint shows what can follow.

| Keys | What they do |
|---|---|
| `h j k l` or arrows | Parent folder, down, up, enter |
| `↩` / `Space` | Open / see it large |
| `g h` `g d` `g t` `g p` | Home, Documents, Downloads, a path you type (Tab completes) |
| `H` `L` | Previous folder, next |
| `v` / `J K` / `⌘A` | Mark / extend / mark all |
| `y` `x` `p` | Copy, cut, paste (also `⌘C ⌘X ⌘V`, including with the Finder) |
| `d d` / `r` / `n` `N` / `D` | Trash / rename / new file, folder / duplicate |
| `u` / `⌃R` | Undo / redo |
| `f` / `F` / `/` | Find a file / search in texts / filter the folder |
| `Tab` | Graph, and back to the list on the chosen file |
| `t` `w` `⌘1…9` | Tabs |
| `a` | Open with the app of your choice |
| `e` `o` `O` `c` | Editor, terminal here, show in the Finder, copy the path |
| `⌘Y` | See what the agent suggests |

`5j` goes down five lines: the numbers on the left of the list give the distance to the cursor. At the bottom of the list, `j` or `↓` goes back to the top, and the other way round. The mouse works too, but nothing needs it.

## Opening with an app

`a` opens the file, the folder or everything marked with the app you pick. The default one and those that say they can come first, then all the others; type a few letters of its name. `Tab` aims at the folder you are in rather than at what is chosen: handy to open a whole project in an editor.

`⌘↩` in that list opens the file and keeps the app for every file of the same kind: from then on, `↩` uses it. `⌘↩` on that app again forgets it. The choice is written in the settings (`app = csv, /Applications/Numbers.app`) and only counts in bloodfinder: the Finder keeps its own.

For an app you use often, give it its key in the settings: `bind = P, open_with, PyCharm`.

## Graph

`Tab` shows the folder you are in: a dot per file, a light line between two files when one mentions the other, a square per folder. It understands Markdown links, `[[notes]]`, and imports, relative or by module name, of common languages. Arrows go to the nearest dot, `m` follows links, `T` hides the lines of folders, `+ - 0` zoom. Past 260 dots, the graph stops and says so: open a subfolder.

## Agent (MCP)

```sh
claude mcp add bloodfinder -- ~/Applications/Bloodfinder.app/Contents/MacOS/bloodfinder mcp
```

| Tool | What it does |
|---|---|
| `list_folder` `find_files` `search_text` `read_file` `graph` | Read, even when the app is closed |
| `context` | Where you are, and what you marked |
| `show` | Show you a file in a new tab |
| `propose` | Suggest moving, renaming, copying, creating or trashing |

`propose` changes nothing. The app shows a banner; `⌘Y` opens the list of steps, `Space` unticks some, `↩` accepts, `Esc` refuses. Afterwards, `u` undoes the whole thing. Without an answer, the suggestion goes away after four minutes.

The agent stays under `mcp_root` (your home by default), even through links. Hidden files and the Library are off limits to it. **What it reads goes to its provider**: to narrow that, set for example `mcp_root = ~/Documents/projects`, or `mcp = false` to turn it all off.

## Settings

In `~/.config/bloodfinder/bloodfinder.conf`, which `⌘,` opens and `⇧⌘R` reloads. Each shortcut there is a line `bind = keys, action`. `bind = b, exec, command` runs a command in the folder, with the chosen files in `"$@"`. `bloodfinder check` reports mistakes; a wrong line doesn't stop the others from working.

## Good to know

- **`u` doesn't undo** what your `exec` commands do, nor what you change in other apps. The history starts from nothing at each launch.
- **Between two disks**, moving becomes copying, then trashing the original.
- **One change at a time.** `Esc` stops a copy, of which nothing is then left. The app refuses to quit before the end.
- **iCloud**: browsing a folder downloads nothing, so a file that is only online has no preview.
- **No drag and drop**, no video preview, no Japanese or Chinese input in the fields.
- **After a rebuild**, macOS may ask again for access to folders, unless you have a certificate: `BLOODFINDER_SIGN="…" ./install.sh`.

## Code

| File | Role |
|---|---|
| `app.blood` | What each key does |
| `kit.blood`, `view.blood` | Colours, keys, knobs, screens; what is shown |
| `scene.blood`, `paint.blood` | Description of a picture, drawing it |
| `programs.blood` | The apps of the Mac |
| `ops.blood`, `disk.blood` | Steps, undo; carrying them out on disk |
| `tab.blood`, `field.blood`, `names.blood` | List, text field, names and paths |
| `walk.blood`, `search.blood`, `fuzzy.blood` | Walking folders and searching |
| `links.blood`, `graph.blood`, `atlas.blood` | Links between files, placing them, reading them |
| `agent.blood`, `tools.blood`, `door.blood` | What the agent may ask for, MCP server, socket to the app |
| `config.blood`, `tour.blood` | Settings, first cards |
| `mac.blood`, `window.blood`, `desk.blood`, `main.blood` | Calls to macOS, window, clipboard, loop |

```sh
blood test
```

The idea of driving AppKit from Blood, without native code, comes from [BloodKit](https://rastreus.com/bloodkit/). Blood is in pre-alpha: `package.blood` pins version 0.0.25.
