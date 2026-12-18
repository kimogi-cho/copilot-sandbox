# copilot-sandbox

A locked-down container for running Copilot against a project directory. It
builds `local/copilot-sandbox:latest` from the `kimogi/copilot-sandbox` base
image, then gives you a `bash` shell with your
project mounted at `/workspace`. Add any project specific extras in Dockerfile.

The container:

- drops all Linux capabilities except `NET_RAW`
- runs with `no-new-privileges`
- uses the hostname `copilot-box`
- keeps `/root` in the named volume `copilot-sandbox-root`, so login state,
  shell history and config survive between runs
- is removed when you exit the shell

## Requirements

- Docker with the Compose plugin (`docker compose`)

## Build the image

```sh
docker compose build
```

Rebuild with `docker compose build --pull` to pick up a newer base image.

## One-time setup

On first container boot run `copilot` and follow the usual Copilot CLI setup steps. You only need to set it up once. After setup is done, you can quit the container and relaunch as many instances as you need.

## Run

From this directory, mounting this directory as the project:

```sh
docker compose -f <path to>/copilot-sandbox/compose.yaml run --rm copilot
```

Mounting another project: set `PROJECT_DIR` to an **absolute** path (relative
paths are resolved against the directory of `compose.yaml`, not your shell's
current directory):

```sh
PROJECT_DIR=/path/to/project docker compose run --rm copilot
```

From inside the project you want to work on:

```sh
cd /path/to/project
PROJECT_DIR="$PWD" docker compose -f <path to>/copilot-sandbox/compose.yaml run --rm copilot
```

`docker compose run` builds the image first if it does not exist yet.

### Run a command on startup

Pass a command after the service name. To keep the shell open afterwards,
end with `exec bash`:

```sh
docker compose run --rm copilot bash -c 'git status; exec bash'
```

## Reset saved state. Warning! This will erase all copilot system context including auth keys, and you'll have to set them up again.

```sh
docker volume rm copilot-sandbox-root
docker volume create copilot-sandbox-root
```

## Base image repo

More info on base image here [kimogi/ai-sandbox](https://github.com/kimogi/ai-sandbox)
