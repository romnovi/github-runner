# Github-runner
This is a production-ready self-hosted runner wrapped into the container.
You need only PAT token and your organization name to start it.
Currently, it works on linux and supports 2 platforms:
- x64
- arm64

32-bit ARM (arm v7) is no longer built: GitHub stopped shipping `linux-arm` runners in v2.339.0.
The last GitHub runner release for arm v7 is [v2.338.2](https://github.com/actions/runner/releases/tag/v2.338.2).

The last image of this project with arm v7 is `ghcr.io/romnovi/github-runner:25`, but it bundles runner 2.321.0,
which can no longer register (GitHub currently requires at least 2.329.0).
To run on arm v7, build the image yourself with the last supported runner:

```shell
docker build -t github-runner src --build-arg RUNNER_PLATFORM=linux-arm --build-arg RUNNER_VERSION=2.338.2
```

This keeps working only until GitHub raises the minimum runner version above 2.338.2.

I wrote a small instruction how to get PAT token here: [getting-pat-token](https://romnovi.dev/notes/github_1/#getting-pat-token)

## How to use:

Change rights to the `docker.sock`. 
Disclaimer: it's a little bit unsecured because we allow all users to read/write docker.sock.

```shell
sudo chmod 666 /var/run/docker.sock
```

Run it with one-liner:

```shell
docker run --rm \
  -e ORG=myorg \
  -e ACCESS_TOKEN=github_pat_... \
  -e NAME=self-hosted \
  -v /var/run/docker.sock:/var/run/docker.sock \
  ghcr.io/romnovi/github-runner:latest
```

Docker compose or swarm example:

```yaml
services:
  runner:
    image: ghcr.io/romnovi/github-runner:latest
    environment:
      - ORG=myorg
      - ACCESS_TOKEN=github_pat_...
      - NAME=self-hosted
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
```

Build locally:

```yaml
docker build -t github-runner src --build-arg RUNNER_PLATFORM=linux-x64
docker build -t github-runner src --build-arg RUNNER_PLATFORM=linux-arm64
```

## Labels

GitHub adds `self-hosted`, the OS and the architecture (e.g. `Linux`, `X64`) on its own. `NAME` is only the runner's name, not a label.
To add your own, set `LABELS` (comma-separated), for example `-e LABELS=my_host`, and target it in a workflow:

```yaml
runs-on: [self-hosted, my_host]
```

Set labels here rather than in the GitHub UI: the runner deregisters when it stops, so labels added by hand are lost.

## Building Custom Images

If you need to add additional tools or dependencies to the runner, you can create a custom image using `ghcr.io/romnovi/github-runner` as a base image.

Example Dockerfile:

```dockerfile
FROM ghcr.io/romnovi/github-runner:latest

USER root

# Install additional tools
RUN apt-get update && apt-get install -y \
    nodejs \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

USER docker
```

For a complete example, see the [custom-image example](example/custom-image/).