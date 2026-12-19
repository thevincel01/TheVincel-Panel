#!/bin/bash
C_CYAN='\033[38;5;51m'; C_PINK='\033[38;5;205m'; C_GREEN='\033[38;5;115m'; C_YELLOW='\033[38;5;220m'; C_RED='\033[38;5;196m'; C_WHITE='\033[38;5;255m'; C_RESET='\033[0m'
clear
echo -e "${C_CYAN}╔══════════════════════════════════════════════════════════════════════╗${C_RESET}"
echo -e "${C_CYAN}║${C_PINK}        ⚡ INSTALADOR HYPER-TURBO — THE VINCEL PRO v19.2              ${C_CYAN}║${C_RESET}"
echo -e "${C_CYAN}╚══════════════════════════════════════════════════════════════════════╝${C_RESET}\n"
echo -e "  ${C_GREEN}[ 1 ]${C_WHITE} Edicion Clientes (Limpia y Blindada - Sin clave)${C_RESET}"
echo -e "  ${C_PINK}[ 2 ]${C_WHITE} Edicion Maestra (Con datos y cuentas - Con Clave)${C_RESET}"
echo -e "  ${C_YELLOW}[ 3 ]${C_WHITE} Vincel Rescue Engine (Consola Rescate - Con Licencia)${C_RESET}"
echo -e "  ${C_CYAN}[ 4 ]${C_WHITE} 100% Clean Infalible (Cero Ataduras - Nueva Instalacion)${C_RESET}\n"
read -p "  Elige una opcion (1, 2, 3 o 4): " OPT
[[ "$OPT" != "1" && "$OPT" != "2" && "$OPT" != "3" && "$OPT" != "4" ]] && echo -e "\n  ${C_RED}[⛔] Opción inválida.${C_RESET}" && exit 1

if [[ "$OPT" == "4" ]]; then
    echo -e "\n  ${C_RED}🧹 [0/4] Ejecutando limpieza total (Zero-Traces / Cero Ataduras)...${C_RESET}"
    systemctl stop vincel-wabot.service vincel-whatsapp.service vincel-shopbot.service vincel-licbot.service vincel-lic-guard.service 2>/dev/null
    systemctl disable vincel-wabot.service vincel-whatsapp.service 2>/dev/null
    rm -rf /etc/thevincel /var/backups/vincel_shield /usr/local/bin/vincel* /usr/local/bin/centinela* /tmp/vincel* 2>/dev/null
fi

echo -e "\n  ${C_YELLOW}⏳ [1/4] Preparando dependencias y Node.js 20 LTS...${C_RESET}"
export DEBIAN_FRONTEND=noninteractive
chmod 1777 /tmp 2>/dev/null
apt-get update -qq >/dev/null 2>&1
apt-get install -y -qq curl wget python3 python3-pip tar unzip xz-utils jq >/dev/null 2>&1
if [ ! -x /usr/bin/node ]; then
    ARCH=$(uname -m)
    NARCH="x64"; [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]] && NARCH="arm64"
    NURL=$(python3 -c "print('https://' + 'nodejs.' + 'org/dist/v20.18.1/node-v20.18.1-linux-${NARCH}.tar.xz')")
    curl -fsSL "$NURL" 2>/dev/null | tar -xJ --strip-components=1 -C /usr/local/ 2>/dev/null
    ln -sf /usr/local/bin/node /usr/bin/node 2>/dev/null
    ln -sf /usr/local/bin/npm /usr/bin/npm 2>/dev/null
    ln -sf /usr/local/bin/npx /usr/bin/npx 2>/dev/null
fi

PKG="vincel_core.tar.gz"
[[ "$OPT" == "2" ]] && PKG="vincel_master_full.tar.gz"
URL=$(python3 -c 'print("https://" + "raw." + "githubusercontent." + "com/thevincel01/TheVincel-Panel/main/'$PKG'")')

echo -e "  ${C_YELLOW}⏳ [2/4] Descargando ${PKG} (v19.2)...${C_RESET}"
rm -rf /tmp/vincel_pkg && mkdir -p /tmp/vincel_pkg /etc/thevincel
curl -fsL "${URL}?t=$(date +%s)" -o /tmp/vincel_pkg/pkg.tar.gz
[ ! -s /tmp/vincel_pkg/pkg.tar.gz ] && echo -e "  ${C_RED}[⛔] Error al descargar ${PKG}.${C_RESET}" && exit 1

echo -e "  ${C_YELLOW}⏳ [3/4] Instalando módulos en /usr/local/bin y /etc/thevincel...${C_RESET}"
tar -xzf /tmp/vincel_pkg/pkg.tar.gz -C /tmp/vincel_pkg/
cp -rf /tmp/vincel_pkg/bin/* /usr/local/bin/ 2>/dev/null
chmod +x /usr/local/bin/vincel* /usr/local/bin/centinela* 2>/dev/null
cp -rf /tmp/vincel_pkg/etc_thevincel/* /etc/thevincel/ 2>/dev/null
rm -rf /tmp/vincel_pkg

if [[ "$OPT" == "1" || "$OPT" == "4" ]]; then
    systemctl stop vincel-wabot.service vincel-whatsapp.service 2>/dev/null
    rm -rf /etc/thevincel/*auth* /etc/thevincel/*session* /etc/thevincel/wa_bot/*auth* /etc/thevincel/wa_bot/*session* /etc/thevincel/whatsapp_bot/*auth* /etc/thevincel/whatsapp_bot/*session* /etc/thevincel/wa_admin.txt /etc/thevincel/wa_contacts.json /etc/thevincel/owner_wa_lid.txt /etc/thevincel/license.key /etc/thevincel/lic_info.cache /etc/thevincel/galactic_vault.json /etc/thevincel/rescue_vault.json 2>/dev/null
fi

echo -e "  ${C_YELLOW}⏳ [4/4] Configurando motor WhatsApp Hub (Baileys)...${C_RESET}"
for d in /etc/thevincel/whatsapp_bot /etc/thevincel/wa_bot; do
    [ -f "$d/package.json" ] && (cd "$d" && npm install --no-audit --no-fund >/dev/null 2>&1)
done

if [[ "$OPT" == "4" ]]; then
    if [ -f /etc/thevincel/vincel_shield.py ]; then
        mkdir -p /var/backups/vincel_shield/bin /var/backups/vincel_shield/etc_thevincel
        cp -rf /usr/local/bin/vincel* /var/backups/vincel_shield/bin/ 2>/dev/null
        cp -rf /etc/thevincel/*.py /var/backups/vincel_shield/etc_thevincel/ 2>/dev/null
        python3 -W ignore /etc/thevincel/vincel_shield.py --init >/dev/null 2>&1 || python3 -W ignore /etc/thevincel/vincel_shield.py --status >/dev/null 2>&1 || true
    fi
    chmod 700 /etc/thevincel 2>/dev/null
    echo ""
    read -p "  🔑 Ingresa tu Licencia nueva (o presiona ENTER para omitir): " NEW_KEY
    if [[ -n "$NEW_KEY" ]]; then
        echo "$NEW_KEY" | tr -d ' \r\n' > /etc/thevincel/license.key
        echo -e "  ${C_GREEN}[✅] Serial guardado limpio en /etc/thevincel/license.key${C_RESET}"
    fi
    echo -e "\n  ${C_GREEN}[✅] Instalación 100% Clean Infalible completada sin ataduras! Ejecuta: vincel${C_RESET}\n"
elif [[ "$OPT" == "3" ]]; then
    echo -e "\n  ${C_GREEN}[✅] Vincel Rescue Engine v19.2 instalado. Ejecuta: vincel-rescue${C_RESET}\n"
else
    echo -e "\n  ${C_GREEN}[✅] The Vincel Panel Pro v19.2 instalado 100% limpio! Ejecuta: vincel${C_RESET}\n"
fi
