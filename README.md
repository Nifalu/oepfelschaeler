

<p align="center">
  <img src="assets/apple-peeler.png" alt="Öpfelschäler" width="200">
</p>

# Öpfelschäler

**Peeling away macOS junk so your files play nice with the rest of the world.**

Ever hand a USB stick to a Windows user and watch them discover 400 `.DS_Store` files? Or zip up a folder only for your Linux colleague to find a mysterious `__MACOSX/` directory? Öpfelschäler fixes that.

A collection of small, focused shell scripts that remove or fix macOS-specific annoyances when sharing files, drives, or repos. Each tool works as a standalone CLI command **and** as a macOS Quick Action (right-click in Finder).

## Install

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Nifalu/oepfelschaeler/main/install-remote.sh)
```

Or clone manually:

```bash
git clone https://github.com/Nifalu/oepfelschaeler.git
cd oepfelschaeler
./install.sh
```

Scripts go to `~/.opfelschaeler/scripts/`, Quick Actions go to `~/Library/Services/`. The installer optionally symlinks CLI tools to `~/.local/bin/`.

## The Tools

### `clean-zip` — Zip without the junk

Creates a zip file from a folder, excluding `.DS_Store`, `._*` resource forks, `__MACOSX/`, Spotlight indexes, and other macOS debris.

```bash
clean-zip ~/Projects/myapp
# → Creates myapp.zip next to the folder, squeaky clean
```

### `clean-drive` — Scrub macOS litter from drives

Recursively finds and deletes all macOS metadata files from an external drive (or any directory). Shows what it'll delete and asks before nuking.

```bash
clean-drive /Volumes/USB-STICK
# 🍎🔪 Found 47 apple peel(s) to strip from USB-STICK:
# ...
# Peel them away? [y/N]
```

Use `--yes` to skip confirmation (for scripting).

### `strip-xattr` — Kill extended attributes

Strips all extended attributes — quarantine flags, download source tracking, the works. No more "are you sure you want to open this?" dialogs.

```bash
strip-xattr ~/Downloads/sketchy-but-legit-app.dmg
```

### `fix-names` — Normalize Unicode filenames

macOS uses NFD Unicode (decomposed), Linux/Windows use NFC (composed). Same-looking filenames, different bytes, "file not found" chaos. This fixes it.

```bash
fix-names ~/shared-folder           # dry-run: shows what would change
fix-names ~/shared-folder --apply   # actually renames
```

Uses `convmv` if installed, falls back to `python3` (ships with macOS).

### `clean-screenshots` — Tame screenshot filenames

Renames `Screenshot 2026-03-19 at 14.32.05.png` → `screenshot-2026-03-19-143205.png`. Because life is too short for spaces and dots in filenames.

```bash
clean-screenshots ~/Desktop
clean-screenshots ~/Desktop --prefix "myproject"
```

### `gitignore-mac` — Add macOS entries to .gitignore

Appends a comprehensive macOS block to your `.gitignore` (or creates one). Clearly marked so you know where it came from.

```bash
gitignore-mac ~/Projects/my-repo
```

## Quick Actions

Every tool is also a Finder Quick Action. Right-click a file or folder → Quick Actions → pick your Öpfelschäler tool.

| Quick Action | What you right-click |
|---|---|
| Öpfelschäler Zip | A folder |
| Öpfelschäler Clean Drive | An external drive or folder |
| Öpfelschäler Strip Attributes | Any file or folder |
| Öpfelschäler Fix Names | A folder |
| Öpfelschäler Clean Screenshots | A folder with screenshots |
| Öpfelschäler Gitignore | A project folder |

Quick Actions show macOS notifications on completion — no silent failures.

> **First time?** You need to enable them: **System Settings → General → Login Items & Extensions → Finder** — toggle on the Öpfelschäler actions.

## Uninstall

```bash
cd opfelschaeler
./uninstall.sh
```

Or just delete `~/.opfelschaeler/` and the workflows from `~/Library/Services/`.

Removes everything cleanly — scripts, Quick Actions, and symlinks.

## Requirements

None beyond what ships with macOS: `bash`, `zip`, `find`, `xattr`, `python3`, `osascript`. No Homebrew required.

(`convmv` via Homebrew is optional and only benefits `fix-names`.)

## License

MIT — do whatever you want with it.
