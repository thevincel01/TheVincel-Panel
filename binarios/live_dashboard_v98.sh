#!/bin/bash
[ -f /etc/thevincel/active_theme.sh ] && source /etc/thevincel/active_theme.sh
type vincel_draw_crystal_header >/dev/null 2>&1 && vincel_draw_crystal_header

ARCH_RAW=$(uname -m)
[[ "$ARCH_RAW" == "aarch64" || "$ARCH_RAW" == "arm64" ]] && ARCH_DIR="arm64" || ARCH_DIR="amd64"

st_tag() {
    python3 /etc/thevincel/real_status_core.py "$1"
}

is_real_on() {
    python3 /etc/thevincel/real_status_core.py "$1" raw
}

render_top_status() {
    VPS_IP=$(curl -s4 --max-time 2 ifconfig.me 2>/dev/null || hostname -I | awk '{print $1}')
    NOW_RD=$(TZ="America/Santo_Domingo" date "+%d/%m/%Y - %I:%M:%S %p")
    RAM_U=$(free -m | awk '/Mem:/ {printf("%s/%sMB", $3, $2)}')
    CPU_U=$(top -bn1 | awk '/Cpu\(s\)/ {printf("%.0f%%", $2+$4)}' 2>/dev/null || echo "2%")

    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}┌──────────────────── TELEMETRÍA VPS ─────────────────────┐\033[0m"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}IP:\033[0m${C_PINK} ${C_PINK}${VPS_IP} (${ARCH_DIR})\033[0m"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}Fecha/Hora:\033[0m${C_PINK} ${C_PINK}${NOW_RD}\033[0m"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}RAM:\033[0m${C_PINK} ${C_PINK}${RAM_U}\033[0m${C_PINK}   ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}CPU:\033[0m${C_PINK} \033[38;5;115m${CPU_U}\033[0m"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}├────────────── ESTADO REAL DE PROTOCOLOS ────────────────┤\033[0m"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} SSH: $(st_tag ssh)         UDP/BadVPN: $(st_tag udp)"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} SSL: $(st_tag ssl)         BHTTP/WS:   $(st_tag ws)"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} V2Ray/Xray: $(st_tag xray)  Hysteria2:  $(st_tag hysteria)"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} HCR/DNS: $(st_tag dns)     Squid:      $(st_tag squid)"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} CloudFront: $(st_tag cloudfront)  PRHTTP/XHTTP: $(st_tag nginx)"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} VMess WS: $(st_tag vmess)    ZIVPN UDP:  $(st_tag zivpn)"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} SingBox: $(st_tag singbox)     NaiveProxy: $(st_tag naive)"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} ShadowTLS: $(st_tag shadowtls)   WireGuard:  $(st_tag wireguard)"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} WARP VPN: $(st_tag warp)    FTP Seguro: $(st_tag ftp)"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}├────────────────────────────────┤\033[0m"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m${C_PINK} \033[38;5;115m[ ON ]\033[0m${C_PINK} ${C_PINK}Encender TODOS\033[0m${C_PINK}   \033[38;5;210m[ OFF ]\033[0m${C_PINK} ${C_PINK}Apagar TODOS\033[0m${C_PINK}   \033[38;5;222m[ 44 ]\033[0m${C_PINK} ${C_PINK}Uno x Uno\033[0m${C_CYAN:-${C_CYAN:-\033[38;5;116m}}│\033[0m"
    echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}└────────────────────────────────┘\033[0m"
}

toggle_live_services() {
    while true; do
        clear
        echo -e "\n  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}=== CONTROL REAL EN VIVO DE PROTOCOLOS (GLOBAL / INDIVIDUAL) ===\033[0m\n"
        echo -e "  \033[38;5;115m[ ON  ]${C_PINK} Encender TODOS   \033[38;5;210m[ OFF ]${C_PINK} Apagar TODOS\033[0m\n"
        echo -e "  ${C_CYAN:-${C_CYAN:-\033[38;5;116m}}─────────────────────────────────────\033[0m"
        echo -e "  \033[38;5;115m[ 1 ]${C_PINK} BHTTP/WS (8883)  $(st_tag ws)    \033[38;5;115m[ 8 ]${C_PINK} ZIVPN UDP        $(st_tag zivpn)\033[0m"
        echo -e "  \033[38;5;115m[ 2 ]${C_PINK} Stunnel4 SSL     $(st_tag ssl)    \033[38;5;115m[ 9 ]${C_PINK} Sing-Box VLESS   $(st_tag singbox)\033[0m"
        echo -e "  \033[38;5;115m[ 3 ]${C_PINK} Squid Proxy      $(st_tag squid)    \033[38;5;115m[ 10 ]${C_PINK} NaiveProxy      $(st_tag naive)\033[0m"
        echo -e "  \033[38;5;115m[ 4 ]${C_PINK} Xray / V2Ray     $(st_tag xray)    \033[38;5;115m[ 11 ]${C_PINK} ShadowTLS v3    $(st_tag shadowtls)\033[0m"
        echo -e "  \033[38;5;115m[ 5 ]${C_PINK} VMess WebSocket  $(st_tag vmess)    \033[38;5;115m[ 12 ]${C_PINK} WireGuard VPN   $(st_tag wireguard)\033[0m"
        echo -e "  \033[38;5;115m[ 6 ]${C_PINK} Nginx / XHTTP    $(st_tag nginx)    \033[38;5;115m[ 13 ]${C_PINK} Cloudflare Tunel $(st_tag cloudfront)\033[0m"
        echo -e "  \033[38;5;115m[ 7 ]${C_PINK} BadVPN UDP       $(st_tag udp)    \033[38;5;115m[ 14 ]${C_PINK} Servidor FTP    $(st_tag ftp)\033[0m"
        echo -e "  \033[38;5;115m[ 15 ]${C_PINK} HCR / SlowDNS   $(st_tag dns)    \033[38;5;115m[ 16 ]${C_PINK} WARP VPN        $(st_tag warp)\033[0m"
        echo -e "\n  \033[38;5;245m[ 0 ]${C_PINK} Volver al Menu Principal\033[0m\n"
        read -p "  Escribe ON, OFF o el numero (1-16): " sop
        [[ "$sop" == "0" || -z "$sop" ]] && break
        [[ "${sop,,}" == "on" ]] && { python3 /etc/thevincel/proto_power_v111.py ON; read -p "  Presiona ENTER..."; continue; }
        [[ "${sop,,}" == "off" ]] && { python3 /etc/thevincel/proto_power_v111.py OFF; read -p "  Presiona ENTER..."; continue; }
        case "$sop" in
            1) if is_real_on ws; then systemctl stop ws-vincel vincel-ws 2>/dev/null; pkill -9 -f "ws_simple.py|ws-vincel"; else systemctl enable --now ws-vincel 2>/dev/null || systemctl enable --now vincel-ws 2>/dev/null; fi ;;
            2) if is_real_on ssl; then systemctl stop stunnel4; pkill -9 -x stunnel4; else systemctl enable --now stunnel4; fi ;;
            3) if is_real_on squid; then systemctl stop squid; pkill -9 -x squid; else systemctl enable --now squid; fi ;;
            4) if is_real_on xray; then systemctl stop xray v2ray 2>/dev/null; pkill -9 -x xray; else systemctl enable --now xray; fi ;;
            5) if is_real_on vmess; then systemctl stop vincel-vmess; else systemctl enable --now vincel-vmess; fi ;;
            6) if is_real_on nginx; then systemctl stop nginx; pkill -9 -x nginx; else systemctl enable --now nginx; fi ;;
            7) if is_real_on udp; then pkill -9 -f "badvpn-udpgw|udpgw"; else nohup badvpn-udpgw --listen-addr 127.0.0.1:7300 --max-clients 1000 >/dev/null 2>&1 & fi ;;
            8) if is_real_on zivpn; then systemctl stop vincel-zivpn; pkill -9 -x zivpn; else systemctl enable --now vincel-zivpn; fi ;;
            9) if is_real_on singbox; then systemctl stop vincel-singbox; pkill -9 -x sing-box; else systemctl enable --now vincel-singbox; fi ;;
            10) if is_real_on naive; then systemctl stop vincel-naive; pkill -9 -x naive; else systemctl enable --now vincel-naive; fi ;;
            11) if is_real_on shadowtls; then systemctl stop vincel-shadowtls; pkill -9 -x shadow-tls; else systemctl enable --now vincel-shadowtls; fi ;;
            12) if is_real_on wireguard; then wg-quick down wg0 2>/dev/null; else wg-quick up wg0 2>/dev/null; fi ;;
            13) if is_real_on cloudfront; then systemctl stop vincel-cftunnel; pkill -9 -x cloudflared; else systemctl enable --now vincel-cftunnel; fi ;;
            14) if is_real_on ftp; then systemctl stop vsftpd; pkill -9 -x vsftpd; else systemctl enable --now vsftpd; fi ;;
            15) if is_real_on dns; then systemctl stop dnstt slowdns 2>/dev/null; pkill -9 -x dnstt-server; else systemctl enable --now dnstt; fi ;;
            16) if is_real_on warp; then systemctl stop warp-svc; else systemctl enable --now warp-svc; fi ;;
            *) continue ;;
        esac
        sleep 0.7
    done
}

[[ "$1" == "TOGGLE" ]] && toggle_live_services
[[ "$1" == "STATUS" ]] && render_top_status
[[ "$1" == "START_ALL" ]] && { python3 /etc/thevincel/proto_power_v111.py ON; read -p "  Presiona ENTER..."; }
[[ "$1" == "STOP_ALL" ]] && { python3 /etc/thevincel/proto_power_v111.py OFF; read -p "  Presiona ENTER..."; }
