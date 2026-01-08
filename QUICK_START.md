# 🚀 เริ่มต้นใช้งานทันที

## 3 ขั้นตอนง่ายๆ

### 1. รัน setup
```bash
chmod +x quick-setup.sh && ./quick-setup.sh
```

### 2. ตั้งค่า ports ใน `.env`
```bash
# Forward ทุก port
FORWARD_ALL=true

# หรือ forward เฉพาะ ports
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123
FORWARD_UDP_PORTS=25565,24454
```

### 3. เริ่ม services
```bash
docker-compose up -d
```

---

## คำสั่งสำคัญ

```bash
# ดูสถานะ
docker-compose ps

# ดู logs
docker-compose logs -f

# ตรวจสอบ WireGuard
docker exec wireguard-gateway wg show

# ตรวจสอบ ports ที่ forward
docker exec wireguard-gateway iptables -t nat -L PREROUTING -v -n

# รีสตาร์ท
docker-compose restart wireguard-gateway

# หยุด
docker-compose down
```

---

## ตั้งค่า Port Forwarding

| สถานการณ์ | `.env` |
|-----------|--------|
| ทุก port | `FORWARD_ALL=true` |
| Minecraft เท่านั้น | `FORWARD_TCP_PORTS=25565`<br>`FORWARD_UDP_PORTS=25565` |
| + Dynmap | `FORWARD_TCP_PORTS=25565,8123` |
| + Voice Chat | `FORWARD_UDP_PORTS=25565,24454` |
| + Web Server | `FORWARD_TCP_PORTS=25565,80,443` |
| Port Range | `FORWARD_TCP_PORTS=25565-25570` |
| ผสม | `FORWARD_TCP_PORTS=25565,8123,8000-8100` |

**สำคัญ:** ต้องแก้ไข `ports` ใน `docker-compose.yml` ด้วย!

---

## เชื่อมต่อ Minecraft

ใช้ **Public IP ของ Gateway** เพื่อเชื่อมต่อ

---

## เอกสารเพิ่มเติม

- 📖 `README_TH.md` - คู่มือภาษาไทยละเอียด
- 📖 `README.md` - English documentation
- 📖 `PORT_FORWARDING_EXAMPLES_TH.md` - ตัวอย่างการตั้งค่า ports
