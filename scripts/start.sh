#!/bin/bash

set -e

WG_INTERFACE=${WG_INTERFACE:-wg0}

echo "Starting WireGuard..."

if [ ! -f "/etc/wireguard/${WG_INTERFACE}.conf" ]; then
    echo "Configuration not found, running setup..."
    /scripts/setup.sh
fi

echo "Starting WireGuard interface ${WG_INTERFACE}..."
exec wg-quick up "${WG_INTERFACE}" --foreground
