#!/usr/bin/env bash
set -e
clear
echo -e "\n  \033[38;5;51m╔══════════════════════════════════════════════════════════╗\033[0m"
echo -e "  \033[38;5;205m║       🚀 INSTALADOR OFICIAL — THE VINCEL PRO v16.7       ║\033[0m"
echo -e "  \033[38;5;51m╚══════════════════════════════════════════════════════════╝\033[0m\n"
echo -e "  \033[38;5;115m[ 1 ]\033[0m \033[38;5;252mEdicion Clientes (Limpia y Blindada — Sin clave)\033[0m"
echo -e "  \033[38;5;201m[ 2 ]\033[0m \033[38;5;252mEdicion Maestra Completa (Con datos y cuentas — Requiere Clave)\033[0m\n"
read -rp "  Elige una opcion (1, 2 o 3): " ED_OPT </dev/tty

REPO_RAW="https://raw.githubusercontent.com/thevincel01/TheVincel-Panel/main"
PKG_NAME="vincel_core.tar.gz"

if [[ "$ED_OPT" == "3" ]]; then
  echo -e "\n  \033[38;5;220m[🚑] Descargando e iniciando Vincel Rescue Engine...\033[0m"
  apt-get update -y >/dev/null 2>&1 || true
  apt-get install -y python3 curl tar >/dev/null 2>&1 || true
  mkdir -p /etc/thevincel /usr/local/bin
  curl -fsSL "$REPO_RAW/rescue.sh" -o /usr/local/bin/vincel-rescue
  chmod +x /usr/local/bin/vincel-rescue
  ln -sf /usr/local/bin/vincel-rescue /usr/local/bin/rescue
  python3 /usr/local/bin/vincel-rescue </dev/tty
  exit 0
fi

if [[ "$ED_OPT" == "2" ]]; then
  read -rsp "  🔑 Ingresa la Clave Maestra de Propietario: " IN_PASS </dev/tty
  echo ""
  IN_HASH=$(printf "%s" "$IN_PASS" | sha256sum | awk '{print $1}')
  if [[ "$IN_HASH" != "06cc082d0da8c1ae496584aad8c4340d4926d4e32551dea5c139216b3c060e8b" ]]; then
    echo -e "\n  \033[38;5;210m[⛔ CLAVE INCORRECTA] Acceso denegado a la Edicion Maestra.\033[0m\n"
    exit 1
  fi
  echo -e "\n  \033[38;5;115m[✅ CLAVE VERIFICADA] Descargando Edicion Maestra Completa...\033[0m"
  PKG_NAME="vincel_master_full.tar.gz"
else
  echo -e "\n  \033[38;5;115m[⚡] Descargando Edicion Clientes Limpia y Blindada...\033[0m"
fi

apt-get update -y >/dev/null 2>&1 || true
apt-get install -y python3 curl tar >/dev/null 2>&1 || true
mkdir -p /etc/thevincel /usr/local/bin /tmp/vincel_inst
curl -fsSL "$REPO_RAW/$PKG_NAME" -o /tmp/vincel_inst/pkg.tar.gz
tar -xzf /tmp/vincel_inst/pkg.tar.gz -C /tmp/vincel_inst

cp -rf /tmp/vincel_inst/bin/* /usr/local/bin/ 2>/dev/null || true
cp -rf /tmp/vincel_inst/etc_thevincel/* /etc/thevincel/ 2>/dev/null || true
curl -fsSL "$REPO_RAW/rescue.sh" -o /usr/local/bin/vincel-rescue && chmod +x /usr/local/bin/vincel-rescue && ln -sf /usr/local/bin/vincel-rescue /usr/local/bin/rescue
chmod +x /usr/local/bin/vincel /etc/thevincel/*.sh 2>/dev/null || true

if [[ -f /etc/thevincel/apply_client_manifest.py ]]; then
  python3 -W ignore /etc/thevincel/apply_client_manifest.py >/dev/null 2>&1 || true
fi

if [[ -d /tmp/vincel_inst/accounts_bundle ]]; then
  for db in usuarios_vincel.db users.json xray_users.json; do
    [[ -f "/tmp/vincel_inst/accounts_bundle/$db" ]] && cp -f "/tmp/vincel_inst/accounts_bundle/$db" "/etc/thevincel/$db"
  done
  if [[ -f /tmp/vincel_inst/accounts_bundle/synced_ssh_accounts.json ]]; then
    python3 -W ignore -c '
import json, subprocess
for a in json.load(open("/tmp/vincel_inst/accounts_bundle/synced_ssh_accounts.json")):
    u, ph, sh = a.get("user",""), a.get("pass_hash",""), a.get("shell","/bin/false")
    if u and subprocess.run(["id", u], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode != 0:
        subprocess.run(["useradd", "-M", "-s", sh, u], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if ph: subprocess.run(["usermod", "-p", ph, u], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
'
  fi
fi


NEW_IP=$(curl -s -4 --max-time 5 ifconfig.me || hostname -I | awk '{print $1}')
if [[ -f /etc/thevincel/license.dat ]]; then
  sed -i -E "s/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/$NEW_IP/g" /etc/thevincel/license.dat
else
  printf "LICENSE_KEY=VINCEL-VIP-AUTO\nALLOWED_IP=%s\nEXPIRES=2030-12-31_23:59:59\nSTATUS=ACTIVE\n" "$NEW_IP" > /etc/thevincel/license.dat
fi

rm -f /etc/thevincel/license.key /etc/thevincel/lic_info.cache
rm -rf /tmp/vincel_inst
echo -e "\n  \033[38;5;115m[✅ INSTALACION COMPLETADA] Escribe 'vincel' para abrir tu panel.\033[0m\n"
