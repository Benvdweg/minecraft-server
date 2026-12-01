# Minecraft server on Oracle Cloud

A self-hosted vanilla Minecraft 26.3 server running in Docker on an Oracle Cloud free-tier instance
(Ampere A1 ARM, 24 GB RAM, Ubuntu 24.04). It hosts two worlds side by side, each with automatic daily backups.

- **Island world** (port 25565): survival in an endless ocean, starting from one small island with a single tree
- **Border world** (port 25566): the world border grows with every advancement, shared by all players

Both worlds are plain vanilla. The custom behaviour comes from two datapacks, whose source is in [`datapacks/`](datapacks/).

## How it works

```mermaid
flowchart LR
    P[Players] -->|:25565| I[mc-island]
    P -->|:25566| B[mc-border]
    I -->|RCON| IB[mc-island-backup]
    B -->|RCON| BB[mc-border-backup]
    I --- ID[(data/island)]
    B --- BD[(data/border)]
    IB -->|daily .tar.gz| IK[(backups/island)]
    BB -->|daily .tar.gz| BK[(backups/border)]
```

| Container | Image | What it does |
|---|---|---|
| `mc-island` / `mc-border` | [itzg/minecraft-server](https://github.com/itzg/docker-minecraft-server) | Downloads the 26.3 server jar, runs it on Java 25, writes `server.properties` from the environment variables in `docker-compose.yml` |
| `mc-island-backup` / `mc-border-backup` | [itzg/mc-backup](https://github.com/itzg/docker-mc-backup) | Uses RCON to pause world saving, archives the world, then resumes. Backups older than 7 days are deleted |

Choices I made:

- **One container per world**, so a crash or restart in one world never affects the other, and each gets its own Java heap size.
- **The image is pinned to `java25`** instead of `latest`, so an image update can never silently switch Java versions.
- **All server settings are in `docker-compose.yml`**, not in a hand-edited `server.properties`. The compose file is the single place to read how the servers are configured.
- **Backups mount the world read-only**, so a backup bug can't corrupt a world.
- **RCON is not published to the internet.** Only the backup containers reach it, over Docker's internal network.
- **A whitelist is on**, because the server has a public IP.

## The datapacks

| Datapack | World | What it does |
|---|---|---|
| `island_survival` | island | Overrides the `overworld/continents` density function with a constant deep-ocean value, so world generation produces ocean everywhere (with a real sea floor, shipwrecks, monuments and strongholds underneath). On first start it builds a small starter island at 0,0 and sets the world spawn there. |
| `shared_border` | border | When any player earns an advancement, everyone gets it and the world border grows once per advancement. |

A datapack only works if it's in the world's `datapacks/` folder. The world generation part of `island_survival` only has an effect when the world is first created.

## Setup

Requirements: a Linux server with Docker and the Compose plugin.
On Ubuntu: `curl -fsSL https://get.docker.com | sudo sh`

```bash
git clone https://github.com/<you>/minecraft-server.git
cd minecraft-server
cp .env.example .env
nano .env                       # set the RCON password, player names and RAM
```

To start a **new** island world, put its datapack in place before the first start:

```bash
mkdir -p data/island/world/datapacks data/border/world/datapacks
cp -r datapacks/island_survival data/island/world/datapacks/
cp -r datapacks/shared_border   data/border/world/datapacks/
docker compose up -d
docker exec mc-island rcon-cli gamerule respawn_radius 0   # spawn exactly on the island, not in the water
```

To use **existing** worlds instead, copy each world folder to `data/island/world` and `data/border/world`
(with the server stopped), then run `docker compose up -d`.

On Oracle Cloud, also add ingress rules for TCP 25565 and TCP 25566 to the VCN security list.

## Everyday commands

| Task | Command |
|---|---|
| See what's running | `docker compose ps` |
| Follow a server log | `docker compose logs -f island` |
| Run a server command | `docker exec mc-island rcon-cli say Hello` |
| Open the live console | `docker attach mc-island` (leave with `Ctrl+P`, `Ctrl+Q`) |
| Restart one world | `docker compose restart island` |
| Update to a new image | `docker compose pull && docker compose up -d` |
| Stop everything | `docker compose down` |

## Restoring a backup

```bash
docker compose stop island
mv data/island/world data/island/world.broken
tar -xzf backups/island/world-<date>.tar.gz -C data/island
docker compose start island
```

Check that the world loads, then delete `world.broken`.

## Next steps

- [ ] Copy backups off the server to Oracle Object Storage (right now they're on the same disk as the worlds)
- [ ] Monitoring with Prometheus and Grafana (TPS, memory, players online)
- [ ] Create the Oracle instance with Terraform, so the whole setup can be rebuilt from this repo
