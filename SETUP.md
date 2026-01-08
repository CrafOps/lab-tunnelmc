# Minecraft WireGuard Gateway - Docker Setup

สคริปต์ Docker Compose สำหรับตั้งค่า Minecraft ด้วย Dedicated IP ผ่าน WireGuard Tunnel

## ไฟล์ที่สร้างขึ้น

```
lab-tunnelmc/
├── Dockerfile              # Docker image (Alpine-based)
├── docker-compose.yml      # Docker Compose configuration
├── .env.example            # Environment variables template
├── .gitignore              # Git ignore file
├── install.sh              # Auto-install script (Ubuntu/Debian/CentOS/RHEL)
├── quick-setup.sh          # Quick setup script (ขั้นตอนง่ายที่สุด)
├── README.md               # English documentation
├── README_TH.md            # Thai documentation
├── scripts/
│   ├── setup.sh            # WireGuard setup & iptables configuration
│   ├── start.sh            # Container entrypoint
│   └── generate-keys.sh    # Key generator
├── config/                 # Directory for gateway keys (สร้างโดย auto)
├── config-home/            # Directory for home keys (สร้างโดย auto)
└── automated.md            # Original documentation
```

## วิธีใช้งานที่รวดเร็วที่สุด

### 1. รัน quick-setup.sh

```bash
chmod +x quick-setup.sh
./quick-setup.sh
```

สคริปต์จะ:
- ✅ สร้าง WireGuard keys ทั้งสองฝั่ง
- ✅ สร้างไฟล์ .env อัตโนมัติ
- ✅ แสดงค่า keys ที่สร้างขึ้น
- ✅ บอกวิธีตั้งค่าถัดไป
- ✅ เริ่ม services (ถ้าตกลง)

### 2. หรือใช้ install.sh (ถ้ายังไม่มี Docker)

```bash
chmod +x install.sh
sudo ./install.sh
```

สคริปต์จะ:
- ✅ ตรวจจับระบบปฏิบัติการ
- ✅ ติดตั้ง Docker (ถ้ายังไม่มี)
- ✅ สร้าง keys
- ✅ แสดงค่าและวิธีตั้งค่า
- ✅ เริ่ม docker-compose

## ตั้งค่า Port Forwarding

แก้ไขไฟล์ `.env`:

**Forward ทุก port (0-65535):**
```bash
FORWARD_ALL=true
```

**Forward specific ports:**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123,80,443
FORWARD_UDP_PORTS=25565,24454
```

**Forward port range:**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565-25570,8000-9000
FORWARD_UDP_PORTS=25565-25570
```

**สำคัญ:** ต้องแก้ไข `ports` ใน `docker-compose.yml` ด้วย!

## ระบบปฏิบัติการที่รองรับ

- ✅ Ubuntu
- ✅ Debian
- ✅ CentOS
- ✅ RHEL
- ✅ Fedora
- ✅ Alpine Linux
- ✅ อื่นๆ ที่รองรับ Docker

## คำสั่งพื้นฐาน

```bash
# สร้าง keys
./scripts/generate-keys.sh gateway
./scripts/generate-keys.sh home

# เริ่ม services
docker-compose up -d

# ดูสถานะ
docker-compose ps
docker-compose logs -f

# ตรวจสอบ WireGuard
docker exec wireguard-gateway wg show
docker exec wireguard-home wg show

# ตรวจสอบ iptables rules
docker exec wireguard-gateway iptables -t nat -L PREROUTING -v -n

# หยุด services
docker-compose down
```

## Environment Variables (สำคัญ)

สำหรับ **Gateway:**
- `HOME_PUBLIC_KEY` = public key ของ home server
- `FORWARD_ALL` = `true` ถ้าต้องการ forward ทุก port
- `FORWARD_TCP_PORTS` = ports tcp ที่ต้องการ (เช่น `25565,8123`)
- `FORWARD_UDP_PORTS` = ports udp ที่ต้องการ (เช่น `25565,24454`)

สำหรับ **Home:**
- `GATEWAY_PUBLIC_KEY` = public key ของ gateway
- `WG_ENDPOINT` = Public IP:51820 ของ gateway

## Ports ที่ต้องเปิด

**Gateway:**
- `51820/udp` - WireGuard
- `25565/tcp` - Minecraft Java
- `25565/udp` - Bedrock/Voice Chat
- `8123/tcp` - Dynmap (ถ้าใช้)
- `24454/udp` - Voice Chat (ถ้าใช้)

**Home:**
- `25565/tcp+udp` - Minecraft
- `8123/tcp` - Dynmap (ถ้าใช้)
- `24454/udp` - Voice Chat (ถ้าใช้)

## เชื่อมต่อ Minecraft

ใช้ **Public IP ของ Gateway** เพื่อเชื่อมต่อเกม

## เอกสารเพิ่มเติม

- ดู `README_TH.md` สำหรับคู่มือภาษาไทยแบบละเอียด
- ดู `README.md` สำหรับคู่มือภาษาอังกฤษ
- ดู `automated.md` สำหรับเอกสารเดิม
