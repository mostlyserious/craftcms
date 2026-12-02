#!/usr/bin/env bash

set -euo pipefail

get_op() {
    op item get 'ENVIRONMENT_DEFAULTS' --fields=label="$1" --reveal --account=mostlyserious.1password.com --vault=Employee
}

if ! command -v ddev &> /dev/null
then
    echo "DDEV not found."
    exit 1
fi

# @todo: check if we can collect Fort Awesome token up-front

[ -f .env ] || cp .env.example .env
ddev dotenv set .env --primary-site-url="https://$(basename "$PWD").ddev.site"
ddev dotenv set .env --imgix-url="https://$(basename "$PWD").imgix.net"
ddev config --project-name="$(basename "$PWD")"
ddev start
ddev composer install
ddev craft setup/keys
ddev craft install/craft
ddev pnpm install --frozen-lockfile

if command -v op &> /dev/null
then
    ddev dotenv set .env --tinypng-key="$(get_op TINYPNG_KEY)"
    ddev pnpm run build
else
    echo "1Password CLI not found."
    echo "Install it for a better experience. https://developer.1password.com/docs/cli/get-started/"
fi
