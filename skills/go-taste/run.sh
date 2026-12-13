#!/bin/sh

if [ "$#" -ne 1 ]; then
    echo "Usage: sh run.sh <module>" >&2
    exit 2
fi

skill_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P) || exit 1
cd -- "$1" || exit 1
exec golangci-lint run --config "$skill_dir/golangci.yml" ./...
