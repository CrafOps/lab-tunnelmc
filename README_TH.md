# Minecraft WireGuard Gateway - คู่มือการติดตั้ง

สคริปต์ Docker สำหรับตั้งค่า Minecraft ด้วย Dedicated IP ผ่าน WireGuard Tunnel

## สนับสนุนระบบปฏิบัติการ
- Ubuntu
- Debian
- CentOS
- RHEL
- Fedora
- Alpine Linux
- และอื่นๆ ที่รองรับ Docker

## การติดตั้งอัตโนมัติ

### วิธีที่ 1: ใช้ quick-setup.sh (แนะนำ)

```bash
chmod +x quick-setup.sh
./quick-setup.sh
```

สคริปต์นี้จะ:
- สร้าง WireGuard keys
- ตั้งค่าไฟล์ .env
- แสดงขั้นตอนถัดไป
- เริ่ม services (ถ้าต้องการ)

### วิธีที่ 2: ใช้ install.sh (ติดตั้ง Docker อัตโนมัติ)

```bash
chmod +x install.sh
./install.sh
```

สคริปต์นี้จะ:
- ตรวจจับระบบปฏิบัติการ
- ติดตั้ง Docker (ถ้ายังไม่มี)
- สร้าง keys
- แสดงวิธีการตั้งค่า
- รัน docker-compose

## การใช้งานแบบ Manual

### 1. ติดตั้ง Docker

**Ubuntu/Debian:**
```bash
curl -fsSL https://get.docker.com | sh
```

**CentOS/RHEL:**
```bash
sudo yum install -y docker-ce docker-ce-cli containerd.io
sudo systemctl enable docker
sudo systemctl start docker
```

### 2. สร้าง Keys

```bash
chmod +x scripts/*.sh

# สร้าง keys สำหรับ Gateway
./scripts/generate-keys.sh gateway

# สร้าง keys สำหรับ Home
./scripts/generate-keys.sh home
```

### 3. ตั้งค่า Environment

```bash
cp .env.example .env
nano .env
```

แก้ไขค่าดังนี้:

**สำหรับ Gateway:**
- `HOME_PUBLIC_KEY` = ใส่ public key จาก `config-home/publickey`

**สำหรับ Home:**
- `GATEWAY_PUBLIC_KEY` = ใส่ public key จาก `config/publickey`
- `WG_ENDPOINT` = ใส่ Public IP ของ Gateway:51820 เช่น `203.0.113.1:51820`

### 4. ตั้งค่า Port Forwarding

แก้ไขไฟล์ `.env` สำหรับการ forward ports:

**วิธีที่ 1: Forward ทุก port (0-65535)**
```bash
FORWARD_ALL=true
```

**วิธีที่ 2: Forward ports ที่ระบุ**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123,80,443
FORWARD_UDP_PORTS=25565,24454
```

**วิธีที่ 3: Forward ด้วย port range**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565-25570,8000-9000
FORWARD_UDP_PORTS=25565-25570
```

**วิธีที่ 4: ผสม (specific + range)**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123,8000-8100
FORWARD_UDP_PORTS=25565,24454-24460
```

**สำคัญ:** หลังจากเปลี่ยน ports ใน `.env` ต้องแก้ไข `ports` ใน `docker-compose.yml` ด้วย:

```yaml
services:
  wireguard-gateway:
    ports:
      - "51820:51820/udp"
      - "25565:25565/tcp"
      - "25565:25565/udp"
      - "8123:8123/tcp"      # เพิ่ม ports ใหม่ที่นี่
      - "24454:24454/udp"    # เพิ่ม ports ใหม่ที่นี่
```

### 5. เริ่ม Services

**เริ่มทั้ง 2 services (สำหรับทดสอบ):**
```bash
docker-compose up -d
```

**เริ่มเฉพาะ Gateway:**
```bash
docker-compose up -d wireguard-gateway
```

**เริ่มเฉพาะ Home:**
```bash
docker-compose up -d wireguard-home
```

## ตรวจสอบสถานะ

**ดูสถานะ containers:**
```bash
docker-compose ps
```

**ดู logs:**
```bash
docker-compose logs -f
```

**ตรวจสอบ WireGuard:**
```bash
docker exec wireguard-gateway wg show
docker exec wireguard-home wg show
```

**ตรวจสอบ iptables rules (gateway):**
```bash
docker exec wireguard-gateway iptables -t nat -L PREROUTING -v -n
```

## เชื่อมต่อ Minecraft

ใช้ **Public IP ของ Gateway server** เพื่อเชื่อมต่อ

## การตั้งค่า Firewall

ต้องเปิด ports ดังนี้:

**Gateway:**
- `51820/udp` - WireGuard VPN
- `25565/tcp` - Minecraft Java
- `25565/udp` - Minecraft Bedrock/Voice Chat
- `8123/tcp` - Dynmap (ถ้าเปิดใช้)
- `24454/udp` - Voice Chat (ถ้าเปิดใช้)

**Home:**
- `25565/tcp` - Minecraft Java
- `25565/udp` - Minecraft Bedrock/Voice Chat
- `8123/tcp` - Dynmap (ถ้าเปิดใช้)
- `24454/udp` - Voice Chat (ถ้าเปิดใช้)

## ตัวอย่างการตั้งค่า Port Forwarding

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

### Port Range สำหรับหลาย services
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565-25570,8000-9000
FORWARD_UDP_PORTS=25565-25570
```

### Forward ทุกอย่าง (ใช้ด้วยความระมัดระวัง!)
```bash
FORWARD_ALL=true
```

## แก้ไขปัญหา

**Ping ไม่ติด:**
- เช็ค firewall: port 51820/udp ต้องเปิด
- ตรวจสอบ key ตรงกันหรือไม่

**Voice Chat ไม่ทำงาน:**
- ตรวจสอบว่า port 25565/udp ถูก forward แล้ว

**ไม่มีคนเข้า:**
- เช็ค logs: `docker-compose logs -f`
- ตรวจสอบ WireGuard: `docker exec wireguard-gateway wg show`
- ตรวจสอบ DNAT rules: `docker exec wireguard-gateway iptables -t nat -L PREROUTING -v -n`

**Container ไม่ start:**
```bash
docker-compose logs
docker-compose down
docker-compose up -d --build
```

**รีสตาร์ทหลังจากเปลี่ยนค่า:**
```bash
docker-compose restart wireguard-gateway
```

## โครงสร้างไฟล์

```
lab-tunnelmc/
├── Dockerfile              # Docker image
├── docker-compose.yml      # Docker Compose config
├── .env                    # Environment variables (สร้างจาก .env.example)
├── .env.example            # Template สำหรับ .env
├── install.sh              # Auto install script
├── quick-setup.sh          # Quick setup script
├── scripts/
│   ├── setup.sh            # WireGuard setup script
│   ├── start.sh            # Container entrypoint
│   └── generate-keys.sh    # Key generator
├── config/                 # Gateway keys & config
├── config-home/            # Home keys & config
└── README.md               # English documentation
```

## Environment Variables

| ตัวแปร | Gateway | Home | ค่าเริ่มต้น |
|--------|---------|------|-------------|
| WG_MODE | gateway | home | gateway |
| WG_INTERFACE | wg0 | wg0 | wg0 |
| WG_PORT | 51820 | - | 51820 |
| WG_SUBNET | 10.0.0.0/24 | 10.0.0.0/24 | 10.0.0.0/24 |
| WG_GATEWAY_IP | 10.0.0.1/24 | - | 10.0.0.1/24 |
| WG_HOME_IP | - | 10.0.0.2/24 | 10.0.0.2/24 |
| WG_DNS | 1.1.1.1 | 1.1.1.1 | 1.1.1.1 |
| GATEWAY_PUBLIC_KEY | - | จำเป็น | - |
| HOME_PUBLIC_KEY | จำเป็น | - | - |
| WG_ENDPOINT | - | จำเป็น | - |
| WG_KEEPALIVE | - | 25 | 25 |
| FORWARD_ALL | Gateway only | - | false |
| FORWARD_TCP_PORTS | Gateway only | - | 25565 |
| FORWARD_UDP_PORTS | Gateway only | - | 25565 |
| HOME_IP_FORWARD | Gateway only | - | 10.0.0.2 |

## License

MIT
