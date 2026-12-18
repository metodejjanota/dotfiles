#!/bin/sh
# Check install.sh: its syntax, and a dry run against an empty home folder,
# as on a new Mac. The dry run must change nothing and finish without errors.
set -eu

cd "$(dirname "$0")/.."

zsh -n install.sh

home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT

HOME=$home ./install.sh --dry-run

# Homebrew keeps its cache in ~/Library; anything else means the dry run changed something.
written=$(ls -A "$home" | grep -vx Library || true)
if [ -n "$written" ]; then
  echo "The dry run wrote into the home folder: $written" >&2
  exit 1
fi
echo "install.sh check passed."
