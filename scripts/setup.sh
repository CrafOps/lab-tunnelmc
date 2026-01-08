#!/bin/bash

set -e

WG_MODE=${WG_MODE:-gateway}
WG_INTERFACE=${WG_INTERFACE:-wg0}
WG_PORT=${WG_PORT:-51820}
WG_SUBNET=${WG_SUBNET:-10.0.0.0/24}
WG_GATEWAY_IP=${WG_GATEWAY_IP:-10.0.0.1/24}
WG_HOME_IP=${WG_HOME_IP:-10.0.0.2/24}
WG_DNS=${WG_DNS:-1.1.1.1}
WG_ENDPOINT=${WG_ENDPOINT:-}
WG_KEEPALIVE=${WG_KEEPALIVE:-25}

FORWARD_ALL=${FORWARD_ALL:-false}
FORWARD_TCP_PORTS=${FORWARD_TCP_PORTS:-25565}
FORWARD_UDP_PORTS=${FORWARD_UDP_PORTS:-25565}
HOME_IP_FORWARD=${HOME_IP_FORWARD:-10.0.0.2}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

generate_keys() {
    if [ ! -f "/etc/wireguard/privatekey" ]; then
        log "Generating WireGuard keys..."
        wg genkey | tee /etc/wireguard/privatekey | wg pubkey > /etc/wireguard/publickey
        chmod 600 /etc/wireguard/privatekey
        log "Keys generated successfully"
    else
        log "Keys already exist, using existing keys"
    fi
}

configure_gateway() {
    log "Configuring WireGuard Gateway..."
    
    generate_keys
    
    if [ ! -f "/etc/wireguard/${WG_INTERFACE}.conf" ]; then
        HOME_PUBLIC_KEY=${HOME_PUBLIC_KEY:-}
        
        if [ -z "$HOME_PUBLIC_KEY" ]; then
            log "ERROR: HOME_PUBLIC_KEY is required for gateway mode"
            log "Please set HOME_PUBLIC_KEY environment variable"
            exit 1
        fi
        
        cat > "/etc/wireguard/${WG_INTERFACE}.conf" <<EOF
[Interface]
PrivateKey = $(cat /etc/wireguard/privatekey)
Address = ${WG_GATEWAY_IP}
ListenPort = ${WG_PORT}
DNS = ${WG_DNS}

[Peer]
PublicKey = ${HOME_PUBLIC_KEY}
AllowedIPs = ${WG_HOME_IP}
EOF
        log "Gateway configuration created"
    else
        log "Gateway configuration already exists"
    fi
}

configure_home() {
    log "Configuring WireGuard Home..."
    
    generate_keys
    
    if [ ! -f "/etc/wireguard/${WG_INTERFACE}.conf" ]; then
        GATEWAY_PUBLIC_KEY=${GATEWAY_PUBLIC_KEY:-}
        
        if [ -z "$GATEWAY_PUBLIC_KEY" ] || [ -z "$WG_ENDPOINT" ]; then
            log "ERROR: GATEWAY_PUBLIC_KEY and WG_ENDPOINT are required for home mode"
            log "Please set GATEWAY_PUBLIC_KEY and WG_ENDPOINT environment variables"
            exit 1
        fi
        
        cat > "/etc/wireguard/${WG_INTERFACE}.conf" <<EOF
[Interface]
PrivateKey = $(cat /etc/wireguard/privatekey)
Address = ${WG_HOME_IP}
DNS = ${WG_DNS}

[Peer]
PublicKey = ${GATEWAY_PUBLIC_KEY}
Endpoint = ${WG_ENDPOINT}
AllowedIPs = ${WG_SUBNET}
PersistentKeepalive = ${WG_KEEPALIVE}
EOF
        log "Home configuration created"
    else
        log "Home configuration already exists"
    fi
}

parse_ports() {
    local port_list="$1"
    local protocol="$2"
    
    if [ -z "$port_list" ]; then
        return
    fi
    
    IFS=',' read -ra PORTS <<< "$port_list"
    for port_entry in "${PORTS[@]}"; do
        port_entry=$(echo "$port_entry" | tr -d ' ')
        if [[ "$port_entry" == *-* ]]; then
            IFS='-' read -ra RANGE <<< "$port_entry"
            local start_port=${RANGE[0]}
            local end_port=${RANGE[1]}
            
            if [ "$start_port" -lt 0 ] || [ "$start_port" -gt 65535 ] || [ "$end_port" -lt 0 ] || [ "$end_port" -gt 65535 ]; then
                log "ERROR: Invalid port range $start_port-$end_port"
                continue
            fi
            
            if [ "$start_port" -gt "$end_port" ]; then
                log "ERROR: Invalid port range $start_port-$end_port (start > end)"
                continue
            fi
            
            log "Forwarding $protocol ports $start_port-$end_port to ${HOME_IP_FORWARD}"
            for ((port=start_port; port<=end_port; port++)); do
                iptables -t nat -A PREROUTING -p "$protocol" --dport "$port" -j DNAT --to-destination "${HOME_IP_FORWARD}:${port}" 2>/dev/null || true
            done
        else
            if [ "$port_entry" -lt 0 ] || [ "$port_entry" -gt 65535 ]; then
                log "ERROR: Invalid port $port_entry"
                continue
            fi
            
            log "Forwarding $protocol port $port_entry to ${HOME_IP_FORWARD}:${port_entry}"
            iptables -t nat -A PREROUTING -p "$protocol" --dport "$port_entry" -j DNAT --to-destination "${HOME_IP_FORWARD}:${port_entry}" 2>/dev/null || true
        fi
    done
}

setup_iptables_gateway() {
    log "Setting up iptables for gateway..."
    
    iptables -t nat -F 2>/dev/null || true
    
    if [ "$FORWARD_ALL" = "true" ]; then
        log "Forwarding ALL ports (0-65535) to ${HOME_IP_FORWARD}"
        for protocol in tcp udp; do
            iptables -t nat -A PREROUTING -p "$protocol" -j DNAT --to-destination "${HOME_IP_FORWARD}" 2>/dev/null || true
        done
    else
        log "Forwarding specific ports..."
        parse_ports "$FORWARD_TCP_PORTS" "tcp"
        parse_ports "$FORWARD_UDP_PORTS" "udp"
    fi
    
    iptables -t nat -A POSTROUTING -j MASQUERADE 2>/dev/null || true
    
    log "iptables configuration completed"
}

show_info() {
    log ""
    log "=== WireGuard Setup Complete ==="
    log ""
    log "Your Public Key: $(cat /etc/wireguard/publickey 2>/dev/null || echo 'Not found')"
    log ""
    log "Mode: ${WG_MODE}"
    log "Interface: ${WG_INTERFACE}"
    log ""
    if [ "$WG_MODE" = "gateway" ]; then
        log "Port Forwarding Configuration:"
        if [ "$FORWARD_ALL" = "true" ]; then
            log "  Forwarding: ALL ports (0-65535) TCP/UDP"
        else
            log "  Forward All: ${FORWARD_ALL}"
            log "  TCP Ports: ${FORWARD_TCP_PORTS}"
            log "  UDP Ports: ${FORWARD_UDP_PORTS}"
        fi
        log "  Destination: ${HOME_IP_FORWARD}"
        log ""
        log "Add this to home server configuration:"
        log "  GATEWAY_PUBLIC_KEY=$(cat /etc/wireguard/publickey)"
        log "  WG_ENDPOINT=<YOUR_PUBLIC_IP>:${WG_PORT}"
        log ""
    else
        log "Add this to gateway server configuration:"
        log "  HOME_PUBLIC_KEY=$(cat /etc/wireguard/publickey)"
        log ""
    fi
    log "================================"
}

main() {
    log "Starting WireGuard setup..."
    log "Mode: ${WG_MODE}"
    
    if [ "$WG_MODE" = "gateway" ]; then
        configure_gateway
        setup_iptables_gateway
    elif [ "$WG_MODE" = "home" ]; then
        configure_home
    else
        log "ERROR: Invalid WG_MODE. Use 'gateway' or 'home'"
        exit 1
    fi
    
    show_info
    
    exec wg-quick up "${WG_INTERFACE}"
}

main "$@"
