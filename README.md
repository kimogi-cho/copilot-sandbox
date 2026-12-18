# copilot-sandbox

A locked-down container for running Copilot against a project directory. It
builds `local/copilot-sandbox:latest` from the `kimogi/copilot-sandbox` base
image (adding an `en_US.UTF-8` locale), then gives you a `bash` shell with your
project mounted at `/workspace`.

The container:

- drops all Linux capabilities except `NET_RAW`
- runs with `no-new-privileges`
- uses the hostname `copilot-box`
- keeps `/root` in the named volume `copilot-sandbox-root`, so login state,
  shell history and config survive between runs
- is removed when you exit the shell

## Requirements

- Docker with the Compose plugin (`docker compose`)

## One-time setup

Create the volume that holds `/root`. Compose treats it as external (it is
shared with `copilot-sandbox.sh`), so it will not create it for you:

```sh
docker volume create copilot-sandbox-root
```

Running this when the volume already exists does nothing, so it is always safe.

## Build the image

```sh
docker compose build
```

Rebuild with `docker compose build --pull` to pick up a newer base image.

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

## Using the script instead

`copilot-sandbox.sh` runs the same container with plain `docker run`. It
expects the image to be built already (`docker compose build`).

```sh
./copilot-sandbox.sh [PROJECT_DIR]   # default: current directory
./copilot-sandbox.sh -h
```

Both share the `copilot-sandbox-root` volume, so state carries over between
them.

## Reset saved state

```sh
docker volume rm copilot-sandbox-root
docker volume create copilot-sandbox-root
```
