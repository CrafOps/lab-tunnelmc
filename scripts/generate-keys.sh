#!/bin/bash

set -e

WG_MODE=${1:-gateway}
WG_PORT=${WG_PORT:-51820}

echo "===================================="
echo "WireGuard Key Generator"
echo "===================================="
echo ""

case "$WG_MODE" in
    gateway)
        DIR="./config"
        ;;
    home)
        DIR="./config-home"
        ;;
    *)
        echo "Usage: $0 [gateway|home]"
        echo ""
        echo "gateway: Generate keys for the gateway server"
        echo "home: Generate keys for the home server"
        exit 1
        ;;
esac

echo "Generating keys for ${WG_MODE} mode..."
echo ""

mkdir -p "$DIR"

wg genkey | tee "$DIR/privatekey" | wg pubkey > "$DIR/publickey"

chmod 600 "$DIR/privatekey"
chmod 644 "$DIR/publickey"

echo "===================================="
echo "Keys generated successfully!"
echo "===================================="
echo ""
echo "Private Key: $(cat $DIR/privatekey)"
echo "Public Key:  $(cat $DIR/publickey)"
echo ""
echo "Files saved to: $DIR/"
echo ""
