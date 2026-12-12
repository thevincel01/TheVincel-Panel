#!/bin/bash
clear
C_CYAN="\033[1;96m"; C_GREEN="\033[1;92m"; C_YELLOW="\033[1;93m"; C_RED="\033[1;91m"; C_RESET="\033[0m"
[[ $EUID -ne 0 ]] && { echo -e "${C_RED}[ERROR] Ejecuta como ROOT (sudo su)${C_RESET}"; exit 1; }

ARCH_RAW=$(uname -m)
case "$ARCH_RAW" in
    x86_64|amd64) ARCH="amd64"; XRAY_ARCH="64"; HY_ARCH="amd64" ;;
    aarch64|arm64) ARCH="arm64"; XRAY_ARCH="arm64-v8a"; HY_ARCH="arm64" ;;
    *) echo -e "${C_RED}[ERROR] Arquitectura no soportada: $ARCH_RAW${C_RESET}"; exit 1 ;;
esac

echo -e "${C_CYAN}╔══════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_CYAN}║     INSTALADOR OFICIAL - BY: THE VINCEL PRO      ║${C_RESET}"
echo -e "${C_CYAN}║     Arquitectura Detectada: ${C_GREEN}$ARCH_RAW ($ARCH)${C_CYAN}        ║${C_RESET}"
echo -e "${C_CYAN}╚══════════════════════════════════════════════════╝${C_RESET}\n"

echo -e "${C_YELLOW}[1/5] Liberando gestor de paquetes e instalando dependencias...${C_RESET}"
export DEBIAN_FRONTEND=noninteractive
systemctl stop unattended-upgrades 2>/dev/null
killall -9 apt apt-get dpkg 2>/dev/null
rm -f /var/lib/apt/lists/lock /var/cache/apt/archives/lock /var/lib/dpkg/lock* 2>/dev/null
dpkg --configure -a >/dev/null 2>&1
apt-get update -y >/dev/null 2>&1
apt-get install -y curl wget jq qrencode python3 python3-pip net-tools ufw iptables-persistent screen cron stunnel4 openssl squid unzip zip p7zip-full wireguard wireguard-tools openvpn sslh nmap lynis tcpdump rkhunter fail2ban dropbear privoxy dante-server tor cmake build-essential >/dev/null 2>&1

echo -e "${C_YELLOW}[2/5] Descargando nucleo By: The Vincel...${C_RESET}"
mkdir -p /etc/thevincel /etc/thevincel/limits /var/log/thevincel
touch /etc/thevincel/users.db /etc/thevincel/paused.list
URL_CORE="https://raw.githubusercontent"".com/thevincel01/TheVincel-Panel/main/vincel_core.tar.gz"
curl -sL "$URL_CORE" -o /tmp/vincel_core.tar.gz
tar -xzf /tmp/vincel_core.tar.gz -C /tmp/
cp -f /tmp/bin/vincel /usr/local/bin/vincel
cp -f /tmp/etc_thevincel/* /etc/thevincel/ 2>/dev/null
chmod +x /usr/local/bin/vincel /etc/thevincel/*.sh 2>/dev/null
ln -sf /usr/local/bin/vincel /root/vincel.sh
rm -rf /tmp/vincel_core.tar.gz /tmp/bin /tmp/etc_thevincel

echo -e "${C_YELLOW}[3/5] Instalando binarios multi-arquitectura...${C_RESET}"
URL_XRAY="https://github"".com/XTLS/Xray-core/releases/latest/download/Xray-linux-${XRAY_ARCH}.zip"
wget -qO /tmp/xray.zip "$URL_XRAY"
if command -v unzip >/dev/null 2>&1; then
    unzip -oq /tmp/xray.zip xray -d /usr/local/bin/
else
    python3 -m zipfile -e /tmp/xray.zip /tmp/xray_ext/ && cp -f /tmp/xray_ext/xray /usr/local/bin/ && rm -rf /tmp/xray_ext
fi
chmod +x /usr/local/bin/xray && rm -f /tmp/xray.zip

URL_HY="https://github"".com/apernet/hysteria/releases/latest/download/hysteria-linux-${HY_ARCH}"
wget -qO /usr/local/bin/hysteria "$URL_HY"
chmod +x /usr/local/bin/hysteria

if ! command -v badvpn-udpgw >/dev/null 2>&1; then
    URL_BV="https://github"".com/ambrop72/badvpn.git"
    git clone -q "$URL_BV" /tmp/badvpn 2>/dev/null
    mkdir -p /tmp/badvpn/build && cd /tmp/badvpn/build
    cmake .. -DBUILD_NOTHING_BY_DEFAULT=1 -DBUILD_UDPGW=1 >/dev/null 2>&1 && make -j$(nproc) >/dev/null 2>&1
    cp udpgw/badvpn-udpgw /usr/local/bin/ && chmod +x /usr/local/bin/badvpn-udpgw
    cd /root && rm -rf /tmp/badvpn
fi

echo -e "${C_YELLOW}[4/5] Configurando servicios y cronjobs...${C_RESET}"
systemctl stop systemd-resolved 2>/dev/null
printf "nameserver 1.1.1.1\nnameserver 8.8.8.8\n" > /etc/resolv.conf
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

(crontab -l 2>/dev/null | grep -v "autolimit.sh"; echo "* * * * * /etc/thevincel/autolimit.sh") | crontab -
(crontab -l 2>/dev/null | grep -v "autoheal.sh"; echo "*/5 * * * * /etc/thevincel/autoheal.sh") | crontab -
systemctl daemon-reload
systemctl enable --now badvpn-udpgw 2>/dev/null

echo -e "\n${C_GREEN}╔══════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_GREEN}║   ¡INSTALACION COMPLETADA CON EXITO!             ║${C_RESET}"
echo -e "${C_GREEN}║   Escribe ${C_YELLOW}vincel${C_GREEN} para abrir tu panel de control  ║${C_RESET}"
echo -e "${C_GREEN}╚══════════════════════════════════════════════════╝${C_RESET}\n"
