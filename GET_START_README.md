# Minecraft WireGuard Gateway

Docker Compose setup for Minecraft Dedicated IP using WireGuard tunnel.

## Quick Start

### 1. Generate Keys

Generate keys for both servers:

```bash
chmod +x scripts/*.sh

# Generate keys for gateway
./scripts/generate-keys.sh gateway

# Generate keys for home
./scripts/generate-keys.sh home
```

### 2. Configure Environment

Edit `docker-compose.yml` and update the following:

**For Gateway service:**
- Set `HOME_PUBLIC_KEY` to the public key from `config-home/publickey`

**For Home service:**
- Set `GATEWAY_PUBLIC_KEY` to the public key from `config/publickey`
- Set `WG_ENDPOINT` to your gateway's public IP:51820

### 3. Configure Port Forwarding

Edit `.env` file to configure port forwarding:

**Option 1: Forward ALL ports (0-65535)**
```bash
FORWARD_ALL=true
```

**Option 2: Forward specific ports**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123,80,443
FORWARD_UDP_PORTS=25565,24454
```

**Option 3: Forward port ranges**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565-25570,8000-9000
FORWARD_UDP_PORTS=25565-25570
```

**Option 4: Mixed (specific + ranges)**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123,8000-8100
FORWARD_UDP_PORTS=25565,24454-24460
```

**IMPORTANT:** After changing ports in `.env`, you must also update the `ports` section in `docker-compose.yml`:

```yaml
services:
  wireguard-gateway:
    ports:
      - "51820:51820/udp"
      - "25565:25565/tcp"
      - "25565:25565/udp"
      - "8123:8123/tcp"      # Add new ports here
      - "24454:24454/udp"    # Add new ports here
```

### 4. Start Services

```bash
docker-compose up -d
```

## Usage

### Gateway Server
The gateway acts as the public IP gateway and forwards traffic to your home server.

### Home Server
The home server runs your Minecraft server behind NAT and connects to the gateway.

## Environment Variables

| Variable | Gateway | Home | Default |
|----------|---------|------|---------|
| WG_MODE | gateway | home | gateway |
| WG_INTERFACE | wg0 | wg0 | wg0 |
| WG_PORT | 51820 | - | 51820 |
| WG_SUBNET | 10.0.0.0/24 | 10.0.0.0/24 | 10.0.0.0/24 |
| WG_GATEWAY_IP | 10.0.0.1/24 | - | 10.0.0.1/24 |
| WG_HOME_IP | - | 10.0.0.2/24 | 10.0.0.2/24 |
| WG_DNS | 1.1.1.1 | 1.1.1.1 | 1.1.1.1 |
| GATEWAY_PUBLIC_KEY | - | Required | - |
| HOME_PUBLIC_KEY | Required | - | - |
| WG_ENDPOINT | - | Required | - |
| WG_KEEPALIVE | - | 25 | 25 |
| FORWARD_ALL | Gateway only | - | false |
| FORWARD_TCP_PORTS | Gateway only | - | 25565 |
| FORWARD_UDP_PORTS | Gateway only | - | 25565 |
| HOME_IP_FORWARD | Gateway only | - | 10.0.0.2 |

## Ports

### Gateway
- `51820/udp` - WireGuard VPN
- `25565/tcp` - Minecraft Java
- `25565/udp` - Minecraft Bedrock/Voice Chat
- `8123/tcp` - Dynmap (if enabled)
- `24454/udp` - Voice Chat (if enabled)

### Home
- `25565/tcp` - Minecraft Java
- `25565/udp` - Minecraft Bedrock/Voice Chat
- `8123/tcp` - Dynmap (if enabled)
- `24454/udp` - Voice Chat (if enabled)

## Connect to Minecraft

Use the **public IP of your gateway server** to connect to Minecraft.

## Troubleshooting

Check connection status:
```bash
docker exec wireguard-gateway wg show
docker exec wireguard-home wg show
```

View logs:
```bash
docker-compose logs -f
```

Check iptables rules (gateway):
```bash
docker exec wireguard-gateway iptables -t nat -L PREROUTING -v -n
```

Restart after changes:
```bash
docker-compose restart wireguard-gateway
```

## Port Forwarding Examples

### Minecraft + Dynmap + Voice Chat
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123
FORWARD_UDP_PORTS=25565,24454
```

### Web Server + Minecraft
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,80,443,8123
FORWARD_UDP_PORTS=25565
```

### Port Range for Multiple Services
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565-25570,8000-9000
FORWARD_UDP_PORTS=25565-25570
```

### Forward Everything (Use with caution!)
```bash
FORWARD_ALL=true
```
