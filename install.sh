#!/usr/bin/env bash
set -e
clear
echo -e "\n  \033[38;5;51m╔══════════════════════════════════════════════════════════════╗\033[0m"
echo -e "  \033[38;5;205m║         🚀 INSTALADOR OFICIAL — THE VINCEL PRO v16.8         ║\033[0m"
echo -e "  \033[38;5;51m╚══════════════════════════════════════════════════════════════╝\033[0m\n"
echo -e "  \033[38;5;115m[ 1 ]\033[0m \033[38;5;252mEdicion Clientes (Limpia y Blindada — Sin clave)\033[0m"
echo -e "  \033[38;5;201m[ 2 ]\033[0m \033[38;5;252mEdicion Maestra Completa (Con datos y cuentas — Requiere Clave)\033[0m"
echo -e "  \033[38;5;220m[ 3 ]\033[0m \033[38;5;252mVincel Rescue Engine (Consola de Rescate Independiente — Con Licencia)\033[0m\n"
read -rp "  Elige una opcion (1, 2 o 3): " ED_OPT </dev/tty

REPO_RAW="https://raw.githubusercontent.com/thevincel01/TheVincel-Panel/main"
PKG_NAME="vincel_core.tar.gz"
EDITION_TITLE="Edicion Clientes (Limpia y Blindada)"

draw_bar() {
  local pct=$1
  local fname="$2"
  local stage="$3"
  local width=34
  local filled=$(( pct * width / 100 ))
  local empty=$(( width - filled ))
  local bar_fill=""
  local bar_empty=""
  for ((i=0; i<filled; i++)); do bar_fill+="━"; done
  for ((i=0; i<empty; i++)); do bar_empty+="─"; done
  printf "\r  \033[38;5;51m[\033[38;5;115m%s\033[38;5;240m%s\033[38;5;51m]\033[0m \033[38;5;220m%3d%%\033[0m │ \033[38;5;205m%-18s\033[0m │ \033[38;5;252m%-28.28s\033[0m\033[K" "$bar_fill" "$bar_empty" "$pct" "$stage" "$fname"
}

if [[ "$ED_OPT" == "3" ]]; then
  echo -e "\n  \033[38;5;116mInstalando:\033[0m \033[38;5;252mVincel Rescue Engine (Consola de Rescate)\033[0m\n"
  draw_bar 12 "Verificando entorno..." "PREPARANDO"
  apt-get update -y >/dev/null 2>&1 || true
  draw_bar 32 "python3, curl, tar..." "DEPENDENCIAS"
  apt-get install -y python3 curl tar >/dev/null 2>&1 || true
  mkdir -p /etc/thevincel /usr/local/bin
  draw_bar 60 "rescue.sh -> vincel-rescue" "DESCARGANDO"
  curl -fsSL "$REPO_RAW/rescue.sh" -o /usr/local/bin/vincel-rescue
  draw_bar 82 "/usr/local/bin/vincel-rescue" "INSTALANDO (1/2)"
  chmod +x /usr/local/bin/vincel-rescue
  draw_bar 95 "/usr/local/bin/rescue" "INSTALANDO (2/2)"
  ln -sf /usr/local/bin/vincel-rescue /usr/local/bin/rescue
  draw_bar 100 "Vincel Rescue Engine listo" "COMPLETADO"
  sleep 0.5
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
  PKG_NAME="vincel_master_full.tar.gz"
  EDITION_TITLE="Edicion Maestra Completa"
fi

draw_bar() {
  local pct=$1
  local fname="$2"
  local stage="$3"
  local width=34
  local filled=$(( pct * width / 100 ))
  local empty=$(( width - filled ))
  local bar_fill=""
  local bar_empty=""
  for ((i=0; i<filled; i++)); do bar_fill+="━"; done
  for ((i=0; i<empty; i++)); do bar_empty+="─"; done
  printf "\r  \033[38;5;51m[\033[38;5;115m%s\033[38;5;240m%s\033[38;5;51m]\033[0m \033[38;5;220m%3d%%\033[0m │ \033[38;5;205m%-18s\033[0m │ \033[38;5;252m%-28.28s\033[0m\033[K" "$bar_fill" "$bar_empty" "$pct" "$stage" "$fname"
}

echo -e "\n  \033[38;5;116mInstalando:\033[0m \033[38;5;252m$EDITION_TITLE\033[0m\n"

draw_bar 2 "Verificando sistema..." "PREPARANDO"
apt-get update -y >/dev/null 2>&1 || true
draw_bar 10 "python3, curl, tar..." "DEPENDENCIAS"
apt-get install -y python3 curl tar >/dev/null 2>&1 || true
mkdir -p /etc/thevincel /usr/local/bin /tmp/vincel_inst

draw_bar 18 "vincel-rescue (Rescate)" "DESCARGANDO"
curl -fsSL "$REPO_RAW/rescue.sh" -o /usr/local/bin/vincel-rescue 2>/dev/null || true
chmod +x /usr/local/bin/vincel-rescue 2>/dev/null || true
ln -sf /usr/local/bin/vincel-rescue /usr/local/bin/rescue 2>/dev/null || true

draw_bar 28 "$PKG_NAME" "DESCARGANDO"
curl -fsSL "$REPO_RAW/$PKG_NAME" -o /tmp/vincel_inst/pkg.tar.gz

draw_bar 40 "Descomprimiendo modulos..." "EXTRAYENDO"
tar -xzf /tmp/vincel_inst/pkg.tar.gz -C /tmp/vincel_inst

python3 - << 'PY_INSTALL_FILES'
import os, sys, time, shutil

src_root = "/tmp/vincel_inst"
tasks = []

bin_dir = os.path.join(src_root, "bin")
if os.path.isdir(bin_dir):
    for fn in sorted(os.listdir(bin_dir)):
        fp = os.path.join(bin_dir, fn)
        if os.path.isfile(fp):
            tasks.append((fp, os.path.join("/usr/local/bin", fn), fn))

etc_dir = os.path.join(src_root, "etc_thevincel")
if os.path.isdir(etc_dir):
    for root, dirs, files in os.walk(etc_dir):
        rel = os.path.relpath(root, etc_dir)
        dst_base = "/etc/thevincel" if rel == "." else os.path.join("/etc/thevincel", rel)
        for fn in sorted(files):
            fp = os.path.join(root, fn)
            tasks.append((fp, os.path.join(dst_base, fn), fn))

total = max(len(tasks), 1)
width = 34

for idx, (src, dst, label) in enumerate(tasks, 1):
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copy2(src, dst)
    pct = 45 + int((idx / total) * 47)
    filled = int(pct * width / 100)
    empty = width - filled
    bar = f"[38;5;51m[[38;5;115m{'━'*filled}[38;5;240m{'─'*empty}[38;5;51m][0m"
    sys.stdout.write(f"
  {bar} [38;5;220m{pct:3d}%[0m │ [38;5;205m{f'INSTALANDO ({idx}/{total})':<18}[0m │ [38;5;252m{label[:28]:<28}[0m[K")
    sys.stdout.flush()
    time.sleep(0.025)
PY_INSTALL_FILES

draw_bar 94 "Permisos y servicios..." "CONFIGURANDO"
chmod +x /usr/local/bin/vincel /usr/local/bin/vincel-rescue /etc/thevincel/*.sh 2>/dev/null || true

if [[ -f /etc/thevincel/apply_client_manifest.py ]]; then
  draw_bar 96 "apply_client_manifest.py" "CONFIGURANDO"
  python3 -W ignore /etc/thevincel/apply_client_manifest.py >/dev/null 2>&1 || true
fi

if [[ -d /tmp/vincel_inst/accounts_bundle ]]; then
  draw_bar 98 "Cuentas y bases de datos" "SINCRONIZANDO"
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
draw_bar 100 "Todos los modulos listos" "COMPLETADO"
echo -e "\n\n  \033[38;5;115m[✅ INSTALACION COMPLETADA AL 100%] Escribe 'vincel' para abrir tu panel.\033[0m\n"
