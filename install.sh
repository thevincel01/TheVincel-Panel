#!/usr/bin/env bash
set -e
clear
echo -e "\n  \033[38;5;51m╔══════════════════════════════════════════════════════╗\033[0m"
echo -e "  \033[38;5;205m║     ⚡ INSTALADOR HYPER-TURBO — THE VINCEL PRO v19.1  ║\033[0m"
echo -e "  \033[38;5;51m╚══════════════════════════════════════════════════════╝\033[0m\n"
echo -e "  \033[38;5;115m[ 1 ]\033[0m \033[38;5;252mEdicion Clientes (Limpia y Blindada — Sin clave)\033[0m"
echo -e "  \033[38;5;201m[ 2 ]\033[0m \033[38;5;252mEdicion Maestra (Con datos y cuentas — Con Clave)\033[0m"
echo -e "  \033[38;5;220m[ 3 ]\033[0m \033[38;5;252mVincel Rescue Engine (Consola Rescate — Con Licencia)\033[0m\n"
read -rp "  Elige una opcion (1, 2 o 3): " ED_OPT </dev/tty

REPO_RAW="https://raw.githubusercontent.com/thevincel01/TheVincel-Panel/main"
PKG_NAME="vincel_core.tar.gz"
EDITION_TITLE="Edicion Clientes (Limpia)"

if [[ "$ED_OPT" == "2" ]]; then
  read -rsp "  🔑 Clave Maestra de Propietario: " IN_PASS </dev/tty
  echo ""
  IN_HASH=$(printf "%s" "$IN_PASS" | sha256sum | awk '{print $1}')
  if [[ "$IN_HASH" != "06cc082d0da8c1ae496584aad8c4340d4926d4e32551dea5c139216b3c060e8b" ]]; then
    echo -e "\n  \033[38;5;210m[⛔ CLAVE INCORRECTA] Acceso denegado.\033[0m\n"
    exit 1
  fi
  PKG_NAME="vincel_master_full.tar.gz"
  EDITION_TITLE="Edicion Maestra Completa"
elif [[ "$ED_OPT" == "3" ]]; then
  EDITION_TITLE="Vincel Rescue Engine"
fi

echo -e "\n  \033[38;5;116mInstalando:\033[0m \033[38;5;252m$EDITION_TITLE\033[0m\n"

CUR_PCT=1
smooth_to() {
  local target=$1
  local label="$2"
  local w=22
  while (( CUR_PCT <= target )); do
    local fl=$(( CUR_PCT * w / 100 ))
    local em=$(( w - fl ))
    local bf="" be=""
    for ((i=0; i<fl; i++)); do bf+="━"; done
    for ((i=0; i<em; i++)); do be+="─"; done
    printf "\r  \033[38;5;51m[\033[38;5;115m%s\033[38;5;240m%s\033[38;5;51m]\033[0m \033[38;5;220m%3d%%\033[0m │ \033[38;5;252m%-24.24s\033[0m\033[K" "$bf" "$be" "$CUR_PCT" "$label"
    CUR_PCT=$(( CUR_PCT + 1 ))
    sleep 0.012
  done
}

smooth_to 8 "Iniciando motor turbo..."
if ! command -v python3 >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1 || ! command -v tar >/dev/null 2>&1; then
  smooth_to 14 "Instalando dependencias..."
  apt-get update -qq >/dev/null 2>&1 && apt-get install -y -qq python3 curl tar >/dev/null 2>&1 || true
fi

mkdir -p /etc/thevincel /usr/local/bin /tmp/vincel_inst
smooth_to 16 "Conectando repositorio..."

if [[ "$ED_OPT" == "3" ]]; then
  curl -fsSL --connect-timeout 8 "$REPO_RAW/rescue.sh?t=$(date +%s)" -o /usr/local/bin/vincel-rescue
  smooth_to 55 "Descargando rescue.sh..."
  chmod +x /usr/local/bin/vincel-rescue
  smooth_to 80 "/usr/local/bin/vincel-rescue"
  ln -sf /usr/local/bin/vincel-rescue /usr/local/bin/rescue
  smooth_to 100 "/usr/local/bin/rescue (Listo)"
  echo -e "\n"
  python3 -W ignore /usr/local/bin/vincel-rescue </dev/tty
  exit 0
fi

curl -fsSL --connect-timeout 8 "$REPO_RAW/rescue.sh?t=$(date +%s)" -o /usr/local/bin/vincel-rescue 2>/dev/null &
PID_R=$!
curl -fsSL --connect-timeout 8 "$REPO_RAW/$PKG_NAME?t=$(date +%s)" -o /tmp/vincel_inst/pkg.tar.gz
wait $PID_R 2>/dev/null || true
chmod +x /usr/local/bin/vincel-rescue 2>/dev/null || true
ln -sf /usr/local/bin/vincel-rescue /usr/local/bin/rescue 2>/dev/null || true

smooth_to 30 "Descargando $PKG_NAME..."
tar -xzf /tmp/vincel_inst/pkg.tar.gz -C /tmp/vincel_inst
smooth_to 40 "Extrayendo modulos..."

python3 -W ignore - << 'PY_INSTALL_1_100'
import os, sys, time, shutil

src_root = "/tmp/vincel_inst"
tasks = []

for sub, dst_root in [("bin", "/usr/local/bin"), ("etc_thevincel", "/etc/thevincel")]:
    sdir = os.path.join(src_root, sub)
    if os.path.isdir(sdir):
        for root, _, files in os.walk(sdir):
            rel = os.path.relpath(root, sdir)
            dbase = dst_root if rel == "." else os.path.join(dst_root, rel)
            for fn in sorted(files):
                tasks.append((os.path.join(root, fn), os.path.join(dbase, fn), fn))

total = max(len(tasks), 1)
w = 22
cr = chr(13)
esc = chr(27)

for idx, (src, dst, label) in enumerate(tasks, 1):
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copy2(src, dst)
    pct = 41 + int((idx / total) * 53)
    fl = int(pct * w / 100)
    bar = f"{esc}[38;5;51m[{esc}[38;5;115m{'━'*fl}{esc}[38;5;240m{'─'*(w-fl)}{esc}[38;5;51m]{esc}[0m"
    sys.stdout.write(f"{cr}  {bar} {esc}[38;5;220m{pct:3d}%{esc}[0m │ {esc}[38;5;252m{label[:24]:<24}{esc}[0m{esc}[K")
    sys.stdout.flush()
    time.sleep(0.015)
PY_INSTALL_1_100

CUR_PCT=95
smooth_to 96 "Activando permisos..."
chmod +x /usr/local/bin/vincel /usr/local/bin/vincel-rescue /etc/thevincel/*.sh 2>/dev/null || true
[[ -f /etc/thevincel/apply_client_manifest.py ]] && python3 -W ignore /etc/thevincel/apply_client_manifest.py >/dev/null 2>&1 || true

if [[ -d /tmp/vincel_inst/accounts_bundle ]]; then
  smooth_to 98 "Sincronizando cuentas..."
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

rm -f /etc/thevincel/license.key /etc/thevincel/lic_info.cache
rm -rf /tmp/vincel_inst
smooth_to 100 "Completado al 100%!"
echo -e "\n\n  \033[38;5;115m[✅ INSTALACION COMPLETADA] Escribe 'vincel' para abrir tu panel.\033[0m\n"
[ -n "$BAK_CLIENT_LIC" ] && mkdir -p /etc/thevincel && echo "$BAK_CLIENT_LIC" > /etc/thevincel/license.key
[ -f /tmp/.vincel_lic_bak ] && mkdir -p /etc/thevincel && mv -f /tmp/.vincel_lic_bak /etc/thevincel/license.key && python3 -W ignore -c "import sys; sys.path.insert(0,'/etc/thevincel'); import vincel_client_guard_stub as g; g.verify_runtime()" >/dev/null 2>&1 || true
