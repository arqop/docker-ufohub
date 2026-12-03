# UFOHub Core container

[![Image build](https://github.com/arqop/docker-ufohub/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-ufohub/actions/workflows/publish.yml)

This image builds UFOHub Core from the pinned `arqop/UFOHub-Coin` source commit `42200add877fc78db54bb0908d10366e960553b1` and packages `ufohubd` and `ufohub-cli` with their runtime libraries.

- Upstream: https://github.com/MyGCoin/UFOHub-Coin
- Source fork: https://github.com/arqop/UFOHub-Coin
- Image: `ghcr.io/arqop/ufohub:25.12.1`

The Compose example publishes only the default mainnet P2P port 15812. RPC stays private to the container. The entrypoint creates a mode-0600 config with a random RPC credential and disables the wallet by default. Existing config and data are preserved.

```sh
mkdir -p data
sudo chown -R 1000:1000 data
docker compose up -d
```

The current Elias node has `disablewallet=1` and no loaded wallet.

Build with the pinned source revision and a bounded job count:

```sh
docker build --build-arg UFOHUB_COMMIT=42200add877fc78db54bb0908d10366e960553b1 --build-arg MAKE_JOBS=4 -t ufohub:25.12.1 .
```

Publishing to this repository builds and pushes the GHCR image.
