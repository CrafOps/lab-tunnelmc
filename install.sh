#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO=$ID
        VERSION=$VERSION_ID
    else
        print_error "Cannot detect Linux distribution"
        exit 1
    fi
    
    print_info "Detected: $DISTRO $VERSION"
}

install_docker() {
    print_info "Installing Docker..."
    
    case $DISTRO in
        ubuntu|debian)
            sudo apt-get update
            sudo apt-get install -y ca-certificates curl gnupg lsb-release
            
            sudo mkdir -p /etc/apt/keyrings
            curl -fsSL https://download.docker.com/linux/$DISTRO/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
            
            echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$DISTRO $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
            
            sudo apt-get update
            sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
            ;;
            
        centos|rhel|fedora)
            if [ "$DISTRO" = "centos" ] || [ "$DISTRO" = "rhel" ]; then
                sudo yum install -y yum-utils
                sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
                sudo yum install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
            else
                sudo dnf -y install dnf-plugins-core
                sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo
                sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
            fi
            ;;
            
        alpine)
            sudo apk add --no-cache docker docker-cli-compose
            ;;
            
        *)
            print_error "Unsupported distribution: $DISTRO"
            print_info "Please install Docker manually: https://docs.docker.com/get-docker/"
            exit 1
            ;;
    esac
    
    sudo systemctl enable docker
    sudo systemctl start docker
    
    print_info "Docker installed successfully"
}

check_docker() {
    if command -v docker &> /dev/null; then
        print_info "Docker is already installed"
        return 0
    else
        return 1
    fi
}

generate_keys() {
    print_info "Generating WireGuard keys..."
    
    chmod +x scripts/*.sh
    
    mkdir -p config config-home
    
    if [ ! -f config/privatekey ]; then
        ./scripts/generate-keys.sh gateway
    else
        print_warn "Gateway keys already exist, skipping"
    fi
    
    if [ ! -f config-home/privatekey ]; then
        ./scripts/generate-keys.sh home
    else
        print_warn "Home keys already exist, skipping"
    fi
}

show_keys() {
    print_info "===================================="
    print_info "Generated Keys"
    print_info "===================================="
    echo ""
    print_info "Gateway Keys (config/):"
    echo "  Private: $(cat config/privatekey | head -c 20)..."
    echo "  Public:  $(cat config/publickey)"
    echo ""
    print_info "Home Keys (config-home/):"
    echo "  Private: $(cat config-home/privatekey | head -c 20)..."
    echo "  Public:  $(cat config-home/publickey)"
    echo ""
}

show_config_instructions() {
    print_info "===================================="
    print_info "Configuration Instructions"
    print_info "===================================="
    echo ""
    print_warn "Please edit docker-compose.yml and set the following:"
    echo ""
    print_info "For Gateway service:"
    echo "  - HOME_PUBLIC_KEY: $(cat config-home/publickey)"
    echo ""
    print_info "For Home service:"
    echo "  - GATEWAY_PUBLIC_KEY: $(cat config/publickey)"
    echo "  - WG_ENDPOINT: YOUR_PUBLIC_IP:51820"
    echo ""
    print_warn "Replace YOUR_PUBLIC_IP with your gateway's public IP address"
    echo ""
}

deploy() {
    print_info "Building and starting containers..."
    
    docker-compose up -d --build
    
    print_info "===================================="
    print_info "Deployment Complete!"
    print_info "===================================="
    echo ""
    print_info "Check status with:"
    echo "  docker-compose ps"
    echo ""
    print_info "View logs with:"
    echo "  docker-compose logs -f"
    echo ""
    print_info "Check WireGuard status:"
    echo "  docker exec wireguard-gateway wg show"
    echo "  docker exec wireguard-home wg show"
    echo ""
}

main() {
    print_info "===================================="
    print_info "Minecraft WireGuard Gateway Setup"
    print_info "===================================="
    echo ""
    
    check_distro
    
    if ! check_docker; then
        read -p "Docker is not installed. Install now? (y/n) " -n 1 -r
        echo ""
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            install_docker
        else
            print_error "Docker is required to continue"
            exit 1
        fi
    fi
    
    generate_keys
    
    show_keys
    
    show_config_instructions
    
    read -p "Have you updated docker-compose.yml with the keys? (y/n) " -n 1 -r
    echo ""
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        deploy
    else
        print_info "Please update docker-compose.yml first, then run:"
        echo "  docker-compose up -d"
    fi
}

main
