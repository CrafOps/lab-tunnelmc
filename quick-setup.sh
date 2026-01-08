#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_header() {
    echo ""
    echo -e "${BLUE}====================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}====================================${NC}"
    echo ""
}

print_step() {
    echo -e "${GREEN}[STEP]${NC} $1"
}

print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_root() {
    if [ "$EUID" -ne 0 ]; then
        print_warn "Some commands require sudo. You may be prompted for your password."
    fi
}

setup_directories() {
    print_step "Creating directories..."
    
    mkdir -p scripts
    mkdir -p config
    mkdir -p config-home
    
    print_info "Directories created"
}

setup_scripts() {
    print_step "Checking scripts..."
    
    if [ ! -f "scripts/setup.sh" ] || [ ! -f "scripts/start.sh" ] || [ ! -f "scripts/generate-keys.sh" ]; then
        print_error "Script files not found!"
        print_info "Make sure you have scripts/ directory with the following files:"
        print_info "  - scripts/setup.sh"
        print_info "  - scripts/start.sh"
        print_info "  - scripts/generate-keys.sh"
        exit 1
    fi
    
    chmod +x scripts/*.sh
    
    print_info "Scripts are ready"
}

generate_keys() {
    print_step "Generating WireGuard keys..."
    
    if [ -f "config/privatekey" ] && [ -f "config-home/privatekey" ]; then
        print_warn "Keys already exist!"
        read -p "Regenerate keys? (y/n) " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Using existing keys"
            show_keys
            return
        fi
    fi
    
    ./scripts/generate-keys.sh gateway
    ./scripts/generate-keys.sh home
    
    print_info "Keys generated successfully"
    show_keys
}

show_keys() {
    print_header "Generated Keys"
    
    if [ -f "config/publickey" ]; then
        print_info "Gateway Public Key (for home server):"
        echo -e "${YELLOW}$(cat config/publickey)${NC}"
        echo ""
    fi
    
    if [ -f "config-home/publickey" ]; then
        print_info "Home Public Key (for gateway server):"
        echo -e "${YELLOW}$(cat config-home/publickey)${NC}"
        echo ""
    fi
}

configure_env() {
    print_step "Configuring environment..."
    
    if [ -f ".env" ]; then
        print_warn ".env file already exists!"
        read -p "Overwrite .env file? (y/n) " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Keeping existing .env file"
            return
        fi
    fi
    
    GATEWAY_PUBLIC_KEY=$(cat config/publickey 2>/dev/null || echo "")
    HOME_PUBLIC_KEY=$(cat config-home/publickey 2>/dev/null || echo "")
    
    cat > .env <<EOF
# Gateway Configuration
WG_MODE=gateway
WG_INTERFACE=wg0
WG_PORT=51820
WG_SUBNET=10.0.0.0/24
WG_GATEWAY_IP=10.0.0.1/24
WG_HOME_IP=10.0.0.2/24
WG_DNS=1.1.1.1
HOME_PUBLIC_KEY=${HOME_PUBLIC_KEY}

# Home Configuration (commented out for gateway)
# WG_MODE=home
# GATEWAY_PUBLIC_KEY=${GATEWAY_PUBLIC_KEY}
# WG_ENDPOINT=YOUR_PUBLIC_IP:51820
# WG_KEEPALIVE=25
EOF
    
    print_info ".env file created"
}

show_next_steps() {
    print_header "Next Steps"
    
    echo "1. If running gateway server:"
    echo "   - Update .env with HOME_PUBLIC_KEY if needed"
    echo "   - Configure port forwarding in .env:"
    echo "     * FORWARD_ALL=true (for all ports 0-65535)"
    echo "     * OR FORWARD_TCP_PORTS=25565,8123"
    echo "     * OR FORWARD_UDP_PORTS=25565,24454"
    echo "   - Update docker-compose.yml ports section!"
    echo "   - Run: docker-compose up -d wireguard-gateway"
    echo ""
    
    echo "2. If running home server:"
    echo "   - Update .env:"
    echo "     * Uncomment home configuration"
    echo "     * Set GATEWAY_PUBLIC_KEY"
    echo "     * Set WG_ENDPOINT to your gateway's public IP:51820"
    echo "   - Run: docker-compose up -d wireguard-home"
    echo ""
    
    echo "3. To run both on same machine (for testing):"
    echo "   - docker-compose up -d"
    echo ""
    
    echo "4. Check status:"
    echo "   - docker-compose ps"
    echo "   - docker exec wireguard-gateway wg show"
    echo "   - docker exec wireguard-home wg show"
    echo ""
    
    echo "5. View logs:"
    echo "   - docker-compose logs -f"
    echo ""
    
    echo "6. Check port forwarding:"
    echo "   - docker exec wireguard-gateway iptables -t nat -L PREROUTING -v -n"
    echo ""
    
    print_warn "IMPORTANT: Make sure ports 51820/udp and forwarded ports are open on your firewall!"
}

check_docker() {
    print_step "Checking Docker..."
    
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed!"
        print_info "Please install Docker first:"
        print_info "  Ubuntu/Debian: curl -fsSL https://get.docker.com | sh"
        print_info "  CentOS/RHEL: yum install -y docker-ce"
        print_info "  Or run: ./install.sh"
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        print_error "Docker Compose is not installed!"
        exit 1
    fi
    
    print_info "Docker is installed and ready"
}

main() {
    print_header "Minecraft WireGuard Gateway - Quick Setup"
    
    check_root
    check_docker
    setup_directories
    setup_scripts
    generate_keys
    configure_env
    show_next_steps
    
    print_header "Setup Complete!"
    
    read -p "Start services now? (y/n) " -n 1 -r
    echo ""
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "Starting services..."
        docker-compose up -d --build
        
        print_info "Waiting for services to start..."
        sleep 3
        
        print_header "Service Status"
        docker-compose ps
        
        print_header "WireGuard Status"
        if docker ps | grep -q wireguard-gateway; then
            echo "--- Gateway ---"
            docker exec wireguard-gateway wg show || echo "Gateway not ready yet"
        fi
        if docker ps | grep -q wireguard-home; then
            echo "--- Home ---"
            docker exec wireguard-home wg show || echo "Home not ready yet"
        fi
    fi
}

main
