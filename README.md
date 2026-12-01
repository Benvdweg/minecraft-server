# Minecraft server

The Minecraft server I run for myself and a few friends, on a free Oracle Cloud instance (Ampere A1 ARM, 24 GB RAM, Ubuntu 24.04).
It used to be one Java process in a `screen` session that I started by hand. Now it runs in Docker, one container per world, with daily backups.

There are two worlds:

- **Island** (port 25565): an endless ocean with one small starting island and a single tree.
- **Border** (port 25566): the world border grows every time someone earns a new advancement. Advancements are shared, so when one player gets one, everyone has it.

Both are vanilla 26.3. Everything custom is done with two datapacks, which are in [`datapacks/`](datapacks/).

## Setup

`docker-compose.yml` runs four containers:

| Container | What it does |
|---|---|
| `mc-island`, `mc-border` | The servers, using [itzg/minecraft-server](https://github.com/itzg/docker-minecraft-server). It downloads the 26.3 jar and writes `server.properties` from the environment variables in the compose file. |
| `mc-island-backup`, `mc-border-backup` | [itzg/mc-backup](https://github.com/itzg/docker-mc-backup). Once a day it turns off world saving over RCON, packs the world into a `.tar.gz` and turns saving back on. Backups older than 7 days are deleted. |

Why it's set up this way:

- One container per world, so if one crashes or needs a restart the other keeps running. Each one also gets its own amount of memory.
- The image is pinned to `java25` instead of `latest`. Minecraft 26.x needs Java 25, and I don't want an image update to change that without me noticing.
- All settings are in the compose file instead of a hand-edited `server.properties`, so there's one place to look.
- The backup containers mount the world read-only, so a bug in the backup tool can't damage a world.
- RCON isn't published to the internet. Only the backup containers can reach it, over Docker's internal network.
- The whitelist is on, since the server has a public IP.

## The datapacks

### island_survival

Minecraft decides where land and ocean go using a value called continentalness. This datapack replaces the `overworld/continents` density function with a constant of `-0.8`, which counts as deep ocean everywhere. The result is a world without land, but with a normal ocean: there's still a sea floor with kelp, shipwrecks, ruins and monuments, and caves, mineshafts and strongholds underneath. The Nether and the End generate as usual.

This only affects chunks that haven't been generated yet, so the datapack has to be in the world folder before the world is created.

On the first start, a function waits until the chunks around 0,0 are loaded, builds a small island there (grass in the middle, a sand beach, one oak tree) and moves the world spawn onto it.

### shared_border

When a player earns an advancement, everyone gets it and the border grows. It only grows once per advancement, no matter how many players have it.
There's a small function for every advancement in `data/border/function/unlock/`. I generated those with a script from the advancement list in the server jar instead of writing 120 files by hand.

## Things I ran into

- Minecraft 26.3 no longer accepts `{"type": "minecraft:constant", "argument": -0.8}` as a density function. The server refused to start until I replaced it with just the number.
- Game rules were renamed in 26.x. `spawnRadius` is now `respawn_radius`. You can find the new names with `rcon-cli help gamerule`.
- My first `.gitignore` had `data/` in it, which also ignored the `data/` folder inside each datapack. It needs to be `/data/` so it only matches the folder at the root.

## Running it

You need Docker with the Compose plugin. On Ubuntu you can install it with `curl -fsSL https://get.docker.com | sudo sh`.

```bash
git clone https://github.com/<you>/minecraft-server.git
cd minecraft-server
cp .env.example .env
nano .env    # RCON password, player names, memory
```

For new worlds, copy the datapacks in before the first start:

```bash
mkdir -p data/island/world/datapacks data/border/world/datapacks
cp -r datapacks/island_survival data/island/world/datapacks/
cp -r datapacks/shared_border   data/border/world/datapacks/
docker compose up -d
docker exec mc-island rcon-cli gamerule respawn_radius 0    # spawn on the island, not next to it
```

For existing worlds, stop the old server and copy the world folders to `data/island/world` and `data/border/world` instead.

On Oracle Cloud you also have to allow TCP 25565 and 25566 in the VCN security list.

## Useful commands

| | |
|---|---|
| What's running | `docker compose ps` |
| Follow a server log | `docker compose logs -f island` |
| Run a server command | `docker exec mc-island rcon-cli say hello` |
| Live console | `docker attach mc-island` (leave with Ctrl+P, Ctrl+Q) |
| Restart one world | `docker compose restart island` |
| Update the images | `docker compose pull && docker compose up -d` |
| Stop everything | `docker compose down` |

## Restoring a backup

```bash
docker compose stop island
mv data/island/world data/island/world.broken
tar -xzf backups/island/world-<date>.tar.gz -C data/island
docker compose start island
```

If the world loads fine, delete `world.broken`.

## To do

- Copy backups to Oracle Object Storage. Right now they're on the same disk as the worlds.
- Monitoring with Prometheus and Grafana.
- Create the Oracle instance with Terraform, so the whole thing can be rebuilt from this repo.
