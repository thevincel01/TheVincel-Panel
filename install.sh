#!/bin/bash
clear
C_CYAN="\033[1;96m"; C_GREEN="\033[1;92m"; C_YELLOW="\033[1;93m"; C_RED="\033[1;91m"; C_RESET="\033[0m"
[[ $EUID -ne 0 ]] && { echo -e "${C_RED}[ERROR] Ejecuta como ROOT (sudo su)${C_RESET}"; exit 1; }

ARCH_RAW=$(uname -m)
case "$ARCH_RAW" in
    x86_64|amd64) ARCH="amd64"; XRAY_ARCH="64"; HY_ARCH="amd64"; SNELL_ARCH="amd64"; GO_ARCH="amd64" ;;
    aarch64|arm64) ARCH="arm64"; XRAY_ARCH="arm64-v8a"; HY_ARCH="arm64"; SNELL_ARCH="aarch64"; GO_ARCH="arm64" ;;
    *) echo -e "${C_RED}[ERROR] Arquitectura no soportada: $ARCH_RAW${C_RESET}"; exit 1 ;;
esac

echo -e "${C_CYAN}╔══════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_CYAN}║     INSTALADOR COMPLETO - BY: THE VINCEL PRO     ║${C_RESET}"
echo -e "${C_CYAN}║     Arquitectura Detectada: ${C_GREEN}$ARCH_RAW ($ARCH)${C_CYAN}        ║${C_RESET}"
echo -e "${C_CYAN}╚══════════════════════════════════════════════════╝${C_RESET}\n"

echo -e "${C_YELLOW}[1/5] Instalando dependencias y servicios base del sistema...${C_RESET}"
export DEBIAN_FRONTEND=noninteractive
systemctl stop unattended-upgrades 2>/dev/null
killall -9 apt apt-get dpkg 2>/dev/null
rm -f /var/lib/apt/lists/lock /var/cache/apt/archives/lock /var/lib/dpkg/lock* 2>/dev/null
dpkg --configure -a >/dev/null 2>&1
apt-get update -y >/dev/null 2>&1
apt-get install -y curl wget jq qrencode python3 python3-pip net-tools ufw iptables-persistent screen cron stunnel4 openssl squid unzip zip p7zip-full wireguard wireguard-tools openvpn sslh nmap lynis tcpdump rkhunter fail2ban dropbear privoxy dante-server tor cmake build-essential git >/dev/null 2>&1

echo -e "${C_YELLOW}[2/5] Instalando nucleo y modulos By: The Vincel...${C_RESET}"
mkdir -p /etc/thevincel /etc/thevincel/limits /var/log/thevincel /usr/local/etc/xray /etc/hysteria /etc/slowdns /etc/stunnel
touch /etc/thevincel/users.db /etc/thevincel/paused.list
URL_CORE="https://raw.githubusercontent""."com/thevincel01/TheVincel-Panel/main/vincel_core.tar.gz"
curl -sL "$URL_CORE" -o /tmp/vincel_core.tar.gz
tar -xzf /tmp/vincel_core.tar.gz -C /tmp/
cp -f /tmp/bin/vincel /usr/local/bin/vincel
cp -f /tmp/etc_thevincel/* /etc/thevincel/ 2>/dev/null
chmod +x /usr/local/bin/vincel /etc/thevincel/*.sh 2>/dev/null
ln -sf /usr/local/bin/vincel /root/vincel.sh
rm -rf /tmp/vincel_core.tar.gz /tmp/bin /tmp/etc_thevincel

echo -e "${C_YELLOW}[3/5] Descargando todos los binarios multi-arquitectura ($ARCH)...${C_RESET}"
GH="https://github""."com

# 1. Xray Core
wget -qO /tmp/xray.zip "${GH}/XTLS/Xray-core/releases/latest/download/Xray-linux-${XRAY_ARCH}.zip"
python3 -m zipfile -e /tmp/xray.zip /tmp/xray_ext/ 2>/dev/null && cp -f /tmp/xray_ext/xray /usr/local/bin/ && rm -rf /tmp/xray_ext /tmp/xray.zip

# 2. Hysteria 2
wget -qO /usr/local/bin/hysteria "${GH}/apernet/hysteria/releases/latest/download/hysteria-linux-${HY_ARCH}"

# 3. Snell v4
wget -qO /tmp/snell.zip "https://nssurge.com{SNELL_ARCH}.zip"
python3 -m zipfile -e /tmp/snell.zip /tmp/snell_ext/ 2>/dev/null && cp -f /tmp/snell_ext/snell-server /usr/local/bin/ && rm -rf /tmp/snell_ext /tmp/snell.zip

# 4. Brook
BROOK_URL=$(curl -sL "${GH}/txthinking/brook/releases/latest" | grep -oE "/txthinking/brook/releases/download/[^\"]+brook_linux_${GO_ARCH}" | head -n 1)
[[ -n "$BROOK_URL" ]] && wget -qO /usr/local/bin/brook "${GH}${BROOK_URL}"

# 5. Chisel
CHISEL_URL=$(curl -sL "${GH}/jpillora/chisel/releases/latest" | grep -oE "/jpillora/chisel/releases/download/[^\"]+linux_${GO_ARCH}\.gz" | head -n 1)
if [[ -n "$CHISEL_URL" ]]; then
    wget -qO /tmp/chisel.gz "${GH}${CHISEL_URL}" && gunzip -f /tmp/chisel.gz && mv -f /tmp/chisel /usr/local/bin/chisel
fi

# 6. GOST v3
GOST_URL=$(curl -sL "${GH}/go-gost/gost/releases/latest" | grep -oE "/go-gost/gost/releases/download/[^\"]+linux_${GO_ARCH}\.tar\.gz" | head -n 1)
if [[ -n "$GOST_URL" ]]; then
    wget -qO /tmp/gost.tar.gz "${GH}${GOST_URL}" && tar -xzf /tmp/gost.tar.gz -C /tmp/ gost 2>/dev/null && mv -f /tmp/gost /usr/local/bin/gost && rm -f /tmp/gost.tar.gz
fi

# 7. WGCF & Wireproxy (WARP)
WGCF_URL=$(curl -sL "${GH}/ViRb3/wgcf/releases/latest" | grep -oE "/ViRb3/wgcf/releases/download/[^\"]+linux_${GO_ARCH}" | head -n 1)
[[ -n "$WGCF_URL" ]] && wget -qO /usr/local/bin/wgcf "${GH}${WGCF_URL}"

WP_URL=$(curl -sL "${GH}/pufferffish/wireproxy/releases/latest" | grep -oE "/pufferffish/wireproxy/releases/download/[^\"]+linux_${GO_ARCH}\.tar\.gz" | head -n 1)
if [[ -n "$WP_URL" ]]; then
    wget -qO /tmp/wp.tar.gz "${GH}${WP_URL}" && tar -xzf /tmp/wp.tar.gz -C /usr/local/bin/ wireproxy 2>/dev/null && rm -f /tmp/wp.tar.gz
fi

# 8. SlowDNS (dnstt-server)
wget -qO /usr/local/bin/dnstt-server "https://dnstt.network{GO_ARCH}" 2>/dev/null

# 9. BadVPN UDPGW
if ! command -v badvpn-udpgw >/dev/null 2>&1; then
    git clone -q "${GH}/ambrop72/badvpn.git" /tmp/badvpn 2>/dev/null
    mkdir -p /tmp/badvpn/build && cd /tmp/badvpn/build
    cmake .. -DBUILD_NOTHING_BY_DEFAULT=1 -DBUILD_UDPGW=1 >/dev/null 2>&1 && make -j$(nproc) >/dev/null 2>&1
    cp udpgw/badvpn-udpgw /usr/local/bin/
    cd /root && rm -rf /tmp/badvpn
fi

chmod +x /usr/local/bin/* 2>/dev/null

echo -e "${C_YELLOW}[4/5] Configurando certificados, servicios systemd y cronjobs...${C_RESET}"
systemctl stop systemd-resolved 2>/dev/null
printf "nameserver 1.1.1.1\nnameserver 8.8.8.8\n" > /etc/resolv.conf

# Certificado SSL base
openssl req -new -x509 -days 3650 -nodes -out /etc/stunnel/stunnel.pem -keyout /etc/stunnel/stunnel.pem -subj "/C=US/ST=State/L=City/O=TheVincel/CN=thevincel.com" >/dev/null 2>&1

# Servicio BadVPN
cat << 'EOF_BV' > /etc/systemd/system/badvpn-udpgw.service
[Unit]
Description=BadVPN UDPGW By The Vincel
After=network.target
[Service]
ExecStart=/usr/local/bin/badvpn-udpgw --listen-addr 127.0.0.1:7300 --max-clients 1000
Restart=always
[Install]
WantedBy=multi-user.target
EOF_BV

# Servicio WebSocket Python (BHTTP / 101)
cat << 'EOF_WS_PY' > /etc/thevincel/ws_proxy.py
import socket, threading, select
LISTEN_PORT = 80
TARGET_HOST = '127.0.0.1'
TARGET_PORT = 22
RESPONSE = b"HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n\r\n"
def handle(client):
    try:
        data = client.recv(4096)
        if not data: client.close(); return
        client.sendall(RESPONSE)
        remote = socket.create_connection((TARGET_HOST, TARGET_PORT))
        while True:
            r, _, _ = select.select([client, remote], [], [])
            if client in r:
                d = client.recv(4096)
                if not d: break
                remote.sendall(d)
            if remote in r:
                d = remote.recv(4096)
                if not d: break
                client.sendall(d)
    except: pass
    finally:
        try: client.close()
        except: pass
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('0.0.0.0', LISTEN_PORT))
s.listen(500)
while True:
    c, _ = s.accept()
    threading.Thread(target=handle, args=(c,), daemon=True).start()
EOF_WS_PY

cat << 'EOF_WS_SVC' > /etc/systemd/system/ws-vincel.service
[Unit]
Description=WebSocket 101 By The Vincel
After=network.target
[Service]
ExecStart=/usr/bin/python3 /etc/thevincel/ws_proxy.py
Restart=always
[Install]
WantedBy=multi-user.target
EOF_WS_SVC

# Servicio Xray Base
cat << 'EOF_XR_CFG' > /usr/local/etc/xray/config.json
{
  "inbounds": [{"port": 10001, "protocol": "vless", "settings": {"clients": [], "decryption": "none"}, "streamSettings": {"network": "ws", "wsSettings": {"path": "/vincel"}}}],
  "outbounds": [{"protocol": "freedom"}]
}
EOF_XR_CFG

cat << 'EOF_XR_SVC' > /etc/systemd/system/xray.service
[Unit]
Description=Xray Core By The Vincel
After=network.target
[Service]
ExecStart=/usr/local/bin/xray run -config /usr/local/etc/xray/config.json
Restart=always
[Install]
WantedBy=multi-user.target
EOF_XR_SVC

(crontab -l 2>/dev/null | grep -v "autolimit.sh"; echo "* * * * * /etc/thevincel/autolimit.sh") | crontab -
(crontab -l 2>/dev/null | grep -v "autoheal.sh"; echo "*/5 * * * * /etc/thevincel/autoheal.sh") | crontab -
systemctl daemon-reload
systemctl enable --now badvpn-udpgw ws-vincel xray 2>/dev/null

echo -e "${C_YELLOW}[5/5] Finalizando instalacion...${C_RESET}"
echo -e "\n${C_GREEN}╔══════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_GREEN}║   ¡INSTALACION COMPLETADA CON EXITO!             ║${C_RESET}"
echo -e "${C_GREEN}║   Escribe ${C_YELLOW}vincel${C_GREEN} para abrir tu panel de control  ║${C_RESET}"
echo -e "${C_GREEN}╚══════════════════════════════════════════════════╝${C_RESET}\n"
