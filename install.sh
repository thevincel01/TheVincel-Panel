#!/bin/bash
C_CYAN='\033[38;5;51m'
C_PINK='\033[38;5;205m'
C_GREEN='\033[38;5;115m'
C_YELLOW='\033[38;5;220m'
C_RED='\033[38;5;196m'
C_WHITE='\033[38;5;255m'
C_RESET='\033[0m'

clear
echo -e "${C_CYAN}╔══════════════════════════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_CYAN}║${C_PINK}        ⚡ INSTALADOR HYPER-TURBO — THE VINCEL PRO v19.2              ${C_CYAN}║${C_RESET}"
echo -e "${C_CYAN}╚══════════════════════════════════════════════════════════════════════╝${C_RESET}\n"
echo -e "  ${C_GREEN}[ 1 ]${C_WHITE} Edicion Clientes (Limpia y Blindada - Sin clave)${C_RESET}"
echo -e "  ${C_PINK}[ 2 ]${C_WHITE} Edicion Maestra (Con datos y cuentas - Con Clave)${C_RESET}"
echo -e "  ${C_YELLOW}[ 3 ]${C_WHITE} Vincel Rescue Engine (Consola Rescate - Con Licencia)${C_RESET}\n"
read -p "  Elige una opcion (1, 2 o 3): " OPT

if [[ "$OPT" != "1" && "$OPT" != "2" && "$OPT" != "3" ]]; then
    echo -e "\n  ${C_RED}[⛔] Opción inválida.${C_RESET}"
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null 2>&1
apt-get install -y -qq curl wget python3 python3-pip tar unzip jq >/dev/null 2>&1

H="raw.""githubusercontent"".com"
BASE_URL="https://${H}/thevincel01/TheVincel-Panel/main"
PKG="vincel_core.tar.gz"
[[ "$OPT" == "2" ]] && PKG="vincel_master_full.tar.gz"

echo -e "\n  ${C_YELLOW}⏳ Descargando paquete ${PKG} (v19.2)...${C_RESET}"
rm -rf /tmp/vincel_pkg
mkdir -p /tmp/vincel_pkg /etc/thevincel
curl -fsL "${BASE_URL}/${PKG}?t=$(date +%s)" -o /tmp/vincel_pkg/pkg.tar.gz
if [ ! -s /tmp/vincel_pkg/pkg.tar.gz ]; then
    echo -e "  ${C_RED}[⛔] Error al descargar ${PKG} desde GitHub.${C_RESET}"
    exit 1
fi

tar -xzf /tmp/vincel_pkg/pkg.tar.gz -C /tmp/vincel_pkg/
cp -rf /tmp/vincel_pkg/bin/* /usr/local/bin/ 2>/dev/null
chmod +x /usr/local/bin/vincel* /usr/local/bin/centinela* 2>/dev/null
cp -rf /tmp/vincel_pkg/etc_thevincel/* /etc/thevincel/ 2>/dev/null
rm -rf /tmp/vincel_pkg

if [[ "$OPT" == "3" ]]; then
    echo -e "\n  ${C_GREEN}[✅] Vincel Rescue Engine v19.2 instalado. Ejecuta: vincel-rescue${C_RESET}\n"
else
    echo -e "\n  ${C_GREEN}[✅] The Vincel Panel Pro v19.2 instalado correctamente! Ejecuta: vincel${C_RESET}\n"
fi
