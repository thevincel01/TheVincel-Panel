#!/bin/bash
clear
C_CYAN="\033[1;96m"; C_GREEN="\033[1;92m"; C_YELLOW="\033[1;93m"; C_RED="\033[1;91m"; C_RESET="\033[0m"
[[ $EUID -ne 0 ]] && { echo -e "${C_RED}[ERROR] Ejecuta como ROOT${C_RESET}"; exit 1; }

ARCH_RAW=$(uname -m)
case "$ARCH_RAW" in
    x86_64|amd64) ARCH="amd64" ;;
    aarch64|arm64) ARCH="arm64" ;;
    *) echo -e "${C_RED}[ERROR] Arquitectura no soportada: $ARCH_RAW${C_RESET}"; exit 1 ;;
esac

RAW="https://raw.githubusercontent""."com/thevincel01/TheVincel-Panel/main

echo -e "${C_CYAN}╔══════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_CYAN}║     INSTALADOR OFICIAL - BY: THE VINCEL PRO      ║${C_RESET}"
echo -e "${C_CYAN}║     Arquitectura Detectada: ${C_GREEN}$ARCH_RAW [$ARCH]${C_CYAN}        ║${C_RESET}"
echo -e "${C_CYAN}╚══════════════════════════════════════════════════╝${C_RESET}\n"

VPS_IP=$(curl -s4 --max-time 5 api.ipify.org || hostname -I | awk '{print $1}')
echo -e "${C_YELLOW}IP de este servidor: ${C_GREEN}${VPS_IP}${C_RESET}\n"
read -p "  Ingresa tu SERIAL / LICENCIA para instalar: " USER_LIC
USER_LIC=$(echo "$USER_LIC" | tr -d ' \r\n')
LIC_TXT=$(curl -sL --max-time 8 -H "Accept: application/vnd.github.v3.raw" -H "Cache-Control: no-cache" "https://api.github.com/repos/thevincel01/TheVincel-Panel/contents/licencias.txt?t=$(date +%s)")
[[ -z "$LIC_TXT" || "$LIC_TXT" == *"API rate limit"* ]] && LIC_TXT=$(curl -sL --max-time 8 -H "Cache-Control: no-cache" "https://raw.githubusercontent.com/thevincel01/TheVincel-Panel/main/licencias.txt?t=$(date +%s)")
LINE_LIC=$(echo "$LIC_TXT" | grep -E "^${USER_LIC}\|" | head -n 1)
if [[ -z "$LINE_LIC" ]]; then
    echo -e "\n${C_RED}[ACCESO DENEGADO] Serial invalido.${C_RESET}\n"
    exit 1
fi
ALW_IP=$(echo "$LINE_LIC" | cut -d'|' -f2)
EXP_D=$(echo "$LINE_LIC" | cut -d'|' -f3)
if [[ "$ALW_IP" != "ANY" && "$ALW_IP" != "$VPS_IP" ]]; then
    echo -e "\n${C_RED}[ACCESO DENEGADO] Serial vinculado a otra IP: $ALW_IP${C_RESET}\n"
    exit 1
fi
[[ "$EXP_D" != *"_"* ]] && EXP_D="${EXP_D}_23:59:59"
NOW_RD=$(TZ="America/Santo_Domingo" date +"%Y-%m-%d_%H:%M")
if [[ "$NOW_RD" > "$EXP_D" ]]; then
    echo -e "\n${C_RED}[ACCESO DENEGADO] Serial vencido: $EXP_D${C_RESET}\n"
    exit 1
fi
if [[ "$ALW_IP" == "ANY" ]]; then curl -sL --max-time 6 "http://129.153.126.98:8888/bind?k=${USER_LIC}&ip=${VPS_IP}" >/dev/null 2>&1; fi
mkdir -p /etc/thevincel
echo "$USER_LIC" > /etc/thevincel/license.key
echo -e "${C_GREEN}[OK] Licencia verificada. Valida hasta: $EXP_D${C_RESET}\n"

echo -e "${C_YELLOW}[1/5] Instalando dependencias...${C_RESET}"
export DEBIAN_FRONTEND=noninteractive
systemctl stop unattended-upgrades 2>/dev/null
killall -9 apt apt-get dpkg 2>/dev/null
rm -f /var/lib/apt/lists/lock /var/cache/apt/archives/lock /var/lib/dpkg/lock* 2>/dev/null
dpkg --configure -a >/dev/null 2>&1
apt-get update -y >/dev/null 2>&1
for pkg in curl wget jq qrencode python3 net-tools ufw iptables-persistent screen cron stunnel4 openssl squid unzip zip wireguard wireguard-tools openvpn sslh fail2ban dropbear privoxy dante-server; do
    echo -ne "\r  -> Instalando: $pkg          "
    apt-get install -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" "$pkg" >/dev/null 2>&1
done
echo ""

echo -e "${C_YELLOW}[2/5] Instalando nucleo By: The Vincel...${C_RESET}"
touch /etc/thevincel/users.db /etc/thevincel/paused.list
curl -sL "${RAW}/vincel_core.tar.gz" -o /tmp/vincel_core.tar.gz
tar -xzf /tmp/vincel_core.tar.gz -C /tmp/
cp -f /tmp/bin/vincel /usr/local/bin/vincel
cp -f /tmp/etc_thevincel/* /etc/thevincel/ 2>/dev/null
chmod +x /usr/local/bin/vincel /etc/thevincel/*.sh 2>/dev/null
bash /etc/thevincel/auto_services_init.sh >/dev/null 2>&1
ln -sf /usr/local/bin/vincel /root/vincel.sh
rm -rf /tmp/vincel_core.tar.gz /tmp/bin /tmp/etc_thevincel

echo -e "${C_YELLOW}[3/5] Descargando binarios [$ARCH]...${C_RESET}"
for bin in xray hysteria badvpn-udpgw dnstt-server tuic-server gost wgcf wireproxy snell-server brook chisel; do
    curl -sfL "${RAW}/binarios/${ARCH}/${bin}" -o "/usr/local/bin/${bin}" && chmod +x "/usr/local/bin/${bin}"
done

echo -e "${C_YELLOW}[4/5] Configurando y encendiendo todos los servicios...${C_RESET}"
systemctl stop systemd-resolved apache2 nginx 2>/dev/null
systemctl disable apache2 nginx 2>/dev/null
printf "nameserver 1.1.1.1\nnameserver 8.8.8.8\n" > /etc/resolv.conf
openssl req -new -x509 -days 3650 -nodes -out /etc/stunnel/stunnel.pem -keyout /etc/stunnel/stunnel.pem -subj "/CN=thevincel.com" >/dev/null 2>&1
printf "http_port 8080\nhttp_access allow all\nvisible_hostname thevincel\n" > /etc/squid/squid.conf
printf "pid = /var/run/stunnel4/stunnel.pid\ncert = /etc/stunnel/stunnel.pem\n[ssh]\naccept = 443\nconnect = 127.0.0.1:22\n" > /etc/stunnel/stunnel.conf
sed -i 's/ENABLED=0/ENABLED=1/g' /etc/default/stunnel4 2>/dev/null
printf "listen: :36712\ntls:\n  cert: /etc/stunnel/stunnel.pem\n  key: /etc/stunnel/stunnel.pem\nauth:\n  type: password\n  password: thevincel2026\n" > /etc/hysteria/config.yaml
[[ ! -f /etc/slowdns/server.key ]] && /usr/local/bin/dnstt-server -gen-key -privkey-file /etc/slowdns/server.key -pubkey-file /etc/slowdns/server.pub 2>/dev/null

printf "[Unit]\nDescription=Hysteria2\nAfter=network.target\n[Service]\nExecStart=/usr/local/bin/hysteria server -c /etc/hysteria/config.yaml\nRestart=always\n[Install]\nWantedBy=multi-user.target\n" > /etc/systemd/system/hysteria-server.service
printf "[Unit]\nDescription=SlowDNS\nAfter=network.target\n[Service]\nExecStart=/usr/local/bin/dnstt-server -udp :5300 -privkey-file /etc/slowdns/server.key https://thevincel.com 127.0.0.1:22\nRestart=always\n[Install]\nWantedBy=multi-user.target\n" > /etc/systemd/system/dnstt-server.service
printf "[Unit]\nDescription=BadVPN\nAfter=network.target\n[Service]\nExecStart=/usr/local/bin/badvpn-udpgw --listen-addr 127.0.0.1:7300 --max-clients 1000\nRestart=always\n[Install]\nWantedBy=multi-user.target\n" > /etc/systemd/system/badvpn-udpgw.service
printf '{"inbounds":[{"port":10001,"protocol":"vless","settings":{"clients":[],"decryption":"none"},"streamSettings":{"network":"ws","wsSettings":{"path":"/vincel"}}}],"outbounds":[{"protocol":"freedom"}]}\n' > /usr/local/etc/xray/config.json
printf '{"inbounds":[{"port":10002,"protocol":"vless","settings":{"clients":[],"decryption":"none"},"streamSettings":{"network":"xhttp","xhttpSettings":{"path":"/xhttp"}}}],"outbounds":[{"protocol":"freedom"}]}\n' > /usr/local/etc/xray/xhttp.json
printf "[Unit]\nDescription=Xray WS\nAfter=network.target\n[Service]\nExecStart=/usr/local/bin/xray run -config /usr/local/etc/xray/config.json\nRestart=always\n[Install]\nWantedBy=multi-user.target\n" > /etc/systemd/system/xray.service
printf "[Unit]\nDescription=Xray XHTTP\nAfter=network.target\n[Service]\nExecStart=/usr/local/bin/xray run -config /usr/local/etc/xray/xhttp.json\nRestart=always\n[Install]\nWantedBy=multi-user.target\n" > /etc/systemd/system/xray-xhttp.service

printf "import socket,threading,select\ndef run(p):\n s=socket.socket();s.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1);s.bind(('0.0.0.0',p));s.listen(500)\n while 1:\n  c,_=s.accept();threading.Thread(target=h,args=(c,),daemon=True).start()\ndef h(c):\n try:\n  if not c.recv(4096):c.close();return\n  c.sendall(b'HTTP/1.1 101 Switching Protocols\\\\r\\\\nUpgrade: websocket\\\\r\\\\nConnection: Upgrade\\\\r\\\\n\\\\r\\\\n')\n  r=socket.create_connection(('127.0.0.1',22))\n  while 1:\n   rd,_,_=select.select([c,r],[],[])\n   for x in rd:\n    d=x.recv(4096)\n    if not d:return\n    (r if x is c else c).sendall(d)\n except:pass\n finally:\n  try:c.close()\n  except:pass\nimport sys;run(int(sys.argv[1]))\n" > /etc/thevincel/ws_mini.py
printf "[Unit]\nDescription=WS 80\nAfter=network.target\n[Service]\nExecStart=/usr/bin/python3 /etc/thevincel/ws_mini.py 80\nRestart=always\n[Install]\nWantedBy=multi-user.target\n" > /etc/systemd/system/ws-vincel.service
printf "[Unit]\nDescription=CF 2082\nAfter=network.target\n[Service]\nExecStart=/usr/bin/python3 /etc/thevincel/ws_mini.py 2082\nRestart=always\n[Install]\nWantedBy=multi-user.target\n" > /etc/systemd/system/vincel-cf.service

(crontab -l 2>/dev/null | grep -v "autolimit.sh"; echo "* * * * * /etc/thevincel/autolimit.sh") | crontab -
(crontab -l 2>/dev/null | grep -v "autoheal.sh"; echo "*/5 * * * * /etc/thevincel/autoheal.sh") | crontab -
systemctl daemon-reload
for s in ssh stunnel4 badvpn-udpgw ws-vincel xray xray-xhttp hysteria-server dnstt-server squid vincel-cf; do
    systemctl enable --now "$s" >/dev/null 2>&1
    systemctl restart "$s" >/dev/null 2>&1
done

echo -e "${C_YELLOW}[5/5] Finalizando instalacion...${C_RESET}"
echo -e "\n${C_GREEN}╔══════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_GREEN}║   ¡INSTALACION COMPLETADA CON EXITO!             ║${C_RESET}"
echo -e "${C_GREEN}║   Escribe ${C_YELLOW}vincel${C_GREEN} para abrir tu panel de control  ║${C_RESET}"
echo -e "${C_GREEN}╚══════════════════════════════════════════════════╝${C_RESET}\n"
