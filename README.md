# Satisfactory mods updater

A small PowerShell script that installs and updates my Satisfactory mods from their GitHub releases, for Windows.

## Use it

1. Install [Satisfactory Mod Manager](https://smm.ficsit.app/) and use it to install SML (the mod loader).
2. [Download this repo](https://github.com/josh-tf/satisfactory-mods-updater/archive/refs/heads/main.zip) and unzip it anywhere.
3. Open `Update-Mods.ps1` in Notepad. Set `$GameFolder`, and set any mod you don't want to `$false`.
4. Close the game and double-click `Update-Mods.bat`.

Run `Update-Mods.bat` again whenever you want to update. The script updates itself first and keeps your settings,
so new mods arrive on their own.

## Mods

[Cladding](https://github.com/josh-tf/cladding),
[Factory Vibecoder](https://github.com/josh-tf/factory-vibecoder) (off by default),
[Hyperbelt](https://github.com/josh-tf/hyperbelt),
[Hyperdepot](https://github.com/josh-tf/hyperdepot),
[Hyperdrones](https://github.com/josh-tf/hyperdrones),
[Hypermachines](https://github.com/josh-tf/hypermachines),
[Hypermonitors](https://github.com/josh-tf/hypermonitors),
[Hyperpipes](https://github.com/josh-tf/hyperpipes),
[Hyperspawner](https://github.com/josh-tf/hyperspawner),
[Hyperstorage](https://github.com/josh-tf/hyperstorage),
[Hypertool](https://github.com/josh-tf/hypertool),
[Hypertrains](https://github.com/josh-tf/hypertrains),
[Hypertweaks](https://github.com/josh-tf/hypertweaks),
[Teleport Logistics](https://github.com/josh-tf/teleport-logistics)

## Good to know

- New mods are installed unless you set them to `$false`. Factory Vibecoder, which puts an AI in the game, starts as `$false`: set it to `$true` if you want it. Any other edits you make to the script are replaced when it updates.
- `$false` leaves a mod alone. The script never removes one.
- Mods you installed with Satisfactory Mod Manager are skipped. To switch one over, remove it there first.
- In multiplayer, everyone needs the same mod versions, including the server. This script only updates your game.
- It only downloads from `github.com/josh-tf`, and checks each mod against the checksum GitHub lists for it.
- GitHub allows 60 checks an hour, which is about five runs with every mod on.
