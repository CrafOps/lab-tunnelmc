# ตัวอย่างการตั้งค่า Port Forwarding

นี่คือตัวอย่างไฟล์ `.env` สำหรับสถานการณ์ต่างๆ

## ตัวอย่างที่ 1: Forward ทุก Port (0-65535)

```bash
# .env
FORWARD_ALL=true
```

ใช้เมื่อต้องการ forward ทุก port ผ่าน gateway

⚠️ **คำเตือน:** วิธีนี้จะเปิดทุก port อาจมีความเสี่ยงด้านความปลอดภัย

## ตัวอย่างที่ 2: Minecraft พื้นฐาน

```bash
# .env
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565
FORWARD_UDP_PORTS=25565
```

ใช้สำหรับ Minecraft Java (TCP) และ Bedrock/Voice Chat (UDP)

## ตัวอย่างที่ 3: Minecraft + Dynmap

```bash
# .env
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123
FORWARD_UDP_PORTS=25565
```

## ตัวอย่างที่ 4: Minecraft + Voice Chat

```bash
# .env
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565
FORWARD_UDP_PORTS=25565,24454
```

## ตัวอย่างที่ 5: Minecraft + Dynmap + Voice Chat

```bash
# .env
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123
FORWARD_UDP_PORTS=25565,24454
```

## ตัวอย่างที่ 6: Web Server + Minecraft

```bash
# .env
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,80,443,8123
FORWARD_UDP_PORTS=25565
```

## ตัวอย่างที่ 7: Port Range

```bash
# .env
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565-25570,8000-9000
FORWARD_UDP_PORTS=25565-25570
```

Forward ports 25565-25570 และ 8000-9000 สำหรับ TCP
Forward ports 25565-25570 สำหรับ UDP

## ตัวอย่างที่ 8: ผสมระหว่าง Specific และ Range

```bash
# .env
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,8123,8000-8100
FORWARD_UDP_PORTS=25565,24454-24460
```

- TCP: 25565, 8123, และ 8000-8100
- UDP: 25565 และ 24454-24460

## ตัวอย่างที่ 9: FTP Server + Minecraft

```bash
# .env
FORWARD_ALL=false
FORWARD_TCP_PORTS=21,25565
FORWARD_UDP_PORTS=25565
```

FTP ใช้ port 21 (TCP) และ port range สำหรับ passive mode

## ตัวอย่างที่ 10: Game Server หลายเกม

```bash
# .env
FORWARD_ALL=false
FORWARD_TCP_PORTS=25565,27015,7777
FORWARD_UDP_PORTS=25565,27015,7777
```

- 25565: Minecraft
- 27015: Rust/CS:GO
- 7777: ARK: Survival Evolved

## อัปเดต docker-compose.yml

หลังจากตั้งค่า `.env` ต้องแก้ไข `docker-compose.yml` ด้วย:

```yaml
services:
  wireguard-gateway:
    ports:
      - "51820:51820/udp"
      - "25565:25565/tcp"
      - "25565:25565/udp"
      # เพิ่ม ports ตามต้องการ:
      # - "8123:8123/tcp"
      # - "24454:24454/udp"
      # - "80:80/tcp"
      # - "443:443/tcp"
```

## รีสตาร์ทหลังจากเปลี่ยนค่า

```bash
docker-compose restart wireguard-gateway
```

## ตรวจสอบ iptables rules

```bash
docker exec wireguard-gateway iptables -t nat -L PREROUTING -v -n
```
