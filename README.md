# 42-coin Core image

Builds the 42-coin v0.12.0 daemon for Linux amd64 from pinned commit `83faae622f29672f24ad2e17c83c8fca77c9dd9d` in the ARQOP source fork [arqop/42](https://github.com/arqop/42). Git submodules are checked out at the exact revisions recorded by that commit.

- Image: `ghcr.io/arqop/42coin:v0.12.0`
- P2P: TCP 4242
- RPC: TCP 2121 inside the container only; Compose does not publish it
- Data path: `./42coin-data` (bind-mounted outside the image)

The current Bernard wallet is empty. The v0.12.0 daemon reports zero block value, so this deployment is intended as a synced relay/archive node for chain availability, not as a mining-income or PoS-bootstrap service. Preserve the existing data directory when migrating.

## Compose

Copy the existing data directory into `42coin-data`, set it to UID/GID 1000, then start the service:

```sh
mkdir -p 42coin-data
docker compose up -d
```

GitHub Actions builds on pushes to `main`; pushing a `v*` tag also publishes the corresponding GHCR image.
