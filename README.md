# Guardian Drops

A small datapack that gives the Guardian a rare bonus drop on death.

Built for Minecraft 26.2 (data pack format 107.1).

## What it drops

One roll per kill, so you never get more than one thing:

- Wet Sponge - 1%
- Nothing - 99%

Guardians already drop prismarine shards, prismarine crystals, fish, and occasionally a raw fish from the Sponge Room's moat, but never a sponge itself - those are normally only found in ocean monument sponge rooms. This is a rare, mostly-cosmetic bonus for people who'd rather farm Guardians than clear a sponge room.

## Variants

The loot table comes in a couple of flavors, so admins can pick whichever fits their server. They're all in `variants/`, same odds, different rules:

- `default` - drops no matter what kills the Guardian (lava, fall damage, etc. all count).
- `player_kill` - only drops if a player actually lands the kill.

There's no `data/` folder in this repo, that's not missing. `build.sh` builds it fresh from whichever variant you pick, and it only shows up inside the zip in `build/`.

## Install

Build the variant you want (see below), drop the resulting pack into your world's `datapacks/` directory, then run `/reload` (or restart the server).

Check it's active, and see the version, with `/datapack list`.

## Building

Run `./build.sh` to package a pack into `build/` as a zip, ready to drop onto a server.

- `./build.sh` on its own builds the `default` variant and bumps the version up by a small bugfix bump (e.g. 0.0.1 -> 0.0.2)
- `./build.sh --variant player_kill` builds a specific variant (see `variants/` for the full list)
- `./build.sh --minor` for a bigger change (0.0.1 -> 0.1.0)
- `./build.sh --major` for a big rework (0.1.0 -> 1.0.0)
- `./build.sh --version 1.2.3` to set the version directly

## License

GPLv3 - see `LICENSE`. Forks and modifications have to stay open source under the same license.
