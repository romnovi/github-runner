#!/bin/bash

ORG=$ORG
NAME=$NAME
ACCESS_TOKEN=$ACCESS_TOKEN

# $1: registration-token | remove-token
runner_token() {
  curl -sS -X POST -H "Authorization: token ${ACCESS_TOKEN}" -H "Accept: application/vnd.github+json" https://api.github.com/orgs/${ORG}/actions/runners/$1 | jq -r '.token'
}

REG_TOKEN=$(runner_token registration-token)

cd /home/docker/actions-runner || exit
# --unattended: never prompt (stdin is closed in a container, prompts would loop forever).
# --replace: take over a leftover registration with the same name (crash, SIGKILL, failed cleanup).
./config.sh --unattended --replace --url https://github.com/${ORG} --token ${REG_TOKEN} --name ${NAME} --labels "${LABELS:-}"

cleanup() {
  echo "Removing runner..."
  # The registration token expires after 1h, so ask for a fresh removal token.
  ./config.sh remove --unattended --token "$(runner_token remove-token)"
}

trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM

./run.sh & wait $!
