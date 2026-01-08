# 🚀 เริ่มต้นใช้งานทันที

## วิธีรันทั้งหมดในครั้งเดียว:

```bash
chmod +x quick-setup.sh install.sh

# วิธี 1: แนะนำ (ถ้ามี Docker อยู่แล้ว)
./quick-setup.sh

# วิธี 2: ถ้ายังไม่มี Docker
./install.sh
```

---

## ตั้งค่า Port Forwarding

แก้ไขไฟล์ `.env`:

**Forward ทุก port (0-65535):**
```bash
FORWARD_ALL=true
```

**Forward เฉพาะ ports:**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123
FORWARD_UDP_PORTS=25565,24454
```

**Forward port range:**
```bash
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565-25570,8000-9000
```

**สำคัญ:** ต้องแก้ไข `ports` ใน `docker-compose.yml` ด้วย!

---

## คำสั่งพื้นฐาน:

```bash
docker-compose up -d           # เริ่ม services
docker-compose ps              # ดูสถานะ
docker-compose logs -f         # ดู logs
docker-compose down            # หยุด

# ตรวจสอบ WireGuard
docker exec wireguard-gateway wg show
docker exec wireguard-home wg show

# ตรวจสอบ ports ที่ forward
docker exec wireguard-gateway iptables -t nat -L PREROUTING -v -n

# รีสตาร์ทหลังจากเปลี่ยนค่า
docker-compose restart wireguard-gateway
```

---

## เชื่อมต่อ Minecraft

ใช้ **Public IP ของ Gateway** เพื่อเชื่อมต่อ

---

## ตัวอย่างการตั้งค่า

| สถานการณ์ | `.env` |
|-----------|--------|
| ทุก port | `FORWARD_ALL=true` |
| Minecraft เท่านั้น | `FORWARD_TCP_PORTS=25565`<br>`FORWARD_UDP_PORTS=25565` |
| + Dynmap | `FORWARD_TCP_PORTS=25565,8123` |
| + Voice Chat | `FORWARD_UDP_PORTS=25565,24454` |
| + Web Server | `FORWARD_TCP_PORTS=25565,80,443` |
| Port Range | `FORWARD_TCP_PORTS=25565-25570` |

---

## เอกสารเพิ่มเติม

- 📖 `QUICK_START.md` - คู่มือแบบย่อ
- 📖 `README_TH.md` - คู่มือภาษาไทยละเอียด
- 📖 `README.md` - English documentation
- 📖 `PORT_FORWARDING_EXAMPLES_TH.md` - ตัวอย่างการตั้งค่า ports
